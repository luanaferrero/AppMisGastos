import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../database/database_helper.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Repositorio para operaciones CRUD de transacciones.
class TransactionRepository {
  final DatabaseHelper _dbHelper;

  TransactionRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  /// Obtiene transacciones con filtros opcionales.
  Future<List<Transaction>> getAll({
    TransactionType? type,
    DateTime? startDate,
    DateTime? endDate,
    int? categoryId,
    PaymentStatus? status,
    String? search,
    int? limit,
    int? offset,
  }) async {
    final db = await _dbHelper.database;

    final whereClauses = <String>[];
    final whereArgs = <dynamic>[];

    if (type != null) {
      whereClauses.add('t.type = ?');
      whereArgs.add(type.index);
    }
    if (startDate != null) {
      whereClauses.add('t.date >= ?');
      whereArgs.add(startDate.toIso8601String());
    }
    if (endDate != null) {
      whereClauses.add('t.date <= ?');
      whereArgs.add(endDate.toIso8601String());
    }
    if (categoryId != null) {
      whereClauses.add('t.category_id = ?');
      whereArgs.add(categoryId);
    }
    if (status != null) {
      whereClauses.add('t.status = ?');
      whereArgs.add(status.index);
    }
    if (search != null && search.isNotEmpty) {
      whereClauses.add('t.description LIKE ?');
      whereArgs.add('%$search%');
    }

    final whereStr =
        whereClauses.isNotEmpty ? 'WHERE ${whereClauses.join(' AND ')}' : '';

    final limitStr = limit != null ? 'LIMIT $limit' : '';
    final offsetStr = offset != null ? 'OFFSET $offset' : '';

    final results = await db.rawQuery('''
      SELECT t.*, c.name as cat_name, c.icon_code as cat_icon_code,
             c.color as cat_color, c.sort_order as cat_sort_order
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      $whereStr
      ORDER BY t.date DESC, t.created_at DESC
      $limitStr $offsetStr
    ''', whereArgs);

    return results.map((map) {
      final category = Category(
        id: map['category_id'] as int,
        name: map['cat_name'] as String? ?? 'Sin categoría',
        icon: _iconFromCode(map['cat_icon_code'] as int? ?? 0),
        color: _colorFromInt(map['cat_color'] as int? ?? 0xFFE8739A),
        sortOrder: map['cat_sort_order'] as int? ?? 0,
      );
      return Transaction.fromMap(map, category: category);
    }).toList();
  }

  /// Obtiene una transacción por ID.
  Future<Transaction?> getById(int id) async {
    final db = await _dbHelper.database;
    final results = await db.rawQuery('''
      SELECT t.*, c.name as cat_name, c.icon_code as cat_icon_code,
             c.color as cat_color, c.sort_order as cat_sort_order
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.id = ?
      LIMIT 1
    ''', [id]);

    if (results.isEmpty) return null;

    final map = results.first;
    final category = Category(
      id: map['category_id'] as int,
      name: map['cat_name'] as String? ?? 'Sin categoría',
      icon: _iconFromCode(map['cat_icon_code'] as int? ?? 0),
      color: _colorFromInt(map['cat_color'] as int? ?? 0xFFE8739A),
      sortOrder: map['cat_sort_order'] as int? ?? 0,
    );
    return Transaction.fromMap(map, category: category);
  }

  /// Inserta una nueva transacción y devuelve el ID generado.
  Future<int> insert(Transaction transaction) async {
    final db = await _dbHelper.database;
    return await db.insert('transactions', transaction.toMap());
  }

  /// Actualiza una transacción existente.
  Future<int> update(Transaction transaction) async {
    final db = await _dbHelper.database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  /// Elimina una transacción.
  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ── Métodos de totalización por período ──

  /// Obtiene el total de gastos e ingresos para un período.
  Future<Map<String, double>> getTotals({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final db = await _dbHelper.database;

    final results = await db.rawQuery('''
      SELECT type, SUM(amount) as total
      FROM transactions
      WHERE date >= ? AND date <= ?
      GROUP BY type
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    double totalIncome = 0;
    double totalExpense = 0;

    for (final row in results) {
      final type = TransactionType.values[row['type'] as int];
      final total = (row['total'] as num).toDouble();

      if (type == TransactionType.income) {
        totalIncome = total;
      } else {
        totalExpense = total;
      }
    }

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }

  /// Obtiene totales agrupados por categoría para un período.
  Future<List<Map<String, dynamic>>> getTotalsByCategory({
    required DateTime startDate,
    required DateTime endDate,
    TransactionType? type,
  }) async {
    final db = await _dbHelper.database;

    final typeFilter =
        type != null ? 'AND t.type = ${type.index}' : '';

    final results = await db.rawQuery('''
      SELECT c.id, c.name, c.icon_code, c.color, c.sort_order,
             SUM(t.amount) as total, COUNT(t.id) as count
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      WHERE t.date >= ? AND t.date <= ? $typeFilter
      GROUP BY c.id
      ORDER BY total DESC
    ''', [startDate.toIso8601String(), endDate.toIso8601String()]);

    return results.map((row) {
      return {
        'category': Category(
          id: row['id'] as int,
          name: row['name'] as String,
          icon: _iconFromCode(row['icon_code'] as int),
          color: _colorFromInt(row['color'] as int),
          sortOrder: row['sort_order'] as int,
        ),
        'total': (row['total'] as num).toDouble(),
        'count': row['count'] as int,
      };
    }).toList();
  }

  /// Obtiene totales mensuales para gráfico de tendencia.
  Future<List<Map<String, dynamic>>> getMonthlyTotals({
    required int months,
  }) async {
    final now = DateTime.now();

    final results = <Map<String, dynamic>>[];

    for (int i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(month.year, month.month + 1, 1);

      final totals = await getTotals(
        startDate: month,
        endDate: nextMonth.subtract(const Duration(seconds: 1)),
      );

      results.add({
        'month': month,
        'income': totals['income']!,
        'expense': totals['expense']!,
        'balance': totals['balance']!,
      });
    }

    return results;
  }

  /// Obtiene el rango de fechas para un período dado.
  static ({DateTime start, DateTime end}) getDateRange(
    TimePeriod period,
    DateTime referenceDate,
  ) {
    switch (period) {
      case TimePeriod.day:
        final start = DateTime(
          referenceDate.year,
          referenceDate.month,
          referenceDate.day,
        );
        final end = start.add(const Duration(days: 1)).subtract(
              const Duration(seconds: 1),
            );
        return (start: start, end: end);

      case TimePeriod.week:
        // Lunes como inicio de semana.
        final weekday = referenceDate.weekday;
        final start = DateTime(
          referenceDate.year,
          referenceDate.month,
          referenceDate.day - (weekday - 1),
        );
        final end = start.add(const Duration(days: 7)).subtract(
              const Duration(seconds: 1),
            );
        return (start: start, end: end);

      case TimePeriod.month:
        final start = DateTime(referenceDate.year, referenceDate.month, 1);
        final end = DateTime(referenceDate.year, referenceDate.month + 1, 1)
            .subtract(const Duration(seconds: 1));
        return (start: start, end: end);

      case TimePeriod.year:
        final start = DateTime(referenceDate.year, 1, 1);
        final end = DateTime(referenceDate.year + 1, 1, 1)
            .subtract(const Duration(seconds: 1));
        return (start: start, end: end);
    }
  }

  // ── Helpers privados ──

  static IconData _iconFromCode(int code) {
    return IconData(code, fontFamily: 'MaterialIcons');
  }

  static Color _colorFromInt(int value) {
    return Color(value);
  }
}
