import 'package:firebase_auth/firebase_auth.dart';

import '../../repositories/auth_repository.dart';

class AuthUseCases {
  AuthUseCases(this._repo);

  final AuthRepository _repo;

  Stream<User?> authChanges() => _repo.authChanges();
  User? get currentUser => _repo.currentUser;

  Future<void> login(String email, String password) => _repo.login(email, password);
  Future<void> register(String email, String password) => _repo.register(email, password);
  Future<void> resetPassword(String email) => _repo.sendPasswordReset(email);
  Future<void> logout() => _repo.logout();
}
