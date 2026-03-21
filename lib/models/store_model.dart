import 'product_model.dart';

class Store {
  final String id;
  final String name;
  final String category; // matches category name
  final String address;
  final bool isOpen;
  final String openTime;
  final String closeTime;
  final String emoji; // placeholder for store image
  final double rating;
  final List<Product> products;

  const Store({
    required this.id,
    required this.name,
    required this.category,
    required this.address,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
    required this.emoji,
    required this.rating,
    required this.products,
  });
}
