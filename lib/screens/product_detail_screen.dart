import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sepatu_app/models/product.dart';
import 'package:sepatu_app/services/interaction_service.dart';
import 'package:sepatu_app/screens/checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final InteractionService _service = InteractionService();
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _checkWishlist();
  }

  void _checkWishlist() async {
    bool liked = await _service.isWishlisted(widget.product.id);
    if(mounted) setState(() => _isLiked = liked);
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA), // Background sama dengan Home
      appBar: AppBar(
        title: const Text('Detail Produk', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          // TOMBOL WISHLIST (HATI)
          IconButton(
            icon: Icon(
              _isLiked ? Icons.favorite : Icons.favorite_border,
              color: _isLiked ? const Color(0xFFFF6B6B) : Colors.grey,
            ),
            onPressed: () async {
              await _service.toggleWishlist(widget.product);
              setState(() => _isLiked = !_isLiked);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(_isLiked ? 'Masuk Wishlist' : 'Dihapus dari Wishlist'), duration: const Duration(milliseconds: 500)),
              );
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GAMBAR PRODUK
            Container(
              width: double.infinity,
              height: 350,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Center(
                child: widget.product.imageUrl.startsWith('http')
                    ? Image.network(widget.product.imageUrl, fit: BoxFit.contain)
                    : Image.memory(base64Decode(widget.product.imageUrl), fit: BoxFit.contain),
              ),
            ),
            
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: const Color(0xFFFF6B6B).withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: Text(widget.product.category, style: const TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.bold)),
                      ),
                      const Row(children: [Icon(Icons.star, color: Colors.amber, size: 20), Text(" 4.8 (230 Review)", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))]),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(widget.product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(currencyFormat.format(widget.product.price), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2193B0))),
                  const SizedBox(height: 20),
                  const Text("Deskripsi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(widget.product.description, style: const TextStyle(color: Colors.grey, height: 1.5), textAlign: TextAlign.justify),
                ],
              ),
            ),
          ],
        ),
      ),
      
      // BOTTOM BAR (KERANJANG & BELI)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -5))]),
        child: Row(
          children: [
            // Tombol Keranjang
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF2193B0)),
                onPressed: () async {
                   await _service.addToCart(widget.product);
                   if(mounted) {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Berhasil masuk keranjang!")));
                   }
                },
              ),
            ),
            const SizedBox(width: 15),
            // Tombol Beli Sekarang
            Expanded(
              child: ElevatedButton(
                // LOGIKA BARU:
                onPressed: () async {
                  // 1. Masukkan barang ke keranjang otomatis
                  await _service.addToCart(widget.product);
                  
                  if (!context.mounted) return;

                  // 2. Langsung pindah ke Halaman Checkout
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CheckoutScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2193B0),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Beli Sekarang", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}