import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../modele/redacteur.dart';

// Classe responsable de la gestion de la base de données SQLite
class DatabaseManager {
  // Variable statique qui contiendra l'instance unique de la base de données
  static Database? _database;

  // Getter permettant d'obtenir la base de données
  // Si elle existe déjà, on la retourne.
  // Sinon, on l'initialise.
  Future<Database> get database async {
    // Vérifie si la base de données est déjà ouverte
    if (_database != null) {
      return _database!;
    }

    // Sinon, on crée ou on ouvre la base
    _database = await _initDatabase();

    return _database!;
  }

  // Méthode privée qui crée ou ouvre la base de données
  Future<Database> _initDatabase() async {
    // Récupère le dossier réservé aux bases de données SQLite
    final databasePath = await getDatabasesPath();

    // Construit le chemin complet du fichier redacteurs.db
    final path = join(databasePath, 'redacteurs.db');

    // Ouvre la base si elle existe,
    // sinon elle est créée automatiquement
    return await openDatabase(
      // Chemin du fichier de la base
      path,

      // Version actuelle de la base
      version: 1,

      // Cette fonction est exécutée uniquement
      // lors de la première création de la base
      onCreate: (db, version) async {
        // Création de la table des rédacteurs
        await db.execute('''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
          )
        ''');
      },
    );
  }

  // Méthode permettant d'ajouter un rédacteur dans la base de données
  Future<int> insertRedacteur(Redacteur redacteur) async {
    final db = await database;
    return await db.insert('redacteurs', redacteur.toMap());
  }

  // Méthode permettant de récupérer tous les rédacteurs
  Future<List<Redacteur>> getRedacteurs() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('redacteurs');

    return maps.map((map) => Redacteur.fromMap(map)).toList();
  }

  // Méthode permettant de modifier un rédacteur
  Future<int> updateRedacteur(Redacteur redacteur) async {
    final db = await database;
    return await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  // Méthode permettant de supprimer un rédacteur
  Future<int> deleteRedacteur(int id) async {
    final db = await database;

    return await db.delete('redacteurs', where: 'id = ?', whereArgs: [id]);
  }
}
