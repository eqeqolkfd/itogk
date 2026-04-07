import '../../models/pizza_item.dart';
import '../../repositories/pizza_repository.dart';

class PizzaUseCases {
  PizzaUseCases(this._repo);

  final PizzaRepository _repo;

  Stream<List<PizzaItem>> watchAll() => _repo.watchAllPizzas();
  Future<void> add(PizzaItem pizza) => _repo.addPizza(pizza);
  Future<PizzaItem?> getById(String id) => _repo.getPizza(id);
  Future<void> update(PizzaItem pizza) => _repo.updatePizza(pizza);
  Future<void> delete(String id) => _repo.deletePizza(id);
}
