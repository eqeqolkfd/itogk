import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isResetInProgress = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthCubit>().login(
          _emailController.text,
          _passwordController.text,
        );
  }

  Future<void> _resetPassword() async {
    if (_isResetInProgress) return;
    if (_emailController.text.trim().isEmpty) {
      final messenger = ScaffoldMessenger.of(context);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(content: Text('Введи email для сброса пароля')),
      );
      return;
    }
    setState(() => _isResetInProgress = true);
    try {
      await context.read<AuthCubit>().resetPassword(_emailController.text);
    } finally {
      if (mounted) {
        setState(() => _isResetInProgress = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (p, n) =>
          p.error != n.error || p.info != n.info || p.isAuthorized != n.isAuthorized,
      listener: (context, state) {
        if (state.isAuthorized) {
          Navigator.of(context).pushNamedAndRemoveUntil('/home', (r) => false);
        } else if (state.error != null) {
          final messenger = ScaffoldMessenger.of(context);
          messenger.clearSnackBars();
          messenger.showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
          context.read<AuthCubit>().clearMessages();
        } else if (state.info != null) {
          final messenger = ScaffoldMessenger.of(context);
          messenger.clearSnackBars();
          messenger.showSnackBar(
            SnackBar(content: Text(state.info!)),
          );
          context.read<AuthCubit>().clearMessages();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('🍕 Вход в пиццерию')),
        body: Center(
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 280),
            tween: Tween(begin: 0.95, end: 1),
            curve: Curves.easeOut,
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                  const Icon(Icons.local_pizza, size: 38, color: Colors.deepOrange),
                  const SizedBox(height: 8),
                  Text('Добро пожаловать!', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) =>
                        (v != null && v.contains('@')) ? null : 'Некорректный email',
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    decoration: const InputDecoration(labelText: 'Пароль'),
                    obscureText: true,
                    validator: (v) => (v != null && v.trim().isNotEmpty)
                        ? null
                        : 'Введите пароль',
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state.isLoading ? null : _login,
                          child: Text(state.isLoading ? 'Вход...' : 'Войти'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      return TextButton(
                        onPressed: (state.isLoading || _isResetInProgress)
                            ? null
                            : _resetPassword,
                        child: const Text('Забыли пароль?'),
                      );
                    },
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamed('/register'),
                    child: const Text('Нет аккаунта? Регистрация'),
                  ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

