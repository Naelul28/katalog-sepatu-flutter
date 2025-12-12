import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Tambah ini
import 'package:sepatu_app/firebase_options.dart'; // Tambah ini
import 'package:sepatu_app/screens/dashboard_screen.dart';

// Ubah main jadi async
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Coba nyalakan Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("✅ FIREBASE BERHASIL KONEK!"); 
  } catch (e) {
    // Jika gagal, print errornya ke terminal (JANGAN BIARKAN CRASH)
    print("❌ ERROR FIREBASE: $e");
  }


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Sepatu',
      theme: ThemeData(
        // Tema Anda yang sudah bagus saya pertahankan
        primarySwatch: Colors.blue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2193B0),
          primary: const Color(0xFF2193B0),
          secondary: const Color(0xFF6DD5ED),
          background: Colors.grey[100],
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color(0xFF2193B0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2193B0), width: 2),
          ),
        ),
        appBarTheme: const AppBarTheme(foregroundColor: Colors.white),
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}