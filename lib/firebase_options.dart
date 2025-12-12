// lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web platform is not supported for this demo.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'iOS platform is not supported for this demo.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'macOS platform is not supported for this demo.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'Windows platform is not supported for this demo.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'Linux platform is not supported for this demo.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    // 1. Salin 'Web API Key' dari Project Settings Firebase
    apiKey: 'AIzaSyBUWkz5BWmxOzz3Fy7dIUQvEDwvQqpFZek', 
    
    // 2. Salin 'App ID' dari Project Settings Firebase (Mulai dengan 1:...)
    appId: '1:295147074214:android:b22f336e57fb5186453a67', 
    
    // 3. Project ID Anda (Sudah saya isikan berdasarkan link Anda)
    projectId: 'sepatu-app-a76ef', 
    
    messagingSenderId: '1234567890', // Bisa diisi random jika tidak pakai notifikasi
    storageBucket: 'sepatu-app-a76ef.appspot.com',
    
    // 4. URL Database Khusus Anda (Sudah saya isikan)
    databaseURL: 'https://sepatu-app-a76ef-default-rtdb.asia-southeast1.firebasedatabase.app',
  );
}