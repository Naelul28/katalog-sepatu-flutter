import 'package:firebase_database/firebase_database.dart';
import 'package:sepatu_app/models/product.dart';

class InteractionService {
  final DatabaseReference _cartRef = FirebaseDatabase.instance.ref('carts');
  final DatabaseReference _wishRef = FirebaseDatabase.instance.ref('wishlists');

  // --- WISHLIST LOGIC ---
  Future<void> toggleWishlist(Product product) async {
    final snapshot = await _wishRef.child(product.id).get();
    if (snapshot.exists) {
      // Jika sudah ada, hapus (Unlike)
      await _wishRef.child(product.id).remove();
    } else {
      // Jika belum ada, simpan (Like)
      await _wishRef.child(product.id).set({
        'name': product.name,
        'brand': product.brand,
        'price': product.price,
        'category': product.category,
        'image_url': product.imageUrl,
        'description': product.description,
      });
    }
  }

  Future<bool> isWishlisted(String id) async {
    final snapshot = await _wishRef.child(id).get();
    return snapshot.exists;
  }

  // --- CART LOGIC ---
  Future<void> addToCart(Product product) async {
    // Cek dulu apakah barang sudah ada di cart
    final snapshot = await _cartRef.child(product.id).get();
    
    if (snapshot.exists) {
      // Jika ada, tambah quantity +1
      final currentQty = (snapshot.value as Map)['quantity'] ?? 1;
      await _cartRef.child(product.id).update({'quantity': currentQty + 1});
    } else {
      // Jika baru, set quantity 1
      await _cartRef.child(product.id).set({
        'name': product.name,
        'brand': product.brand,
        'price': product.price,
        'category': product.category,
        'image_url': product.imageUrl,
        'quantity': 1,
        'isChecked': true, // Default tercentang
      });
    }
  }

  Future<void> updateCartQuantity(String id, int newQty) async {
    if (newQty < 1) return;
    await _cartRef.child(id).update({'quantity': newQty});
  }

  Future<void> removeFromCart(String id) async {
    await _cartRef.child(id).remove();
  }

  Future<void> clearCart() async {
    await _cartRef.remove();
  }
}