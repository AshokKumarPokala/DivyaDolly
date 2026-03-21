enum FoodType { veg, nonVeg, egg, na }

class ProductVariant {
  final String label; // e.g. "500g", "1kg", "250ml"
  final double price;
  const ProductVariant({required this.label, required this.price});
}

class Product {
  final String id;
  final String name;
  final String description;
  final FoodType foodType;
  final List<ProductVariant> variants;
  final String? imageEmoji; // emoji placeholder until real images

  const Product({
    required this.id,
    required this.name,
    required this.description,
    this.foodType = FoodType.na,
    required this.variants,
    this.imageEmoji,
  });

  double get basePrice => variants.first.price;
}
