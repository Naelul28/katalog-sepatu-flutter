class Product {
  final String id;
  final String name;
  final String brand;
  final double price; // Baru
  final String category; // Baru
  final String imageUrl;
  final String description;

  Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.description,
  });

  // Factory method untuk mengubah JSON dari API menjadi Object Dart
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'],
      brand: json['brand'],
      // Pastikan konversi tipe data aman (double/int)
      price: double.parse(json['price'].toString()),
      category: json['category'] ?? 'Footwear',
      imageUrl: json['image_url'],
      description: json['description'] ?? '',
    );
  }
}