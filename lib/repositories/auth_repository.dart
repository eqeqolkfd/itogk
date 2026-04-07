import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String _ru = 'ru';

  Stream<User?> authChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> _setRuLanguage() => _auth.setLanguageCode(_ru);

  Future<void> login(String email, String password) async {
    await _setRuLanguage();
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> register(String email, String password) async {
    await _setRuLanguage();
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.sendEmailVerification();
  }

  Future<void> sendPasswordReset(String email) async {
    await _setRuLanguage();
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() => _auth.signOut();
}

