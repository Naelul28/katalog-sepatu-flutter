import 'dart:convert'; // Import Penting untuk ubah gambar jadi teks
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sepatu_app/models/product.dart';
import 'package:sepatu_app/services/product_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;

  // Variabel Gambar
  File? _imageFile; 
  String? _currentImageUrl; // Bisa URL (http) atau Base64 (teks panjang)
  
  String _selectedCategory = 'Footwear';
  final List<String> _categories = ['Footwear', 'Watch', 'Bag'];
  bool _isLoading = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _brandController = TextEditingController(text: widget.product?.brand ?? '');
    _priceController = TextEditingController(text: widget.product?.price.toString() ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
    
    if (_isEditing) {
      _currentImageUrl = widget.product!.imageUrl;
      _selectedCategory = widget.product!.category;
    }
  }

  // Fungsi: Ambil Gambar dari Galeri
  // Ganti fungsi _pickImage yang lama dengan yang ini:
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      
      // === SETTING KOMPRESI EKSTREM ===
      maxWidth: 400,       // Lebar dipaksa cuma 400px (Kecil & Ringan)
      maxHeight: 400,      // Tinggi dipaksa cuma 400px
      imageQuality: 10,    // Kualitas diturunkan jadi 10% 
      // ================================
    );

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      // Kita print ukurannya biar Anda tahu bedanya
      print("✅ Gambar berhasil dipilih! Ukuran file: ${await _imageFile!.length()} bytes");
    }
  }

  // Fungsi: Ubah Gambar jadi Teks Base64
  Future<String?> _imageToBase64() async {
    if (_imageFile == null) return _currentImageUrl; 

    try {
      final bytes = await _imageFile!.readAsBytes();
      String base64String = base64Encode(bytes);
      return base64String;
    } catch (e) {
      print("Error Convert: $e");
      return null;
    }
  }

  Future<void> _saveForm() async {
    if (_formKey.currentState!.validate()) {
      if (_imageFile == null && _currentImageUrl == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mohon pilih gambar')),
        );
        return;
      }

      setState(() => _isLoading = true);

      // 1. Ubah Gambar jadi Teks
      String? finalImageString = await _imageToBase64();

      if (finalImageString == null) {
        setState(() => _isLoading = false);
        return;
      }

      // 2. Simpan ke Database
      final service = ProductService();
      final productData = Product(
        id: _isEditing ? widget.product!.id : '',
        name: _nameController.text,
        brand: _brandController.text,
        price: double.parse(_priceController.text),
        category: _selectedCategory,
        imageUrl: finalImageString, // Simpan teks panjang ini
        description: _descriptionController.text,
      );

      bool success;
      if (_isEditing) {
        success = await service.updateProduct(productData);
      } else {
        success = await service.addProduct(productData);
      }

      setState(() => _isLoading = false);

      if (success && mounted) {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fungsi bantuan untuk menampilkan gambar di form (bisa file, http, atau base64)
    Widget buildPreviewImage() {
      if (_imageFile != null) {
        return Image.file(_imageFile!, fit: BoxFit.cover);
      }
      if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
        // Cek apakah URL internet atau Base64
        if (_currentImageUrl!.startsWith('http')) {
          return Image.network(_currentImageUrl!, fit: BoxFit.cover);
        } else {
          try {
             return Image.memory(base64Decode(_currentImageUrl!), fit: BoxFit.cover);
          } catch (e) {
             return const Icon(Icons.broken_image);
          }
        }
      }
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
          Text("Ketuk untuk upload gambar"),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Produk' : 'Tambah Produk'),
        backgroundColor: const Color(0xFF2193B0),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: buildPreviewImage(),
                ),
              ),
              const SizedBox(height: 20),
              // ... Input field lainnya SAMA PERSIS seperti sebelumnya ...
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama'), validator: (v) => v!.isEmpty ? 'Isi' : null),
              const SizedBox(height: 10),
              TextFormField(controller: _brandController, decoration: const InputDecoration(labelText: 'Brand'), validator: (v) => v!.isEmpty ? 'Isi' : null),
              const SizedBox(height: 10),
              TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Harga'), keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v!),
              ),
              const SizedBox(height: 10),
              TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Deskripsi'), maxLines: 3),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveForm,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2193B0)),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}