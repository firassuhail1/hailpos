import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Abstraksi storage yang support mobile dan web
class SecureStorage {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  SharedPreferences? _prefs;

  /// Menulis data ke storage
  Future<void> write({required String key, required String value}) async {
    if (kIsWeb) {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setString(key, value);
    } else {
      await _secureStorage.write(key: key, value: value);
    }
  }

  /// Membaca data dari storage
  Future<String?> read({required String key}) async {
    if (kIsWeb) {
      _prefs ??= await SharedPreferences.getInstance();
      return _prefs!.getString(key);
    } else {
      return await _secureStorage.read(key: key);
    }
  }

  /// Menghapus data dari storage
  Future<void> delete({required String key}) async {
    if (kIsWeb) {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.remove(key);
    } else {
      await _secureStorage.delete(key: key);
    }
  }

  /// Menghapus semua data dari storage
  Future<void> deleteAll() async {
    if (kIsWeb) {
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.clear();
    } else {
      await _secureStorage.deleteAll();
    }
  }
}

class StorageKeys {
  static const printerWidth = 'printer_width';
  static const deviceUUID = 'device_uuid';
}

// Instance global (seperti yang Anda punya sebelumnya)
SecureStorage storage = SecureStorage();
