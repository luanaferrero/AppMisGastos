import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/enums.dart';
import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository.dart';

/// Estado del TransactionCubit.
class TransactionState {
  final List<Transaction> transactions;
  final bool isLoading;
  final String? error;
  final TransactionType? filterType;
  final String? searchQuery;

  const TransactionState({
    this.transactions = const [],
    this.isLoading = false,
    this.error,
    this.filterType,
    this.searchQuery,
  });

  TransactionState copyWith({
    List<Transaction>? transactions,
    bool? isLoading,
    String? error,
    TransactionType? filterType,
    String? searchQuery,
    bool clearFilterType = false,
    bool clearSearchQuery = false,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      filterType: clearFilterType ? null : (filterType ?? this.filterType),
      searchQuery:
          clearSearchQuery ? null : (searchQuery ?? this.searchQuery),
    );
  }
}

/// Cubit para gestionar las transacciones.
class TransactionCubit extends Cubit<TransactionState> {
  final TransactionRepository _repository;

  // Mes actualmente seleccionado.
  DateTime _currentMonth = DateTime.now();

  TransactionCubit({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository(),
        super(const TransactionState());

  DateTime get currentMonth => _currentMonth;

  /// Carga las transacciones del mes actual con filtros.
  Future<void> loadTransactions() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final range = TransactionRepository.getDateRange(
        TimePeriod.month,
        _currentMonth,
      );

      final transactions = await _repository.getAll(
        type: state.filterType,
        startDate: range.start,
        endDate: range.end,
        search: state.searchQuery,
      );

      emit(state.copyWith(
        transactions: transactions,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Error al cargar las transacciones: $e',
      ));
    }
  }

  /// Cambia el mes seleccionado.
  Future<void> changeMonth(DateTime month) async {
    _currentMonth = month;
    await loadTransactions();
  }

  /// Navega al mes anterior.
  Future<void> previousMonth() async {
    _currentMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month - 1,
      1,
    );
    await loadTransactions();
  }

  /// Navega al mes siguiente.
  Future<void> nextMonth() async {
    _currentMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      1,
    );
    await loadTransactions();
  }

  /// Filtra por tipo de transacción.
  Future<void> setTypeFilter(TransactionType? type) async {
    emit(state.copyWith(
      filterType: type,
      clearFilterType: type == null,
    ));
    await loadTransactions();
  }

  /// Busca transacciones por descripción.
  Future<void> search(String? query) async {
    emit(state.copyWith(
      searchQuery: query,
      clearSearchQuery: query == null || query.isEmpty,
    ));
    await loadTransactions();
  }

  /// Agrega una nueva transacción.
  Future<void> addTransaction(Transaction transaction) async {
    try {
      await _repository.insert(transaction);
      await loadTransactions();
    } catch (e) {
      emit(state.copyWith(
        error: 'Error al agregar la transacción: $e',
      ));
    }
  }

  /// Actualiza una transacción existente.
  Future<void> updateTransaction(Transaction transaction) async {
    try {
      await _repository.update(transaction);
      await loadTransactions();
    } catch (e) {
      emit(state.copyWith(
        error: 'Error al actualizar la transacción: $e',
      ));
    }
  }

  /// Elimina una transacción.
  Future<void> deleteTransaction(int id) async {
    try {
      await _repository.delete(id);
      await loadTransactions();
    } catch (e) {
      emit(state.copyWith(
        error: 'Error al eliminar la transacción: $e',
      ));
    }
  }

  /// Alterna el estado de pago de un gasto.
  Future<void> togglePaymentStatus(Transaction transaction) async {
    if (!transaction.isExpense) return;

    final newStatus = transaction.isPaid
        ? PaymentStatus.pending
        : PaymentStatus.paid;

    final updated = transaction.copyWith(status: newStatus);
    await updateTransaction(updated);
  }

  /// Limpia el error actual.
  void clearError() {
    emit(state.copyWith(error: null));
  }
}
