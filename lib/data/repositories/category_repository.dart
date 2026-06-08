import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/category_model.dart';

/// Repositorio para operaciones CRUD de categorías.
class CategoryRepository {
  final DatabaseHelper _dbHelper;

  CategoryRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  /// Obtiene todas las categorías ordenadas.
  Future<List<Category>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'categories',
      orderBy: 'sort_order ASC',
    );
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  /// Obtiene una categoría por ID.
  Future<Category?> getById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Category.fromMap(maps.first);
  }

  /// Inserta una nueva categoría y devuelve el ID generado.
  Future<int> insert(Category category) async {
    final db = await _dbHelper.database;
    return await db.insert('categories', category.toMap());
  }

  /// Actualiza una categoría existente.
  Future<int> update(Category category) async {
    final db = await _dbHelper.database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  /// Elimina una categoría.
  /// Lanza excepción si tiene transacciones asociadas.
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;

    // Verificar si hay transacciones asociadas.
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE category_id = ?',
        [id],
      ),
    );

    if (count != null && count > 0) {
      throw Exception(
        'No se puede eliminar la categoría porque tiene $count transacciones asociadas.',
      );
    }

    return await db.delete(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Cuenta las transacciones por categoría.
  Future<Map<int, int>> getTransactionCounts() async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT category_id, COUNT(*) as count
      FROM transactions
      GROUP BY category_id
    ''');

    final map = <int, int>{};
    for (final row in results) {
      map[row['category_id'] as int] = row['count'] as int;
    }
    return map;
  }
}
