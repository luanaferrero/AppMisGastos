import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../logic/cubits/reports_cubit.dart';
import '../../widgets/period_selector.dart';
import '../../widgets/summary_card.dart';

/// Pantalla de informes y estadísticas.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ReportsCubit>().loadReport();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        final cubit = context.read<ReportsCubit>();
        final filteredData = state.filteredCategoryData;

        return state.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : CustomScrollView(slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Text('Informes', style: AppTextStyles.headlineMedium),
                  ),
                ),

                // Period selector.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: PeriodSelector(
                      selectedPeriod: state.period,
                      onChanged: (p) => cubit.changePeriod(p),
                    ),
                  ),
                ),

                // Period navigation.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      IconButton(
                        onPressed: () => cubit.previousPeriod(),
                        icon: const Icon(Icons.chevron_left_rounded),
                        color: AppColors.textSecondary,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlush,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _periodLabel(state.period, state.referenceDate),
                          style: AppTextStyles.titleSmall.copyWith(color: AppColors.primary),
                        ),
                      ),
                      IconButton(
                        onPressed: () => cubit.nextPeriod(),
                        icon: const Icon(Icons.chevron_right_rounded),
                        color: AppColors.textSecondary,
                      ),
                    ]),
                  ),
                ),

                // Summary cards.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(children: [
                      Expanded(
                          child: SummaryCard(
                              title: 'Ingresos',
                              amount: AppFormatters.currency(state.totalIncome),
                              icon: Icons.trending_up_rounded,
                              color: AppColors.income)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: SummaryCard(
                              title: 'Gastos',
                              amount: AppFormatters.currency(state.totalExpense),
                              icon: Icons.trending_down_rounded,
                              color: AppColors.expense)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: SummaryCard(
                              title: 'Balance',
                              amount: AppFormatters.currency(state.balance),
                              icon: Icons.account_balance_wallet_rounded,
                              color: state.balance >= 0 ? AppColors.income : AppColors.expense)),
                    ]),
                  ),
                ),

                // ── Filtros de categoría ──
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Text(state.categoryBreakdownTitle, style: AppTextStyles.titleMedium),
                  ),
                ),

                // Selector de tipo (Gastos / Ingresos / Ambos).
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: _TypeFilterSelector(
                      selected: state.categoryFilterType,
                      onChanged: (type) => cubit.changeCategoryFilterType(type),
                    ),
                  ),
                ),

                // Selector de categoría.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                    child: _CategoryDropdown(
                      categories: state.availableCategories,
                      selectedCategory: state.selectedCategory,
                      onChanged: (cat) => cubit.selectCategory(cat),
                    ),
                  ),
                ),

                // Pie chart.
                if (filteredData.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 200,
                      child: PieChart(PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 50,
                        sections: filteredData.map((ct) {
                          return PieChartSectionData(
                            value: ct.total,
                            color: ct.category.color,
                            radius: 35,
                            title: '${ct.percentage.toStringAsFixed(0)}%',
                            titleStyle: AppTextStyles.labelSmall.copyWith(
                                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10),
                          );
                        }).toList(),
                      )),
                    ),
                  ),
                  // Legend.
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 8,
                        children: filteredData.map((ct) {
                          return Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                                width: 10, height: 10,
                                decoration: BoxDecoration(color: ct.category.color, shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text('${ct.category.name} ${AppFormatters.currency(ct.total)}',
                                style: AppTextStyles.bodySmall),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                ],

                // Empty state for filtered data.
                if (filteredData.isEmpty &&
                    (state.expensesByCategory.isNotEmpty || state.incomesByCategory.isNotEmpty))
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.filter_list_off_rounded, size: 48, color: AppColors.primarySoft),
                          const SizedBox(height: 12),
                          Text(
                            'Sin datos para el filtro seleccionado',
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Category bars.
                if (filteredData.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                      child: Column(
                        children: filteredData.map((ct) {
                          final maxTotal = filteredData.first.total;
                          final ratio = maxTotal > 0 ? ct.total / maxTotal : 0.0;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(children: [
                              SizedBox(
                                width: 80,
                                child: Text(ct.category.name, style: AppTextStyles.bodySmall, maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    backgroundColor: AppColors.surfaceVariant,
                                    color: ct.category.color,
                                    minHeight: 10,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(AppFormatters.currencyCompact(ct.total), style: AppTextStyles.labelMedium),
                            ]),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                // Monthly trend chart.
                if (state.monthlyTrend.isNotEmpty) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Text('Tendencia mensual', style: AppTextStyles.titleMedium),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      height: 200,
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
                      child: LineChart(LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= state.monthlyTrend.length) return const SizedBox();
                                return Text(
                                  DateFormat('MMM', 'es_AR').format(state.monthlyTrend[i].month),
                                  style: AppTextStyles.labelSmall,
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          // Expenses.
                          LineChartBarData(
                            spots: state.monthlyTrend.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(), e.value.expense);
                            }).toList(),
                            isCurved: true,
                            color: AppColors.expense,
                            barWidth: 3,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (s, d, b, i) => FlDotCirclePainter(
                                  radius: 4, color: AppColors.expense, strokeWidth: 0),
                            ),
                            belowBarData: BarAreaData(
                                show: true, color: AppColors.expense.withAlpha(30)),
                          ),
                          // Income.
                          LineChartBarData(
                            spots: state.monthlyTrend.asMap().entries.map((e) {
                              return FlSpot(e.key.toDouble(), e.value.income);
                            }).toList(),
                            isCurved: true,
                            color: AppColors.income,
                            barWidth: 3,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (s, d, b, i) => FlDotCirclePainter(
                                  radius: 4, color: AppColors.income, strokeWidth: 0),
                            ),
                            belowBarData: BarAreaData(
                                show: true, color: AppColors.income.withAlpha(30)),
                          ),
                        ],
                      )),
                    ),
                  ),
                ],

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ]);
      },
    );
  }

  String _periodLabel(TimePeriod period, DateTime ref) {
    switch (period) {
      case TimePeriod.day:
        return AppFormatters.dateMedium(ref);
      case TimePeriod.week:
        final start = ref.subtract(Duration(days: ref.weekday - 1));
        final end = start.add(const Duration(days: 6));
        return '${start.day}/${start.month} - ${end.day}/${end.month}';
      case TimePeriod.month:
        return AppFormatters.monthYear(ref);
      case TimePeriod.year:
        return ref.year.toString();
    }
  }
}

