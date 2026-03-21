import 'package:flutter/material.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/store_model.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  int get itemCount => _items.values.fold(0, (sum, i) => sum + i.quantity);
  double get total => _items.values.fold(0, (sum, i) => sum + i.total);
  bool get isEmpty => _items.isEmpty;

  int quantityOf(String productId, String variantLabel) =>
      _items['${productId}_$variantLabel']?.quantity ?? 0;

  void add(Product product, ProductVariant variant, Store store) {
    final key = '${product.id}_${variant.label}';
    if (_items.containsKey(key)) {
      _items[key]!.quantity++;
    } else {
      _items[key] = CartItem(product: product, variant: variant, store: store);
    }
    notifyListeners();
  }

  void remove(String productId, String variantLabel) {
    final key = '${productId}_$variantLabel';
    if (!_items.containsKey(key)) return;
    if (_items[key]!.quantity > 1) {
      _items[key]!.quantity--;
    } else {
      _items.remove(key);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
