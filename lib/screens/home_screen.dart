import 'package:flutter/material.dart';
import 'package:sepatu_app/screens/home_content.dart'; // Nanti kita pisah konten home
import 'package:sepatu_app/screens/wishlist_screen.dart';
import 'package:sepatu_app/screens/cart_screen.dart';

// KITA BUAT WIDGET BARU UNTUK ISI HOME AGAR RAPI
// (Simpan file ini tetap bernama home_screen.dart)

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // Daftar Halaman
  final List<Widget> _pages = [
    const HomeContent(),     // Halaman 0: Home (Isi Produk)
    const WishlistScreen(),  // Halaman 1: Wishlist
    const CartScreen(),      // Halaman 2: Keranjang
    const Center(child: Text("Profil (Belum dibuat)")), // Halaman 3
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Body berubah sesuai tab yang dipilih
      body: _pages[_currentIndex],
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFFF6B6B),
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favorite', activeIcon: Icon(Icons.favorite)),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Cart', activeIcon: Icon(Icons.shopping_cart)),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}