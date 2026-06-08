import 'package:intl/intl.dart';

/// Utilidades para formateo de moneda, fechas y números.
class AppFormatters {
  AppFormatters._();

  /// Formatea un monto en pesos argentinos.
  /// Ejemplo: 1500.50 → "$ 1.500,50"
  static String currency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'es_AR',
      symbol: '\$',
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  /// Formatea un monto sin decimales.
  /// Ejemplo: 1500 → "$ 1.500"
  static String currencyCompact(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'es_AR',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Formatea una fecha en formato corto.
  /// Ejemplo: "06/05/2026"
  static String dateShort(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'es_AR').format(date);
  }

  /// Formatea una fecha con nombre del día.
  /// Ejemplo: "Mié, 6 de mayo"
  static String dateMedium(DateTime date) {
    return DateFormat('EEE, d \'de\' MMMM', 'es_AR').format(date);
  }

  /// Formatea una fecha completa.
  /// Ejemplo: "Miércoles, 6 de mayo de 2026"
  static String dateFull(DateTime date) {
    return DateFormat('EEEE, d \'de\' MMMM \'de\' yyyy', 'es_AR').format(date);
  }

  /// Formatea mes y año.
  /// Ejemplo: "Mayo 2026"
  static String monthYear(DateTime date) {
    final formatted = DateFormat('MMMM yyyy', 'es_AR').format(date);
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  /// Devuelve etiqueta relativa: "Hoy", "Ayer", o la fecha.
  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    if (diff < 7) return dateMedium(date);
    return dateShort(date);
  }

  /// Porcentaje con un decimal.
  static String percentage(double value) {
    return '${value.toStringAsFixed(1)}%';
  }
}
