import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/ouvrier.dart';

class OuvrierScreen extends StatefulWidget {
  const OuvrierScreen({super.key});

  @override
  State<OuvrierScreen> createState() => _OuvrierScreenState();
}

class _OuvrierScreenState extends State<OuvrierScreen> {
  final dbHelper = DatabaseHelper.instance;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  List<Ouvrier> _ouvriers = [];

  @override
  void initState() {
    super.initState();
    _loadOuvriers();
  }

  Future<void> _loadOuvriers() async {
    final db = await dbHelper.database;
    final data = await db.query('ouvriers');
    setState(() {
      _ouvriers = data.map((e) => Ouvrier.fromMap(e)).toList();
    });
  }

  Future<void> _addOuvrier() async {
    try {
      if (_nomController.text.isEmpty ||
          _contactController.text.isEmpty ||
          _roleController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez remplir tous les champs')),
        );
        return;
      }

      final ouvrier = {
        'nom': _nomController.text,
        'contact': _contactController.text,
        'role': _roleController.text,
      };

      await dbHelper.insertOuvrier(ouvrier);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ouvrier ajouté avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      _clearFields();
      _loadOuvriers();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _clearFields() {
    _nomController.clear();
    _contactController.clear();
    _roleController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ouvriers'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _nomController,
                      decoration: const InputDecoration(
                        labelText: 'Nom de l\'ouvrier',
                        icon: Icon(Icons.person),
                      ),
                    ),
                    TextField(
                      controller: _contactController,
                      decoration: const InputDecoration(
                        labelText: 'Contact',
                        icon: Icon(Icons.phone),
                      ),
                    ),
                    TextField(
                      controller: _roleController,
                      decoration: const InputDecoration(
                        labelText: 'Rôle',
                        icon: Icon(Icons.work),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _addOuvrier,
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter l\'ouvrier'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _ouvriers.length,
              itemBuilder: (context, index) {
                final ouvrier = _ouvriers[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text(ouvrier.nom),
                    subtitle: Text(
                      'Contact: ${ouvrier.contact}\n'
                      'Rôle: ${ouvrier.role}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final db = await dbHelper.database;
                        await db.delete(
                          'ouvriers',
                          where: 'id = ?',
                          whereArgs: [ouvrier.id],
                        );
                        _loadOuvriers();
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}