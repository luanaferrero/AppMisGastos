import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../logic/cubits/transaction_cubit.dart';
import '../../widgets/month_selector.dart';
import '../../widgets/transaction_card.dart';
import '../add_transaction/add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) {
        final cubit = context.read<TransactionCubit>();
        final grouped = _groupByDate(state.transactions);

        return Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Text('Transacciones', style: AppTextStyles.headlineMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: MonthSelector(
              currentMonth: cubit.currentMonth,
              onPrevious: () => cubit.previousMonth(),
              onNext: () => cubit.nextMonth(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _TypeFilter(
              selected: state.filterType,
              onChanged: (type) => cubit.setTypeFilter(type),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => cubit.search(v),
              decoration: InputDecoration(
                hintText: 'Buscar transacciones...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          cubit.search(null);
                        })
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : state.transactions.isEmpty
                    ? Center(
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.receipt_long_rounded, size: 64, color: AppColors.primarySoft),
                        const SizedBox(height: 16),
                        Text('No hay transacciones',
                            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
                      ]))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: grouped.length,
                        itemBuilder: (context, index) {
                          final entry = grouped.entries.elementAt(index);
                          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8, top: 8),
                              child: Text(entry.key,
                                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
                            ),
                            ...entry.value.map((t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: TransactionCard(
                                    transaction: t,
                                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                        builder: (_) => AddTransactionScreen(editTransaction: t))),
                                    onLongPress: () => _showDelete(context, t),
                                  ),
                                )),
                          ]);
                        }),
          ),
        ]);
      },
    );
  }

  Map<String, List<dynamic>> _groupByDate(List txns) {
    final m = <String, List<dynamic>>{};
    for (final t in txns) {
      m.putIfAbsent(AppFormatters.relativeDate(t.date), () => []).add(t);
    }
    return m;
  }

  void _showDelete(BuildContext ctx, dynamic t) {
    showDialog(
        context: ctx,
        builder: (c) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('Eliminar transacción', style: AppTextStyles.titleLarge),
              content: Text('¿Eliminar "${t.description}"?', style: AppTextStyles.bodyMedium),
              actions: [
                TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Cancelar')),
                ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                    onPressed: () {
                      ctx.read<TransactionCubit>().deleteTransaction(t.id);
                      Navigator.of(c).pop();
                    },
                    child: const Text('Eliminar')),
              ],
            ));
  }
}

class _TypeFilter extends StatelessWidget {
  final TransactionType? selected;
  final ValueChanged<TransactionType?> onChanged;
  const _TypeFilter({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        _chip('Todos', selected == null, () => onChanged(null)),
        _chip('Gastos', selected == TransactionType.expense, () => onChanged(TransactionType.expense)),
        _chip('Ingresos', selected == TransactionType.income, () => onChanged(TransactionType.income)),
      ]),
    );
  }

  Widget _chip(String label, bool sel, VoidCallback onTap) {
    return Expanded(
        child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                  color: sel ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(10)),
              child: Text(label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelMedium.copyWith(
                      color: sel ? AppColors.textOnPrimary : AppColors.textSecondary,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
            )));
  }
}
