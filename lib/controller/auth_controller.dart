// lib/controllers/auth_controller.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pos/services/auth_services.dart';
import 'package:pos/utils/secure_storage.dart'; // Import yang baru
import 'package:pos/utils/platform_helper.dart';

class AuthController extends ChangeNotifier {
  final AuthServices _authServices = AuthServices();
  // Hapus FlutterSecureStorage, ganti dengan SecureStorage dari utils
  // final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    setLoading(true);

    try {
      final result = await _authServices.login(identifier, password);

      if (result['success']) {
        await _saveCredentials(
          token: result['token'],
          user: result['user'],
          tenant: result['tenant'],
          outlet: result['outlet'],
        );

        // Simpan login time untuk web (untuk tracking expiry)
        if (PlatformHelper.isWeb) {
          await storage.write(
            key: '_login_time',
            value: DateTime.now().toIso8601String(),
          );
        }

        // Debug print
        await _printStoredCredentials();
      }

      return result;
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan saat menghubungkan ke server',
      };
    } finally {
      setLoading(false);
    }
  }

  Future<void> _saveCredentials({
    required String token,
    required dynamic user,
    required dynamic tenant,
    dynamic outlet,
  }) async {
    await storage.write(key: '_token', value: token);
    await storage.write(key: '_user', value: jsonEncode(user));
    await storage.write(key: '_tenant', value: jsonEncode(tenant));

    if (outlet != null) {
      await storage.write(key: '_outlet', value: jsonEncode(outlet));
    }
  }

  Future<void> _printStoredCredentials() async {
    String? token = await storage.read(key: '_token');
    String? user = await storage.read(key: '_user');
    String? tenant = await storage.read(key: '_tenant');
    String? outlet = await storage.read(key: '_outlet');

    print("token terpasang : $token");
    print("user terpasang : $user");
    print("tenant terpasang : $tenant");
    print("outlet terpasang : $outlet");
    print("Platform: ${PlatformHelper.getPlatformType()}");
  }

  Future<bool> isLoggedIn() async {
    String? token = await storage.read(key: '_token');
    return token != null && token.isNotEmpty;
  }

  /// Method untuk handle token expired (dipanggil dari API interceptor)
  Future<void> handleTokenExpired() async {
    print('Token expired, logging out...');
    await logout();
  }

  Future<void> logout() async {
    // Panggil logout API jika perlu
    try {
      await _authServices.logout();
    } catch (e) {
      print('Error during logout API call: $e');
    }

    // Hapus semua data lokal
    await storage.delete(key: '_token');
    await storage.delete(key: '_user');
    await storage.delete(key: '_tenant');
    await storage.delete(key: '_outlet');
    await storage.delete(key: '_login_time');

    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
