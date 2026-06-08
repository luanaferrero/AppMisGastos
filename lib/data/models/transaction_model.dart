import '../../core/constants/enums.dart';
import 'category_model.dart';

/// Modelo de transacción (gasto o ingreso).
class Transaction {
  final int? id;
  final TransactionType type;
  final double amount;
  final String description;
  final DateTime date;
  final int categoryId;
  final PaymentStatus? status; // Solo aplica a gastos.
  final DateTime createdAt;
  final DateTime updatedAt;

  // Campo calculado (no se almacena en BD).
  final Category? category;

  Transaction({
    this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    required this.categoryId,
    this.status,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.category,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Crea una transacción a partir de un Map (lectura de base de datos).
  factory Transaction.fromMap(Map<String, dynamic> map, {Category? category}) {
    final type = TransactionType.values[map['type'] as int];
    return Transaction(
      id: map['id'] as int?,
      type: type,
      amount: (map['amount'] as num).toDouble(),
      description: map['description'] as String,
      date: DateTime.parse(map['date'] as String),
      categoryId: map['category_id'] as int,
      status: type == TransactionType.expense && map['status'] != null
          ? PaymentStatus.values[map['status'] as int]
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      category: category,
    );
  }

  /// Convierte la transacción a Map (escritura en base de datos).
  Map<String, dynamic> toMap() {
    final now = DateTime.now().toIso8601String();
    return {
      if (id != null) 'id': id,
      'type': type.index,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
      'category_id': categoryId,
      'status': type == TransactionType.expense
          ? (status?.index ?? PaymentStatus.pending.index)
          : null,
      'created_at': id == null ? now : createdAt.toIso8601String(),
      'updated_at': now,
    };
  }

  /// Crea una copia con los campos modificados.
  Transaction copyWith({
    int? id,
    TransactionType? type,
    double? amount,
    String? description,
    DateTime? date,
    int? categoryId,
    PaymentStatus? status,
    Category? category,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      category: category ?? this.category,
    );
  }

  /// Indica si la transacción es un gasto.
  bool get isExpense => type == TransactionType.expense;

  /// Indica si la transacción es un ingreso.
  bool get isIncome => type == TransactionType.income;

  /// Indica si el gasto está pagado.
  bool get isPaid => status == PaymentStatus.paid;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Transaction(id: $id, type: ${type.label}, amount: $amount, desc: $description)';
}
