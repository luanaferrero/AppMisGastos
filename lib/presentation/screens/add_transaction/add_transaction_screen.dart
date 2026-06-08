import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../logic/cubits/category_cubit.dart';
import '../../../logic/cubits/transaction_cubit.dart';

/// Pantalla para agregar o editar una transacción.
class AddTransactionScreen extends StatefulWidget {
  final Transaction? editTransaction;

  const AddTransactionScreen({super.key, this.editTransaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TransactionType _type;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late DateTime _selectedDate;
  int? _selectedCategoryId;
  PaymentStatus _status = PaymentStatus.pending;
  bool get _isEditing => widget.editTransaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.editTransaction;
    _type = t?.type ?? TransactionType.expense;
    _amountController = TextEditingController(
      text: t != null ? t.amount.toStringAsFixed(2) : '',
    );
    _descriptionController = TextEditingController(text: t?.description ?? '');
    _selectedDate = t?.date ?? DateTime.now();
    _selectedCategoryId = t?.categoryId;
    _status = t?.status ?? PaymentStatus.pending;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Transacción' : 'Nueva Transacción'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, catState) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tipo selector.
                _buildTypeSelector(),
                const SizedBox(height: 28),

                // Importe.
                Center(
                  child: Column(children: [
                    Text('Importe', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('\$ ', style: AppTextStyles.amount.copyWith(color: AppColors.primary)),
                      IntrinsicWidth(
                        child: TextField(
                          controller: _amountController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}'))],
                          textAlign: TextAlign.center,
                          style: AppTextStyles.amount.copyWith(color: AppColors.primary),
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            fillColor: Colors.transparent,
                            hintText: '0.00',
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ]),
                  ]),
                ),
                const SizedBox(height: 28),

                // Descripción.
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    hintText: 'Ej: Compra supermercado',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 20),

                // Categoría.
                Text('Categoría', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                _buildCategorySelector(catState.categories),
                const SizedBox(height: 20),

                // Fecha.
                _buildDatePicker(),
                const SizedBox(height: 20),

                // Estado (solo gastos).
                if (_type == TransactionType.expense) _buildStatusToggle(),
                const SizedBox(height: 32),

                // Botón guardar.
                ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    _isEditing ? 'Actualizar' : 'Guardar',
                    style: AppTextStyles.button.copyWith(color: AppColors.textOnPrimary),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        _typeChip('Gasto', TransactionType.expense),
        _typeChip('Ingreso', TransactionType.income),
      ]),
    );
  }

  Widget _typeChip(String label, TransactionType type) {
    final sel = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: sel ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: AppTextStyles.titleSmall.copyWith(
                  color: sel ? AppColors.textOnPrimary : AppColors.textSecondary,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(List<Category> categories) {
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final sel = _selectedCategoryId == cat.id;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategoryId = cat.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 72,
              decoration: BoxDecoration(
                color: sel ? AppColors.primary.withAlpha(20) : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: sel ? AppColors.primary : Colors.transparent, width: 2),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(cat.icon, color: sel ? AppColors.primary : AppColors.textSecondary, size: 28),
                const SizedBox(height: 6),
                Text(cat.name,
                    style: AppTextStyles.labelSmall.copyWith(
                        color: sel ? AppColors.primary : AppColors.textSecondary, fontSize: 9),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: AppColors.primary, onPrimary: Colors.white),
            ),
            child: child!,
          ),
        );
        if (date != null) setState(() => _selectedDate = date);
      },
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Fecha',
          prefixIcon: Icon(Icons.calendar_today_rounded),
        ),
        child: Text(
          '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
          style: AppTextStyles.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildStatusToggle() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Estado', style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          _statusChip('Pendiente', PaymentStatus.pending),
          _statusChip('Pagado', PaymentStatus.paid),
        ]),
      ),
    ]);
  }

  Widget _statusChip(String label, PaymentStatus s) {
    final sel = _status == s;
    final isPaid = s == PaymentStatus.paid;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _status = s),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? (isPaid ? AppColors.paid : AppColors.pending) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: AppTextStyles.labelMedium.copyWith(
                  color: sel ? (isPaid ? AppColors.paidText : AppColors.pendingText) : AppColors.textSecondary,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
        ),
      ),
    );
  }

  void _save() {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showError('Ingresá un importe válido');
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      _showError('Ingresá una descripción');
      return;
    }
    if (_selectedCategoryId == null) {
      _showError('Seleccioná una categoría');
      return;
    }

    final transaction = Transaction(
      id: widget.editTransaction?.id,
      type: _type,
      amount: amount,
      description: _descriptionController.text.trim(),
      date: _selectedDate,
      categoryId: _selectedCategoryId!,
      status: _type == TransactionType.expense ? _status : null,
      createdAt: widget.editTransaction?.createdAt,
    );

    final cubit = context.read<TransactionCubit>();
    if (_isEditing) {
      cubit.updateTransaction(transaction);
    } else {
      cubit.addTransaction(transaction);
    }
    Navigator.of(context).pop();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}
