import 'dart:convert';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class OutletService {
  final MainServices services = MainServices();
  static List<Outlet> _outlets = [];

  Future<List<Outlet>> getAllOutlets() async {
    try {
      final headers = await services.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${services.baseUrl}/outlets'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final responseData =
            (data['data'] as List)
                .map((item) => Outlet.fromJson(item))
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

      // ========== RECEIVABLES SETTINGS (NEW) ==========
      request.fields['enable_customer_credit'] =
          outlet.enableCustomerCredit == true ? "1" : "0";
      request.fields['enable_late_fee'] =
          outlet.enableLateFee == true ? "1" : "0";
      request.fields['late_fee_percentage'] =
          outlet.lateFeePercentage?.toString() ?? "0";
      request.fields['late_fee_type'] = outlet.lateFeeType ?? "daily";
      request.fields['require_minimum_dp'] =
          outlet.requireMinimumDp == true ? "1" : "0";

      // Kirim sesuai tipe minimum DP
      if (outlet.minimumDpType == 'percentage' &&
          outlet.minimumDpPercentage != null) {
        request.fields['minimum_dp_percentage'] =
            outlet.minimumDpPercentage.toString();
        request.fields['minimum_dp_amount'] = ""; // kosongkan yang lain
      } else if (outlet.minimumDpType == 'fixed_amount' &&
          outlet.minimumDpAmount != null) {
        request.fields['minimum_dp_amount'] = outlet.minimumDpAmount.toString();
        request.fields['minimum_dp_percentage'] = ""; // kosongkan yang lain
      }

      request.fields['minimum_dp_type'] = outlet.minimumDpType ?? "percentage";
      request.fields['default_credit_days'] =
          outlet.defaultCreditDays?.toString() ?? "7";
      // ========== END RECEIVABLES SETTINGS ==========

      // Tambahkan file jika ada
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image_outlet',
            imageFile.path,
            filename: imageFile.path.split('/').last,
          ),
        );
      }

      // Tambahkan headers
      request.headers.addAll(headers);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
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

  Future<bool> updateOutlet(Outlet outlet) async {
    final baseUrl = services.baseUrl;
    final headers = await services.getAuthHeaders();

    final imageFile = outlet.imageOutlet;

    try {
      var uri = Uri.parse('$baseUrl/outlets/${outlet.id}');
      var request = http.MultipartRequest('POST', uri);

      // Laravel method spoofing untuk PUT/PATCH
      request.fields['_method'] = 'PUT';

      // Tambahkan data form biasa
      request.fields['outlet_name'] = outlet.outletName;
      request.fields['province'] = outlet.provinsi ?? "";
      request.fields['city'] = outlet.kota ?? "";
      request.fields['district'] = outlet.kecamatan ?? "";
      request.fields['village'] = outlet.desa ?? "";
      request.fields['street_address'] = outlet.streetAddress ?? "";
      request.fields['email'] = outlet.email ?? "";
      request.fields['no_hp'] = outlet.noHp ?? "";
      request.fields['note_1_struk'] = outlet.note1 ?? "";
      request.fields['note_2_struk'] = outlet.note2 ?? "";
      request.fields['note_3_struk'] = outlet.note3 ?? "";
      request.fields['show_queue_on_receipt'] =
          outlet.showQueueOnReceipt ? "1" : "0";

      request.fields['print_kitchen_receipt'] =
          outlet.printKitchenReceipt ? "1" : "0";
      request.fields['kitchen_receipt_copies'] =
          outlet.kitchenReceiptCopies.toString();

      request.fields['status_active'] = outlet.isActive == true ? "1" : "0";

      // ========== RECEIVABLES SETTINGS (NEW) ==========
      request.fields['enable_customer_credit'] =
          outlet.enableCustomerCredit == true ? "1" : "0";
      request.fields['enable_late_fee'] =
          outlet.enableLateFee == true ? "1" : "0";
      request.fields['late_fee_percentage'] =
          outlet.lateFeePercentage?.toString() ?? "0";
      request.fields['late_fee_type'] = outlet.lateFeeType ?? "daily";
      request.fields['require_minimum_dp'] =
          outlet.requireMinimumDp == true ? "1" : "0";

      // Kirim sesuai tipe minimum DP
      if (outlet.minimumDpType == 'percentage' &&
          outlet.minimumDpPercentage != null) {
        request.fields['minimum_dp_percentage'] =
            outlet.minimumDpPercentage.toString();
        request.fields['minimum_dp_amount'] = ""; // kosongkan yang lain
      } else if (outlet.minimumDpType == 'fixed_amount' &&
          outlet.minimumDpAmount != null) {
        request.fields['minimum_dp_amount'] = outlet.minimumDpAmount.toString();
        request.fields['minimum_dp_percentage'] = ""; // kosongkan yang lain
      }

      request.fields['minimum_dp_type'] = outlet.minimumDpType ?? "percentage";
      request.fields['default_credit_days'] =
          outlet.defaultCreditDays?.toString() ?? "7";
      // ========== END RECEIVABLES SETTINGS ==========

      // Tambahkan file jika ada (image baru)
      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'image_outlet',
            imageFile.path,
            filename: imageFile.path.split('/').last,
          ),
        );
      }

      // Tambahkan headers
      request.headers.addAll(headers);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        print("Update Berhasil: ${response.body}");
        return true;
      } else {
        print("Update Gagal: ${response.body}");
        return false;
      }
    } catch (e) {
      print("Error Update: $e");
      return false;
    }
  }

  Future<Outlet> loadDetailOutlet(id) async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/outlets/$id'),
        headers: await services.getAuthHeaders(),
      );

      print("ini adalah response dari detail outlet : ${response.body}");
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return Outlet.fromJson(jsonData);
      } else {
        throw Exception('Failed to load recent activities');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static void deleteOutlet(int id) {
    _outlets.removeWhere((outlet) => outlet.id == id);
  }

  static Outlet? getOutletById(String id) {
    try {
      return _outlets.firstWhere((outlet) => outlet.id == id);
    } catch (e) {
      return null;
    }
  }
}
