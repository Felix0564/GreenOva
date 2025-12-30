import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/activite.dart';
import '../models/culture.dart';

class ActiviteScreen extends StatefulWidget {
  const ActiviteScreen({super.key});

  @override
  State<ActiviteScreen> createState() => _ActiviteScreenState();
}

class _ActiviteScreenState extends State<ActiviteScreen> {
  final dbHelper = DatabaseHelper.instance;
  String? _selectedType;
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _nombreOuvriersController = TextEditingController();
  List<Activite> _activites = [];
  List<Culture> _cultures = [];
  Culture? _selectedCulture;

  // Liste prédéfinie des types d'activités
  final List<String> typesActivites = [
    'Nettoyage',
    'Arrosage',
    'Balayage du champ',
    'Pompage',
    'Récolte',
    'Mettre engrais',
    'Repiquage',
    'Brûlure du champ',
    'Pépinière',
    'Matoquage'
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadCultures();
    await _loadActivites();
  }

  Future<void> _loadCultures() async {
    final db = await dbHelper.database;
    final data = await db.query('cultures');
    setState(() {
      _cultures = data.map((e) => Culture.fromMap(e)).toList();
    });
  }

  Future<void> _loadActivites() async {
    final db = await dbHelper.database;
    final data = await db.query('activites');
    setState(() {
      _activites = data.map((e) => Activite.fromMap(e)).toList();
    });
  }

  // Mettre à jour la méthode _addActivite
  Future<void> _addActivite() async {
    if (_selectedCulture == null || _selectedType == null || 
        _dateController.text.isEmpty || _nombreOuvriersController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs requis'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final activite = {
      'type': _selectedType,
      'description': _descriptionController.text,
      'date': _dateController.text,
      'culture_id': _selectedCulture!.id,
      'nombre_ouvriers': int.parse(_nombreOuvriersController.text),
    };

    try {
      await dbHelper.insertActivite(activite);
      _clearFields();
      _loadActivites();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activité ajoutée avec succès'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'ajout: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearFields() {
    setState(() {
      _selectedType = null;
      _descriptionController.clear();
      _dateController.clear();
      _nombreOuvriersController.clear();
      _selectedCulture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activités'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView( // Add this wrapper
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Sélection de la culture
                      DropdownButtonFormField<Culture>(
                        value: _selectedCulture,
                        decoration: const InputDecoration(
                          labelText: 'Sélectionner une culture',
                          icon: Icon(Icons.agriculture),
                        ),
                        items: _cultures.map((culture) {
                          return DropdownMenuItem(
                            value: culture,
                            child: Text(culture.nom),
                          );
                        }).toList(),
                        onChanged: (Culture? value) {
                          setState(() {
                            _selectedCulture = value;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Veuillez sélectionner une culture';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Type d'activité
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: const InputDecoration(
                          labelText: 'Type d\'activité',
                          icon: Icon(Icons.work),
                        ),
                        items: typesActivites.map((String type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          setState(() {
                            _selectedType = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez sélectionner un type d\'activité';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Nombre d'ouvriers
                      TextFormField(
                        controller: _nombreOuvriersController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Nombre d\'ouvriers',
                          icon: Icon(Icons.people),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez entrer le nombre d\'ouvriers';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Veuillez entrer un nombre valide';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          icon: Icon(Icons.description),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Date
                      TextFormField(
                        controller: _dateController,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          icon: Icon(Icons.calendar_today),
                        ),
                        readOnly: true,
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _addActivite,
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter l\'activité'),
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
            // Wrap ListView in a Container with fixed height
            Container(
              height: MediaQuery.of(context).size.height - 400, // Adjust this value as needed
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _activites.length,
                itemBuilder: (context, index) {
                  final activite = _activites[index];
                  final culture = _cultures.firstWhere(
                    (c) => c.id == activite.culture_id,
                    orElse: () => Culture(
                      nom: 'Inconnue',
                      type: '',
                      superficie: 0,
                      dateSemis: '',
                    ),
                  );

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      title: Text('${activite.type} - ${culture.nom}'),
                      subtitle: Text(
                        'Date: ${activite.date}\n'
                        'Description: ${activite.description}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final db = await dbHelper.database;
                          await db.delete(
                            'activites',
                            where: 'id = ?',
                            whereArgs: [activite.id],
                          );
                          _loadActivites();
                        },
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