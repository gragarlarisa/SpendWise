import 'package:material_ui/material_ui.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../utils/finance_calculator.dart';
import '../utils/formatters.dart';

class BudgetScreen extends StatelessWidget {
  final List<Budget> budgets;
  final List<FinanceCategory> categories;
  final List<FinanceTransaction> transactions;

  final void Function(String categoryId, double limit, String? existingId)
  onSave;

  final void Function(String id) onDelete;

  const BudgetScreen({
    super.key,
    required this.budgets,
    required this.categories,
    required this.transactions,
    required this.onSave,
    required this.onDelete,
  });

  String categoryName(String id) {
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return 'Kategorija';
  }

  Future<void> openForm(BuildContext context, [Budget? budget]) async {
    final now = DateTime.now();

    final availableCategories = categories.where((category) {
      if (category.type != 'odhodek') return false;

      return !budgets.any(
        (item) =>
            item.categoryId == category.id &&
            item.month == now.month &&
            item.year == now.year &&
            item.id != budget?.id,
      );
    }).toList();

    if (availableCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ni več razpoložljivih kategorij.')),
      );
      return;
    }

    final result = await showDialog<_BudgetFormData>(
      context: context,
      builder: (context) =>
          _BudgetDialog(categories: availableCategories, budget: budget),
    );

    if (result == null || !context.mounted) return;

    onSave(result.categoryId, result.limit, budget?.id);
  }

  Future<void> confirmDelete(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Izbriši proračun'),
        content: const Text('Ali res želiš izbrisati ta proračun?'),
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
    final now = DateTime.now();

    final monthlyBudgets = budgets
        .where((budget) => budget.month == now.month && budget.year == now.year)
        .toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mesečni proračun',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24104F),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Načrtuj in nadzoruj svojo porabo.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              Text(
                'Obdobje: ${now.month}/${now.year}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openForm(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Dodaj proračun'),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: monthlyBudgets.isEmpty
                    ? const Center(
                        child: Text('Za ta mesec še nimaš proračuna.'),
                      )
                    : ListView.builder(
                        itemCount: monthlyBudgets.length,
                        itemBuilder: (context, index) {
                          final budget = monthlyBudgets[index];

                          final spent = FinanceCalculator.categoryExpenses(
                            transactions,
                            budget.categoryId,
                            budget.month,
                            budget.year,
                          );

                          final remaining = budget.limit - spent;

                          final progress = budget.limit <= 0
                              ? 0.0
                              : (spent / budget.limit)
                                    .clamp(0.0, 1.0)
                                    .toDouble();

                          final exceeded = spent > budget.limit;
                          final warning = progress >= 0.8;

                          final color = exceeded
                              ? Colors.red
                              : warning
                              ? Colors.orange
                              : const Color(0xFF7135D9);

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 14),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          categoryName(budget.categoryId),
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            openForm(context, budget);
                                          } else if (value == 'delete') {
                                            confirmDelete(context, budget.id);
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
                                  const SizedBox(height: 12),
                                  Text(
                                    '${Formatters.currency(spent)} / '
                                    '${Formatters.currency(budget.limit)}',
                                  ),
                                  const SizedBox(height: 12),
                                  LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 12,
                                    color: color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Porabljeno: '
                                    '${(budget.limit > 0 ? spent / budget.limit * 100 : 0).toStringAsFixed(0)} %',
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Preostalo: '
                                    '${Formatters.currency(remaining)}',
                                  ),
                                  if (exceeded || warning) ...[
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.warning_amber, color: color),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            exceeded ? 'Proračun je presežen!' : 'Porabljenih je najmanj 80 % proračuna.',
                                            style: TextStyle(
                                              color: color,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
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

class _BudgetFormData {
  final String categoryId;
  final double limit;

  const _BudgetFormData({required this.categoryId, required this.limit});
}

class _BudgetDialog extends StatefulWidget {
  final List<FinanceCategory> categories;
  final Budget? budget;

  const _BudgetDialog({required this.categories, this.budget});

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _limitController;
  String? _categoryId;

  @override
  void initState() {
    super.initState();

    _limitController = TextEditingController(
      text: widget.budget?.limit.toString() ?? '',
    );

    _categoryId = widget.budget?.categoryId;

    if (!widget.categories.any((category) => category.id == _categoryId)) {
      _categoryId = widget.categories.isNotEmpty
          ? widget.categories.first.id
          : null;
    }
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) return;

    Navigator.pop(
      context,
      _BudgetFormData(
        categoryId: _categoryId!,
        limit: double.parse(_limitController.text.replaceAll(',', '.')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.budget == null ? 'Nov proračun' : 'Uredi proračun'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Kategorija',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.categories.map((category) {
                    return DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _categoryId = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Izberi kategorijo.' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _limitController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Mesečna omejitev',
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
