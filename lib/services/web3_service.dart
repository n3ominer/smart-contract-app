import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';

import '../config/blockchain_config.dart';

/// Service bas niveau : c'est le SEUL endroit qui parle a web3dart.
///
/// Il expose 4 briques reutilisables par les services metier
/// (ElectionService, CagnotteService) :
///   1. chargerContrat()  : lit une ABI dans les assets -> DeployedContract
///   2. lire()            : appel `view` (gratuit, pas de transaction)
///   3. ecrire()          : envoi d'une transaction signee (payante en gas)
///   4. attendreRecu()    : polling jusqu'a ce que la tx soit minee
class Web3Service {
  /// Client JSON-RPC vers le noeud Sepolia.
  final Web3Client _client;

  /// Cache des credentials : construit a la demande, car une cle privee encore
  /// en placeholder ferait planter l'application au demarrage.
  EthPrivateKey? _credentials;

  Web3Service() : _client = Web3Client(BlockchainConfig.rpcUrl, http.Client());

  /// Compte utilise pour signer. Leve une exception lisible si la cle privee
  /// n'a pas ete renseignee dans BlockchainConfig.
  EthPrivateKey get _compte {
    try {
      return _credentials ??= EthPrivateKey.fromHex(BlockchainConfig.privateKey);
    } catch (_) {
      throw Exception(
        'Cle privee invalide : renseignez BlockchainConfig.privateKey '
        '(0x + 64 caracteres hexadecimaux, compte de test uniquement).',
      );
    }
  }

  /// Adresse publique du compte de test (celle qui vote / contribue).
  String get adresseCompte => _compte.address.hexEip55;

  /// Solde en ETH du compte de test (utile pour verifier qu'on a du gas).
  Future<double> soldeDuCompte() async {
    final solde = await _client.getBalance(_compte.address);
    return solde.getValueInUnit(EtherUnit.ether);
  }

  /// Charge une ABI depuis les assets et la lie a une adresse deployee.
  ///
  /// [cheminAbi] ex. 'assets/abi/election.json'
  /// [nomContrat] nom logique du contrat (sert aux messages d'erreur de l'ABI)
  Future<DeployedContract> chargerContrat({
    required String cheminAbi,
    required String nomContrat,
    required String adresse,
  }) async {
    final abiJson = await rootBundle.loadString(cheminAbi);
    if (abiJson.trim() == '[]' || abiJson.trim().isEmpty) {
      throw Exception(
        'ABI vide dans $cheminAbi : collez-y l\'ABI du contrat $nomContrat '
        'copiee depuis Remix (onglet "Compile" > bouton ABI).',
      );
    }
    return DeployedContract(
      ContractAbi.fromJson(abiJson, nomContrat),
      EthereumAddress.fromHex(adresse),
    );
  }

  /// Appel d'une fonction `view` / `pure`. Ne coute rien et ne signe rien.
  ///
  /// Retourne une liste de valeurs brutes : les `uint` et les `enum` Solidity
  /// arrivent en [BigInt], les `address` en [EthereumAddress].
  Future<List<dynamic>> lire({
    required DeployedContract contrat,
    required String fonction,
    List<dynamic> params = const [],
  }) {
    return _client.call(
      contract: contrat,
      function: contrat.function(fonction),
      params: params,
    );
  }

  /// Envoie une transaction signee et retourne son hash.
  ///
  /// [valeurEnWei] : montant d'ETH a joindre (fonctions `payable` comme
  /// contribuer()). Laisser null pour une fonction non payable.
  ///
  /// Le `chainId` est OBLIGATOIRE : sans lui, la signature n'est pas conforme
  /// a l'EIP-155 et le noeud rejette la transaction.
  Future<String> ecrire({
    required DeployedContract contrat,
    required String fonction,
    List<dynamic> params = const [],
    BigInt? valeurEnWei,
  }) {
    return _client.sendTransaction(
      _compte,
      Transaction.callContract(
        contract: contrat,
        function: contrat.function(fonction),
        parameters: params,
        value: valeurEnWei == null ? null : EtherAmount.inWei(valeurEnWei),
      ),
      chainId: BlockchainConfig.chainId,
    );
  }

  /// Attend qu'une transaction soit minee en interrogeant le noeud toutes les
  /// [intervalle]. Retourne le recu, ou leve une exception apres un timeout.
  ///
  /// Sepolia mine un bloc toutes ~12 s : 60 tentatives ~= 2 minutes.
  Future<TransactionReceipt> attendreRecu(
    String hashTx, {
    Duration intervalle = const Duration(seconds: 2),
    int maxTentatives = 60,
  }) async {
    for (var tentative = 0; tentative < maxTentatives; tentative++) {
      final recu = await _client.getTransactionReceipt(hashTx);
      if (recu != null) {
        if (recu.status == false) {
          throw Exception('Transaction rejetee par le contrat (revert) : $hashTx');
        }
        return recu;
      }
      await Future<void>.delayed(intervalle);
    }
    throw Exception(
      'Transaction toujours en attente apres ${maxTentatives * intervalle.inSeconds}s : $hashTx',
    );
  }

  // --- Conversions wei <-> ETH -------------------------------------------
  // Regroupees ici pour que les widgets n'aient jamais besoin de web3dart.

  /// wei (BigInt) -> ETH (double), pour l'affichage uniquement.
  static double weiVersEth(BigInt wei) =>
      EtherAmount.inWei(wei).getValueInUnit(EtherUnit.ether);

  /// ETH (double saisi par l'utilisateur) -> wei (BigInt).
  ///
  /// ⚠️ Le passage par un `double` peut introduire une erreur d'arrondi sur
  /// les montants a beaucoup de decimales (un double n'a que ~15 chiffres
  /// significatifs). Acceptable pour un TP avec des montants type 0.01 ETH ;
  /// en production on parserait la chaine en BigInt sans passer par un double.
  static BigInt ethVersWei(double montantEth) =>
      BigInt.from(montantEth * 1e18);

  /// Libere le client HTTP sous-jacent. A appeler dans le dispose() du widget.
  Future<void> fermer() => _client.dispose();
}
