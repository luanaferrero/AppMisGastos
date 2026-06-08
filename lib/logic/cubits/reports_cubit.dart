import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/enums.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/transaction_repository.dart';

/// Filtro de tipo de transacción para la sección de categorías.
enum CategoryFilterType {
  expenses,
  income,
  both;

  String get label {
    switch (this) {
      case CategoryFilterType.expenses:
        return 'Gastos';
      case CategoryFilterType.income:
        return 'Ingresos';
      case CategoryFilterType.both:
        return 'Ambos';
    }
  }
}

/// Estado del ReportsCubit.
class ReportsState {
  final TimePeriod period;
  final DateTime referenceDate;
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final List<CategoryTotal> expensesByCategory;
  final List<CategoryTotal> incomesByCategory;
  final List<MonthlyTotal> monthlyTrend;
  final bool isLoading;
  final String? error;

  /// Filtro de tipo para la sección de categorías.
  final CategoryFilterType categoryFilterType;

  /// Categoría seleccionada para filtrar (null = Todas).
  final Category? selectedCategory;

  /// Lista de categorías disponibles para el selector.
  final List<Category> availableCategories;

  ReportsState({
    this.period = TimePeriod.month,
    DateTime? referenceDate,
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.balance = 0,
    this.expensesByCategory = const [],
    this.incomesByCategory = const [],
    this.monthlyTrend = const [],
    this.isLoading = false,
    this.error,
    this.categoryFilterType = CategoryFilterType.expenses,
    this.selectedCategory,
    this.availableCategories = const [],
  }) : referenceDate = referenceDate ?? DateTime.now();

  ReportsState copyWith({
    TimePeriod? period,
    DateTime? referenceDate,
    double? totalIncome,
    double? totalExpense,
    double? balance,
    List<CategoryTotal>? expensesByCategory,
    List<CategoryTotal>? incomesByCategory,
    List<MonthlyTotal>? monthlyTrend,
    bool? isLoading,
    String? error,
    CategoryFilterType? categoryFilterType,
    Category? selectedCategory,
    bool clearSelectedCategory = false,
    List<Category>? availableCategories,
  }) {
    return ReportsState(
      period: period ?? this.period,
      referenceDate: referenceDate ?? this.referenceDate,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      balance: balance ?? this.balance,
      expensesByCategory: expensesByCategory ?? this.expensesByCategory,
      incomesByCategory: incomesByCategory ?? this.incomesByCategory,
      monthlyTrend: monthlyTrend ?? this.monthlyTrend,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      categoryFilterType: categoryFilterType ?? this.categoryFilterType,
      selectedCategory:
          clearSelectedCategory ? null : (selectedCategory ?? this.selectedCategory),
      availableCategories: availableCategories ?? this.availableCategories,
    );
  }

  /// Devuelve la lista de categorías filtrada según el tipo y categoría seleccionados.
  List<CategoryTotal> get filteredCategoryData {
    List<CategoryTotal> data;

    switch (categoryFilterType) {
      case CategoryFilterType.expenses:
        data = expensesByCategory;
        break;
      case CategoryFilterType.income:
        data = incomesByCategory;
        break;
      case CategoryFilterType.both:
        // Combinar ambas listas, sumando totales de categorías compartidas.
        final Map<int?, CategoryTotal> combined = {};
        for (final ct in expensesByCategory) {
          combined[ct.category.id] = ct;
        }
        for (final ct in incomesByCategory) {
          if (combined.containsKey(ct.category.id)) {
            final existing = combined[ct.category.id]!;
            combined[ct.category.id] = CategoryTotal(
              category: existing.category,
              total: existing.total + ct.total,
              count: existing.count + ct.count,
              percentage: 0, // Se recalcula abajo.
            );
          } else {
            combined[ct.category.id] = ct;
          }
        }
        data = combined.values.toList();
        // Recalcular porcentajes.
        final grandTotal = data.fold<double>(0, (sum, ct) => sum + ct.total);
        if (grandTotal > 0) {
          data = data
              .map((ct) => CategoryTotal(
                    category: ct.category,
                    total: ct.total,
                    count: ct.count,
                    percentage: (ct.total / grandTotal) * 100,
                  ))
              .toList();
        }
        // Ordenar por total descendente.
        data.sort((a, b) => b.total.compareTo(a.total));
        break;
    }

    // Filtrar por categoría seleccionada.
    if (selectedCategory != null) {
      data = data.where((ct) => ct.category.id == selectedCategory!.id).toList();
    }

    return data;
  }

  /// Título dinámico de la sección según el filtro de tipo.
  String get categoryBreakdownTitle {
    switch (categoryFilterType) {
      case CategoryFilterType.expenses:
        return 'Gastos por categoría';
      case CategoryFilterType.income:
        return 'Ingresos por categoría';
      case CategoryFilterType.both:
        return 'Movimientos por categoría';
    }
  }
}

/// Total por categoría.
class CategoryTotal {
  final Category category;
  final double total;
  final int count;
  final double percentage;

