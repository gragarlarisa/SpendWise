import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendwise/screens/login_screen.dart';

void main() {
  Future<void> openScreen(
    WidgetTester tester, {
    Future<void> Function(String, String)? onLogin,
    VoidCallback? onRegister,
  }) async {
    await tester.binding.setSurfaceSize(const Size(1000, 1000));

    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onLogin: onLogin ?? (email, password) async {},
          onRegister: onRegister ?? () {},
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets('WT01 - Prikaz prijavnega zaslona', (tester) async {
    await openScreen(tester);

    expect(find.text('SpendWise'), findsOneWidget);
    expect(find.text('Dobrodošla nazaj!'), findsOneWidget);
    expect(find.text('E-poštni naslov'), findsOneWidget);
    expect(find.text('Geslo'), findsOneWidget);
    expect(find.text('Prijava'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('WT02 - Prazni prijavni podatki', (tester) async {
    bool loginCalled = false;

    await openScreen(
      tester,
      onLogin: (email, password) async {
        loginCalled = true;
      },
    );

    await tester.tap(find.text('Prijava'));
    await tester.pumpAndSettle();

    expect(find.text('Vnesi veljaven e-poštni naslov.'), findsOneWidget);

    expect(find.text('Vnesi geslo.'), findsOneWidget);
    expect(loginCalled, isFalse);
  });

  testWidgets('WT03 - Neveljaven e-poštni naslov', (tester) async {
    await openScreen(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'neveljaven-email',
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'Test12345');

    await tester.tap(find.text('Prijava'));
    await tester.pumpAndSettle();

    expect(find.text('Vnesi veljaven e-poštni naslov.'), findsOneWidget);
  });

  testWidgets('WT04 - Veljavni prijavni podatki', (tester) async {
    String? receivedEmail;
    String? receivedPassword;

    await openScreen(
      tester,
      onLogin: (email, password) async {
        receivedEmail = email;
        receivedPassword = password;
      },
    );

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'test@example.com',
    );

    await tester.enterText(find.byType(TextFormField).at(1), 'Test12345');

    await tester.tap(find.text('Prijava'));
    await tester.pumpAndSettle();

    expect(receivedEmail, 'test@example.com');
    expect(receivedPassword, 'Test12345');
  });

  testWidgets('WT05 - Prehod na registracijo', (tester) async {
    bool registerCalled = false;

    await openScreen(
      tester,
      onRegister: () {
        registerCalled = true;
      },
    );

    await tester.tap(find.text('Registriraj se'));
    await tester.pumpAndSettle();

    expect(registerCalled, isTrue);
  });
}
