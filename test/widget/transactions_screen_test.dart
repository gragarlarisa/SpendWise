import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:spendwise/models/category.dart';
import 'package:spendwise/models/transaction.dart';
import 'package:spendwise/screens/transactions_screen.dart';

void main() {
  late List<FinanceTransaction> transactions;
  late List<FinanceCategory> categories;

  setUp(() {
    categories = const [
      FinanceCategory(id: 'hrana', name: 'Hrana', type: 'odhodek'),
      FinanceCategory(id: 'placa', name: 'Plača', type: 'prihodek'),
    ];

    transactions = [
      FinanceTransaction(
        id: '1',
        userId: 'user1',
        categoryId: 'placa',
        amount: 1500,
        type: 'prihodek',
        description: 'Mesečna plača',
        date: DateTime(2026, 12, 17),
      ),
      FinanceTransaction(
        id: '2',
        userId: 'user1',
        categoryId: 'hrana',
        amount: 50,
        type: 'odhodek',
        description: 'Nakup živil',
        date: DateTime(2026, 12, 16),
      ),
    ];
  });

  Future<void> openScreen(
    WidgetTester tester, {
    List<FinanceTransaction>? items,
    void Function(String, double, String, String, DateTime, String?)? onSave,
    void Function(String)? onDelete,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionsScreen(
            transactions: items ?? transactions,
            categories: categories,
            onSave:
                onSave ?? (description, amount, type, categoryId, date, id) {},
            onDelete: onDelete ?? (id) {},
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> openForm(WidgetTester tester) async {
    await tester.tap(find.text('Dodaj transakcijo'));
    await tester.pumpAndSettle();
  }

  testWidgets('WT11 - Prikaz seznama transakcij', (tester) async {
    await openScreen(tester);

    expect(find.text('Transakcije'), findsOneWidget);
    expect(find.text('Mesečna plača'), findsOneWidget);
    expect(find.text('Nakup živil'), findsOneWidget);
    expect(find.text('+1500,00 €'), findsOneWidget);
    expect(find.text('-50,00 €'), findsOneWidget);
  });

  testWidgets('WT12 - Prazen seznam transakcij', (tester) async {
    await openScreen(tester, items: []);

    expect(find.text('Zaenkrat še nimaš transakcij.'), findsOneWidget);
  });

  testWidgets('WT13 - Odpiranje obrazca za transakcijo', (tester) async {
    await openScreen(tester);
    await openForm(tester);

    expect(find.text('Nova transakcija'), findsOneWidget);
    expect(find.text('Opis transakcije'), findsOneWidget);
    expect(find.text('Znesek'), findsOneWidget);
    expect(find.text('Kategorija'), findsOneWidget);
    expect(find.text('Shrani'), findsOneWidget);
  });

  testWidgets('WT14 - Negativen znesek transakcije', (tester) async {
    bool saveCalled = false;

    await openScreen(
      tester,
      onSave: (description, amount, type, categoryId, date, id) {
        saveCalled = true;
      },
    );

    await openForm(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Testni odhodek');

    await tester.enterText(find.byType(TextFormField).at(1), '-50');

    await tester.tap(find.text('Shrani'));
    await tester.pumpAndSettle();

    expect(find.text('Vnesi veljaven znesek.'), findsOneWidget);

    expect(saveCalled, isFalse);
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('WT15 - Shranjevanje veljavne transakcije', (tester) async {
    String? receivedDescription;
    double? receivedAmount;
    String? receivedType;
    String? receivedCategory;
    DateTime? receivedDate;
    String? receivedId;

    int saveCalls = 0;

    await openScreen(
      tester,
      onSave: (description, amount, type, categoryId, date, id) {
        saveCalls++;
        receivedDescription = description;
        receivedAmount = amount;
        receivedType = type;
        receivedCategory = categoryId;
        receivedDate = date;
        receivedId = id;
      },
    );

    await openForm(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'Testni nakup');

    await tester.enterText(find.byType(TextFormField).at(1), '25,50');

    await tester.tap(find.text('Shrani'));
    await tester.pumpAndSettle();

    expect(saveCalls, 1);
    expect(receivedDescription, 'Testni nakup');
    expect(receivedAmount, 25.50);
    expect(receivedType, 'odhodek');
    expect(receivedCategory, 'hrana');
    expect(receivedDate, isNotNull);
    expect(receivedId, isNull);

    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
