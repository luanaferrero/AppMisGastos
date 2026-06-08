import 'package:flutter/material.dart';

import '../../core/constants/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction_model.dart';

/// Tarjeta que muestra una transacción individual.
class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final category = transaction.category;
    final isExpense = transaction.isExpense;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icono de categoría.
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (category?.color ?? AppColors.primary).withAlpha(30),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                category?.icon ?? Icons.category_rounded,
                color: category?.color ?? AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),

            // Descripción y categoría.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: AppTextStyles.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        category?.name ?? 'Sin categoría',
                        style: AppTextStyles.bodySmall,
                      ),
                      if (isExpense && transaction.status != null) ...[
                        const SizedBox(width: 8),
                        _StatusBadge(status: transaction.status!),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Monto y fecha.
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isExpense ? "-" : "+"} ${AppFormatters.currency(transaction.amount)}',
                  style: AppTextStyles.titleSmall.copyWith(
                    color: isExpense ? AppColors.expense : AppColors.income,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormatters.dateShort(transaction.date),
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Badge de estado: Pagado / Pendiente.
class _StatusBadge extends StatelessWidget {
  final PaymentStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isPaid = status == PaymentStatus.paid;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isPaid ? AppColors.paid.withAlpha(80) : AppColors.pending.withAlpha(80),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.labelSmall.copyWith(
          color: isPaid ? AppColors.paidText : AppColors.pendingText,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
