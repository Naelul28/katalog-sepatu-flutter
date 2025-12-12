import 'package:firebase_database/firebase_database.dart';
import 'package:sepatu_app/models/product.dart';

class ProductService {
  // Referensi ke database 'products'
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('products');

  // 1. GET Data
  Future<List<Product>> fetchProducts({String? query, String? category}) async {
    try {
      final snapshot = await _dbRef.get();

      if (snapshot.exists) {
        // Ambil data mentah dari Firebase
        final data = snapshot.value as Map<dynamic, dynamic>;
        
        List<Product> products = [];

        data.forEach((key, value) {
          final item = Map<String, dynamic>.from(value);
          
          products.add(Product(
            id: key, // ID unik dari Firebase (misal: -Nj7s8d...)
            name: item['name'] ?? '',
            brand: item['brand'] ?? '',
            price: double.tryParse(item['price'].toString()) ?? 0.0,
            category: item['category'] ?? 'Footwear',
            imageUrl: item['image_url'] ?? '',
            description: item['description'] ?? '',
          ));
        });

        // Filter Kategori
        if (category != null && category != 'All') {
          products = products.where((p) => p.category == category).toList();
        }

        // Filter Search
        if (query != null && query.isNotEmpty) {
          products = products
              .where((p) => p.name.toLowerCase().contains(query.toLowerCase()))
              .toList();
        }

        return products;
      } else {
        return [];
      }
    } catch (e) {
      print("Error Firebase: $e");
      return []; // Return kosong jika error, biar aplikasi tidak crash
    }
  }

  // 2. POST Data
  Future<bool> addProduct(Product product) async {
    try {
      await _dbRef.push().set({
        'name': product.name,
        'brand': product.brand,
        'price': product.price,
        'category': product.category,
        'image_url': product.imageUrl,
        'description': product.description,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // 3. PUT Data (Edit)
  Future<bool> updateProduct(Product product) async {
    try {
      // Update berdasarkan ID unik Firebase
      await _dbRef.child(product.id).update({
        'name': product.name,
        'brand': product.brand,
        'price': product.price,
        'category': product.category,
        'image_url': product.imageUrl,
        'description': product.description,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  // 4. DELETE Data
  Future<bool> deleteProduct(String id) async {
    try {
      await _dbRef.child(id).remove();
      return true;
    } catch (e) {
      return false;
    }
  }
}