import 'package:flutter/material.dart';

import 'common.dart';

class _AuthLayout extends StatelessWidget {
  final String title, subtitle;
  final List<Widget> children;
  const _AuthLayout({required this.title, required this.subtitle, required this.children});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: PageWidth(
              maxWidth: 420,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.rocket_launch, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 10),
                    const Text('Launchpad',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  ]),
                  const SizedBox(height: 36),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  const SizedBox(height: 8),
                  Text(subtitle, style: const TextStyle(color: AppColors.muted, height: 1.4)),
                  const SizedBox(height: 28),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hide = true;

  void _login() {
    if (!_form.currentState!.validate()) return;
    // TODO: call POST /api/auth/login, read role from the JWT.
    final isAdmin = _email.text.toLowerCase().contains('admin');
    Navigator.pushReplacementNamed(context, isAdmin ? '/admin' : '/home');
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      title: 'Welcome back',
      subtitle: 'Log in to research your market and plan your product launch.',
      children: [
        Form(
          key: _form,
          child: Column(children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: _hide,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
              validator: (v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null,
            ),
          ]),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: _login, child: const Text('Log in')),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => Navigator.pushNamed(context, '/register'),
            child: const Text('New here? Create an account'),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Demo tip: an email containing "admin" opens the admin dashboard.',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AuthLayout(
      title: 'Create your account',
      subtitle: 'It takes a minute. Then add your first product.',
      children: [
        Form(
          key: _form,
          child: Column(children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) => (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
              validator: (v) => (v == null || v.length < 6) ? 'Use at least 6 characters' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirm password'),
              validator: (v) => v != _password.text ? 'Passwords do not match' : null,
            ),
          ]),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            // TODO: call POST /api/auth/register
            Navigator.pushReplacementNamed(context, '/home');
          },
          child: const Text('Create account'),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I already have an account'),
          ),
        ),
      ],
    );
  }
}