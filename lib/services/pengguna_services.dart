import 'dart:convert';
import 'dart:io';
import 'package:pos/models/User.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class PenggunaServices {
  final MainServices services = MainServices();

  Future<List<User>> getAllKaryawan() async {
    try {
      final baseUrl = services.baseUrl;
      final headers = await services.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/pengguna'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List).map((item) => User.fromJson(item)).toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  Future<bool> addKaryawan(
    String nama,
    String email,
    String jabatan,
    String noHp,
    String alamat,
    String password,
    File? image,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/pengguna'),
        body: jsonEncode({
          'role': jabatan,
          'name': nama,
          'address': alamat,
          'phone': noHp,
          'email': email,
          'password': password,
        }),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  Future<Map<String, dynamic>> updateKaryawan(
    int id,
    String nama,
    String email,
    String jabatan,
    String noHp,
    String alamat,
    bool? status,
    File? image,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      var uri = Uri.parse('${services.baseUrl}/pengguna/$id');
      var request = http.MultipartRequest('POST', uri);

      // kebutuhan method untuk rute resources
      request.fields['_method'] = 'PUT'; // <--- penting untuk Laravel!

      // Tambahkan data form biasa
      request.fields['name'] = nama;
      request.fields['address'] = alamat;
      request.fields['phone'] = noHp;
      request.fields['email'] = email;
      request.fields['role'] = jabatan;

      // Tambahkan file jika ada
      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            image.path,
            filename: image.path.split('/').last,
          ),
        );
      }

      // Tambahkan headers jika perlu
      request.headers.addAll(headers);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // final responseBody = json.decode(response.body);
        print("Berhasil: ${response.body}");
        Map<String, dynamic> responseData = json.decode(response.body);

        // bisa gunakan responseBody untuk feedback
        return {'success': true, 'data': responseData['data']};
      } else {
        print("Gagal: ${response.body}");
        return {'success': false};
      }
    } catch (e) {
      print("Error: $e");
      return {'success': false};
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/pengguna/change-password'),
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
        }),
        headers: headers,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Password berhasil diubah',
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? 'Gagal mengubah password',
        };
      }
    } catch (e) {
      print('Error change password: $e');
      return {'success': false, 'message': 'Terjadi kesalahan server'};
    }
  }
}
