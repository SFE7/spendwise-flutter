import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/transaction_type.dart';
import '../providers/spendwise_provider.dart';
import 'category_icons.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SpendWiseProvider>(
      builder: (context, store, _) {
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 23, 20, 22),
            children: [
              const Text(
                'Settings',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              const Text(
                'Your tracker, just for you.',
                style: TextStyle(color: Color(0xFF9BA9A6), fontSize: 13),
              ),
              const SizedBox(height: 23),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2224),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.offline_bolt_rounded, color: Color(0xFF68D9B3)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Private & offline',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Your information stays on this device.',
                            style: TextStyle(
                              color: Color(0xFF9BA9A6),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.check_circle_rounded, color: Color(0xFF68D9B3)),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Categories',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () => _showCategoryEditor(context, store),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _CategoryGroup(
                title: 'INCOME',
                categories: store.incomeCategories,
                store: store,
              ),
              const SizedBox(height: 21),
              _CategoryGroup(
                title: 'EXPENSES',
                categories: store.expenseCategories,
                store: store,
              ),
              const SizedBox(height: 26),
              const Center(
                child: Text(
                  'SpendWise · TND · 3 decimal places',
                  style: TextStyle(color: Color(0xFF74817E), fontSize: 11),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CategoryGroup extends StatelessWidget {
  const _CategoryGroup({
    required this.title,
    required this.categories,
    required this.store,
  });

  final String title;
  final List<Category> categories;
  final SpendWiseProvider store;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF8F9D99),
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.15,
          ),
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Text(
              'No categories yet.',
              style: TextStyle(color: Color(0xFF9BA9A6), fontSize: 12),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A2224),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                for (var index = 0; index < categories.length; index++) ...[
                  _CategoryRow(category: categories[index], store: store),
                  if (index != categories.length - 1)
                    Divider(
                      height: 1,
                      indent: 64,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.store});

  final Category category;
  final SpendWiseProvider store;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.colorValue);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 9, 5, 9),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              iconForCategory(category.iconKey),
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              category.name,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Edit ${category.name}',
            onPressed: () =>
                _showCategoryEditor(context, store, category: category),
            icon: const Icon(Icons.edit_rounded, size: 17),
            color: const Color(0xFF9BA9A6),
          ),
          IconButton(
            tooltip: 'Delete ${category.name}',
            onPressed: () => _deleteCategory(context, store, category),
            icon: const Icon(Icons.delete_outline_rounded, size: 19),
            color: const Color(0xFFFF879A),
          ),
        ],
      ),
    );
  }
}

Future<void> _deleteCategory(
  BuildContext context,
  SpendWiseProvider store,
  Category category,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete category?'),
      content: Text('Delete “${category.name}”? This cannot be undone.'),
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

  try {
    await store.deleteCategory(category.id!);
  } on CategoryInUseException {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '“${category.name}” can’t be deleted because it’s used by a '
          'transaction or monthly budget.',
        ),
      ),
    );
  } catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not delete category: $error')),
    );
  }
}

Future<void> _showCategoryEditor(
  BuildContext context,
  SpendWiseProvider store, {
  Category? category,
}) async {
  await showDialog<void>(
    context: context,
    builder: (_) => _CategoryEditorDialog(store: store, category: category),
  );
}

class _CategoryEditorDialog extends StatefulWidget {
  const _CategoryEditorDialog({required this.store, this.category});

  final SpendWiseProvider store;
  final Category? category;

  @override
  State<_CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<_CategoryEditorDialog> {
  static const _colors = [
    0xFFFFB46A,
    0xFF83A9FF,
    0xFFC5A2FF,
    0xFFFF879A,
    0xFF76D7C4,
    0xFFFFD166,
    0xFF72D7B3,
    0xFF72C8D7,
  ];
  static const _iconKeys = [
    'category',
    'work',
    'income',
    'food',
    'transport',
    'home',
    'health',
    'shopping',
    'leisure',
    'coffee',
    'education',
    'travel',
    'utilities',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late TransactionType _type;
  late int _colorValue;
  late String _iconKey;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.name ?? '');
    _type = category?.type ?? TransactionType.expense;
    _colorValue = category?.colorValue ?? _colors.first;
    _iconKey = category?.iconKey ?? 'category';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Add category' : 'Edit category'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a category name.'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TransactionType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(
                    value: TransactionType.expense,
                    child: Text('Expense'),
                  ),
                  DropdownMenuItem(
                    value: TransactionType.income,
                    child: Text('Income'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _type = value);
                },
              ),
              const SizedBox(height: 16),
              const Text(
                'ICON',
                style: TextStyle(
                  color: Color(0xFF9BA9A6),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  for (final key in _iconKeys)
                    _ChoiceIcon(
                      iconKey: key,
                      selected: key == _iconKey,
                      color: Color(_colorValue),
                      onTap: () => setState(() => _iconKey = key),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'COLOR',
                style: TextStyle(
                  color: Color(0xFF9BA9A6),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 9),
              Wrap(
                spacing: 10,
                children: [
                  for (final color in _colors)
                    InkWell(
                      onTap: () => setState(() => _colorValue = color),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                          border: color == _colorValue
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                        ),
                        child: color == _colorValue
                            ? const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: Colors.black,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.store.saveCategory(
        Category(
          id: widget.category?.id,
          name: _nameController.text.trim(),
          type: _type,
          colorValue: _colorValue,
          iconKey: _iconKey,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not save this category: $error';
        _saving = false;
      });
    }
  }
}

class _ChoiceIcon extends StatelessWidget {
  const _ChoiceIcon({
    required this.iconKey,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String iconKey;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 37,
        height: 37,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : const Color(0xFF20292A),
          borderRadius: BorderRadius.circular(12),
          border: selected ? Border.all(color: color) : null,
        ),
        child: Icon(
          iconForCategory(iconKey),
          size: 19,
          color: selected ? color : const Color(0xFF9BA9A6),
        ),
      ),
    );
  }
}
