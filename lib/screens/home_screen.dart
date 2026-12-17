import 'package:material_ui/material_ui.dart';

import '../models/transaction.dart';
import '../models/budget.dart';
import '../utils/finance_calculator.dart';
import '../utils/formatters.dart';

class HomeScreen extends StatelessWidget {
  final List<FinanceTransaction> transactions;
  final List<Budget> budgets;

  const HomeScreen({
    super.key,
    required this.transactions,
    required this.budgets,
  });

  @override
  Widget build(BuildContext context) {
    final income = FinanceCalculator.totalIncome(transactions);
    final expenses = FinanceCalculator.totalExpenses(transactions);
    final balance = FinanceCalculator.balance(transactions);

    final now = DateTime.now();

    final monthlyBudgets = budgets
        .where((budget) => budget.month == now.month && budget.year == now.year)
        .toList();

    final budgetLimit = monthlyBudgets.fold<double>(
      0,
      (sum, budget) => sum + budget.limit,
    );

    final budgetSpent = monthlyBudgets.fold<double>(
      0,
      (sum, budget) =>
          sum +
          FinanceCalculator.categoryExpenses(
            transactions,
            budget.categoryId,
            now.month,
            now.year,
          ),
    );

    final progress = budgetLimit <= 0
        ? 0.0
        : (budgetSpent / budgetLimit).clamp(0.0, 1.0).toDouble();

    final recentTransactions = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dobrodošla! 👋',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24104F),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Prevzemi nadzor nad svojimi financami.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 24),

              // TRENUTNO STANJE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8950ED), Color(0xFF492096)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Trenutno stanje',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Formatters.currency(balance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Skupno stanje tvojih financ',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // PRIHODKI IN ODHODKI
              Row(
                children: [
                  Expanded(
                    child: _FinanceCard(
                      title: 'Prihodki',
                      amount: Formatters.currency(income),
                      icon: Icons.arrow_downward,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _FinanceCard(
                      title: 'Odhodki',
                      amount: Formatters.currency(expenses),
                      icon: Icons.arrow_upward,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // MESEČNI PRORAČUN
              const Text(
                'Mesečni proračun',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Poraba v načrtovanih kategorijah'),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(10),
                        color: budgetSpent > budgetLimit
                            ? Colors.red
                            : const Color(0xFF7135D9),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        budgetLimit == 0
                            ? 'Proračun še ni nastavljen.'
                            : '${Formatters.currency(budgetSpent)} / '
                                  '${Formatters.currency(budgetLimit)}',
                      ),
                      if (budgetLimit > 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Preostalo: ${Formatters.currency(budgetLimit - budgetSpent)}',
                        ),
                      ],
                      if (budgetLimit > 0 && budgetSpent > budgetLimit)
                        const Text(
                          'Proračun je presežen!',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ZADNJE TRANSAKCIJE
              const Text(
                'Zadnje transakcije',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (recentTransactions.isEmpty)
                const Card(
                  color: Colors.white,
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 40,
                            color: Color(0xFF7135D9),
                          ),
                          SizedBox(height: 12),
                          Text('Zaenkrat še nimaš transakcij.'),
                        ],
                      ),
                    ),
                  ),
                ),

              ...recentTransactions.take(5).map((transaction) {
                final color = transaction.isIncome ? Colors.green : Colors.red;

                return Card(
                  color: Colors.white,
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
                    title: Text(transaction.description),
                    subtitle: Text(Formatters.date(transaction.date)),
                    trailing: Text(
                      '${transaction.isIncome ? '+' : '-'}'
                      '${Formatters.currency(transaction.amount)}',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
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

class _FinanceCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const _FinanceCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withAlpha(25),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 12),
            Text(title),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                amount,
                style: TextStyle(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
