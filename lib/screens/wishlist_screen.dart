import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_database/ui/firebase_animated_list.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sepatu_app/models/product.dart';
import 'package:sepatu_app/screens/product_detail_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    final DatabaseReference wishRef = FirebaseDatabase.instance.ref('wishlists');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Wishlist Saya', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: FirebaseAnimatedList(
        query: wishRef,
        defaultChild: const Center(child: CircularProgressIndicator()),
        itemBuilder: (context, snapshot, animation, index) {
          final json = Map<String, dynamic>.from(snapshot.value as Map);
          final product = Product(
            id: snapshot.key!,
            name: json['name'],
            brand: json['brand'],
            price: double.parse(json['price'].toString()),
            category: json['category'],
            imageUrl: json['image_url'],
            description: json['description'],
          );

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(10),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 60, height: 60,
                    child: product.imageUrl.startsWith('http')
                        ? Image.network(product.imageUrl, fit: BoxFit.cover)
                        : Image.memory(base64Decode(product.imageUrl), fit: BoxFit.cover),
                  ),
                ),
                title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(currencyFormat.format(product.price), style: const TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.bold)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => wishRef.child(product.id).remove(),
                ),
                onTap: () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)));
                },
              ),
            ),
          );
        },
      ),
    );
  }
}