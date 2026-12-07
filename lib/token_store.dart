import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Pembungkus tipis di atas [FlutterSecureStorage] untuk menyimpan token.
///
/// Dengan membungkusnya, key tidak tersebar sebagai string di banyak tempat
/// dan storage mudah diganti saat testing.
class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<void> save(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// Mengembalikan `null` jika belum ada token tersimpan.
  Future<String?> read() => _storage.read(key: _tokenKey);

  Future<bool> exists() => _storage.containsKey(key: _tokenKey);

  Future<void> delete() => _storage.delete(key: _tokenKey);

  /// Menghapus semua data yang disimpan app ini di secure storage.
  Future<void> clearAll() => _storage.deleteAll();
}
