import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/prefs_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _userC = TextEditingController();
  final _passC = TextEditingController();

  @override
  void dispose() {
    _userC.dispose();
    _passC.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_formKey.currentState!.validate()) return;
    await PrefsService.saveLoginSession(_userC.text.trim());
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _userC,
              decoration: const InputDecoration(
                labelText: 'Nama pengguna',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Minimal 3 karakter'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passC,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.length < 4)
                  ? 'Minimal 4 karakter'
                  : null,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _masuk, child: const Text('Masuk')),
          ],
        ),
      ),
    );
  }
}