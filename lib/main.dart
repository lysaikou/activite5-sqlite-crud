import 'package:activite5/modele/redacteur.dart';
import 'package:flutter/material.dart';
import 'views/redacteur_interface.dart';

void main() {
  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des Redacteurs',
      debugShowCheckedModeBanner: false,
      home: RedacteurInterface(),
    );
  }
}
