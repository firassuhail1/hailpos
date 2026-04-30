// lib/services/auth_services.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/services/services.dart';
import 'package:pos/utils/secure_storage.dart'; // Import yang baru
import 'package:pos/utils/platform_helper.dart';

class AuthServices {
  final MainServices services = MainServices();
  // Tidak perlu deklarasi storage lagi, langsung pakai yang global

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    // final url = Uri.parse("${services.baseUrl}/web/login"); // aktifkan jika ini di build flutter web
    final url = Uri.parse("${services.baseUrl}/login");

    // Kirim platform info ke backend
    final requestBody = {
      'identifier': identifier,
      'password': password,
      'platform': PlatformHelper.getPlatformType(), // 'web', 'android', 'ios'
      'device_name': PlatformHelper.getDeviceInfo(),
    };

    final response = await http.post(
      url,
      body: jsonEncode(requestBody),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'X-Platform': PlatformHelper.getPlatformType(), // Header tambahan
      },
    );

    print('erss : ${response.body}');
    if (response.statusCode == 200) {
      print("response dari flutter : ${response.body}");
      Map<String, dynamic> responseData = json.decode(response.body);

      return {
        'success': true,
        'message': 'Berhasil masuk ke aplikasi.',
        'token': responseData['token_user'],
        'user': responseData['data'],
        'tenant': responseData['tenant'],
        'outlet': responseData['outlet'],
      };
    } else if (response.statusCode == 405) {
      return {
        'success': false,
        'message': 'Gagal masuk, periksa kode akses toko anda.',
      };
    } else {
      return {
        'success': false,
        'message': 'Gagal masuk, periksa email dan password anda.',
      };
    }
  }

  Future<bool> logout() async {
    final headers = await services.getAuthHeaders();

    // Tambahkan platform info
    headers['X-Platform'] = PlatformHelper.getPlatformType();

    final url = Uri.parse('${services.baseUrl}/logout');

    try {
      final response = await http.post(url, headers: headers);

      if (response.statusCode == 200) {
        // Logout sukses di server, hapus data lokal
        await storage.delete(key: '_token');
        await storage.delete(key: '_user');
        await storage.delete(key: '_tenant');
        await storage.delete(key: '_outlet');
        await storage.delete(key: '_login_time');

        print('Logout successful on server and client.');
        return true;
      } else {
        // Handle error jika server gagal mencabut token
        print(
          'Failed to logout on server: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print('Error during logout API call: $e');
      return false;
    }
  }
}
