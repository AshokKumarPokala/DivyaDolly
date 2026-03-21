import 'product_model.dart';
import 'store_model.dart';

class CartItem {
  final Product product;
  final ProductVariant variant;
  final Store store;
  int quantity;

  CartItem({
    required this.product,
    required this.variant,
    required this.store,
    this.quantity = 1,
  });

  double get total => variant.price * quantity;

  String get key => '${product.id}_${variant.label}';
}
