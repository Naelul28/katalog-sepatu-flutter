import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sepatu_app/services/interaction_service.dart';
import 'package:sepatu_app/screens/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final DatabaseReference _cartRef = FirebaseDatabase.instance.ref('carts');
  final InteractionService _service = InteractionService();
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Map<String, dynamic> _cartItems = {};
  double _totalPrice = 0;
  bool _isAllChecked = true;

  @override
  void initState() {
    super.initState();
    // Mendengarkan perubahan data Realtime
    _cartRef.onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        setState(() {
          _cartItems = data;
          _calculateTotal();
        });
      } else {
        setState(() {
          _cartItems = {};
          _totalPrice = 0;
        });
      }
    });
  }

  void _calculateTotal() {
    double tempTotal = 0;
    _cartItems.forEach((key, value) {
      if (value['isChecked'] == true) {
        tempTotal += (value['price'] * value['quantity']);
      }
    });
    _totalPrice = tempTotal;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Keranjang', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _cartItems.isEmpty
          ? const Center(child: Text("Keranjang kosong"))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 100), // Ruang untuk bottom bar
              itemCount: _cartItems.length,
              itemBuilder: (context, index) {
                final key = _cartItems.keys.elementAt(index);
                final item = _cartItems[key];
                
                return Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  color: Colors.white,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Checkbox
                      Checkbox(
                        activeColor: const Color(0xFFFF6B6B),
                        value: item['isChecked'] ?? true,
                        onChanged: (val) {
                          _cartRef.child(key).update({'isChecked': val});
                        },
                      ),
                      
                      // 2. Gambar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 80, height: 80,
                          child: item['image_url'].startsWith('http')
                            ? Image.network(item['image_url'], fit: BoxFit.cover)
                            : Image.memory(base64Decode(item['image_url']), fit: BoxFit.cover),
                        ),
                      ),
                      
                      const SizedBox(width: 10),

                      // 3. Detail Produk & Counter
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14), maxLines: 2, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 5),
                            const Text("Gratis Ongkir", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            Text(currencyFormat.format(item['price']), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                // Tombol Hapus (Tong Sampah)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.grey),
                                  onPressed: () => _service.removeFromCart(key),
                                ),
                                // Counter (- 1 +)
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Row(
                                    children: [
                                      InkWell(
                                        onTap: () => _service.updateCartQuantity(key, item['quantity'] - 1),
                                        child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text("-")),
                                      ),
                                      Text("${item['quantity']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                                      InkWell(
                                        onTap: () => _service.updateCartQuantity(key, item['quantity'] + 1),
                                        child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text("+")),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 15),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      
      // Bottom Bar (Total & Beli)
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Total Harga", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(currencyFormat.format(_totalPrice), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color.fromARGB(255, 96, 195, 121))),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              // LOGIKA BARU: Cek dulu total harga
              onPressed: _totalPrice == 0 
                  ? null // Jika 0, tombol mati (abu-abu)
                  : () {
                      // Jika ada isinya, pindah ke Checkout
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CheckoutScreen(),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2193B0),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("Beli", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}