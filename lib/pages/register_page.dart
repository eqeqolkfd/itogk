import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthCubit>().register(
          _emailController.text,
          _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (p, n) => p.error != n.error || p.info != n.info,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
          context.read<AuthCubit>().clearMessages();
        } else if (state.info != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.info!)),
          );
          context.read<AuthCubit>().clearMessages();
          Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('🧾 Регистрация')),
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
                  const Icon(Icons.local_pizza_outlined, size: 38, color: Colors.deepOrange),
                  const SizedBox(height: 8),
                  Text('Создай аккаунт', style: Theme.of(context).textTheme.titleMedium),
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
                    decoration: const InputDecoration(
                      labelText: 'Пароль (минимум 6 символов)',
                    ),
                    obscureText: true,
                    validator: (v) =>
                        (v != null && v.length >= 6) ? null : 'Минимум 6 символов',
                  ),
                  const SizedBox(height: 16),
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      return SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state.isLoading ? null : _register,
                          child: Text(
                            state.isLoading ? 'Создание...' : 'Зарегистрироваться',
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.of(context).pushNamed('/login'),
                    child: const Text('Уже есть аккаунт? Вход'),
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

