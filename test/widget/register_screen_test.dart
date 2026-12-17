import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/screens/register_screen.dart';

void main() {
  Future<void> openScreen(
    WidgetTester tester, {
    Future<void> Function(String, String)? onRegister,
    VoidCallback? onBack,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          onRegister: onRegister ?? (email, password) async {},
          onBack: onBack ?? () {},
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> fillForm(
    WidgetTester tester,
    String email,
    String password,
    String confirmation,
  ) async {
    await tester.enterText(find.byType(TextFormField).at(0), email);

    await tester.enterText(find.byType(TextFormField).at(1), password);

    await tester.enterText(find.byType(TextFormField).at(2), confirmation);
  }

  testWidgets('WT06 - Prikaz registracijskega zaslona', (tester) async {
    await openScreen(tester);

    expect(find.text('Ustvari račun'), findsOneWidget);
    expect(find.text('E-poštni naslov'), findsOneWidget);
    expect(find.text('Geslo'), findsOneWidget);
    expect(find.text('Ponovi geslo'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('WT07 - Prekratko geslo', (tester) async {
    bool registerCalled = false;

    await openScreen(
      tester,
      onRegister: (email, password) async {
        registerCalled = true;
      },
    );

    await fillForm(tester, 'test@example.com', '123', '123');

    await tester.tap(find.text('Registracija'));
    await tester.pumpAndSettle();

    expect(find.text('Geslo naj vsebuje vsaj 8 znakov.'), findsOneWidget);

    expect(registerCalled, isFalse);
  });

  testWidgets('WT08 - Gesli se ne ujemata', (tester) async {
    bool registerCalled = false;

    await openScreen(
      tester,
      onRegister: (email, password) async {
        registerCalled = true;
      },
    );

    await fillForm(tester, 'test@example.com', 'Test12345', 'Drugogeslo123');

    await tester.tap(find.text('Registracija'));
    await tester.pumpAndSettle();

    expect(find.text('Gesli se ne ujemata.'), findsOneWidget);

    expect(registerCalled, isFalse);
  });

  testWidgets('WT09 - Veljavni registracijski podatki', (tester) async {
    String? receivedEmail;
    String? receivedPassword;

    await openScreen(
      tester,
      onRegister: (email, password) async {
        receivedEmail = email;
        receivedPassword = password;
      },
    );

    await fillForm(tester, 'test@example.com', 'Test12345', 'Test12345');

    await tester.tap(find.text('Registracija'));
    await tester.pumpAndSettle();

    expect(receivedEmail, 'test@example.com');
    expect(receivedPassword, 'Test12345');
  });

  testWidgets('WT10 - Vrnitev na prijavni zaslon', (tester) async {
    bool backCalled = false;

    await openScreen(
      tester,
      onBack: () {
        backCalled = true;
      },
    );

    await tester.tap(find.text('Nazaj na prijavo'));
    await tester.pumpAndSettle();

    expect(backCalled, isTrue);
  });
}
