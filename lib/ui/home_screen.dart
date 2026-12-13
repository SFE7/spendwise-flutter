import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/expense_transaction.dart';
import '../models/transaction_type.dart';
import '../providers/spendwise_provider.dart';
import 'category_icons.dart';
import 'money_format.dart';
import 'transaction_editor.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Consumer<SpendWiseProvider>(
      builder: (context, store, _) {
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _monthLabel(DateTime.now()),
                          style: const TextStyle(
                            color: Color(0xFF9BA9A6),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Your money, in balance',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1A2224),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      color: Color(0xFF68D9B3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _BalanceCard(store: store),
              const SizedBox(height: 28),
              _SectionHeading(
                title: 'Monthly budgets',
                trailing: '${store.expenseCategories.length} categories',
              ),
              const SizedBox(height: 13),
              SizedBox(
                height: 154,
                child: store.expenseCategories.isEmpty
                    ? const _HorizontalEmptyCard(
                        message: 'Add an expense category in Settings.',
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: store.expenseCategories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 11),
                        itemBuilder: (context, index) {
                          final category = store.expenseCategories[index];
                          return _BudgetCard(
                            category: category,
                            spent: store.spentForCategory(category.id!),
                            budget: store.budgetForCategory(category.id!),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 27),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      label: 'Add expense',
                      icon: Icons.north_east_rounded,
                      color: const Color(0xFFFF879A),
                      onTap: () => showTransactionEditor(
                        context,
                        store,
                        type: TransactionType.expense,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      label: 'Add income',
                      icon: Icons.south_west_rounded,
                      color: const Color(0xFF68D9B3),
                      onTap: () => showTransactionEditor(
                        context,
                        store,
                        type: TransactionType.income,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _SectionHeading(
                title: 'Recent transactions',
                trailing: '${store.transactions.length} total',
              ),
              const SizedBox(height: 10),
              if (store.transactions.isEmpty)
                const _TransactionEmptyState()
              else
                ..._buildGroupedTransactions(context, store),
              const SizedBox(height: 18),
              Center(
                child: TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add a transaction'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildGroupedTransactions(
    BuildContext context,
    SpendWiseProvider store,
  ) {
    final grouped = <DateTime, List<ExpenseTransaction>>{};
    for (final transaction in store.transactions) {
      final date = transaction.occurredAt;
      final key = DateTime(date.year, date.month, date.day);
      grouped.putIfAbsent(key, () => []).add(transaction);
    }

    return grouped.entries
        .expand((entry) {
          return [
            Padding(
              padding: const EdgeInsets.only(top: 15, bottom: 8),
              child: Text(
                _dateLabel(entry.key),
                style: const TextStyle(
                  color: Color(0xFF9BA9A6),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ...entry.value.map(
              (transaction) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _TransactionTile(
                  transaction: transaction,
                  category: store.categories.firstWhere(
                    (category) => category.id == transaction.categoryId,
                    orElse: () => Category(
                      id: transaction.categoryId,
                      name: 'Unknown category',
                      type: transaction.type,
                      colorValue: 0xFF83918D,
                    ),
                  ),
                  store: store,
                ),
              ),
            ),
          ];
        })
        .toList(growable: false);
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.store});

  final SpendWiseProvider store;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF245D50), Color(0xFF183D38)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MONTHLY BALANCE',
            style: TextStyle(
              color: Color(0xFFB7DFD1),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.25,
            ),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatTnd(store.currentMonthBalance),
              style: const TextStyle(
                fontSize: 31,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
          ),
          const SizedBox(height: 23),
          Row(
            children: [
              Expanded(
                child: _BalanceTotal(
                  label: 'Income',
                  amount: store.currentMonthIncome,
                  icon: Icons.south_west_rounded,
                ),
              ),
              Container(
                height: 36,
                width: 1,
                color: Colors.white.withValues(alpha: 0.16),
              ),
              Expanded(
                child: _BalanceTotal(
                  label: 'Expenses',
                  amount: store.currentMonthExpenses,
                  icon: Icons.north_east_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceTotal extends StatelessWidget {
  const _BalanceTotal({
    required this.label,
    required this.amount,
    required this.icon,
  });

  final String label;
  final int amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: const Color(0xFFB7DFD1)),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(color: Color(0xFFB7DFD1), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatTnd(amount),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.category,
    required this.spent,
    required this.budget,
  });

  final Category category;
  final int spent;
  final int? budget;

  @override
  Widget build(BuildContext context) {
    final progress = budget == null || budget == 0
        ? 0.0
        : (spent / budget!).clamp(0.0, 1.0);
    final color = Color(category.colorValue);

    return Container(
      width: 177,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2224),
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: Colors.white.withValues(alpha: 0.04)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _CategoryIcon(category: category, size: 33),
              const Spacer(),
              const Icon(
                Icons.more_horiz_rounded,
                color: Color(0xFF8F9D99),
                size: 20,
              ),
            ],
          ),
          const Spacer(),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            budget == null
                ? '${formatTnd(spent)} spent'
                : '${formatTnd(spent)} / ${formatTnd(budget!)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF9BA9A6), fontSize: 10),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              color: color,
              backgroundColor: Colors.white.withValues(alpha: 0.09),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category, this.size = 40});

  final Category category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        iconForCategory(category.iconKey),
        color: color,
        size: size * 0.52,
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),
        Text(
          trailing,
          style: const TextStyle(color: Color(0xFF8F9D99), fontSize: 11),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onTap,
      icon: Icon(icon, color: color, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF20292A),
        foregroundColor: const Color(0xFFF2F5F4),
        minimumSize: const Size.fromHeight(49),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.category,
    required this.store,
  });

  final ExpenseTransaction transaction;
  final Category category;
  final SpendWiseProvider store;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 4, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2224),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _CategoryIcon(category: category, size: 42),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.note.isEmpty ? category.name : transaction.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${category.name} · ${_timeLabel(transaction.occurredAt)}',
                  style: const TextStyle(
                    color: Color(0xFF8F9D99),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${isIncome ? '+' : '−'}${formatTnd(transaction.amountMillimes)}',
            style: TextStyle(
              color: isIncome
                  ? const Color(0xFF68D9B3)
                  : const Color(0xFFFFA0AA),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Transaction actions',
            icon: const Icon(Icons.more_vert_rounded, size: 19),
            onSelected: (action) async {
              if (action == 'edit') {
                await showTransactionEditor(
                  context,
                  store,
                  transaction: transaction,
                );
              } else {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Delete transaction?'),
                    content: const Text('This transaction will be removed.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true || !context.mounted) return;
                await _runAction(
                  context,
                  () => store.deleteTransaction(transaction.id!),
                );
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _HorizontalEmptyCard extends StatelessWidget {
  const _HorizontalEmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2224),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF9BA9A6), fontSize: 12),
      ),
    );
  }
}

class _TransactionEmptyState extends StatelessWidget {
  const _TransactionEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2224),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(Icons.receipt_long_rounded, color: Color(0xFF68D9B3), size: 30),
          SizedBox(height: 9),
          Text(
            'No transactions yet',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4),
          Text(
            'Add your first income or expense to get started.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF9BA9A6), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

Future<void> _runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not complete the action: $error')),
    );
  }
}

String _monthLabel(DateTime date) {
  const months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${months[date.month - 1]} ${date.year}';
}

String _dateLabel(DateTime date) {
  final today = DateTime.now();
  final day = DateTime(today.year, today.month, today.day);
  if (date == day) return 'TODAY';
  if (date == day.subtract(const Duration(days: 1))) return 'YESTERDAY';
  const weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  return '${weekdays[date.weekday - 1]} · ${date.day} ${_monthLabel(date).split(' ').first.toUpperCase()}';
}

String _timeLabel(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
