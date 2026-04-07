import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/auth_usecases.dart';
import '../services/app_notifications.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._useCases) : super(const AuthState.unknown()) {
    emit(AuthState.authenticated(user: _useCases.currentUser));
    _sub = _useCases.authChanges().listen(_onAuthChanged);
  }

  final AuthUseCases _useCases;
  StreamSubscription<User?>? _sub;

  void _onAuthChanged(User? user) {
    emit(AuthState.authenticated(user: user));
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _useCases.login(email.trim(), password.trim());
      emit(state.copyWith(isLoading: false));
      await AppNotifications.show(
        title: 'Вход выполнен',
        body: 'Добро пожаловать в Пиццерию',
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: _friendlyError(e)));
    }
  }

  Future<void> register(String email, String password) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _useCases.register(email.trim(), password.trim());
      emit(state.copyWith(
        isLoading: false,
        info: 'Аккаунт создан. Письмо подтверждения отправлено на $email',
      ));
      await AppNotifications.show(
        title: 'Регистрация успешна',
        body: 'Проверь почту для подтверждения аккаунта',
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: _friendlyError(e)));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(state.copyWith(isLoading: true, error: null, info: null));
    try {
      await _useCases.resetPassword(email.trim());
      emit(state.copyWith(
        isLoading: false,
        info: 'Письмо для сброса пароля отправлено на $email',
      ));
      await AppNotifications.show(
        title: 'Сброс пароля',
        body: 'Письмо отправлено на $email',
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: _friendlyError(e)));
    }
  }

  Future<void> logout() async {
    await _useCases.logout();
    await AppNotifications.show(
      title: 'Выход выполнен',
      body: 'Вы вышли из аккаунта',
    );
  }

  void clearMessages() {
    emit(state.copyWith(error: null, info: null));
  }

  String _friendlyError(Object e) {
    if (e is FirebaseAuthException) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return 'Пароль неверный';
      }
      if (e.code == 'user-not-found') return 'Пользователь не найден.';
      if (e.code == 'network-request-failed') return 'Проблема с сетью. Проверь интернет.';
      if (e.code == 'email-already-in-use') return 'Почта уже используется.';
    }
    final msg = e.toString();
    if (msg.contains('network')) return 'Проблема с сетью. Проверь интернет.';
    if (msg.contains('wrong-password') || msg.contains('invalid-credential')) {
      return 'Пароль неверный';
    }
    if (msg.contains('user-not-found')) return 'Пользователь не найден.';
    if (msg.contains('email-already-in-use')) return 'Почта уже используется.';
    return 'Операция не выполнена. Попробуй еще раз.';
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}

