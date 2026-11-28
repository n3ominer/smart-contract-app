import 'package:flutter/material.dart';

import '../config/blockchain_config.dart';
import '../services/web3_service.dart';

/// Ecran unique de l'application : 2 onglets (Election / Cagnotte).
///
/// C'est ici qu'on cree l'unique instance de [Web3Service], partagee par les
/// deux onglets et fermee dans dispose().
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Web3Service _web3;

  @override
  void initState() {
    super.initState();
    _web3 = Web3Service();
  }

  @override
  void dispose() {
    // Libere le client HTTP du noeud RPC.
    _web3.fermer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('TP Blockchain — Sepolia'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.how_to_vote), text: 'Élection'),
              Tab(icon: Icon(Icons.savings), text: 'Cagnotte'),
            ],
          ),
        ),
        body: BlockchainConfig.estConfigure
            ? const TabBarView(
                children: [
                  Center(child: Text('Onglet Élection — à venir')),
                  Center(child: Text('Onglet Cagnotte — à venir')),
                ],
              )
            : const _MessageConfigManquante(),
      ),
    );
  }
}

/// Affiche la liste des valeurs a remplir quand BlockchainConfig est encore
/// rempli de placeholders (evite des erreurs reseau incomprehensibles).
class _MessageConfigManquante extends StatelessWidget {
  const _MessageConfigManquante();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings, size: 48),
            const SizedBox(height: 16),
            Text(
              'Configuration incomplète',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Renseignez lib/config/blockchain_config.dart :\n'
              '• rpcUrl (Infura / Alchemy Sepolia)\n'
              '• privateKey (compte de test jetable)\n'
              '• adresseElection et adresseCagnotte\n\n'
              'Puis collez les 2 ABI dans assets/abi/.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
