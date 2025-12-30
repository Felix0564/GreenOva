import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/depense.dart';

class DepenseScreen extends StatefulWidget {
  const DepenseScreen({super.key});

  @override
  State<DepenseScreen> createState() => _DepenseScreenState();
}

class _DepenseScreenState extends State<DepenseScreen> {
  final dbHelper = DatabaseHelper.instance;
  String? _selectedType;
  final TextEditingController _montantController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  List<Depense> _depenses = [];

  // Liste prédéfinie des types de dépenses
  final List<String> typesDepenses = [
    'Achat de carburant moto',
    'Achat de carburant moteur',
    'Achat de nourriture',
    'Location de moto taxi',
    'Achat de produit phyto',
    'Achat d\'engrais',
    'Salaire ouvriers',
    'Paiement main d\'oeuvre',
    'Achat de materiel',
    'Soins',
    'Reparation'
  ];

  @override
  void initState() {
    super.initState();
    _loadDepenses();
  }

  Future<void> _loadDepenses() async {
    final db = await dbHelper.database;
    final data = await db.query('depenses');
    setState(() {
      _depenses = data.map((e) => Depense.fromMap(e)).toList();
    });
  }

  Future<void> _selectDate() async {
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
  }

  Future<void> _addDepense() async {
    if (_selectedType == null || _montantController.text.isEmpty || _dateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs requis'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final depense = {
        'type': _selectedType,
        'montant': double.parse(_montantController.text),
        'date': _dateController.text,
        'description': _descriptionController.text,
      };

      final db = await dbHelper.database;
      await db.insert('depenses', depense);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dépense ajoutée avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      _clearFields();
      _loadDepenses();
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
      _montantController.clear();
      _dateController.clear();
      _descriptionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Dépenses'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Card(
              margin: const EdgeInsets.all(8.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Type de dépense',
                        icon: Icon(Icons.category),
                      ),
                      items: typesDepenses.map((String type) {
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
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _montantController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Montant',
                        icon: Icon(Icons.monetization_on),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        icon: Icon(Icons.description),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: _selectDate,
                      child: IgnorePointer(
                        child: TextFormField(
                          controller: _dateController,
                          decoration: const InputDecoration(
                            labelText: 'Date',
                            icon: Icon(Icons.calendar_today),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _addDepense,
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter la dépense'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _depenses.length,
              itemBuilder: (context, index) {
                final depense = _depenses[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.monetization_on),
                    ),
                    title: Text('${depense.type} - ${depense.montant} FCFA'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Date: ${depense.date}'),
                        if (depense.description?.isNotEmpty ?? false)
                          Text('Description: ${depense.description}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await dbHelper.database.then((db) =>
                            db.delete('depenses', where: 'id = ?', whereArgs: [depense.id]));
                        _loadDepenses();
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}