  const CategoryTotal({
    required this.category,
    required this.total,
    required this.count,
    required this.percentage,
  });
}

/// Total mensual para gráfico de tendencia.
class MonthlyTotal {
  final DateTime month;
  final double income;
  final double expense;
  final double balance;

  const MonthlyTotal({
    required this.month,
    required this.income,
    required this.expense,
    required this.balance,
  });
}

/// Cubit para gestionar los informes y estadísticas.
class ReportsCubit extends Cubit<ReportsState> {
  final TransactionRepository _repository;
  final CategoryRepository _categoryRepository;

  ReportsCubit({
    TransactionRepository? repository,
    CategoryRepository? categoryRepository,
  })  : _repository = repository ?? TransactionRepository(),
        _categoryRepository = categoryRepository ?? CategoryRepository(),
        super(ReportsState(referenceDate: DateTime.now()));

  /// Carga los datos del informe para el período actual.
  Future<void> loadReport() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final range = TransactionRepository.getDateRange(
        state.period,
        state.referenceDate,
      );

      // Totales generales.
      final totals = await _repository.getTotals(
        startDate: range.start,
        endDate: range.end,
      );

      // Gastos por categoría.
      final expenseCategoryData = await _repository.getTotalsByCategory(
        startDate: range.start,
        endDate: range.end,
        type: TransactionType.expense,
      );

      final totalExpense = totals['expense']!;
      final expensesByCategory = expenseCategoryData.map((data) {
        final total = data['total'] as double;
        return CategoryTotal(
          category: data['category'] as Category,
          total: total,
          count: data['count'] as int,
          percentage: totalExpense > 0 ? (total / totalExpense) * 100 : 0,
        );
      }).toList();

      // Ingresos por categoría.
      final incomeCategoryData = await _repository.getTotalsByCategory(
        startDate: range.start,
        endDate: range.end,
        type: TransactionType.income,
      );

      final totalIncome = totals['income']!;
      final incomesByCategory = incomeCategoryData.map((data) {
        final total = data['total'] as double;
        return CategoryTotal(
          category: data['category'] as Category,
          total: total,
          count: data['count'] as int,
          percentage: totalIncome > 0 ? (total / totalIncome) * 100 : 0,
        );
      }).toList();

      // Tendencia mensual (últimos 6 meses).
      final monthlyData = await _repository.getMonthlyTotals(months: 6);
      final monthlyTrend = monthlyData
          .map((data) => MonthlyTotal(
                month: data['month'] as DateTime,
                income: data['income'] as double,
                expense: data['expense'] as double,
                balance: data['balance'] as double,
              ))
          .toList();

      // Categorías disponibles.
      final categories = await _categoryRepository.getAll();

      emit(state.copyWith(
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        balance: totals['balance'],
        expensesByCategory: expensesByCategory,
        incomesByCategory: incomesByCategory,
        monthlyTrend: monthlyTrend,
        availableCategories: categories,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Error al cargar el informe: $e',
      ));
    }
  }

  /// Cambia el período de totalización.
  Future<void> changePeriod(TimePeriod period) async {
    emit(state.copyWith(period: period));
    await loadReport();
  }

  /// Cambia el filtro de tipo de transacción para la sección de categorías.
  void changeCategoryFilterType(CategoryFilterType type) {
    emit(state.copyWith(categoryFilterType: type));
  }

  /// Selecciona una categoría para filtrar (null = Todas).
  void selectCategory(Category? category) {
    if (category == null) {
      emit(state.copyWith(clearSelectedCategory: true));
    } else {
      emit(state.copyWith(selectedCategory: category));
    }
  }

  /// Navega al período anterior.
  Future<void> previousPeriod() async {
    final ref = state.referenceDate;
    late DateTime newRef;

    switch (state.period) {
      case TimePeriod.day:
        newRef = ref.subtract(const Duration(days: 1));
        break;
      case TimePeriod.week:
        newRef = ref.subtract(const Duration(days: 7));
        break;
      case TimePeriod.month:
        newRef = DateTime(ref.year, ref.month - 1, 1);
        break;
      case TimePeriod.year:
        newRef = DateTime(ref.year - 1, 1, 1);
        break;
    }

    emit(state.copyWith(referenceDate: newRef));
    await loadReport();
  }

  /// Navega al período siguiente.
  Future<void> nextPeriod() async {
    final ref = state.referenceDate;
    late DateTime newRef;

    switch (state.period) {
      case TimePeriod.day:
        newRef = ref.add(const Duration(days: 1));
        break;
      case TimePeriod.week:
        newRef = ref.add(const Duration(days: 7));
        break;
      case TimePeriod.month:
        newRef = DateTime(ref.year, ref.month + 1, 1);
        break;
      case TimePeriod.year:
        newRef = DateTime(ref.year + 1, 1, 1);
        break;
    }

    emit(state.copyWith(referenceDate: newRef));
    await loadReport();
  }

  /// Limpia el error actual.
  void clearError() {
    emit(state.copyWith(error: null));
  }
}
