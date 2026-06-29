import 'package:activite5/modele/redacteur.dart';
import 'package:activite5/services/database_manager.dart';
import 'package:flutter/material.dart';
//import 'package:sqflite/sqflite.dart';

class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  List<Redacteur> _redacteurs = [];

  final DatabaseManager _databaseManager = DatabaseManager();

  Future<void> _ajouterRedacteur() async {
    final nom = _nomController.text;
    final prenom = _prenomController.text;
    final email = _emailController.text;
    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      return;
    }

    final redacteur = Redacteur.sansId(nom, prenom, email);

    await _databaseManager.insertRedacteur(redacteur);
    await _chargerRedacteurs();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Rédacteur ajouté avec succès"),
        backgroundColor: Colors.green,
      ),
    );

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();
  }

  @override
  void initState() {
    super.initState();

    _chargerRedacteurs();
  }

  Future<void> _chargerRedacteurs() async {
    final redacteurs = await _databaseManager.getRedacteurs();

    setState(() {
      _redacteurs = redacteurs;
    });
  }

  //Suppression d'un redacteur
  Future<void> _supprimerRedacteur(int id) async {
    await _databaseManager.deleteRedacteur(id);
    await _chargerRedacteurs();
  }

  //modification d'un redacteur
  Future<void> _modifierRedacteur(Redacteur redacteur) async {
    final nomController = TextEditingController(text: redacteur.nom);
    final prenomController = TextEditingController(text: redacteur.prenom);
    final emailController = TextEditingController(text: redacteur.email);
    //fenettre pour effectuer la modification
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Modifier un rédacteur"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: prenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'E-mail'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Annuler"),
            ),

            ElevatedButton(
              onPressed: () async {
                final redacteurModifie = Redacteur(
                  redacteur.id!,
                  nomController.text,
                  prenomController.text,
                  emailController.text,
                );
                await _databaseManager.updateRedacteur(redacteurModifie);

                await _chargerRedacteurs();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Rédacteur modifié avec succès"),
                    backgroundColor: Colors.blue,
                  ),
                );

                Navigator.pop(context);
              },
              child: const Text("Modifier"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people),
            SizedBox(width: 8),
            Text(
              "Gestion des rédacteurs",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Text(
                "Nombre de rédacteurs : ${_redacteurs.length}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            TextField(
              controller: _nomController,
              decoration: InputDecoration(
                labelText: 'Nom',
                hintText: 'Saisissez le nom',
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),
            TextField(
              controller: _prenomController,
              decoration: InputDecoration(
                labelText: 'Prénom',
                hintText: 'Saisissez le prénom',
                prefixIcon: const Icon(Icons.badge),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'E-mail',
                prefixIcon: const Icon(Icons.email),
                hintText: 'Saisissez l’adresse e-mail',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            //Ajoutter un redacteur
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  _ajouterRedacteur();
                },
                icon: const Icon(Icons.add),
                label: const Text(
                  "Ajouter un rédacteur",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            Expanded(
              child: _redacteurs.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 80,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Aucun rédacteur enregistré",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Ajoutez votre premier rédacteur",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: _redacteurs.length,
                      itemBuilder: (context, index) {
                        final redacteur = _redacteurs[index];
                        return Card(
                          elevation: 4,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              child: Icon(Icons.person),
                            ),
                            title: Text("${redacteur.nom} ${redacteur.prenom}"),
                            subtitle: Text(redacteur.email),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.blueAccent,
                                  ),
                                  onPressed: () {
                                    _modifierRedacteur(redacteur);
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text("Confirmation"),

                                          content: const Text(
                                            "Voulez-vous vraiment supprimer ce rédacteur ?",
                                          ),

                                          actions: [
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(context);
                                              },
                                              child: const Text("Annuler"),
                                            ),

                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed: () async {
                                                await _supprimerRedacteur(
                                                  redacteur.id!,
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      "Rédacteur supprimé avec succès",
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                                Navigator.pop(context);
                                              },
                                              child: const Text("Supprimer"),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
