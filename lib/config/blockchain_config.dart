/// Configuration de la connexion blockchain (testnet Sepolia).
///
/// ⚠️⚠️ AVERTISSEMENT DE SECURITE — TP UNIQUEMENT ⚠️⚠️
/// La cle privee est stockee en clair dans le code source. C'est un
/// ANTI-PATTERN ASSUME, acceptable seulement dans un contexte pedagogique :
///   - n'utilisez QU'UN COMPTE DE TEST JETABLE, sans valeur reelle ;
///   - ne committez JAMAIS une vraie cle privee (ni un mnemonique) ;
///   - dans une vraie application, la signature se delegue au wallet de
///     l'utilisateur (MetaMask / WalletConnect), l'app ne voit jamais la cle.
class BlockchainConfig {
  /// URL du noeud RPC Sepolia (Infura, Alchemy, ou un noeud public).
  /// Exemple : `https://sepolia.infura.io/v3/VOTRE_CLE`
  static const String rpcUrl = 'https://sepolia.infura.io/v3/VOTRE_CLE_INFURA';

  /// Identifiant de chaine. 11155111 = Sepolia.
  /// Obligatoire a l'envoi d'une transaction (protection anti-replay, EIP-155).
  static const int chainId = 11155111;

  /// Cle privee du compte de test utilise pour signer les transactions.
  /// Format : 0x suivi de 64 caracteres hexadecimaux.
  static const String privateKey = '0xVOTRE_CLE_PRIVEE_DE_TEST';

  /// Adresse du contrat ElectionDelegue deploye sur Sepolia.
  static const String adresseElection = '0xADRESSE_ELECTION';

  /// Adresse du contrat Cagnotte deploye sur Sepolia.
  static const String adresseCagnotte = '0xADRESSE_CAGNOTTE';

  /// true si les valeurs ci-dessus ont ete remplacees par de vraies valeurs.
  /// Permet d'afficher un message clair dans l'UI plutot qu'une erreur reseau.
  static bool get estConfigure =>
      !rpcUrl.contains('VOTRE_CLE_INFURA') &&
      !privateKey.contains('VOTRE_CLE') &&
      !adresseElection.contains('ADRESSE') &&
      !adresseCagnotte.contains('ADRESSE');
}
