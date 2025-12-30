import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final dbHelper = DatabaseHelper.instance;
  final currencyFormat = NumberFormat.currency(symbol: 'FCFA ', decimalDigits: 0);
  List<Map<String, dynamic>> _expenses = [];
  List<Map<String, dynamic>> _cultures = [];
  
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final db = await dbHelper.database;
      
      final expenses = await db.query('depenses');
      final cultures = await db.query('cultures');

      print('=== DEBUG STATS ===');
      print('Nombre de dépenses chargées: ${expenses.length}');
      print('Dépenses: $expenses');
      print('Nombre de cultures chargées: ${cultures.length}');
      print('==================');

      setState(() {
        _expenses = expenses;
        _cultures = cultures;
      });
    } catch (e) {
      print('Erreur lors du chargement des données: $e');
      // Initialiser avec des listes vides en cas d'erreur
      setState(() {
        _expenses = [];
        _cultures = [];
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistiques'),
          backgroundColor: Colors.green,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.pie_chart), text: 'Dépenses'),
              Tab(icon: Icon(Icons.agriculture), text: 'Cultures'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildExpensesTab(),
            _buildCulturesTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesTab() {
    if (_expenses.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Aucune dépense enregistrée',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des dépenses pour voir les statistiques',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildPieChartCard('Dépenses Journalières', _getDailyExpenses(DateTime.now())),
          const SizedBox(height: 16),
          _buildPieChartCard('Dépenses Hebdomadaires', _getWeeklyExpenses(DateTime.now())),
          const SizedBox(height: 16),
          _buildPieChartCard('Dépenses Mensuelles', _getMonthlyExpenses(DateTime.now())),
          const SizedBox(height: 16),
          _buildPieChartCard('Dépenses Annuelles', _getYearlyExpenses(DateTime.now())),
        ],
      ),
    );
  }

  Widget _buildPieChartCard(String title, Map<String, double> data) {
    // Si pas de données, ne pas afficher la carte
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    // Définir différentes palettes de couleurs pour chaque type de dépense
    final Map<String, List<Color>> colorPalettes = {
      'Dépenses Journalières': [
        Colors.blue[400]!,
        Colors.blue[300]!,
        Colors.blue[200]!,
        Colors.blue[100]!,
      ],
      'Dépenses Hebdomadaires': [
        Colors.green[400]!,
        Colors.green[300]!,
        Colors.green[200]!,
        Colors.green[100]!,
      ],
      'Dépenses Mensuelles': [
        Colors.orange[400]!,
        Colors.orange[300]!,
        Colors.orange[200]!,
        Colors.orange[100]!,
      ],
      'Dépenses Annuelles': [
        Colors.purple[400]!,
        Colors.purple[300]!,
        Colors.purple[200]!,
        Colors.purple[100]!,
      ],
    };

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 180, // Réduction de la hauteur
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PieChart(
                      PieChartData(
                        sections: _buildPieChartSections(data, colorPalettes[title] ?? colorPalettes['Dépenses Journalières']!),
                        sectionsSpace: 2,
                        centerSpaceRadius: 30, // Réduction du rayon central
                        startDegreeOffset: 180,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: data.entries.map((entry) {
                        final total = data.values.isNotEmpty ? data.values.reduce((a, b) => a + b) : 0.0;
                        final percentage = total > 0 ? (entry.value / total) * 100 : 0;
                        final index = data.keys.toList().indexOf(entry.key);
                        final color = colorPalettes[title]![index % colorPalettes[title]!.length];
                        
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      entry.key,
                                      style: const TextStyle(fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${percentage.toStringAsFixed(1)}%',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(),
            Text(
              'Total: ${currencyFormat.format(data.values.isNotEmpty ? data.values.reduce((a, b) => a + b) : 0.0)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(Map<String, double> data, List<Color> colors) {
    return data.entries.map((entry) {
      final index = data.keys.toList().indexOf(entry.key);
      
      return PieChartSectionData(
        value: entry.value,
        title: '', // Suppression du titre dans le diagramme
        color: colors[index % colors.length],
        radius: 60, // Réduction du rayon
        titleStyle: const TextStyle(
          fontSize: 0, // Masquer le texte dans le diagramme
        ),
      );
    }).toList();
  }

  Widget _buildCulturesTab() {
    if (_cultures.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.agriculture,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Aucune culture enregistrée',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des cultures pour voir les statistiques',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _cultures.length,
      itemBuilder: (context, index) {
        final culture = _cultures[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  culture['nom'] ?? 'Sans nom',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text('Type: ${culture['type'] ?? 'Non spécifié'}'),
                Text('Superficie: ${culture['superficie']?.toString() ?? '0'} ha'),
                Text('Date de semis: ${culture['date_semis'] ?? 'Non spécifiée'}'),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, double> _getDailyExpenses(DateTime date) {
    final dayExpenses = <String, double>{};
    final dateStr = DateFormat('yyyy-MM-dd').format(date);
    
    print('=== DEBUG DAILY EXPENSES ===');
    print('Date recherchée: $dateStr');
    print('Toutes les dépenses: $_expenses');
    
    for (var expense in _expenses) {
      print('Dépense: ${expense['date']} - Type: ${expense['type']} - Montant: ${expense['montant']}');
      if (expense['date'] == dateStr) {
        final type = expense['type'] as String;
        final montant = expense['montant'] as double;
        dayExpenses[type] = (dayExpenses[type] ?? 0) + montant;
      }
    }
    
    print('Dépenses du jour: $dayExpenses');
    print('=============================');
    return dayExpenses;
  }

  Map<String, double> _getWeeklyExpenses(DateTime date) {
    final weekExpenses = <String, double>{};
    final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    for (var expense in _expenses) {
      final expenseDate = DateTime.parse(expense['date']);
      if (expenseDate.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
          expenseDate.isBefore(endOfWeek.add(const Duration(days: 1)))) {
        final type = expense['type'] as String;
        final montant = expense['montant'] as double;
        weekExpenses[type] = (weekExpenses[type] ?? 0) + montant;
      }
    }
    return weekExpenses;
  }

  Map<String, double> _getMonthlyExpenses(DateTime date) {
    final monthExpenses = <String, double>{};
    final monthStr = DateFormat('yyyy-MM').format(date);
    
    for (var expense in _expenses) {
      if (expense['date'].startsWith(monthStr)) {
        final type = expense['type'] as String;
        final montant = expense['montant'] as double;
        monthExpenses[type] = (monthExpenses[type] ?? 0) + montant;
      }
    }
    return monthExpenses;
  }

  Map<String, double> _getYearlyExpenses(DateTime date) {
    final yearExpenses = <String, double>{};
    final yearStr = date.year.toString();
    
    for (var expense in _expenses) {
      if (expense['date'].startsWith(yearStr)) {
        final type = expense['type'] as String;
        final montant = expense['montant'] as double;
        yearExpenses[type] = (yearExpenses[type] ?? 0) + montant;
      }
    }
    return yearExpenses;
  }

  double _getCultureExpenses(int cultureId) {
    return _expenses
        .where((expense) => expense['culture_id'] == cultureId)
        .fold(0.0, (sum, expense) => sum + (expense['montant'] as double));
  }
}