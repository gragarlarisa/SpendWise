import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../models/category.dart';
import '../utils/formatters.dart';

class TransactionsScreen extends StatelessWidget {
  final List<FinanceTransaction> transactions;
  final List<FinanceCategory> categories;

  final void Function(
    String description,
    double amount,
    String type,
    String categoryId,
    DateTime date,
    String? existingId,
  )
  onSave;

  final void Function(String id) onDelete;

  const TransactionsScreen({
    super.key,
    required this.transactions,
    required this.categories,
    required this.onSave,
    required this.onDelete,
  });

  String categoryName(String id) {
    for (final category in categories) {
      if (category.id == id) return category.name;
    }

    return 'Drugo';
  }

  Future<void> openForm(
    BuildContext context, [
    FinanceTransaction? transaction,
  ]) async {
    final result = await showDialog<_TransactionFormData>(
      context: context,
      builder: (context) =>
          _TransactionDialog(categories: categories, transaction: transaction),
    );

    if (result == null || !context.mounted) return;

    onSave(
      result.description,
      result.amount,
      result.type,
      result.categoryId,
      result.date,
      transaction?.id,
    );
  }

  Future<void> confirmDelete(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Izbriši transakcijo'),
        content: const Text('Ali res želiš izbrisati to transakcijo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Prekliči'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Izbriši'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      onDelete(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedTransactions = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Transakcije',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24104F),
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Spremljaj svoje prihodke in odhodke.',
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openForm(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Dodaj transakcijo'),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: sortedTransactions.isEmpty
                    ? const Center(child: Text('Zaenkrat še nimaš transakcij.'))
                    : ListView.builder(
                        itemCount: sortedTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = sortedTransactions[index];

                          final color = transaction.isIncome
                              ? Colors.green
                              : Colors.red;

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: color.withAlpha(25),
                                child: Icon(
                                  transaction.isIncome
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color: color,
                                ),
                              ),
                              title: Text(
                                transaction.description,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${categoryName(transaction.categoryId)}'
                                '\n${Formatters.date(transaction.date)}',
                              ),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${transaction.isIncome ? '+' : '-'}'
                                    '${Formatters.currency(transaction.amount)}',
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        openForm(context, transaction);
                                      } else if (value == 'delete') {
                                        confirmDelete(context, transaction.id);
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Uredi'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Izbriši'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// PODATKI OBRAZCA
// ==========================================

class _TransactionFormData {
  final String description;
  final double amount;
  final String type;
  final String categoryId;
  final DateTime date;

  const _TransactionFormData({
    required this.description,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
  });
}

// ==========================================
// POGOVORNO OKNO ZA TRANSAKCIJO
// ==========================================

class _TransactionDialog extends StatefulWidget {
  final List<FinanceCategory> categories;
  final FinanceTransaction? transaction;

  const _TransactionDialog({required this.categories, this.transaction});

  @override
  State<_TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<_TransactionDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;

  late String _type;
  String? _categoryId;
  late DateTime _date;

  List<FinanceCategory> get availableCategories {
    return widget.categories
        .where((category) => category.type == _type)
        .toList();
  }

  @override
  void initState() {
    super.initState();

    _descriptionController = TextEditingController(
      text: widget.transaction?.description ?? '',
    );

    _amountController = TextEditingController(
      text: widget.transaction?.amount.toString() ?? '',
    );

    _type = widget.transaction?.type ?? 'odhodek';
    _categoryId = widget.transaction?.categoryId;
    _date = widget.transaction?.date ?? DateTime.now();

    selectValidCategory();
  }

  void selectValidCategory() {
    if (!availableCategories.any((category) => category.id == _categoryId)) {
      _categoryId = availableCategories.isNotEmpty
          ? availableCategories.first.id
          : null;
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();

    super.dispose();
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) return;

    final result = _TransactionFormData(
      description: _descriptionController.text.trim(),
      amount: double.parse(_amountController.text.replaceAll(',', '.')),
      type: _type,
      categoryId: _categoryId!,
      date: _date,
    );

    Navigator.pop(context, result);
  }

  Future<void> selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected != null && mounted) {
      setState(() {
        _date = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.transaction == null ? 'Nova transakcija' : 'Uredi transakcijo',
      ),

      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'prihodek', label: Text('Prihodek')),
                    ButtonSegment(value: 'odhodek', label: Text('Odhodek')),
                  ],
                  selected: {_type},
                  onSelectionChanged: (value) {
                    setState(() {
                      _type = value.first;
                      _categoryId = null;
                      selectValidCategory();
                    });
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Opis transakcije',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vnesi opis.';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Znesek',
                    suffixText: '€',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );

                    if (amount == null || !amount.isFinite || amount <= 0) {
                      return 'Vnesi veljaven znesek.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  key: ValueKey(_type),
                  initialValue: _categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Kategorija',
                    border: OutlineInputBorder(),
                  ),
                  items: availableCategories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _categoryId = value;
                    });
                  },
                  validator: (value) {
                    return value == null ? 'Izberi kategorijo.' : null;
                  },
                ),

                const SizedBox(height: 16),

                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today),
                  label: Text(Formatters.date(_date)),
                  onPressed: selectDate,
                ),
              ],
            ),
          ),
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Prekliči'),
        ),
        FilledButton(onPressed: save, child: const Text('Shrani')),
      ],
    );
  }
}
