import 'dart:convert';
import 'package:pos/models/Supplier.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class SupplierServices {
  final MainServices services = MainServices();

  Future<List<Supplier>> getAllSupplier() async {
    try {
      final baseUrl = services.baseUrl;
      final headers = await services.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/supplier'),
        headers: headers,
      );

      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData = (data['data'] as List)
            .map((item) => Supplier.fromJson(item))
            .toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  Future<bool> addSupplier(String nama, String contactPerson, String email,
      String noHp, String alamat, String? notes) async {
    final headers = await services.getAuthHeaders();

    print('masuk ke add');
    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/supplier'),
        body: jsonEncode({
          'nama': nama,
          'contact_person': contactPerson,
          'alamat': alamat,
          'no_hp': noHp,
          'email': email,
          'notes': notes,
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

  Future<Map<String, dynamic>> updateSupplier(
    int id,
    String nama,
    String contactPerson,
    String email,
    String noHp,
    String alamat,
    String? notes,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      var uri = Uri.parse('${services.baseUrl}/supplier/$id');
      var request = http.MultipartRequest('POST', uri);

      // kebutuhan method untuk rute resources
      request.fields['_method'] = 'PUT'; // <--- penting untuk Laravel!

      // Tambahkan data form biasa
      request.fields['nama'] = nama;
      request.fields['contact_person'] = contactPerson;
      request.fields['alamat'] = alamat;
      request.fields['no_hp'] = noHp;
      request.fields['email'] = email;
      request.fields['notes'] = notes ?? "";

      // Tambahkan headers jika perlu
      request.headers.addAll(headers);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // final responseBody = json.decode(response.body);
        print("Berhasil: ${response.body}");
        Map<String, dynamic> responseData = json.decode(response.body);

        // bisa gunakan responseBody untuk feedback
        return {
          'success': true,
          'data': responseData['data'],
        };
      } else {
        print("Gagal: ${response.body}");
        return {
          'success': false,
        };
      }
    } catch (e) {
      print("Error: $e");
      return {
        'success': false,
      };
    }
  }
}
