import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/repositories/transaction_repository.dart';
import '../../../logic/cubits/transaction_cubit.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/transaction_card.dart';

/// Pantalla principal (Dashboard) con resumen del mes.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TransactionRepository _repository = TransactionRepository();
  Map<String, double> _totals = {'income': 0, 'expense': 0, 'balance': 0};

  @override
  void initState() {
    super.initState();
    _loadTotals();
  }

  Future<void> _loadTotals() async {
    final cubit = context.read<TransactionCubit>();
    final range = TransactionRepository.getDateRange(
      TimePeriod.month,
      cubit.currentMonth,
    );
    final totals = await _repository.getTotals(
      startDate: range.start,
      endDate: range.end,
    );
    if (mounted) {
      setState(() => _totals = totals);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TransactionCubit, TransactionState>(
      listener: (context, state) {
        _loadTotals();
      },
      builder: (context, state) {
        final cubit = context.read<TransactionCubit>();
        final recentTransactions = state.transactions.take(5).toList();

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await cubit.loadTransactions();
          },
          child: CustomScrollView(
            slivers: [
              // ── Header ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola 👋',
                        style: AppTextStyles.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tu resumen financiero',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Selector de mes ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: MonthSelector(
                    currentMonth: cubit.currentMonth,
                    onPrevious: () => cubit.previousMonth(),
                    onNext: () => cubit.nextMonth(),
                  ),
                ),
              ),

              // ── Tarjeta de balance ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primary,
                          AppColors.primaryMauve,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withAlpha(60),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Balance del mes',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white.withAlpha(200),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppFormatters.currency(_totals['balance'] ?? 0),
                          style: AppTextStyles.amount.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Tarjetas de ingresos y gastos ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'Ingresos',
                          amount: AppFormatters.currency(
                              _totals['income'] ?? 0),
                          icon: Icons.trending_up_rounded,
                          color: AppColors.income,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: 'Gastos',
                          amount: AppFormatters.currency(
                              _totals['expense'] ?? 0),
                          icon: Icons.trending_down_rounded,
                          color: AppColors.expense,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Últimas transacciones header ──
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Últimas transacciones',
                        style: AppTextStyles.titleMedium,
                      ),
                      if (state.transactions.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            // Navegar a la pestaña de transacciones.
                            // Se maneja desde el MainScreen.
                          },
                          child: Text(
                            'Ver todas',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // ── Lista de transacciones recientes ──
              if (state.isLoading)
                const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )
              else if (recentTransactions.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 64,
                          color: AppColors.primarySoft,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay transacciones este mes',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Toca + para agregar la primera',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TransactionCard(
                            transaction: recentTransactions[index],
                          ),
                        );
                      },
                      childCount: recentTransactions.length,
                    ),
                  ),
                ),

              // Spacer inferior.
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ),
        );
      },
    );
  }
}
