// lib/services/table_service.dart
import 'dart:convert';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;

class TableService {
  final MainServices services = MainServices();

  // READ: Mengambil daftar meja
  Future<List<dynamic>> fetchTables() async {
    final response = await http.get(
      Uri.parse('${services.baseUrl}/tables'),
      headers: await services.getAuthHeaders(),
    );
    if (response.statusCode == 200) {
      print(response.body);
      return json.decode(response.body);
    } else {
      throw Exception('Gagal memuat meja');
    }
  }

  // CREATE: Menambah meja baru
  Future<http.Response> createTable({
    required String tableNumber,
    int? capacity,
    String? status,
  }) async {
    final url = Uri.parse('${services.baseUrl}/tables');
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    final body = json.encode({
      'table_number': tableNumber,
      if (capacity != null) 'capacity': capacity,
      if (status != null) 'status': status,
      'outlet_id': outlet?.id,
    });

    return http.post(url, headers: headers, body: body);
  }

  // UPDATE: Mengupdate meja
  Future<http.Response> updateTable({
    required int tableId,
    String? tableNumber,
    int? capacity,
    String? status,
  }) async {
    final url = Uri.parse('${services.baseUrl}/tables/$tableId');
    final headers = await services.getAuthHeaders();

    final body = json.encode({
      if (tableNumber != null) 'table_number': tableNumber,
      if (capacity != null) 'capacity': capacity,
      if (status != null) 'status': status,
    });

    return http.put(url, headers: headers, body: body);
  }

  // UPDATE STATUS: Mengupdate status meja
  Future<http.Response> updateTableStatus(int tableId, String status) async {
    final url = Uri.parse('${services.baseUrl}/tables/$tableId/status');
    final headers = await services.getAuthHeaders();
    final body = json.encode({'status': status});
    return http.patch(url, headers: headers, body: body);
  }

  // DELETE: Menghapus meja
  Future<http.Response> deleteTable(int tableId) async {
    final url = Uri.parse('${services.baseUrl}/tables/$tableId');
    return http.delete(url, headers: await services.getAuthHeaders());
  }
}
