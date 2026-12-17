import 'package:material_ui/material_ui.dart';

class RegisterScreen extends StatefulWidget {
  final Future<void> Function(String email, String password) onRegister;

  final VoidCallback onBack;

  const RegisterScreen({
    super.key,
    required this.onRegister,
    required this.onBack,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _loading = false;

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await widget.onRegister(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (error, stackTrace) {
      debugPrint('================================');
      debugPrint('NAPAKA REGISTRACIJE: $error');
      debugPrintStack(stackTrace: stackTrace);
      debugPrint('================================');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Napaka: $error'),
          duration: const Duration(seconds: 10),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 42,
                      backgroundColor: Color(0xFFE6D7FF),
                      child: Icon(
                        Icons.person_add_alt_1,
                        size: 44,
                        color: Color(0xFF7135D9),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'SpendWise',
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7135D9),
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Ustvari račun',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // E-POŠTNI NASLOV
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-poštni naslov',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || !value.trim().contains('@')) {
                          return 'Vnesi veljaven e-poštni naslov.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // GESLO
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Geslo',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.length < 8) {
                          return 'Geslo naj vsebuje vsaj 8 znakov.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // PONOVITEV GESLA
                    TextFormField(
                      controller: _confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Ponovi geslo',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return 'Gesli se ne ujemata.';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // GUMB ZA REGISTRACIJO
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton(
                        onPressed: _loading ? null : register,
                        child: _loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Registracija'),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text('Že imaš račun?'),

                    TextButton(
                      onPressed: _loading ? null : widget.onBack,
                      child: const Text('Nazaj na prijavo'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
