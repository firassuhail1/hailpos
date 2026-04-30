import 'dart:convert';
import 'dart:io';
import 'package:pos/models/Toko.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

final MainServices services = MainServices();

class TenantServices {
  Future<Map<String, dynamic>> registerTenant({
    // Step 1: Info Toko
    required String storeName,
    required String jenisToko,
    String? kategoriBisnis,

    // Step 2: Info Pemilik
    required String ownerName,
    String? ownerBirthDate,
    required String email,
    required String noHp,

    // Step 3: Alamat
    required String provinsi,
    required String kota,
    required String kecamatan,
    String? desa,
    required String alamat,
    String? kodePos,

    // Step 4: Data KYC
    required String nik,
    required File ktpImage,
    String? npwp,
    File? npwpImage,

    // Step 5: Info Bank
    required String bankName,
    required String bankAccountNumber,
    required String bankAccountName,
    File? bankBookImage,

    // Step 6: Settings
    bool statusActive = true,
    bool statusPublic = true,
    bool pembulatanHarga = true,
    bool deringScan = true,
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${services.baseUrl}/tenant'),
      );

      // Add text fields
      request.fields['store_name'] = storeName;
      request.fields['jenis_toko'] = jenisToko;
      if (kategoriBisnis != null)
        request.fields['kategori_bisnis'] = kategoriBisnis;

      request.fields['owner_name'] = ownerName;
      if (ownerBirthDate != null)
        request.fields['owner_birth_date'] = ownerBirthDate;
      request.fields['email'] = email;
      request.fields['no_hp'] = noHp;

      request.fields['provinsi'] = provinsi;
      request.fields['kota'] = kota;
      request.fields['kecamatan'] = kecamatan;
      if (desa != null) request.fields['desa'] = desa;
      request.fields['alamat'] = alamat;
      if (kodePos != null) request.fields['kode_pos'] = kodePos;

      request.fields['nik'] = nik;
      if (npwp != null) request.fields['npwp'] = npwp;

      request.fields['bank_name'] = bankName;
      request.fields['bank_account_number'] = bankAccountNumber;
      request.fields['bank_account_name'] = bankAccountName;

      request.fields['status_active'] = statusActive ? '1' : '0';
      request.fields['status_public'] = statusPublic ? '1' : '0';
      request.fields['pembulatan_harga'] = pembulatanHarga ? '1' : '0';
      request.fields['dering_scan'] = deringScan ? '1' : '0';

      // Add files
      request.files.add(
        await http.MultipartFile.fromPath('ktp_image', ktpImage.path),
      );

      if (npwpImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath('npwp_image', npwpImage.path),
        );
      }

      if (bankBookImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'bank_book_image',
            bankBookImage.path,
          ),
        );
      }

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        return {'success': true, 'data': json.decode(response.body)};
      } else {
        var errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Registrasi gagal',
          'errors': errorData['errors'] ?? {},
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }

  Future<Toko> editPengaturanTenant(int id, bool status, String field) async {
    final headers = await services.getAuthHeaders();

    final response = await http.put(
      Uri.parse('${services.baseUrl}/tenant/$id'),
      body: jsonEncode({'id': id, field: status ? 1 : 0}),
      headers: headers,
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);

      return Toko.fromJson(jsonData['data']);
    } else {
      throw Exception("Gagal mengupdate status tenant: ${response.body}");
    }
  }

  Future<Toko> editPengaturanOutlet(int id, bool status, String field) async {
    final headers = await services.getAuthHeaders();

    final response = await http.put(
      Uri.parse('${services.baseUrl}/outlet/$id'),
      body: jsonEncode({'id': id, field: status ? 1 : 0}),
      headers: headers,
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);

      return Toko.fromJson(jsonData['data']);
    } else {
      throw Exception("Gagal mengupdate status tenant: ${response.body}");
    }
  }

  Future<Toko> editInventoryMethod(int id, String method, String field) async {
    final headers = await services.getAuthHeaders();

    final response = await http.put(
      Uri.parse('${services.baseUrl}/tenant/$id'),
      body: jsonEncode({'id': id, field: method.toLowerCase()}),
      headers: headers,
    );

    print(response.body);
    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);

      return Toko.fromJson(jsonData['data']);
    } else {
      throw Exception("Gagal mengupdate status tenant: ${response.body}");
    }
  }

  Future<Toko> editMakeToMethod(int id, String method, String field) async {
    final headers = await services.getAuthHeaders();

    final response = await http.put(
      Uri.parse('${services.baseUrl}/tenant/$id'),
      body: jsonEncode({'id': id, field: method.toLowerCase()}),
      headers: headers,
    );

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);

      return Toko.fromJson(jsonData['data']);
    } else {
      throw Exception("Gagal mengupdate status tenant: ${response.body}");
    }
  }
}
