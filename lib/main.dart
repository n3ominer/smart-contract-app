import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const TpBlockchainApp());
}

/// Point d'entree de l'application.
/// Un seul ecran : HomeScreen, avec 2 onglets (Election / Cagnotte).
class TpBlockchainApp extends StatelessWidget {
  const TpBlockchainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TP Blockchain — Election & Cagnotte',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const HomeScreen(),
    );
  }
}
