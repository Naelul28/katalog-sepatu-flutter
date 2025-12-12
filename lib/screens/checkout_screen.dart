import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sepatu_app/services/interaction_service.dart';


class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final DatabaseReference _cartRef = FirebaseDatabase.instance.ref('carts');
  final InteractionService _service = InteractionService();
  final _addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  
  // Format Mata Uang
  final currencyFormat = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Map<String, dynamic> _checkoutItems = {};
  double _totalPrice = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCheckoutItems();
  }

  void _loadCheckoutItems() {
    _cartRef.onValue.listen((event) {
      if (event.snapshot.exists) {
        final data = Map<String, dynamic>.from(event.snapshot.value as Map);
        
        // Filter: Hanya ambil barang yang dicentang (isChecked == true)
        Map<String, dynamic> filteredItems = {};
        double tempTotal = 0;

        data.forEach((key, value) {
          if (value['isChecked'] == true) {
            filteredItems[key] = value;
            tempTotal += (value['price'] * value['quantity']);
          }
        });

        if (mounted) {
          setState(() {
            _checkoutItems = filteredItems;
            _totalPrice = tempTotal;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _checkoutItems = {};
            _totalPrice = 0;
            _isLoading = false;
          });
        }
      }
    });
  }

  void _processPayment() {
    if (!_formKey.currentState!.validate()) return;

    // Tampilkan Popup Sukses
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Column(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 10),
            Text("Pembayaran Berhasil!", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          "Terima kasih telah berbelanja.\nBarang akan segera dikirim ke:\n\n${_addressController.text}",
          textAlign: TextAlign.center,
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2193B0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              // 1. Bersihkan Keranjang (Hapus data di Firebase)
              await _service.clearCart();
              
              if (!mounted) return;
              // 2. Tutup Dialog
              Navigator.of(ctx).pop(); 
              // 3. Kembali ke Home
              Navigator.of(context).pop(); 
            },
            child: const Text("OK, Mantap!", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _checkoutItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.remove_shopping_cart, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 10),
                      const Text("Tidak ada barang yang di-checkout", style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. SECTION ALAMAT (Simulasi Maps)
                        const Text("Alamat Pengiriman", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            children: [
                              // Simulasi Visual Maps
                              Container(
                                height: 100,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(10),
                                  image: const DecorationImage(
                                    image: NetworkImage("https://mt.google.com/vt/lyrs=m&x=1325&y=3143&z=13"), // Gambar peta statis dummy
                                    fit: BoxFit.cover,
                                    opacity: 0.6
                                  )
                                ),
                                child: const Center(
                                  child: Icon(Icons.location_on, color: Colors.red, size: 40),
                                ),
                              ),
                              const SizedBox(height: 15),
                              TextFormField(
                                controller: _addressController,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  hintText: 'Masukkan alamat lengkap & patokan...',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.home_work_outlined),
                                  contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
                                ),
                                validator: (val) => val!.isEmpty ? 'Alamat wajib diisi' : null,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),

                        // 2. PREVIEW BARANG
                        const Text("Barang yang dibeli", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _checkoutItems.length,
                          itemBuilder: (context, index) {
                            final key = _checkoutItems.keys.elementAt(index);
                            final item = _checkoutItems[key];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: SizedBox(
                                      width: 60, height: 60,
                                      child: item['image_url'].startsWith('http')
                                          ? Image.network(item['image_url'], fit: BoxFit.cover)
                                          : Image.memory(base64Decode(item['image_url']), fit: BoxFit.cover),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                        Text("${item['quantity']} x ${currencyFormat.format(item['price'])}", style: const TextStyle(color: Colors.grey)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    currencyFormat.format(item['price'] * item['quantity']),
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2193B0)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 25),

                        // 3. RINGKASAN PEMBAYARAN
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("Subtotal Produk"),
                                  Text(currencyFormat.format(_totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: const [
                                  Text("Biaya Pengiriman"),
                                  Text("Rp 0 (Gratis)", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("Total Tagihan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  Text(currencyFormat.format(_totalPrice), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFF6B6B))),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      
      // TOMBOL BAYAR
      bottomNavigationBar: _checkoutItems.isEmpty ? null : Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: ElevatedButton(
          onPressed: _processPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2193B0), // Warna Tema Biru
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text("Bayar Sekarang", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }
}