import 'package:flutter/material.dart';

/// Paleta de colores de la app MisGastos.
/// Estilo femenino, minimalista y elegante con gama rosa.
class AppColors {
  AppColors._();

  // ── Colores primarios (rosa) ──
  static const Color primary = Color(0xFFE8739A);
  static const Color primaryLight = Color(0xFFF4A0B6);
  static const Color primarySoft = Color(0xFFFADADD);
  static const Color primaryBlush = Color(0xFFFFE4E9);
  static const Color primaryMauve = Color(0xFFC98BA7);

  // ── Fondos ──
  static const Color background = Color(0xFFFEFEFE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFFFF5F7);

  // ── Texto ──
  static const Color textPrimary = Color(0xFF2D2D3A);
  static const Color textSecondary = Color(0xFF8E8E9A);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Semánticos ──
  static const Color income = Color(0xFF4ECDC4);
  static const Color incomeLight = Color(0xFFE0F7F5);
  static const Color expense = Color(0xFFE8739A);
  static const Color expenseLight = Color(0xFFFFE4E9);

  // ── Estados ──
  static const Color paid = Color(0xFFA8E6CF);
  static const Color paidText = Color(0xFF2D8659);
  static const Color pending = Color(0xFFFFD3B6);
  static const Color pendingText = Color(0xFFBF6A30);

  // ── Otros ──
  static const Color divider = Color(0xFFF0F0F2);
  static const Color shadow = Color(0x14000000);
  static const Color error = Color(0xFFE85D75);

  // ── Gráficos (tonos rosa/mauve para categorías) ──
  static const List<Color> chartColors = [
    Color(0xFFE8739A),
    Color(0xFFF4A0B6),
    Color(0xFFC98BA7),
    Color(0xFFFFB6C1),
    Color(0xFFDDA0DD),
    Color(0xFFE6A8D7),
    Color(0xFFF0C0D0),
    Color(0xFFD4A0C0),
    Color(0xFFB08DAB),
    Color(0xFFE8B4CB),
    Color(0xFFF5C6D0),
    Color(0xFFCCA0B3),
  ];
}
