// lib/main.dart

import 'package:flutter/material.dart';
import 'package:sepatu_app/screens/dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Katalog Sepatu',
      theme: ThemeData(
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
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF2193B0), width: 2),
          ),
        ),
        appBarTheme: const AppBarTheme(
            foregroundColor: Colors.white,
        ),
      ),
      home: const DashboardScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}