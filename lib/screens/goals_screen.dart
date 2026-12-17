import 'package:material_ui/material_ui.dart';

import '../models/savings_goal.dart';
import '../utils/formatters.dart';

class GoalsScreen extends StatelessWidget {
  final List<SavingsGoal> goals;

  final void Function(
    String name,
    double target,
    double saved,
    String? existingId,
  )
  onSave;

  final void Function(String id) onDelete;

  const GoalsScreen({
    super.key,
    required this.goals,
    required this.onSave,
    required this.onDelete,
  });

  Future<void> openForm(BuildContext context, [SavingsGoal? goal]) async {
    final result = await showDialog<_GoalFormData>(
      context: context,
      builder: (context) => _GoalDialog(goal: goal),
    );

    if (result == null || !context.mounted) return;

    onSave(result.name, result.target, result.saved, goal?.id);
  }

  Future<void> confirmDelete(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Izbriši cilj'),
        content: const Text('Ali res želiš izbrisati ta varčevalni cilj?'),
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 650),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Varčevalni cilji',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24104F),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Postavi si cilje in spremljaj napredek.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => openForm(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Dodaj varčevalni cilj'),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: goals.isEmpty
                    ? const Center(
                        child: Text('Zaenkrat še nimaš varčevalnih ciljev.'),
                      )
                    : ListView.builder(
                        itemCount: goals.length,
                        itemBuilder: (context, index) {
                          final goal = goals[index];

                          final progress = goal.targetAmount <= 0
                              ? 0.0
                              : (goal.savedAmount / goal.targetAmount)
                                    .clamp(0.0, 1.0)
                                    .toDouble();

                          final completed =
                              goal.savedAmount >= goal.targetAmount;

                          final remaining =
                              (goal.targetAmount - goal.savedAmount)
                                  .clamp(0.0, double.infinity)
                                  .toDouble();

                          final color = completed
                              ? Colors.green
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
                                      CircleAvatar(
                                        backgroundColor: color.withAlpha(25),
                                        child: Icon(
                                          completed
                                              ? Icons.check
                                              : Icons.flag_outlined,
                                          color: color,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          goal.name,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            openForm(context, goal);
                                          } else if (value == 'delete') {
                                            confirmDelete(context, goal.id);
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
                                  const SizedBox(height: 20),
                                  Text(
                                    '${Formatters.currency(goal.savedAmount)} / '
                                    '${Formatters.currency(goal.targetAmount)}',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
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
                                    'Doseženo: '
                                    '${(progress * 100).toStringAsFixed(0)} %',
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    completed
                                        ? 'Čestitke! Cilj je dosežen.'
                                        : 'Do cilja manjka še '
                                              '${Formatters.currency(remaining)}.',
                                  ),
                                  const SizedBox(height: 16),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: () => openForm(context, goal),
                                      icon: const Icon(Icons.savings_outlined),
                                      label: const Text('Posodobi prihranke'),
                                    ),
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

class _GoalFormData {
  final String name;
  final double target;
  final double saved;

  const _GoalFormData({
    required this.name,
    required this.target,
    required this.saved,
  });
}

class _GoalDialog extends StatefulWidget {
  final SavingsGoal? goal;

  const _GoalDialog({this.goal});

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.goal?.name ?? '');

    _targetController = TextEditingController(
      text: widget.goal?.targetAmount.toString() ?? '',
    );

    _savedController = TextEditingController(
      text: widget.goal?.savedAmount.toString() ?? '0',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  void save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      _GoalFormData(
        name: _nameController.text.trim(),
        target: double.parse(_targetController.text.replaceAll(',', '.')),
        saved: double.parse(_savedController.text.replaceAll(',', '.')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.goal == null ? 'Nov varčevalni cilj' : 'Uredi varčevalni cilj',
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Naziv cilja',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Vnesi naziv cilja.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _targetController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Ciljni znesek',
                    suffixText: '€',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );

                    if (amount == null || !amount.isFinite || amount <= 0) {
                      return 'Vnesi veljaven ciljni znesek.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _savedController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Privarčevani znesek',
                    suffixText: '€',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );

                    if (amount == null || !amount.isFinite || amount < 0) {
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
