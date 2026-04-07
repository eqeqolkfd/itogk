import 'package:equatable/equatable.dart';

class PizzaItem extends Equatable {
  const PizzaItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.authorEmail,
    this.photoBase64,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String authorEmail;
  final String? photoBase64;

  PizzaItem copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? authorEmail,
    String? photoBase64,
  }) {
    return PizzaItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      authorEmail: authorEmail ?? this.authorEmail,
      photoBase64: photoBase64 ?? this.photoBase64,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'description': description,
      'price': price,
      'authorEmail': authorEmail,
      if (photoBase64 != null && photoBase64!.isNotEmpty) 'photoBase64': photoBase64,
    };
  }

  static PizzaItem fromMap(String id, Map<String, dynamic> map) {
    return PizzaItem(
      id: id,
      name: (map['name'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      price: (map['price'] is num) ? (map['price'] as num).toDouble() : 0,
      authorEmail: (map['authorEmail'] ?? '').toString(),
      photoBase64: (map['photoBase64'] ?? '').toString().isEmpty
          ? null
          : (map['photoBase64']).toString(),
    );
  }

  @override
  List<Object?> get props => [id, name, description, price, authorEmail, photoBase64];
}

