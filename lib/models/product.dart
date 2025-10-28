// lib/models/product.dart

class Product {
  String id;
  String imageUrl;
  String name;
  String brand;
  String description;

  Product({
    required this.id,
    required this.imageUrl,
    required this.name,
    required this.brand,
    required this.description,
  });
}