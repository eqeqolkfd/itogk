import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/pizza_usecases.dart';
import '../models/pizza_item.dart';
import '../services/app_notifications.dart';

part 'pizza_list_state.dart';

class PizzaListCubit extends Cubit<PizzaListState> {
  PizzaListCubit(this._useCases) : super(const PizzaListState.loading());

  final PizzaUseCases _useCases;
  StreamSubscription<List<PizzaItem>>? _sub;

  void start() {
    _sub?.cancel();
    emit(state.copyWith(isLoading: true));
    _sub = _useCases.watchAll().listen(
      (items) => emit(PizzaListState.ready(items: items)),
      onError: (_) => emit(const PizzaListState.failure('Не удалось загрузить меню')),
    );
  }

  Future<void> delete(String id) async {
    try {
      await _useCases.delete(id);
      emit(state.copyWith(info: 'Пицца удалена'));
      await AppNotifications.show(
        title: 'Пицца удалена',
        body: 'Позиция удалена из меню',
      );
    } catch (_) {
      emit(state.copyWith(error: 'Не удалось удалить пиццу'));
    }
  }

  void clearMessages() => emit(state.copyWith(error: null, info: null));

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}

