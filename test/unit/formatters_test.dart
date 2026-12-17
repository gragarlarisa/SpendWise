import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/utils/formatters.dart';

void main() {
  group('Formatiranje denarnih zneskov', () {
    test('UT13 - Formatiranje pozitivnega zneska', () {
      expect(Formatters.currency(1500), '1500,00 €');
    });

    test('UT14 - Formatiranje decimalnega zneska', () {
      expect(Formatters.currency(19.95), '19,95 €');
    });

    test('UT15 - Formatiranje ničelnega zneska', () {
      expect(Formatters.currency(0), '0,00 €');
    });

    test('UT16 - Formatiranje negativnega zneska', () {
      expect(Formatters.currency(-50), '-50,00 €');
    });

    test('UT17 - Zaokroževanje decimalnega zneska', () {
      expect(Formatters.currency(12.346), '12,35 €');
    });
  });

  group('Formatiranje datumov', () {
    test('UT18 - Formatiranje običajnega datuma', () {
      expect(Formatters.date(DateTime(2026, 12, 17)), '17.12.2026');
    });

    test('UT19 - Dodajanje vodilnih ničel', () {
      expect(Formatters.date(DateTime(2026, 1, 5)), '05.01.2026');
    });

    test('UT20 - Formatiranje prestopnega dne', () {
      expect(Formatters.date(DateTime(2028, 2, 29)), '29.02.2028');
    });
  });
}
