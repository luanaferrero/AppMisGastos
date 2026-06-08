import 'package:flutter/material.dart';

/// Modelo de categoría de transacción.
class Category {
  final int? id;
  final String name;
  final IconData icon;
  final Color color;
  final int sortOrder;

  const Category({
    this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.sortOrder = 0,
  });

  /// Crea una categoría a partir de un Map (lectura de base de datos).
  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: IconData(
        map['icon_code'] as int,
        fontFamily: 'MaterialIcons',
      ),
      color: Color(map['color'] as int),
      sortOrder: map['sort_order'] as int? ?? 0,
    );
  }

  /// Convierte la categoría a Map (escritura en base de datos).
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon_code': icon.codePoint,
      'color': color.toARGB32(),
      'sort_order': sortOrder,
    };
  }

  /// Crea una copia con los campos modificados.
  Category copyWith({
    int? id,
    String? name,
    IconData? icon,
    Color? color,
    int? sortOrder,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Category(id: $id, name: $name)';
}
