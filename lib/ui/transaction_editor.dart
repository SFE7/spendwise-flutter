import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/expense_transaction.dart';
import '../models/transaction_type.dart';
import '../providers/spendwise_provider.dart';
import 'category_icons.dart';
import 'money_format.dart';

Future<void> showTransactionEditor(
  BuildContext context,
  SpendWiseProvider store, {
  ExpenseTransaction? transaction,
  TransactionType? type,
}) async {
  final transactionType = transaction?.type ?? type ?? TransactionType.expense;
  final categories = store.categories
      .where((category) => category.type == transactionType)
      .toList(growable: false);
  if (categories.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Add a ${transactionType.name} category first.')),
    );
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (_) => _TransactionEditorDialog(
      store: store,
      transaction: transaction,
      type: transactionType,
      categories: categories,
    ),
  );
}

class _TransactionEditorDialog extends StatefulWidget {
  const _TransactionEditorDialog({
    required this.store,
    required this.type,
    required this.categories,
    this.transaction,
  });

  final SpendWiseProvider store;
  final TransactionType type;
  final List<Category> categories;
  final ExpenseTransaction? transaction;

  @override
  State<_TransactionEditorDialog> createState() =>
      _TransactionEditorDialogState();
}

class _TransactionEditorDialogState extends State<_TransactionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late int _categoryId;
  late DateTime _date;
  String? _saveError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _amountController = TextEditingController(
      text: transaction == null ? '' : _amountInput(transaction.amountMillimes),
    );
    _noteController = TextEditingController(text: transaction?.note ?? '');
    _categoryId = transaction?.categoryId ?? widget.categories.first.id!;
    _date = transaction?.occurredAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = widget.type == TransactionType.income;
    return AlertDialog(
      title: Text(
        widget.transaction == null
            ? 'Add ${isIncome ? 'income' : 'expense'}'
            : 'Edit transaction',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _amountController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  hintText: '0.000',
                  suffixText: 'TND',
                ),
                validator: (value) {
                  final amount = parseTndMillimes(value ?? '');
                  if (amount == null || amount <= 0) {
                    return 'Enter an amount with up to 3 decimal places.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Category'),
                items: widget.categories
                    .map(
                      (category) => DropdownMenuItem(
                        value: category.id,
                        child: Row(
                          children: [
                            Icon(
                              iconForCategory(category.iconKey),
                              color: Color(category.colorValue),
                              size: 19,
                            ),
                            const SizedBox(width: 9),
                            Text(category.name),
                          ],
                        ),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value != null) setState(() => _categoryId = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  hintText: 'Optional',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                maxLength: 80,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded, size: 17),
                  label: Text(_dateLabel(_date)),
                ),
              ),
              if (_saveError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _saveError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save'),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _date = DateTime(
          date.year,
          date.month,
          date.day,
          _date.hour,
          _date.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = parseTndMillimes(_amountController.text)!;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.store.saveTransaction(
        ExpenseTransaction(
          id: widget.transaction?.id,
          categoryId: _categoryId,
          type: widget.type,
          amountMillimes: amount,
          note: _noteController.text.trim(),
          occurredAt: _date,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saveError = 'Could not save this transaction: $error';
        _saving = false;
      });
    }
  }
}

String _amountInput(int millimes) {
  final dinars = millimes ~/ 1000;
  final fraction = (millimes % 1000).toString().padLeft(3, '0');
  return '$dinars.$fraction';
}

String _dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
