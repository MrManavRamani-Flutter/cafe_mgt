import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../state/cafe_store.dart';

class ExpensesScreen extends StatefulWidget {
  final CafeStore store;
  const ExpensesScreen({super.key, required this.store});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _titleFocus = FocusNode();
  final _amountFocus = FocusNode();
  String _selectedCategory = 'Raw Material (Milk/Veggies)';

  static const _presets = [
    ('Amul Milk', 'Raw Material (Milk/Veggies)'),
    ('Ice Cubes', 'Raw Material (Milk/Veggies)'),
    ('Bread / Buns / Veggies', 'Raw Material (Milk/Veggies)'),
    ('Earthen Kulhad', 'Packaging & Misc'),
    ('Gas / Electricity', 'Electricity / Gas / Wi-Fi'),
    ('Staff Tiffin / Advance', 'Staff Salary'),
  ];

  final List<String> _categories = const [
    'Raw Material (Milk/Veggies)',
    'Shop Rent',
    'Staff Salary',
    'Electricity / Gas / Wi-Fi',
    'Packaging & Misc',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _titleFocus.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _applyPreset(int idx) {
    if (idx < 0 || idx >= _presets.length) return;
    setState(() {
      _titleController.text = _presets[idx].$1;
      _selectedCategory = _presets[idx].$2;
    });
    _amountFocus.requestFocus();
  }

  void _addExpense() {
    final title = _titleController.text.trim();
    final amount = double.tryParse(_amountController.text.trim());
    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid title and amount')),
      );
      return;
    }
    widget.store.addExpense(
      title: title,
      category: _selectedCategory,
      amount: amount,
    );
    _titleController.clear();
    _amountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final totalExp = widget.store.totalExpenses(todayOnly: false);
    final todayExp = widget.store.totalExpenses(todayOnly: true);

    final shortcuts = <ShortcutActivator, VoidCallback>{
      const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
          _titleFocus.requestFocus(),
      const SingleActivator(LogicalKeyboardKey.keyN, meta: true): () =>
          _titleFocus.requestFocus(),
      const SingleActivator(LogicalKeyboardKey.enter, control: true):
          _addExpense,
      const SingleActivator(LogicalKeyboardKey.enter, meta: true): _addExpense,
      const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
          _applyPreset(0),
      const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
          _applyPreset(1),
      const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
          _applyPreset(2),
      const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
          _applyPreset(3),
      const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
          _applyPreset(4),
      const SingleActivator(LogicalKeyboardKey.digit6, alt: true): () =>
          _applyPreset(5),
    };

    return CallbackShortcuts(
      bindings: shortcuts,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
        Row(
          children: [
            Expanded(
              child: _summaryBox(
                  'Today Expenses', '₹${todayExp.toStringAsFixed(0)}'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryBox(
                  'Total Expenses', '₹${totalExp.toStringAsFixed(0)}'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 1,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Expense (Kharcho) • Alt+1..6 Presets',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(_presets.length, (i) {
                    return ActionChip(
                      label: Text('+ ${_presets[i].$1}',
                          style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _applyPreset(i),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleController,
                  focusNode: _titleFocus,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _amountFocus.requestFocus(),
                  decoration: const InputDecoration(
                    labelText:
                        'Expense Description (Ctrl+N) • Enter ➔ Amount',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: _categories
                            .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedCategory = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _amountController,
                        focusNode: _amountFocus,
                        keyboardType: TextInputType.number,
                        onSubmitted: (_) => _addExpense(),
                        decoration: const InputDecoration(
                          labelText: 'Amount (₹)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC65D3B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _addExpense,
                    icon: const Icon(Icons.add),
                    label: const Text('Save Expense (Ctrl+Enter)'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Expense History',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (widget.store.expenses.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text('No expenses recorded yet.',
                  style: TextStyle(color: Colors.grey)),
            ),
          )
        else
          ...widget.store.expenses.map((exp) {
            final dt = DateFormat('dd MMM, hh:mm a').format(exp.timestamp);
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFF6EFE6),
                  child: Icon(Icons.payments_outlined,
                      color: Color(0xFFC65D3B)),
                ),
                title: Text(exp.title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${exp.category} • $dt',
                    style: const TextStyle(fontSize: 12)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '-₹${exp.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                        fontSize: 15,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.grey, size: 20),
                      onPressed: () => widget.store.deleteExpense(exp.id),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    ),
    );
  }

  Widget _summaryBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6EFE6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0D2C3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFC65D3B),
            ),
          ),
        ],
      ),
    );
  }
}

