import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/models/transaction.dart';

void main() {
  late Map<String, dynamic> json;

  setUp(() {
    json = {
      'id': '1',
      'uporabnik_id': 'user1',
      'kategorija_id': 'placa',
      'znesek': 1500,
      'vrsta': 'prihodek',
      'opis': 'Plača',
      'datum': '2026-12-17',
    };
  });

  group('FinanceTransaction', () {
    test('UT21 - Pretvorba JSON v objekt', () {
      final transaction = FinanceTransaction.fromJson(json);

      expect(transaction.id, '1');
      expect(transaction.userId, 'user1');
      expect(transaction.categoryId, 'placa');
      expect(transaction.amount, 1500.0);
      expect(transaction.type, 'prihodek');
      expect(transaction.description, 'Plača');
      expect(transaction.date, DateTime(2026, 12, 17));
    });

    test('UT22 - Pretvorba objekta v JSON', () {
      final transaction = FinanceTransaction.fromJson(json);
      final result = transaction.toJson();

      expect(result, {
        'id': '1',
        'uporabnik_id': 'user1',
        'kategorija_id': 'placa',
        'znesek': 1500.0,
        'vrsta': 'prihodek',
        'opis': 'Plača',
        'datum': '2026-12-17',
      });
    });

    test('UT23 - Prepoznavanje prihodka', () {
      final transaction = FinanceTransaction.fromJson(json);

      expect(transaction.isIncome, isTrue);
      expect(transaction.isExpense, isFalse);
    });

    test('UT24 - Prepoznavanje odhodka', () {
      json['vrsta'] = 'odhodek';

      final transaction = FinanceTransaction.fromJson(json);

      expect(transaction.isIncome, isFalse);
      expect(transaction.isExpense, isTrue);
    });

    test('UT25 - Manjkajoči opis transakcije', () {
      json.remove('opis');

      final transaction = FinanceTransaction.fromJson(json);

      expect(transaction.description, '');
    });

    test('UT26 - Pretvorba decimalnega zneska', () {
      json['znesek'] = 19.95;

      final transaction = FinanceTransaction.fromJson(json);

      expect(transaction.amount, 19.95);
    });

    test('UT27 - Pretvorba celoštevilskega zneska', () {
      json['znesek'] = 50;

      final transaction = FinanceTransaction.fromJson(json);

      expect(transaction.amount, 50.0);
      expect(transaction.amount, isA<double>());
    });
  });
}
