# Flutter Secure Storage

![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)

Contoh sederhana menyimpan **data sensitif** (token login, API key) di Flutter dengan [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage). Data dienkripsi dan disimpan di Keystore (Android) atau Keychain (iOS), bukan sebagai teks biasa.

<!-- Ganti dengan screenshot / GIF demo -->
<!-- ![Demo](docs/demo.gif) -->

## Kenapa tidak pakai SharedPreferences?

`shared_preferences` menyimpan data sebagai **teks biasa**. Siapa pun yang bisa membuka file app (perangkat root, backup, atau debugging) dapat membacanya langsung. Untuk token atau password, itu tidak aman.

|                | `shared_preferences`          | `flutter_secure_storage`        |
| -------------- | ----------------------------- | ------------------------------- |
| Enkripsi       | Tidak ada                     | Ya                              |
| Kunci enkripsi | -                             | Disimpan di Keystore / Keychain |
| Cocok untuk    | Tema, bahasa, flag onboarding | Token, password, API key        |
| Kecepatan      | Cepat                         | Lebih lambat (operasi kripto)   |

Aturan praktisnya: simpan di secure storage hanya data yang rahasia, sisanya cukup di `shared_preferences`.

## Demo

1. Ketik token, lalu tekan **Simpan**.
2. Status berubah menjadi **Tersimpan**. Nilainya disamarkan, tekan ikon mata untuk menampilkan.
3. Tutup app sepenuhnya lalu buka lagi. Token tetap ada.
4. Tekan **Hapus** untuk menghapus token.

## Cara menjalankan

Prasyarat: Flutter SDK 3.41+ dan emulator atau perangkat.

```bash
git clone https://github.com/aamfahrur/flutter_secure_storage.git
cd flutter_secure_storage
flutter pub get
flutter run
```

Menjalankan tes:

```bash
flutter test
```

## Cara kerja

### Alur data

```
write(key, value)
   │
   ▼
 Plugin (platform channel)
   │
   ├─ Android: kunci RSA di Android Keystore
   │            └─ membungkus kunci AES-GCM
   │                  └─ mengenkripsi value → disimpan di SharedPreferences
   │
   └─ iOS/macOS: nilai disimpan langsung di Keychain
```

- **Android:** sejak v10, kunci AES-GCM dibungkus dengan kunci RSA OAEP yang hidup di Android Keystore. Kunci RSA tidak pernah keluar dari Keystore, sehingga data terenkripsi yang tersalin tanpa kunci itu tidak bisa dibuka.
- **iOS / macOS:** memakai Keychain milik sistem. Kapan nilai bisa diakses diatur lewat `accessibility` (mis. `first_unlock` agar bisa dibaca saat app di background).
- **Windows, Linux, Web:** memakai mekanisme aman bawaan platform masing-masing. Di Web, hanya berjalan di HTTPS atau localhost.

### Kode

Seluruh akses ke storage dibungkus di [lib/token_store.dart](lib/token_store.dart), sehingga key tidak tersebar di banyak tempat dan storage mudah diganti saat testing.

```dart
final storage = FlutterSecureStorage();

await storage.write(key: 'auth_token', value: 'abc123'); // simpan
final token = await storage.read(key: 'auth_token');     // baca (null jika kosong)
final ada = await storage.containsKey(key: 'auth_token');
await storage.delete(key: 'auth_token');                 // hapus satu key
await storage.deleteAll();                               // hapus semua
```

Semua method bersifat `async`. Panggil `WidgetsFlutterBinding.ensureInitialized()` di `main()` sebelum memakai plugin ini, seperti di [lib/main.dart](lib/main.dart).

## Konfigurasi penting

### Android

- **`minSdk` 23 atau lebih** (Android 6.0). Flutter terbaru sudah memenuhi ini secara default.
- **Matikan auto backup.** Di [AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) sudah ditambahkan `android:allowBackup="false"`. Tanpa ini, data terenkripsi bisa ikut ter-restore ke perangkat lain tanpa kunci Keystore-nya dan memicu error `InvalidKeyException: Failed to unwrap key`.

### iOS

- Data Keychain **bisa bertahan setelah app di-uninstall**. Jika perlu, hapus saat first launch.

### Opsi tambahan

```dart
// Biometrik di Android
FlutterSecureStorage(
  aOptions: AndroidOptions.biometric(
    enforceBiometrics: false,
    biometricPromptTitle: 'Verifikasi untuk mengakses data',
  ),
);

// Akses saat app di background di iOS
await storage.write(
  key: 'k',
  value: 'v',
  iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
);
```

## Keterbatasan

Secure storage bukan jaminan mutlak. Pada perangkat yang di-root atau di-jailbreak, penyerang yang cukup mampu masih bisa mengekstrak data. Jangan menyimpan lebih dari yang diperlukan, dan utamakan token berumur pendek yang bisa dicabut dari server.

## Struktur project

```
lib/
├── main.dart                 # entry point & tema
├── secure_storage_page.dart  # halaman demo
└── token_store.dart          # pembungkus FlutterSecureStorage
test/
└── widget_test.dart          # unit test + widget test (storage di-mock)
```

## Pengujian

Tes memakai `FlutterSecureStorage.setMockInitialValues()` sehingga berjalan tanpa emulator dan tanpa platform channel.

## Troubleshooting

**Nama project sama dengan nama package**
Dart tidak mengizinkan package bernama sama dengan dependensinya. Karena itu nama package di `pubspec.yaml` adalah `flutter_secure_storage_demo`, sedangkan nama repo tetap `flutter_secure_storage`.

## Lisensi

MIT
