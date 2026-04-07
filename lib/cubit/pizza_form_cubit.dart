import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/usecases/pizza_usecases.dart';
import '../models/pizza_item.dart';
import '../services/app_notifications.dart';

part 'pizza_form_state.dart';

class PizzaFormCubit extends Cubit<PizzaFormState> {
  PizzaFormCubit(this._useCases) : super(const PizzaFormState.initial());

  final PizzaUseCases _useCases;

  Future<void> load(String id) async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final pizza = await _useCases.getById(id);
      if (pizza == null) {
        emit(state.copyWith(isLoading: false, error: 'Пицца не найдена'));
        return;
      }
      emit(state.copyWith(isLoading: false, initial: pizza));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Не удалось загрузить пиццу'));
    }
  }

  Future<void> create({
    required String name,
    required String description,
    required String priceRaw,
    required String authorEmail,
    String? photoBase64,
  }) async {
    final price = _parsePrice(priceRaw);
    final hasPhoto = photoBase64 != null && photoBase64.trim().isNotEmpty;
    if (name.trim().isEmpty ||
        description.trim().isEmpty ||
        authorEmail.trim().isEmpty ||
        price == null) {
      emit(state.copyWith(error: 'Заполни все поля: название, состав, цена'));
      return;
    }
    if (price <= 0) {
      emit(state.copyWith(error: 'Цена должна быть больше 0'));
      return;
    }
    if (!hasPhoto) {
      emit(state.copyWith(error: 'Добавь фото пиццы'));
      return;
    }

    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _useCases.add(
        PizzaItem(
          id: '',
          name: name.trim(),
          description: description.trim(),
          price: price,
          authorEmail: authorEmail.trim(),
          photoBase64: photoBase64,
        ),
      );
      emit(state.copyWith(isLoading: false, success: 'Пицца добавлена'));
      await AppNotifications.show(
        title: 'Пицца добавлена',
        body: '${name.trim()} появилась в меню',
      );
    } catch (e) {
      final s = e.toString();
      final msg = s.contains('permission-denied')
          ? 'Нет прав для записи в Firestore. Проверь Rules для коллекции posts.'
          : s.contains('longer than')
              ? 'Фото слишком большое. Выбери меньше размер.'
              : 'Не удалось добавить пиццу';
      emit(state.copyWith(isLoading: false, error: msg));
    }
  }

  Future<void> update({
    required PizzaItem source,
    required String name,
    required String description,
    required String priceRaw,
    String? photoBase64,
    required bool imageChanged,
  }) async {
    final price = _parsePrice(priceRaw);
    if (name.trim().isEmpty || description.trim().isEmpty || price == null) {
      emit(state.copyWith(error: 'Проверь поля: название, состав, цена'));
      return;
    }
    if (price <= 0) {
      emit(state.copyWith(error: 'Цена должна быть больше 0'));
      return;
    }

    emit(state.copyWith(isLoading: true, error: null));
    try {
      await _useCases.update(
        source.copyWith(
          name: name.trim(),
          description: description.trim(),
          price: price,
          photoBase64: imageChanged ? photoBase64 : source.photoBase64,
        ),
      );
      emit(state.copyWith(isLoading: false, success: 'Изменения сохранены'));
      await AppNotifications.show(
        title: 'Пицца обновлена',
        body: '${name.trim()} успешно изменена',
      );
    } catch (e) {
      final s = e.toString();
      final msg = s.contains('permission-denied')
          ? 'Нет прав для изменения. Проверь Rules для коллекции posts.'
          : s.contains('longer than')
              ? 'Фото слишком большое. Выбери меньше размер.'
              : 'Не удалось сохранить изменения';
      emit(state.copyWith(isLoading: false, error: msg));
    }
  }

  double? _parsePrice(String raw) {
    final normalized = raw.replaceAll(',', '.').trim();
    return double.tryParse(normalized);
  }

  void clearMessages() => emit(state.copyWith(error: null, success: null));
}

