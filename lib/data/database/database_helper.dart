import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/theme/app_colors.dart';

/// Helper para manejar la base de datos SQLite.
class DatabaseHelper {
  static const String _databaseName = 'mis_gastos.db';
  static const int _databaseVersion = 1;

  // Singleton.
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  /// Obtiene la instancia de la base de datos (lazy init).
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla de categorías.
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color INTEGER NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Tabla de transacciones.
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type INTEGER NOT NULL,
        amount REAL NOT NULL,
        description TEXT NOT NULL,
        date TEXT NOT NULL,
        category_id INTEGER NOT NULL,
        status INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
          ON DELETE RESTRICT
      )
    ''');

    // Índices para optimizar consultas.
    await db.execute(
        'CREATE INDEX idx_transactions_date ON transactions (date)');
    await db.execute(
        'CREATE INDEX idx_transactions_type ON transactions (type)');
    await db.execute(
        'CREATE INDEX idx_transactions_category ON transactions (category_id)');

    // Insertar categorías predefinidas.
    await _insertDefaultCategories(db);
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final defaultCategories = [
      {
        'name': 'Alimentación',
        'icon_code': Icons.restaurant_rounded.codePoint,
        'color': AppColors.chartColors[0].toARGB32(),
        'sort_order': 0,
      },
      {
        'name': 'Transporte',
        'icon_code': Icons.directions_car_rounded.codePoint,
        'color': AppColors.chartColors[1].toARGB32(),
        'sort_order': 1,
      },
      {
        'name': 'Compras',
        'icon_code': Icons.shopping_bag_rounded.codePoint,
        'color': AppColors.chartColors[2].toARGB32(),
        'sort_order': 2,
      },
      {
        'name': 'Ocio',
        'icon_code': Icons.sports_esports_rounded.codePoint,
        'color': AppColors.chartColors[3].toARGB32(),
        'sort_order': 3,
      },
      {
        'name': 'Salud',
        'icon_code': Icons.favorite_rounded.codePoint,
        'color': AppColors.chartColors[4].toARGB32(),
        'sort_order': 4,
      },
      {
        'name': 'Hogar',
        'icon_code': Icons.home_rounded.codePoint,
        'color': AppColors.chartColors[5].toARGB32(),
        'sort_order': 5,
      },
      {
        'name': 'Educación',
        'icon_code': Icons.school_rounded.codePoint,
        'color': AppColors.chartColors[6].toARGB32(),
        'sort_order': 6,
      },
      {
        'name': 'Suscripciones',
        'icon_code': Icons.repeat_rounded.codePoint,
        'color': AppColors.chartColors[7].toARGB32(),
        'sort_order': 7,
      },
      {
        'name': 'Belleza',
        'icon_code': Icons.auto_awesome_rounded.codePoint,
        'color': AppColors.chartColors[8].toARGB32(),
        'sort_order': 8,
      },
      {
        'name': 'Mascotas',
        'icon_code': Icons.pets_rounded.codePoint,
        'color': AppColors.chartColors[9].toARGB32(),
        'sort_order': 9,
      },
      {
        'name': 'Regalos',
        'icon_code': Icons.card_giftcard_rounded.codePoint,
        'color': AppColors.chartColors[10].toARGB32(),
        'sort_order': 10,
      },
      {
        'name': 'Otros',
        'icon_code': Icons.more_horiz_rounded.codePoint,
        'color': AppColors.chartColors[11].toARGB32(),
        'sort_order': 11,
      },
    ];

    for (final category in defaultCategories) {
      await db.insert('categories', category);
    }
  }

  /// Cierra la base de datos.
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
