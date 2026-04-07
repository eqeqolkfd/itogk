part of 'pizza_list_cubit.dart';

class PizzaListState extends Equatable {
  const PizzaListState({
    required this.items,
    required this.isLoading,
    this.error,
    this.info,
  });

  const PizzaListState.loading()
      : items = const [],
        isLoading = true,
        error = null,
        info = null;

  const PizzaListState.ready({required this.items})
      :
        isLoading = false,
        error = null,
        info = null;

  const PizzaListState.failure(String message)
      : items = const [],
        isLoading = false,
        error = message,
        info = null;

  final List<PizzaItem> items;
  final bool isLoading;
  final String? error;
  final String? info;

  PizzaListState copyWith({
    List<PizzaItem>? items,
    bool? isLoading,
    String? error,
    String? info,
  }) {
    return PizzaListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      info: info,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, error, info];
}

