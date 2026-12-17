import '../models/transaction.dart';

class FinanceCalculator {
  static double totalIncome(List<FinanceTransaction> transactions) {
    return transactions
        .where((transaction) => transaction.isIncome)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);
  }

  static double totalExpenses(List<FinanceTransaction> transactions) {
    return transactions
        .where((transaction) => transaction.isExpense)
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);
  }

  static double balance(List<FinanceTransaction> transactions) {
    return totalIncome(transactions) - totalExpenses(transactions);
  }

  static List<FinanceTransaction> monthlyTransactions(
    List<FinanceTransaction> transactions,
    int month,
    int year,
  ) {
    return transactions.where((transaction) {
      return transaction.date.month == month && transaction.date.year == year;
    }).toList();
  }

  static double categoryExpenses(
    List<FinanceTransaction> transactions,
    String categoryId,
    int month,
    int year,
  ) {
    return transactions
        .where(
          (transaction) =>
              transaction.isExpense &&
              transaction.categoryId == categoryId &&
              transaction.date.month == month &&
              transaction.date.year == year,
        )
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);
  }
}
