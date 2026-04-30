import 'dart:convert';
import 'package:pos/models/Purchase.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class PembelianServices {
  final MainServices services = MainServices();

  Future<List<Purchase>> getDataPembelian(
    String period,
    DateTime? startDate,
    DateTime? endDate,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.get(
        Uri.parse(
          "${services.baseUrl}/pembelian/get-data?period=$period&&start_date=$startDate&&end_date=$endDate",
        ),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        final List<Purchase> loadedProducts =
            (jsonData['data'] as List)
                .map((json) => Purchase.fromJson(json))
                .toList();

        return loadedProducts;
      } else {
        throw Exception("Failed to load data pembelian");
      }
    } catch (e) {
      print(e);
      throw Exception("Failed to load data pembelian");
    }
  }

  Future<List<Map<String, dynamic>>> fetchProductForPembelian() async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    final response = await http.get(
      Uri.parse(
        "${services.baseUrl}/pembelian/get-product-for-pembelian?outlet_id=${outlet?.id}",
      ),
      headers: headers,
    );

    print('ini adalah produk yg producible');
    print(response.body);
    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List<Map<String, dynamic>> loadedProducts =
          (jsonData['data'] as List)
              .map((json) => Map<String, dynamic>.from(json))
              .toList();

      return loadedProducts;
    } else {
      throw Exception("Failed to load products");
    }
  }

  Future<bool> saveProduct(
    int supplierId,
    int? outletId,
    DateTime purchaseDate,
    String invoiceNumber,
    double totalAmount,
    List<Map<String, dynamic>> items,
  ) async {
    final headers = await services.getAuthHeaders();
    String? inventory_method = await services.getInventoryMethod();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/pembelian/buat-pembelian'),
        body: jsonEncode({
          'supplier_id': supplierId,
          'outlet_id': outletId,
          'inventory_method': inventory_method,
          'purchase_date': purchaseDate.toIso8601String(),
          'invoice_number': invoiceNumber,
          'total_amount': totalAmount,
          'items': items,
        }),
        headers: headers,
      );

      print(response.body);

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
}
