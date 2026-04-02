// Login & Sign-up screen — uses AppDataProvider (in-memory, works on web)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _loginKey = GlobalKey<FormState>();
  final _signupKey = GlobalKey<FormState>();
  final _loginEmail = TextEditingController(text: 'demo@smartwaste.app');
  final _loginPass = TextEditingController(text: 'demo123');
  final _signupName = TextEditingController();
  final _signupEmail = TextEditingController();
  final _signupPass = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_loginKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await context.read<AppDataProvider>().login(
          _loginEmail.text.trim(), _loginPass.text.trim());
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _signup() async {
    if (!_signupKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await context.read<AppDataProvider>().signUp(
          _signupName.text.trim(),
          _signupEmail.text.trim(),
          _signupPass.text.trim());
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.recycling, size: 70, color: Colors.white),
              const Text('Smart Waste',
                  style: TextStyle(
                      color: Colors.white, fontSize: 28,
                      fontWeight: FontWeight.bold)),
              const Text('Management & Recycling',
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
              // Demo hint
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(40),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('Demo Mode — tap Login to enter',
                    style: TextStyle(color: Colors.white, fontSize: 12)),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tab,
                        indicatorColor: const Color(0xFF2E7D32),
                        labelColor: const Color(0xFF2E7D32),
                        unselectedLabelColor: Colors.grey,
                        tabs: const [Tab(text: 'Login'), Tab(text: 'Sign Up')],
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tab,
                          children: [_loginForm(), _signupForm()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _loginForm() => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _loginKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              _field('Email', _loginEmail, isEmail: true),
              const SizedBox(height: 14),
              _field('Password', _loginPass, isPassword: true),
              const SizedBox(height: 28),
              _btn('Login', _login),
            ],
          ),
        ),
      );

  Widget _signupForm() => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _signupKey,
          child: Column(
            children: [
              const SizedBox(height: 16),
              _field('Full Name', _signupName),
              const SizedBox(height: 14),
              _field('Email', _signupEmail, isEmail: true),
              const SizedBox(height: 14),
              _field('Password', _signupPass, isPassword: true),
              const SizedBox(height: 28),
              _btn('Create Account', _signup),
            ],
          ),
        ),
      );

  Widget _field(String label, TextEditingController ctrl,
      {bool isEmail = false, bool isPassword = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPassword,
      keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        return null;
      },
    );
  }

  Widget _btn(String label, VoidCallback onTap) => SizedBox(
        width: double.infinity, height: 50,
        child: ElevatedButton(
          onPressed: _loading ? null : onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
          ),
          child: _loading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(label, style: const TextStyle(fontSize: 16)),
        ),
      );
}
