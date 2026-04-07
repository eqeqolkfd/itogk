import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pizza_item.dart';

class PizzaRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = 'posts';

  Stream<List<PizzaItem>> watchAllPizzas() {
    return _db.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => PizzaItem.fromMap(doc.id, doc.data()))
          .where((pizza) =>
              pizza.name.trim().isNotEmpty &&
              pizza.description.trim().isNotEmpty &&
              pizza.authorEmail.trim().isNotEmpty &&
              pizza.price > 0)
          .toList(growable: false);
    });
  }

  Future<void> addPizza(PizzaItem pizza) {
    return _db.collection(_collection).add(pizza.toMap());
  }

  Future<PizzaItem?> getPizza(String id) async {
    final doc = await _db.collection(_collection).doc(id).get();
    if (!doc.exists || doc.data() == null) return null;
    return PizzaItem.fromMap(doc.id, doc.data()!);
  }

  Future<void> updatePizza(PizzaItem pizza) {
    return _db.collection(_collection).doc(pizza.id).update(pizza.toMap());
  }

  Future<void> deletePizza(String id) {
    return _db.collection(_collection).doc(id).delete();
  }
}

