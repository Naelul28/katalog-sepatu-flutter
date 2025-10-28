// lib/screens/product_list_screen.dart

import 'package:flutter/material.dart';
import 'package:sepatu_app/models/product.dart';
import 'package:sepatu_app/screens/product_detail_screen.dart';
import 'package:sepatu_app/screens/product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  
  final List<Product> _products = [
    
    Product(
      id: '1',
      name: 'Running Shoes',
      brand: 'Nike',
      imageUrl:
          'assets/images/lari_nike.jpg',
      description:
          'Sepatu lari yang nyaman dengan bantalan empuk dan desain yang ringan, cocok untuk lari jarak jauh maupun pendek.',
    ),
    Product(
      id: '2',
      name: 'Classic Sandals',
      brand: 'Birkenstock',
      imageUrl:
          'assets/images/sandal_birkenstock.jpg',
      description:
          'Sandal klasik yang ikonik dengan footbed anatomis untuk kenyamanan maksimal sepanjang hari.',
    ),
  ];

  
  void _addItem() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProductFormScreen()),
    );

    if (result != null && result is Product) {
      setState(() {
        _products.add(result);
      });
    }
  }

 
  void _editItem(int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductFormScreen(product: _products[index]),
      ),
    );

    if (result != null && result is Product) {
      setState(() {
        _products[index] = result;
      });
    }
  }

  // Fungsi untuk menghapus data
  void _deleteItem(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus "${_products[index].name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _products.removeAt(index);
              });
              Navigator.of(ctx).pop();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Produk'),
        backgroundColor: const Color(0xFF2193B0),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addItem,
          ),
        ],
      ),
      body: _products.isEmpty
          ? const Center(
              child: Text(
              'Belum ada produk. Silakan tambahkan.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ))
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _products.length,
              itemBuilder: (context, index) {
                final product = _products[index];
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(10.0),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8.0),
                      child: Image.asset(
                        product.imageUrl,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image, size: 60),
                      ),
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(product.brand),
                    trailing: PopupMenuButton(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editItem(index);
                        } else if (value == 'delete') {
                          _deleteItem(index);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Hapus'),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              ProductDetailScreen(product: product),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}