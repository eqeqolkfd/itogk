import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/pizza_list_cubit.dart';
import '../models/pizza_item.dart';
import '../pizza_author.dart';
import '../pizza_photo.dart';

class PizzaMenuPage extends StatefulWidget {
  const PizzaMenuPage({super.key});

  @override
  State<PizzaMenuPage> createState() => _PizzaMenuPageState();
}

class _PizzaMenuPageState extends State<PizzaMenuPage> {
  bool _onlyMine = false;
  bool _sortByPriceAsc = true;

  List<PizzaItem> _applyViewOptions(List<PizzaItem> items, String? myEmail) {
    var list = items;
    if (_onlyMine) {
      list = list
          .where((e) => isPizzaAuthorEmail(e.authorEmail, myEmail))
          .toList(growable: false);
    }
    list = [...list]
      ..sort((a, b) =>
          _sortByPriceAsc ? a.price.compareTo(b.price) : b.price.compareTo(a.price));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final myEmail = context.watch<AuthCubit>().state.user?.email;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🍕 Пиццерия'),
        actions: [
          IconButton(
            onPressed: () async {
              final authCubit = context.read<AuthCubit>();
              await authCubit.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/pizzas/add'),
        child: const Icon(Icons.add),
      ),
      body: BlocConsumer<PizzaListCubit, PizzaListState>(
        listener: (context, state) {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
            context.read<PizzaListCubit>().clearMessages();
          } else if (state.info != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.info!)));
            context.read<PizzaListCubit>().clearMessages();
          }
        },
        builder: (context, state) {
          if (state.isLoading) return const Center(child: CircularProgressIndicator());

          final pizzas = _applyViewOptions(state.items, myEmail);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilterChip(
                          label: const Text('👨‍🍳 Только мои'),
                          selected: _onlyMine,
                          onSelected: (v) => setState(() => _onlyMine = v)),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: DropdownButtonFormField<bool>(
                        initialValue: _sortByPriceAsc,
                        decoration: const InputDecoration(
                          labelText: 'Сортировка по цене',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: true,
                            child: Text('Цена: сначала дешевле'),
                          ),
                          DropdownMenuItem(
                            value: false,
                            child: Text('Цена: сначала дороже'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _sortByPriceAsc = v ?? true),
                      ),
                    ),
                  ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: pizzas.isEmpty
                      ? const Center(child: Text('Пицц пока нет'))
                      : ListView.separated(
                          key: ValueKey('${pizzas.length}_${_onlyMine}_$_sortByPriceAsc'),
                          padding: const EdgeInsets.all(16),
                          cacheExtent: 300,
                          itemCount: pizzas.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final pizza = pizzas[index];
                            final canEdit = isPizzaAuthorEmail(pizza.authorEmail, myEmail);
                            final data = <String, dynamic>{
                              'photoBase64': pizza.photoBase64 ?? '',
                            };
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Text('🍕', style: TextStyle(fontSize: 18)),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            pizza.name,
                                            style: Theme.of(context).textTheme.titleMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(pizza.description),
                                    const SizedBox(height: 6),
                                    Text(
                                      '💸 Цена: ${pizza.price.toStringAsFixed(2)} ₽',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Добавил: ${pizza.authorEmail}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (pizzaHasImage(data)) ...[
                                      const SizedBox(height: 8),
                                      RepaintBoundary(child: buildPizzaImage(data, height: 120)),
                                    ],
                                    if (canEdit) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          ElevatedButton(
                                            onPressed: () => Navigator.of(context).pushNamed(
                                              '/pizzas/edit',
                                              arguments: pizza.id,
                                            ),
                                            child: const Text('Изменить'),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton(
                                            onPressed: () async {
                                              final ok = await showDialog<bool>(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: const Text('Удалить пиццу?'),
                                                  content: const Text('Это действие нельзя отменить.'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(context).pop(false),
                                                      child: const Text('Отмена'),
                                                    ),
                                                    TextButton(
                                                      onPressed: () =>
                                                          Navigator.of(context).pop(true),
                                                      child: const Text('Удалить'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                              if (ok == true && context.mounted) {
                                                await context.read<PizzaListCubit>().delete(pizza.id);
                                              }
                                            },
                                            child: const Text('Удалить'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

