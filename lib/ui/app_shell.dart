import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction_type.dart';
import '../providers/spendwise_provider.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import 'transaction_editor.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  Future<void> _addTransaction(SpendWiseProvider store) async {
    final type = await showModalBottomSheet<TransactionType>(
      context: context,
      backgroundColor: const Color(0xFF1A2224),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'What would you like to add?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _AddChoice(
                      label: 'Expense',
                      icon: Icons.north_east_rounded,
                      color: const Color(0xFFFF879A),
                      onTap: () =>
                          Navigator.pop(context, TransactionType.expense),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AddChoice(
                      label: 'Income',
                      icon: Icons.south_west_rounded,
                      color: const Color(0xFF68D9B3),
                      onTap: () =>
                          Navigator.pop(context, TransactionType.income),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || type == null) return;
    await showTransactionEditor(context, store, type: type);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.read<SpendWiseProvider>();
    final pages = [
      HomeScreen(onAdd: () => _addTransaction(store)),
      const StatisticsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFF20292A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              _NavItem(
                label: 'Home',
                icon: Icons.home_rounded,
                selected: _selectedIndex == 0,
                onTap: () => setState(() => _selectedIndex = 0),
              ),
              _NavItem(
                label: 'Stats',
                icon: Icons.insert_chart_rounded,
                selected: _selectedIndex == 1,
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: FloatingActionButton(
                      heroTag: 'add-transaction',
                      elevation: 0,
                      onPressed: () => _addTransaction(store),
                      child: const Icon(Icons.add_rounded, size: 30),
                    ),
                  ),
                ),
              ),
              _NavItem(
                label: 'Settings',
                icon: Icons.tune_rounded,
                selected: _selectedIndex == 2,
                onTap: () => setState(() => _selectedIndex = 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF68D9B3) : const Color(0xFF9BA9A6);
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 21),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddChoice extends StatelessWidget {
  const _AddChoice({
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
      icon: Icon(icon, color: color),
      label: Text(label),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
