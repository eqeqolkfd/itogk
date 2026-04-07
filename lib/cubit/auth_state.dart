part of 'auth_cubit.dart';

class AuthState extends Equatable {
  const AuthState({
    required this.user,
    required this.isLoading,
    this.error,
    this.info,
  });

  const AuthState.unknown()
      : user = null,
        isLoading = false,
        error = null,
        info = null;

  const AuthState.authenticated({required this.user})
      :
        isLoading = false,
        error = null,
        info = null;

  final User? user;
  final bool isLoading;
  final String? error;
  final String? info;

  bool get isAuthorized => user != null;

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    String? info,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      info: info,
    );
  }

  @override
  List<Object?> get props => [user?.uid, isLoading, error, info];
}

