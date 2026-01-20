import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import '../models/menu.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('menu_db.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE menus(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        namaMenu TEXT NOT NULL,
        harga INTEGER NOT NULL,
        photo TEXT
      )
    ''');
  }

  // ================= CRUD =================

  Future<void> insertMenu(Menu menu) async {
    final db = await instance.database;
    await db.insert(
      'menus',
      menu.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Menu>> getMenus() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('menus');

    return List.generate(
      maps.length,
      (i) => Menu.fromMap(maps[i]),
    );
  }

  Future<void> updateMenu(Menu menu) async {
    final db = await instance.database;
    await db.update(
      'menus',
      menu.toMap(),
      where: 'id = ?',
      whereArgs: [menu.id],
    );
  }

  Future<void> deleteMenu(int id) async {
    final db = await instance.database;
    await db.delete(
      'menus',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
