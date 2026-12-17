import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../models/category.dart';
import '../utils/finance_calculator.dart';
import '../utils/formatters.dart';

class StatisticsScreen extends StatefulWidget {
  final List<FinanceTransaction> transactions;
  final List<FinanceCategory> categories;

  const StatisticsScreen({
    super.key,
    required this.transactions,
    required this.categories,
  });

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  DateTime selectedMonth = DateTime.now();

  void changeMonth(int offset) {
    setState(() {
      selectedMonth = DateTime(
        selectedMonth.year,
        selectedMonth.month + offset,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final monthlyTransactions = FinanceCalculator.monthlyTransactions(
      widget.transactions,
      selectedMonth.month,
      selectedMonth.year,
    );

    final income = FinanceCalculator.totalIncome(monthlyTransactions);

    final expenses = FinanceCalculator.totalExpenses(monthlyTransactions);

    final maximum = income > expenses ? income : expenses;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistika',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24104F),
                ),
              ),
              const SizedBox(height: 6),
              const Text('Analiziraj svoje finančne navade.'),
              const SizedBox(height: 20),
              Card(
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => changeMonth(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(
                      '${selectedMonth.month}/${selectedMonth.year}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    IconButton(
                      onPressed: () => changeMonth(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Prihodki in odhodki',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _StatisticBar(
                        title: 'Prihodki',
                        amount: income,
                        maximum: maximum,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 20),
                      _StatisticBar(
                        title: 'Odhodki',
                        amount: expenses,
                        maximum: maximum,
                        color: Colors.red,
                      ),
                      const Divider(height: 32),
                      Text(
                        'Razlika: ${Formatters.currency(income - expenses)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Poraba po kategorijah',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (expenses == 0)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('V tem obdobju še ni odhodkov.'),
                  ),
                ),
              ...widget.categories
                  .where((category) => category.type == 'odhodek')
                  .map((category) {
                    final spent = FinanceCalculator.categoryExpenses(
                      widget.transactions,
                      category.id,
                      selectedMonth.month,
                      selectedMonth.year,
                    );

                    if (spent == 0) {
                      return const SizedBox.shrink();
                    }

                    return Card(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: _StatisticBar(
                          title: category.name,
                          amount: spent,
                          maximum: expenses,
                          color: const Color(0xFF7135D9),
                        ),
                      ),
                    );
                  }),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatisticBar extends StatelessWidget {
  final String title;
  final double amount;
  final double maximum;
  final Color color;

  const _StatisticBar({
    required this.title,
    required this.amount,
    required this.maximum,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maximum <= 0
        ? 0.0
        : (amount / maximum).clamp(0.0, 1.0).toDouble();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title),
            Text(
              Formatters.currency(amount),
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: progress,
          color: color,
          minHeight: 14,
          borderRadius: BorderRadius.circular(10),
        ),
      ],
    );
  }
}
