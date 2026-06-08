import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';

/// Estado del CategoryCubit.
class CategoryState {
  final List<Category> categories;
  final Map<int, int> transactionCounts;
  final bool isLoading;
  final String? error;

  const CategoryState({
    this.categories = const [],
    this.transactionCounts = const {},
    this.isLoading = false,
    this.error,
  });

  CategoryState copyWith({
    List<Category>? categories,
    Map<int, int>? transactionCounts,
    bool? isLoading,
    String? error,
  }) {
    return CategoryState(
      categories: categories ?? this.categories,
      transactionCounts: transactionCounts ?? this.transactionCounts,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Cubit para gestionar las categorías.
class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepository _repository;

  CategoryCubit({CategoryRepository? repository})
      : _repository = repository ?? CategoryRepository(),
        super(const CategoryState());

  /// Carga todas las categorías.
  Future<void> loadCategories() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final categories = await _repository.getAll();
      final counts = await _repository.getTransactionCounts();
      emit(state.copyWith(
        categories: categories,
        transactionCounts: counts,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Error al cargar las categorías: $e',
      ));
    }
  }

  /// Agrega una nueva categoría.
  Future<void> addCategory(Category category) async {
    try {
      final id = await _repository.insert(category);
      final newCategory = category.copyWith(id: id);
      emit(state.copyWith(
        categories: [...state.categories, newCategory],
      ));
    } catch (e) {
      emit(state.copyWith(
        error: 'Error al agregar la categoría: $e',
      ));
    }
  }

  /// Actualiza una categoría existente.
  Future<void> updateCategory(Category category) async {
    try {
      await _repository.update(category);
      final updated = state.categories.map((c) {
        return c.id == category.id ? category : c;
      }).toList();
      emit(state.copyWith(categories: updated));
    } catch (e) {
      emit(state.copyWith(
        error: 'Error al actualizar la categoría: $e',
      ));
    }
  }

  /// Elimina una categoría.
  Future<void> deleteCategory(int id) async {
    try {
      await _repository.delete(id);
      final filtered = state.categories.where((c) => c.id != id).toList();
      emit(state.copyWith(categories: filtered));
    } catch (e) {
      emit(state.copyWith(
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  /// Limpia el error actual.
  void clearError() {
    emit(state.copyWith(error: null));
  }
}
