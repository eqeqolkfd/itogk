part of 'pizza_form_cubit.dart';

class PizzaFormState extends Equatable {
  const PizzaFormState({
    required this.isLoading,
    this.initial,
    this.error,
    this.success,
  });

  const PizzaFormState.initial()
      : isLoading = false,
        initial = null,
        error = null,
        success = null;

  final bool isLoading;
  final PizzaItem? initial;
  final String? error;
  final String? success;

  PizzaFormState copyWith({
    bool? isLoading,
    PizzaItem? initial,
    String? error,
    String? success,
  }) {
    return PizzaFormState(
      isLoading: isLoading ?? this.isLoading,
      initial: initial ?? this.initial,
      error: error,
      success: success,
    );
  }

  @override
  List<Object?> get props => [isLoading, initial, error, success];
}