// ── Widgets privados ──

/// Selector de tipo de transacción (Gastos / Ingresos / Ambos).
/// Usa el mismo estilo visual que el PeriodSelector para consistencia.
class _TypeFilterSelector extends StatelessWidget {
  final CategoryFilterType selected;
  final ValueChanged<CategoryFilterType> onChanged;

  const _TypeFilterSelector({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: CategoryFilterType.values.map((type) {
          final isSelected = type == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(40),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  type.label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: isSelected ? AppColors.textOnPrimary : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Dropdown para seleccionar una categoría específica o "Todas".
class _CategoryDropdown extends StatelessWidget {
  final List categories;
  final dynamic selectedCategory;
  final ValueChanged onChanged;

  /// Valor sentinel para "Todas las categorías".
  static const int _allValue = -1;

  const _CategoryDropdown({
    required this.categories,
    required this.selectedCategory,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          isExpanded: true,
          value: selectedCategory?.id ?? _allValue,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textSecondary),
          style: AppTextStyles.bodyMedium,
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          items: [
            DropdownMenuItem<int>(
              value: _allValue,
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlush,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.select_all_rounded, size: 14, color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  Text('Todas las categorías', style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
            ...categories.map((cat) {
              return DropdownMenuItem<int>(
                value: cat.id,
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: cat.color.withAlpha(30),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(cat.icon, size: 14, color: cat.color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cat.name,
                        style: AppTextStyles.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          onChanged: (id) {
            if (id == null || id == _allValue) {
              onChanged(null);
            } else {
              final cat = categories.firstWhere((c) => c.id == id);
              onChanged(cat);
            }
          },
        ),
      ),
    );
  }
}
