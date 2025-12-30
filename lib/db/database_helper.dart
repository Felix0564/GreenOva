import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('agrinova.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path, 
      version: 3, // Increment version number
      onCreate: _createDB,
      onUpgrade: _onUpgrade
    );
  }

  Future _createDB(Database db, int version) async {
  // Table Cultures
  await db.execute('''
  CREATE TABLE cultures (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL,
    type TEXT NOT NULL,
    superficie REAL NOT NULL,
    date_semis TEXT NOT NULL
  )
  ''');

  // Table Ouvriers
  await db.execute('''
  CREATE TABLE ouvriers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL,
    contact TEXT NOT NULL,
    role TEXT NOT NULL
  )
  ''');

  // Table Activites
  await db.execute('''
  CREATE TABLE activites (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,
    description TEXT,
    date TEXT NOT NULL,
    culture_id INTEGER,
    nombre_ouvriers INTEGER NOT NULL,
    FOREIGN KEY (culture_id) REFERENCES cultures (id) ON DELETE CASCADE
  )
  ''');

  // Ajouter la table Depenses
  await db.execute('''
  CREATE TABLE depenses (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,
    montant REAL NOT NULL,
    date TEXT NOT NULL,
    description TEXT,
    culture_id INTEGER,
    FOREIGN KEY (culture_id) REFERENCES cultures (id) ON DELETE CASCADE
  )
  ''');
}

  // Update _onUpgrade method
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      try {
        // Add nombre_ouvriers column to activites table
        await db.execute('ALTER TABLE activites ADD COLUMN nombre_ouvriers INTEGER NOT NULL DEFAULT 0');
       // print('Database upgraded successfully to version 3');
      } catch (e) {
       // print('Error upgrading database: $e');
      }
    }
  }

  // Helper methods for common queries
  Future<List<Map<String, dynamic>>> getDailyExpenses(String date) async {
    final db = await database;
    return await db.query(
      'depenses',
      where: 'date = ?',
      whereArgs: [date],
    );
  }

  Future<List<Map<String, dynamic>>> getMonthlyExpenses(String yearMonth) async {
    final db = await database;
    return await db.query(
      'depenses',
      where: 'date LIKE ?',
      whereArgs: ['$yearMonth%'],
    );
  }

  Future<List<Map<String, dynamic>>> getCultureActivites(int cultureId) async {
    final db = await database;
    return await db.query(
      'activites',
      where: 'culture_id = ?',
      whereArgs: [cultureId],
      orderBy: 'date DESC',
    );
  }

  // Méthodes pour Culture
  Future<int> insertCulture(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('cultures', row);
  }

  // Méthodes pour Ouvrier
  Future<int> insertOuvrier(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('ouvriers', row);
  }

  // Méthodes pour Activite
  Future<int> insertActivite(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('activites', row);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  Future<void> deleteAndRecreateDatabase() async {
    try {
      // 1. Fermer la connexion existante
      if (_database != null) {
        await _database!.close();
        _database = null;
      }

      // 2. Supprimer le fichier de base de données
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'agrinova.db');
      await deleteDatabase(path);
      
     // print('Base de données supprimée avec succès');
      
      // 3. La prochaine fois que database est appelé, une nouvelle base sera créée
      _database = await _initDB('agrinova.db');
      
     // print('Nouvelle base de données créée avec succès');
    } catch (e) {
      //print('Erreur lors de la réinitialisation de la base de données: $e');
    }
  }
}
