import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Database? _database;

  DatabaseService._internal();

  factory DatabaseService() {
    _instance ??= DatabaseService._internal();
    return _instance!;
  }

  static const String _databaseName = 'restaurant_app.db';
  static const int _databaseVersion = 1;
  static const String _tableFavorites = 'favorites';

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableFavorites (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        pictureId TEXT,
        city TEXT,
        rating REAL
      )
    ''');
  }

  Future<int> insertFavorite(Restaurant restaurant) async {
    final db = await database;
    return await db.insert(_tableFavorites, {
      'id': restaurant.id,
      'name': restaurant.name,
      'description': restaurant.description,
      'pictureId': restaurant.pictureId,
      'city': restaurant.city,
      'rating': restaurant.rating,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> deleteFavorite(String id) async {
    final db = await database;
    return await db.delete(_tableFavorites, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Restaurant>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableFavorites);
    return List.generate(maps.length, (index) {
      return Restaurant(
        id: maps[index]['id'],
        name: maps[index]['name'],
        description: maps[index]['description'] ?? '',
        pictureId: maps[index]['pictureId'] ?? '',
        city: maps[index]['city'] ?? '',
        rating: (maps[index]['rating'] ?? 0).toDouble(),
      );
    });
  }

  Future<bool> isFavorite(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableFavorites,
      where: 'id = ?',
      whereArgs: [id],
    );
    return maps.isNotEmpty;
  }

  Future<Restaurant?> getFavoriteById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableFavorites,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Restaurant(
        id: maps[0]['id'],
        name: maps[0]['name'],
        description: maps[0]['description'] ?? '',
        pictureId: maps[0]['pictureId'] ?? '',
        city: maps[0]['city'] ?? '',
        rating: (maps[0]['rating'] ?? 0).toDouble(),
      );
    }
    return null;
  }
}
