# FP PBB - Flutter Firebase Auth & Firestore

Project ini adalah aplikasi Flutter yang mengimplementasikan sistem manajemen pengguna (Autentikasi & Database) menggunakan **Firebase**. Aplikasi ini dirancang untuk menangani pendaftaran pengguna dengan peran tertentu (Admin/User) dan menyimpan data tambahan ke **Cloud Firestore**.

## 🌟 Fitur Utama

- **Autentikasi Email & Password**: Menggunakan Firebase Authentication.
- **Manajemen Role**: Mendukung role `Admin` dan `User` yang dipilih saat registrasi.
- **Sinkronisasi Firestore**: Data profil pengguna (Nama, Email, Role) disimpan secara otomatis ke koleksi `users`.
- **Reactive UI**: Status login dipantau secara real-time menggunakan `authStateChanges()`.
- **Manajemen State**: Implementasi `UserService` untuk operasi CRUD (Create, Read, Update, Deactivate) pada data pengguna.

## 🛠️ Teknologi yang Digunakan

- **Frontend**: Flutter (Dart)
- **Backend**: 
  - **Firebase Auth**: Untuk manajemen sesi pengguna.
  - **Cloud Firestore**: Untuk penyimpanan database NoSQL.
- **Plugins Utama**:
  - `firebase_core`, `firebase_auth`, `cloud_firestore`

## 📁 Struktur Folder Penting

- `lib/main.dart`: Inisialisasi Firebase dan konfigurasi rute aplikasi (`login`, `register`, `home`).
- `lib/screens/`: 
  - `login.dart`: Halaman masuk.
  - `register.dart`: Halaman pendaftaran dengan pilihan role.
  - `home.dart`: Halaman utama setelah berhasil login.
- `lib/user_model.dart`: Definisi struktur data pengguna.
- `lib/user_service.dart`: Logika bisnis untuk interaksi dengan Firestore.

## 🚀 Cara Menjalankan Project

### 1. Prasyarat
- Pastikan Flutter SDK sudah terinstal (`flutter --version`).
- Pastikan Firebase CLI sudah terinstal jika ingin mengubah konfigurasi.

### 2. Setup Project
Jalankan perintah berikut untuk mengunduh library yang dibutuhkan:
```bash
flutter pub get
```

### 3. Konfigurasi Firebase
Aplikasi ini sudah dikonfigurasi menggunakan `firebase_options.dart`. Pastikan Anda memiliki akses ke project Firebase terkait atau buat project baru dan jalankan:
```bash
flutterfire configure
```

### 4. Menjalankan Aplikasi
Pilih emulator atau perangkat fisik, lalu jalankan:
```bash
flutter run
```

## 📱 Catatan untuk iOS
Jika Anda menjalankan di iOS, pastikan untuk melakukan `pod install` di dalam direktori `ios/`:
```bash
cd ios
pod install
cd ..
```
*Pastikan file `GoogleService-Info.plist` sudah ada di folder `ios/Runner/`.*
