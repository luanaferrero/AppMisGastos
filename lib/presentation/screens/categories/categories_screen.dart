import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/category_model.dart';
import '../../../logic/cubits/category_cubit.dart';

/// Pantalla de gestión de categorías.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<CategoryCubit>().loadCategories();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CategoryCubit, CategoryState>(
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
          context.read<CategoryCubit>().clearError();
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header.
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Categorías', style: AppTextStyles.headlineMedium),
                  IconButton(
                    onPressed: () => _showCategoryDialog(context),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlush,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
                    ),
                  ),
                ],
              ),
            ),

            // Grid.
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.3,
                      ),
                      itemCount: state.categories.length,
                      itemBuilder: (context, index) {
                        final cat = state.categories[index];
                        final count = state.transactionCounts[cat.id] ?? 0;
                        return _CategoryCard(
                          category: cat,
                          transactionCount: count,
                          onTap: () => _showCategoryDialog(context, category: cat),
                          onLongPress: () => _showDeleteDialog(context, cat),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  void _showCategoryDialog(BuildContext context, {Category? category}) {
    final nameController = TextEditingController(text: category?.name ?? '');
    final isEditing = category != null;
    int selectedIconCode = category?.icon.codePoint ?? Icons.category_rounded.codePoint;
    int selectedColorIdx = 0;

    if (category != null) {
      final idx = AppColors.chartColors.indexWhere((c) => c.toARGB32() == category.color.toARGB32());
      if (idx >= 0) selectedColorIdx = idx;
    }

    final iconOptions = [
      Icons.restaurant_rounded, Icons.directions_car_rounded, Icons.shopping_bag_rounded,
      Icons.sports_esports_rounded, Icons.favorite_rounded, Icons.home_rounded,
      Icons.school_rounded, Icons.repeat_rounded, Icons.auto_awesome_rounded,
      Icons.pets_rounded, Icons.card_giftcard_rounded, Icons.work_rounded,
      Icons.flight_rounded, Icons.music_note_rounded, Icons.coffee_rounded,
      Icons.more_horiz_rounded,
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEditing ? 'Editar categoría' : 'Nueva categoría', style: AppTextStyles.titleLarge),
          content: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nombre', hintText: 'Ej: Viajes'),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 16),
              Text('Icono', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: iconOptions.map((icon) {
                  final sel = icon.codePoint == selectedIconCode;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedIconCode = icon.codePoint),
                    child: Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary.withAlpha(30) : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                        border: sel ? Border.all(color: AppColors.primary, width: 2) : null,
                      ),
                      child: Icon(icon, color: sel ? AppColors.primary : AppColors.textSecondary, size: 20),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Color', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: AppColors.chartColors.asMap().entries.map((e) {
                  final sel = e.key == selectedColorIdx;
                  return GestureDetector(
                    onTap: () => setDialogState(() => selectedColorIdx = e.key),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: e.value,
                        shape: BoxShape.circle,
                        border: sel ? Border.all(color: AppColors.textPrimary, width: 3) : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                final cat = Category(
                  id: category?.id,
                  name: nameController.text.trim(),
                  icon: IconData(selectedIconCode, fontFamily: 'MaterialIcons'),
                  color: AppColors.chartColors[selectedColorIdx],
                  sortOrder: category?.sortOrder ?? (context.read<CategoryCubit>().state.categories.length),
                );
                if (isEditing) {
                  context.read<CategoryCubit>().updateCategory(cat);
                } else {
                  context.read<CategoryCubit>().addCategory(cat);
                }
                Navigator.of(ctx).pop();
              },
              child: Text(isEditing ? 'Actualizar' : 'Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Category cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Eliminar categoría', style: AppTextStyles.titleLarge),
        content: Text('¿Eliminar "${cat.name}"?', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              context.read<CategoryCubit>().deleteCategory(cat.id!);
              Navigator.of(ctx).pop();
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final int transactionCount;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _CategoryCard({
    required this.category,
    required this.transactionCount,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border(left: BorderSide(color: category.color, width: 4)),
          boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: category.color.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(category.icon, color: category.color, size: 24),
            ),
            const SizedBox(height: 10),
            Text(category.name, style: AppTextStyles.titleSmall, textAlign: TextAlign.center,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text('$transactionCount transacciones', style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}
