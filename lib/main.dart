import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/posts_page.dart';
import 'pages/add_post_page.dart';
import 'pages/edit_post_page.dart';

Future<void> main() async {

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase Posts',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthGate(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/posts': (_) => PostsPage(),
        '/posts/add': (_) => const AddPostPage(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/posts/edit') {
          final args = settings.arguments;
          final postId = args is String ? args : null;
          if (postId == null) {
            return MaterialPageRoute(
              builder: (_) => const Scaffold(
                body: Center(child: Text('Некорректный пост')),
              ),
            );
          }
          return MaterialPageRoute(
            builder: (_) => EditPostPage(postId: postId),
          );
        }
        return null;
      },
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    Stream<User?> authStream;
    try {
      authStream = FirebaseAuth.instance.authStateChanges();
    } catch (_) {
      // На тестах/раннем запуске Firebase может быть не инициализирован.
      authStream = const Stream<User?>.empty();
    }

    return StreamBuilder<User?>(
      stream: authStream,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final user = snapshot.data;

        if (isLoading && user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (user == null) {
          return const LoginPage();
        }
        return PostsPage();
      },
    );
  }
}