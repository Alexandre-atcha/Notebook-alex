import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/DatabaseManager.dart';
import '../models/user.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLogin = true;

  bool _obscurePassword = true;


  bool _isLoading = false;

  String _errorMessage = '';

  final Color primaryBlue = const Color(0xFF1A73E8);
  final Color backgroundBlue = const Color(0xFFE8F0FE);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = '';
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
    });

    try {
      if (_isLogin) {
        final user = await DatabaseManager.instance.authenticate(email, password);
        if (user == null) {
          setState(() {
            _errorMessage = 'Email ou mot de passe incorrect';
            _isLoading = false;
          });
          return;
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', user.id!);

        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        final existing = await DatabaseManager.instance.getUserByEmail(email);
        if (existing != null) {
          setState(() {
            _errorMessage = 'Un compte avec cet email existe déjà';
            _isLoading = false;
          });
          return;
        }

        final newUser = User(email: email, password: password);
        final id = await DatabaseManager.instance.createUser(newUser);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', id);

        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur : ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: size.height * 0.26,
                decoration: BoxDecoration(
                  color: backgroundBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Image.asset(
                      'assets/images/Modern_Minimalist.png',
                      fit: BoxFit.contain,
                      width: size.width * 0.7,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                _isLogin ? 'Bienvenue' : 'Créer un compte',
                style: TextStyle(
                  color: primaryBlue,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.left,
              ),
              const SizedBox(height: 8),
              Text(
                _isLogin
                    ? 'Connecte-toi pour accéder à toutes tes notes.'
                    : 'Crée ton compte pour commencer à prendre des notes.',
                style: const TextStyle(fontSize: 14, color: Color(0xFF555555)),
              ),

              const SizedBox(height: 20),

              if (_errorMessage.isNotEmpty) ...[
                Text(
                  _errorMessage,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 12),
              ],

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email, color: primaryBlue),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (value) {
                        final v = value ?? '';
                        if (v.isEmpty) return 'L\'email est requis';
                        if (!_isValidEmail(v)) return 'Format d\'email invalide';
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Mot de passe',
                        prefixIcon: Icon(Icons.lock, color: primaryBlue),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      validator: (value) {
                        final v = value ?? '';
                        if (v.isEmpty) return 'Le mot de passe est requis';
                        if (v.length < 6) return 'Le mot de passe doit avoir au moins 6 caractères';
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: _isLoading

                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: _submit,
                              child: Text(
                                _isLogin ? 'Se connecter' : 'Créer un compte',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _isLogin ? 'Pas de compte ?' : 'Tu as déjà un compte ?',
                          style: const TextStyle(color: Color(0xFF666666)),
                        ),
                        TextButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _isLogin = !_isLogin;
                                    _passwordController.clear();
                                    _errorMessage = '';
                                  });
                                },
                          child: Text(
                            _isLogin ? 'Créer un compte' : 'Se connecter',
                            style: TextStyle(color: primaryBlue, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Center(
                child: Text(
                  'Nous ne partageons jamais vos informations.',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
