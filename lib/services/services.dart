import 'dart:convert';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Toko.dart';
import 'package:pos/models/User.dart';
import 'package:pos/utils/secure_storage.dart'; // Import SecureStorage yang support web & mobile

class MainServices {
  // Gunakan instance global storage dari secure_storage.dart
  // Tidak perlu create instance baru

  final String url = "https://aljava-api.hailpos.com";
  final String baseUrl = "https://aljava-api.hailpos.com/api";

  /// Mendapatkan headers untuk authentication
  /// Support untuk mobile native (FlutterSecureStorage) dan web (SharedPreferences)
  Future<Map<String, String>> getAuthHeaders() async {
    String? authToken = await storage.read(key: '_token');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    print('Auth Token: $authToken');

    if (authToken != null && authToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }

    return headers;
  }

  /// Mendapatkan data user dari storage
  /// Returns User object jika ada, null jika tidak ada
  Future<User?> getUser() async {
    try {
      String? userJson = await storage.read(key: '_user');

      if (userJson != null && userJson.isNotEmpty) {
        return User.fromJson(jsonDecode(userJson));
      }

      return null;
    } catch (e) {
      print('Error getting user from storage: $e');
      return null;
    }
  }

  /// Mendapatkan data outlet dari storage
  /// Returns Outlet object jika ada, null jika tidak ada
  Future<Outlet?> getOutlet() async {
    try {
      String? outletJson = await storage.read(key: '_outlet');

      if (outletJson != null && outletJson.isNotEmpty) {
        return Outlet.fromJson(jsonDecode(outletJson));
      }

      return null;
    } catch (e) {
      print('Error getting outlet from storage: $e');
      return null;
    }
  }

  /// Mendapatkan data tenant/toko dari storage
  /// Returns Toko object jika ada, null jika tidak ada
  Future<Toko?> getTenant() async {
    try {
      String? tenantJson = await storage.read(key: '_tenant');

      if (tenantJson != null && tenantJson.isNotEmpty) {
        return Toko.fromJson(jsonDecode(tenantJson));
      }

      return null;
    } catch (e) {
      print('Error getting tenant from storage: $e');
      return null;
    }
  }

  /// Mendapatkan inventory method dari tenant settings
  /// Returns string inventory method atau empty string jika tidak ada
  Future<String?> getInventoryMethod() async {
    try {
      String? tenantJson = await storage.read(key: '_tenant');

      if (tenantJson == null || tenantJson.isEmpty) {
        print('Tenant data not found in storage');
        return "";
      }

      final toko = Toko.fromJson(jsonDecode(tenantJson));
      String? inventoryMethod = toko.inventoryMethod;

      print("Inventory method: $inventoryMethod");

      return inventoryMethod ?? "";
    } catch (e) {
      print('Error getting inventory method: $e');
      return "";
    }
  }

  /// Mendapatkan make to method dari tenant settings
  /// Returns string make to method atau empty string jika tidak ada
  Future<String?> getMakeToMethod() async {
    try {
      String? tenantJson = await storage.read(key: '_tenant');

      if (tenantJson == null || tenantJson.isEmpty) {
        print('Tenant data not found in storage');
        return "";
      }

      final toko = Toko.fromJson(jsonDecode(tenantJson));
      String? makeToMethod = toko.makeToMethod;

      return makeToMethod ?? "";
    } catch (e) {
      print('Error getting make to method: $e');
      return "";
    }
  }

  /// Helper method untuk cek apakah user sudah login
  Future<bool> isLoggedIn() async {
    String? token = await storage.read(key: '_token');
    return token != null && token.isNotEmpty;
  }

  /// Helper method untuk cek apakah user memiliki outlet
  Future<bool> hasOutlet() async {
    String? outlet = await storage.read(key: '_outlet');
    return outlet != null && outlet.isNotEmpty;
  }

  /// Clear all stored data (untuk logout)
  Future<void> clearStorage() async {
    await storage.delete(key: '_token');
    await storage.delete(key: '_user');
    await storage.delete(key: '_tenant');
    await storage.delete(key: '_outlet');
    await storage.delete(key: '_login_time');
    print('All storage data cleared');
  }

  Future<String> getDeviceUUID() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      return android.id; // ANDROID_ID (stabil)
    }

    if (Platform.isIOS) {
      final ios = await deviceInfo.iosInfo;
      return ios.identifierForVendor ?? 'UNKNOWN-IOS';
    }

    return 'UNKNOWN-DEVICE';
  }

  Future<int> getPrinterWidth() async {
    final value = await storage.read(key: StorageKeys.printerWidth);

    if (value == null) {
      return 58; // default aman
    }

    return int.tryParse(value) ?? 58;
  }
}
