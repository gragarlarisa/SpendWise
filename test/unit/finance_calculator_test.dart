import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/transaction.dart';
import 'package:spendwise/utils/finance_calculator.dart';

void main() {
  late List<FinanceTransaction> transactions;

  setUp(() {
    transactions = [
      FinanceTransaction(
        id: '1',
        userId: 'user1',
        categoryId: 'placa',
        amount: 1500,
        type: 'prihodek',
        description: 'Plača',
        date: DateTime(2026, 12, 17),
      ),
      FinanceTransaction(
        id: '2',
        userId: 'user1',
        categoryId: 'stipendija',
        amount: 190,
        type: 'prihodek',
        description: 'Štipendija',
        date: DateTime(2026, 12, 17),
      ),
      FinanceTransaction(
        id: '3',
        userId: 'user1',
        categoryId: 'hrana',
        amount: 50,
        type: 'odhodek',
        description: 'Nakup živil',
        date: DateTime(2026, 12, 17),
      ),
      FinanceTransaction(
        id: '4',
        userId: 'user1',
        categoryId: 'placa',
        amount: 1500,
        type: 'prihodek',
        description: 'Novembrska plača',
        date: DateTime(2026, 11, 17),
      ),
      FinanceTransaction(
        id: '5',
        userId: 'user1',
        categoryId: 'prevoz',
        amount: 30,
        type: 'odhodek',
        description: 'Gorivo',
        date: DateTime(2026, 12, 10),
      ),
      FinanceTransaction(
        id: '6',
        userId: 'user1',
        categoryId: 'hrana',
        amount: 20,
        type: 'odhodek',
        description: 'Novembrski nakup',
        date: DateTime(2026, 11, 10),
      ),
    ];
  });

  group('FinanceCalculator', () {
    test('UT01 - Izračun skupnih prihodkov', () {
      expect(FinanceCalculator.totalIncome(transactions), 3190.0);
    });

    test('UT02 - Izračun skupnih odhodkov', () {
      expect(FinanceCalculator.totalExpenses(transactions), 100.0);
    });

    test('UT03 - Izračun trenutnega stanja', () {
      expect(FinanceCalculator.balance(transactions), 3090.0);
    });

    test('UT04 - Filtriranje transakcij po mesecu', () {
      final result = FinanceCalculator.monthlyTransactions(
        transactions,
        12,
        2026,
      );

      expect(result.length, 4);
      expect(
        result.map((transaction) => transaction.id),
        unorderedEquals(['1', '2', '3', '5']),
      );
    });

    test('UT05 - Izračun porabe kategorije Hrana', () {
      expect(
        FinanceCalculator.categoryExpenses(transactions, 'hrana', 12, 2026),
        50.0,
      );
    });

    test('UT06 - Prazen seznam transakcij', () {
      expect(FinanceCalculator.totalIncome([]), 0.0);
      expect(FinanceCalculator.totalExpenses([]), 0.0);
      expect(FinanceCalculator.balance([]), 0.0);
    });

    test('UT07 - Mesec brez transakcij', () {
      expect(
        FinanceCalculator.monthlyTransactions(transactions, 1, 2026),
        isEmpty,
      );
    });

    test('UT08 - Kategorija brez odhodkov', () {
      expect(
        FinanceCalculator.categoryExpenses(transactions, 'zabava', 12, 2026),
        0.0,
      );
    });

    test('UT09 - Negativno finančno stanje', () {
      final expenses = transactions
          .where((transaction) => transaction.isExpense)
          .toList();

      expect(FinanceCalculator.balance(expenses), -100.0);
    });

    test('UT10 - Filtriranje po napačnem letu', () {
      expect(
        FinanceCalculator.monthlyTransactions(transactions, 12, 2025),
        isEmpty,
      );
    });

    test('UT11 - Prihodki se ne štejejo med odhodke', () {
      expect(
        FinanceCalculator.categoryExpenses(transactions, 'placa', 12, 2026),
        0.0,
      );
    });

    test('UT12 - Izračun mesečnega finančnega stanja', () {
      final monthly = FinanceCalculator.monthlyTransactions(
        transactions,
        12,
        2026,
      );

      expect(FinanceCalculator.totalIncome(monthly), 1690.0);
      expect(FinanceCalculator.totalExpenses(monthly), 80.0);
      expect(FinanceCalculator.balance(monthly), 1610.0);
    });
  });
}
