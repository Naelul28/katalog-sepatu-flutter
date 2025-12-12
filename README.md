# 👟 Aplikasi Katalog Sepatu (Flutter & Firebase)

Aplikasi mobile E-Commerce sederhana untuk katalog dan penjualan sepatu. Aplikasi ini dibangun menggunakan **Flutter** dan terintegrasi dengan **Firebase Realtime Database** sebagai backend (Serverless).

## 📱 Fitur Utama

* **Manajemen Produk (CRUD):** Admin dapat menambah, mengedit, dan melihat daftar sepatu.
* **Penyimpanan Gambar Base64:** Upload gambar dari galeri HP dan disimpan langsung ke Database Realtime (Tanpa Cloud Storage).
* **Realtime Database:** Data produk, keranjang, dan wishlist tersinkronisasi secara langsung.
* **Wishlist System:** Fitur menyukai produk (Like/Unlike).
* **Shopping Cart:** Menambahkan barang ke keranjang, mengubah jumlah (quantity), dan menghitung total harga otomatis.
* **Simulasi Checkout:** Input alamat pengiriman dengan visualisasi peta dan ringkasan pembayaran.

## 🛠️ Teknologi yang Digunakan

* **Frontend:** Flutter (Dart)
* **Backend:** Firebase Realtime Database
* **State Management:** `setState` (Native)
* **Plugins Utama:**
    * `firebase_core` & `firebase_database`: Koneksi ke Firebase.
    * `image_picker`: Mengambil gambar dari Galeri.
    * `intl`: Format mata uang Rupiah.

## 📸 Screenshots

| Home Screen | Detail Produk | Keranjang | Checkout |
|:---:|:---:|:---:|:---:|
| *(Taruh screenshot Home di sini)* | *(Taruh screenshot Detail di sini)* | *(Taruh screenshot Cart di sini)* | *(Taruh screenshot Checkout di sini)* |

## 🚀 Cara Menjalankan Project

1.  **Clone Repository**
    ```bash
    git clone [https://github.com/USERNAME_ANDA/nama-repo-anda.git](https://github.com/USERNAME_ANDA/nama-repo-anda.git)
    ```
2.  **Install Dependencies**
    ```bash
    flutter pub get
    ```
3.  **Konfigurasi Firebase**
    * Buat project di Firebase Console.
    * Download `google-services.json` dan taruh di `android/app/`.
    * Sesuaikan `lib/firebase_options.dart` dengan API Key Anda.
4.  **Jalankan Aplikasi**
    ```bash
    flutter run
    ```

---
**Dibuat oleh:** [Nama Anda] - [NIM Anda]