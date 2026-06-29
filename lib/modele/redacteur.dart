import 'package:flutter/foundation.dart';

class Redacteur {
  int? id;
  String nom;
  String prenom;
  String email;

  // Constructeur avec tous les attributs
  Redacteur(this.id, this.nom, this.prenom, this.email);

  // Constructeur sans id
  Redacteur.sansId(this.nom, this.prenom, this.email);

  // Convertit un objet Redacteur en Map
  Map<String, dynamic> toMap() {
    return {'id': id, 'nom': nom, 'prenom': prenom, 'email': email};
  }

  // Reconstruit un objet Redacteur à partir d'une Map
  factory Redacteur.fromMap(Map<String, dynamic> map) {
    return Redacteur(map['id'], map['nom'], map['prenom'], map['email']);
  }
}
