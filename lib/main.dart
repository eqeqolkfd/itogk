import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/auth_cubit.dart';
import 'cubit/pizza_list_cubit.dart';
import 'domain/usecases/auth_usecases.dart';
import 'domain/usecases/pizza_usecases.dart';
import 'firebase_options.dart';
import 'repositories/auth_repository.dart';
import 'repositories/pizza_repository.dart';
import 'pages/app_shell_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/pizza_menu_page.dart';
import 'pages/add_pizza_page.dart';
import 'pages/edit_pizza_page.dart';
import 'services/app_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AppNotifications.init();
  await FirebaseAuth.instance.signOut();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = AuthRepository();
    final pizzaRepository = PizzaRepository();
    final authUseCases = AuthUseCases(authRepository);
    final pizzaUseCases = PizzaUseCases(pizzaRepository);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: pizzaRepository),
        RepositoryProvider.value(value: authUseCases),
        RepositoryProvider.value(value: pizzaUseCases),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit(authUseCases)),
          BlocProvider(create: (_) => PizzaListCubit(pizzaUseCases)..start()),
        ],
        child: MaterialApp(
          title: 'Pizzeria App',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepOrange,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFFFF8F3),
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              backgroundColor: Color(0xFFFFE7D6),
              foregroundColor: Color(0xFF2F1B12),
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFFFE1CF)),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFFFD2B8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFFFD2B8)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          home: const AuthGate(),
          routes: {
            '/login': (_) => const LoginPage(),
            '/register': (_) => const RegisterPage(),
            '/home': (_) => const AppShellPage(),
            '/pizzas': (_) => const PizzaMenuPage(),
            '/pizzas/add': (_) => const AddPizzaPage(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/pizzas/edit') {
              final args = settings.arguments;
              final pizzaId = args is String ? args : null;
              if (pizzaId == null) {
                return MaterialPageRoute(
                  builder: (_) => const Scaffold(
                    body: Center(child: Text('Некорректная пицца')),
                  ),
                );
              }
              return MaterialPageRoute(
                builder: (_) => EditPizzaPage(pizzaId: pizzaId),
              );
            }
            return null;
          },
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: state.isAuthorized ? const AppShellPage() : const LoginPage(),
        );
      },
    );
  }
}