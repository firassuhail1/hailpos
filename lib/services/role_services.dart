import 'dart:convert';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Role.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class RoleService {
  final MainServices services = MainServices();

  Future<List<Role>> getAllRoles() async {
    try {
      final baseUrl = services.baseUrl;
      final headers = await services.getAuthHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/roles'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List).map((item) => Role.fromJson(item)).toList();

        return responseData;
      } else {
        throw Exception('Error status code');
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  Future<bool> addOutlet(Outlet outlet) async {
    final baseUrl = services.baseUrl;
    final headers = await services.getAuthHeaders();

    final imageFile = outlet.imageOutlet;

    try {
      var uri = Uri.parse('$baseUrl/outlets');
      var request = http.MultipartRequest('POST', uri);

      // Tambahkan data form biasa
      request.fields['outlet_name'] = outlet.outletName;
      request.fields['province'] = outlet.provinsi ?? "";
      request.fields['city'] = outlet.kota ?? "";
      request.fields['district'] = outlet.kecamatan ?? "";
      request.fields['village'] = outlet.desa ?? "";
      request.fields['street_address'] = outlet.streetAddress ?? "";
      request.fields['email'] = outlet.email ?? "";
      request.fields['no_hp'] = outlet.noHp ?? "";
      request.fields['status_active'] = outlet.isActive == true ? "1" : "0";

      // Tambahkan file jika ada
      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image_outlet',
          imageFile.path,
          filename: imageFile.path.split('/').last,
        ));
      }

      // Tambahkan headers jika perlu
      request.headers.addAll(headers);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // final responseBody = json.decode(response.body);
        print("Berhasil: ${response.body}");
        return true;
      } else {
        print("Gagal: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error: $e");
      return false;
    }
  }

  // static void updateOutlet(Outlet updatedOutlet) {
  //   final index =
  //       _outlets.indexWhere((outlet) => outlet.id == updatedOutlet.id);
  //   if (index != -1) {
  //     _outlets[index] = updatedOutlet;
  //   }
  // }

  // static void deleteOutlet(int id) {
  //   _outlets.removeWhere((outlet) => outlet.id == id);
  // }

  // static Outlet? getOutletById(String id) {
  //   try {
  //     return _outlets.firstWhere((outlet) => outlet.id == id);
  //   } catch (e) {
  //     return null;
  //   }
  // }
}
