/// Enumeración del tipo de transacción.
enum TransactionType {
  expense,
  income;

  String get label {
    switch (this) {
      case TransactionType.expense:
        return 'Gasto';
      case TransactionType.income:
        return 'Ingreso';
    }
  }
}

/// Estado de pago (solo aplica a gastos).
enum PaymentStatus {
  paid,
  pending;

  String get label {
    switch (this) {
      case PaymentStatus.paid:
        return 'Pagado';
      case PaymentStatus.pending:
        return 'Pendiente';
    }
  }
}

/// Periodos para totalización.
enum TimePeriod {
  day,
  week,
  month,
  year;

  String get label {
    switch (this) {
      case TimePeriod.day:
        return 'Día';
      case TimePeriod.week:
        return 'Semana';
      case TimePeriod.month:
        return 'Mes';
      case TimePeriod.year:
        return 'Año';
    }
  }
}
