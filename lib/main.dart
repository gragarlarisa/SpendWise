import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/supabase_config.dart';
import 'services/auth_service.dart';
import 'services/finance_service.dart';

import 'models/transaction.dart';
import 'models/category.dart';
import 'models/budget.dart';
import 'models/savings_goal.dart';

import 'screens/home_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/budget_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

import 'utils/finance_calculator.dart';
import 'utils/formatters.dart';

// ==========================================
// ZAGON APLIKACIJE
// ==========================================

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );

  runApp(const SpendWiseApp());
}

// ==========================================
// GLAVNA APLIKACIJA
// ==========================================

class SpendWiseApp extends StatelessWidget {
  const SpendWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpendWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7135D9)),
        scaffoldBackgroundColor: const Color(0xFFF7F3FF),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F3FF),
          foregroundColor: Color(0xFF24104F),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ==========================================
// PREVERJANJE PRIJAVE
// ==========================================

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _authService = AuthService();

  late final StreamSubscription<AuthState> _subscription;

  bool _showRegister = false;

  @override
  void initState() {
    super.initState();

    _subscription = _authService.authStateChanges.listen(
      (event) {
        if (mounted) {
          setState(() {
            if (_authService.isLoggedIn) {
              _showRegister = false;
            }
          });
        }
      },
      onError: (Object error) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Napaka pri preverjanju prijave.')),
        );
      },
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  Future<void> login(String email, String password) async {
    await _authService.signIn(email, password);
  }

  Future<void> register(String email, String password) async {
    final response = await _authService.signUp(email, password);

    if (!mounted) return;

    if (response.session == null) {
      setState(() {
        _showRegister = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preveri e-pošto in potrdi registracijo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_authService.isLoggedIn) {
      return MainScreen(key: ValueKey(_authService.currentUser?.id));
    }

    if (_showRegister) {
      return RegisterScreen(
        onRegister: register,
        onBack: () {
          setState(() {
            _showRegister = false;
          });
        },
      );
    }

    return LoginScreen(
      onLogin: login,
      onRegister: () {
        setState(() {
          _showRegister = true;
        });
      },
    );
  }
}

// ==========================================
// GLAVNI ZASLON IN NAVIGACIJA
// ==========================================

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final AuthService _authService = AuthService();
  final FinanceService _financeService = FinanceService();

  int _selectedIndex = 0;

  bool _loading = true;
  bool _saving = false;
  String? _error;

  List<FinanceTransaction> _transactions = [];
  List<FinanceCategory> _categories = [];
  List<Budget> _budgets = [];
  List<SavingsGoal> _goals = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ==========================================
  // PRIDOBIVANJE PODATKOV IZ SUPABASE
  // ==========================================

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final categories = await _financeService.getCategories();

      final transactions = await _financeService.getTransactions();

      final budgets = await _financeService.getBudgets();

      final goals = await _financeService.getGoals();

      if (!mounted) return;

      setState(() {
        _categories = categories;
        _transactions = transactions;
        _budgets = budgets;
        _goals = goals;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = 'Podatkov ni bilo mogoče naložiti.';
      });

      debugPrint('Napaka pri nalaganju: $error');
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // ==========================================
  // IZVAJANJE SPREMEMB
  // ==========================================

  Future<void> performAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    if (_saving || !mounted) return;

    setState(() {
      _saving = true;
    });

    try {
      await action();

      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _error == null
                ? successMessage
                : 'Sprememba je shranjena, osvežitev pa ni uspela.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      debugPrint('Napaka pri shranjevanju: $error');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Spremembe ni bilo mogoče izvesti.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  // ==========================================
  // TRANSAKCIJE
  // ==========================================

  void saveTransaction(
    String description,
    double amount,
    String type,
    String categoryId,
    DateTime date,
    String? existingId,
  ) {
    performAction(
      () => _financeService.saveTransaction(
        description,
        amount,
        type,
        categoryId,
        date,
        existingId,
      ),
      existingId == null
          ? 'Transakcija je dodana.'
          : 'Transakcija je posodobljena.',
    );
  }

  void deleteTransaction(String id) {
    performAction(
      () => _financeService.deleteTransaction(id),
      'Transakcija je izbrisana.',
    );
  }

  // ==========================================
  // PRORAČUNI
  // ==========================================

  void saveBudget(String categoryId, double limit, String? existingId) {
    performAction(
      () => _financeService.saveBudget(categoryId, limit, existingId),
      'Proračun je shranjen.',
    );
  }

  void deleteBudget(String id) {
    performAction(
      () => _financeService.deleteBudget(id),
      'Proračun je izbrisan.',
    );
  }

  // ==========================================
  // VARČEVALNI CILJI
  // ==========================================

  void saveGoal(String name, double target, double saved, String? existingId) {
    performAction(
      () => _financeService.saveGoal(name, target, saved, existingId),
      'Varčevalni cilj je shranjen.',
    );
  }

  void deleteGoal(String id) {
    performAction(
      () => _financeService.deleteGoal(id),
      'Varčevalni cilj je izbrisan.',
    );
  }

  // ==========================================
  // OPOZORILA
  // ==========================================

  List<String> get budgetWarnings {
    final now = DateTime.now();
    final warnings = <String>[];

    for (final budget in _budgets) {
      if (budget.month != now.month || budget.year != now.year) {
        continue;
      }

      final spent = FinanceCalculator.categoryExpenses(
        _transactions,
        budget.categoryId,
        budget.month,
        budget.year,
      );

      String categoryName = 'Kategorija';

      for (final category in _categories) {
        if (category.id == budget.categoryId) {
          categoryName = category.name;
          break;
        }
      }

      if (budget.isExceeded(spent)) {
        warnings.add(
          '$categoryName: proračun je presežen za '
          '${Formatters.currency(spent - budget.limit)}.',
        );
      } else if (budget.isWarning(spent)) {
        warnings.add(
          '$categoryName: porabljenih je najmanj '
          '80 % proračuna.',
        );
      }
    }

    return warnings;
  }

  void showNotifications() {
    final warnings = budgetWarnings;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Opozorila'),
        content: SizedBox(
          width: 400,
          child: warnings.isEmpty
              ? const Text('Trenutno nimaš novih opozoril.')
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: warnings.map((warning) {
                      return ListTile(
                        leading: const Icon(
                          Icons.warning_amber,
                          color: Colors.orange,
                        ),
                        title: Text(warning),
                      );
                    }).toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Zapri'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // UPORABNIŠKI PROFIL
  // ==========================================

  void showProfile() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Moj profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 35,
              backgroundColor: Color(0xFFE6D7FF),
              child: Icon(Icons.person, size: 40, color: Color(0xFF7135D9)),
            ),
            const SizedBox(height: 16),
            Text(_authService.currentUser?.email ?? ''),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Zapri'),
          ),
          FilledButton.icon(
            onPressed: () async {
              Navigator.pop(dialogContext);

              try {
                await _authService.signOut();
              } catch (_) {
                if (!mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Odjava ni uspela.')),
                );
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Odjava'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // IZBIRA ZASLONA
  // ==========================================

  Widget get selectedScreen {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(transactions: _transactions, budgets: _budgets);

      case 1:
        return TransactionsScreen(
          transactions: _transactions,
          categories: _categories,
          onSave: saveTransaction,
          onDelete: deleteTransaction,
        );

      case 2:
        return BudgetScreen(
          budgets: _budgets,
          categories: _categories,
          transactions: _transactions,
          onSave: saveBudget,
          onDelete: deleteBudget,
        );

      case 3:
        return StatisticsScreen(
          transactions: _transactions,
          categories: _categories,
        );

      case 4:
        return GoalsScreen(
          goals: _goals,
          onSave: saveGoal,
          onDelete: deleteGoal,
        );

      default:
        return HomeScreen(transactions: _transactions, budgets: _budgets);
    }
  }

  // ==========================================
  // UPORABNIŠKI VMESNIK
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final warnings = budgetWarnings;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SpendWise',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26),
        ),
        actions: [
          IconButton(
            tooltip: 'Osveži podatke',
            onPressed: _loading || _saving ? null : loadData,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Opozorila',
            onPressed: _loading ? null : showNotifications,
            icon: Badge(
              isLabelVisible: warnings.isNotEmpty,
              label: Text('${warnings.length}'),
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Moj profil',
            onPressed: _saving ? null : showProfile,
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 60, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(_error!),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: loadData,
                    child: const Text('Poskusi ponovno'),
                  ),
                ],
              ),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                AbsorbPointer(absorbing: _saving, child: selectedScreen),
                if (_saving) const Center(child: CircularProgressIndicator()),
              ],
            ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE6D7FF),
        onDestinationSelected: (index) {
          if (_saving) return;

          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Domov',
          ),
          NavigationDestination(
            icon: Icon(Icons.swap_horiz),
            label: 'Transakcije',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            label: 'Proračun',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Statistika',
          ),
          NavigationDestination(
            icon: Icon(Icons.track_changes),
            label: 'Cilji',
          ),
        ],
      ),
    );
  }
}
