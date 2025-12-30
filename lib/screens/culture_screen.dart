import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/culture.dart';

class CultureScreen extends StatefulWidget {
  const CultureScreen({super.key});

  @override
  State<CultureScreen> createState() => _CultureScreenState();
}

class _CultureScreenState extends State<CultureScreen> {
  final dbHelper = DatabaseHelper.instance;
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _typeController = TextEditingController();
  final TextEditingController _superficieController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  List<Culture> _cultures = [];

  @override
  void initState() {
    super.initState();
    _loadCultures();
  }

  Future<void> _loadCultures() async {
    final db = await dbHelper.database;
    final data = await db.query('cultures');
    setState(() {
      _cultures = data.map((e) => Culture.fromMap(e)).toList();
    });
  }

  Future<void> _addCulture() async {
    try {
      if (_nomController.text.isEmpty ||
          _typeController.text.isEmpty ||
          _superficieController.text.isEmpty ||
          _dateController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez remplir tous les champs')),
        );
        return;
      }

      final culture = {
        'nom': _nomController.text,
        'type': _typeController.text,
        'superficie': double.parse(_superficieController.text),
        'date_semis': _dateController.text,
      };

      await dbHelper.insertCulture(culture);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajout réussi'),
          backgroundColor: Colors.green,
        ),
      );

      _clearFields();
      _loadCultures();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _deleteCulture(int id) async {
    final db = await dbHelper.database;
    await db.delete('cultures', where: 'id = ?', whereArgs: [id]);
    _loadCultures();
  }

  void _clearFields() {
    _nomController.clear();
    _typeController.clear();
    _superficieController.clear();
    _dateController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cultures'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                TextField(controller: _nomController, decoration: const InputDecoration(labelText: 'Nom de la culture')),
                TextField(controller: _typeController, decoration: const InputDecoration(labelText: 'Type de culture')),
                TextField(controller: _superficieController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Superficie (ha)')),
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(
                    labelText: 'Date de plantation/semis',
                    hintText: 'Sélectionnez la date de plantation',
                    icon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      helpText: 'Sélectionnez la date de plantation',
                    );
                    if (picked != null) {
                      setState(() {
                        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
                      });
                    }
                  },
                ),
                ElevatedButton(
                  onPressed: _addCulture,
                  child: const Text('Ajouter'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _cultures.length,
              itemBuilder: (context, index) {
                final c = _cultures[index];
                return ListTile(
                  title: Text(c.nom),
                  subtitle: Text('Superficie: ${c.superficie} ha\nDate semis: ${c.dateSemis}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteCulture(c.id!),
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
