import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/SalesTarget.dart';
import 'package:pos/services/services.dart';

// Dapatkan instance services global
final MainServices services = MainServices();

class SalesTargetService {
  // Constructor kini kosong/default
  SalesTargetService();

  // Helper untuk membuat URL dengan query parameters
  Uri _buildUri(String path, [Map<String, dynamic>? query]) {
    final Map<String, dynamic> finalQuery = {};
    query?.forEach((key, value) {
      if (value != null) {
        finalQuery[key] = value.toString();
      }
    });
    // Menggunakan baseUrl dari instance services global
    return Uri.parse(
      '${services.baseUrl}$path',
    ).replace(queryParameters: finalQuery.isEmpty ? null : finalQuery);
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- GET ALL TARGETS ---
  // ------------------------------------------------------------------------------------------------------------------
  Future<List<SalesTarget>> getTargets({
    required int outletId,
    int? year,
    int? month,
  }) async {
    try {
      final uri = _buildUri('/manager/sales-targets', {
        'outlet_id': outletId,
        'year': year,
        'month': month,
      });

      // Panggilan HTTP langsung menggunakan http.get
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      final decodedBody = _handleResponse(response);

      final List<dynamic> data = decodedBody['data'];
      return data.map((json) => SalesTarget.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load targets: $e');
    }
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- GET SPECIFIC TARGET ---
  // ------------------------------------------------------------------------------------------------------------------
  Future<SalesTarget> getTargetDetail(int id) async {
    try {
      final uri = _buildUri('/manager/sales-targets/$id');
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      final decodedBody = _handleResponse(response);

      return SalesTarget.fromJson(decodedBody['data']);
    } catch (e) {
      throw Exception('Failed to load target detail: $e');
    }
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- CREATE TARGET ---
  // ------------------------------------------------------------------------------------------------------------------
  Future<SalesTarget> createTarget(SalesTargetFormData formData) async {
    try {
      final uri = _buildUri('/manager/sales-targets');
      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
        body: json.encode(formData.toJson()),
      );

      print(response.body);
      final decodedBody = _handleResponse(response, expectedStatusCode: 201);

      return SalesTarget.fromJson(decodedBody['data']);
    } catch (e) {
      throw Exception('Failed to create target: $e');
    }
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- UPDATE TARGET ---
  // ------------------------------------------------------------------------------------------------------------------
  Future<SalesTarget> updateTarget(int id, SalesTargetFormData formData) async {
    try {
      final uri = _buildUri('/manager/sales-targets/$id');
      final response = await http.put(
        uri,
        headers: await services.getAuthHeaders(),
        body: json.encode(formData.toJson()),
      );

      final decodedBody = _handleResponse(response);

      return SalesTarget.fromJson(decodedBody['data']);
    } catch (e) {
      throw Exception('Failed to update target: $e');
    }
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- DELETE TARGET ---
  // ------------------------------------------------------------------------------------------------------------------
  Future<void> deleteTarget(int id) async {
    try {
      final uri = _buildUri('/manager/sales-targets/$id');
      final response = await http.delete(
        uri,
        headers: await services.getAuthHeaders(),
      );

      _handleResponse(response, isDeletion: true);
    } catch (e) {
      throw Exception('Failed to delete target: $e');
    }
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- GET ACHIEVEMENT ---
  // ------------------------------------------------------------------------------------------------------------------
  Future<TargetAchievement> getAchievement({
    required int outletId,
    required int year,
    required int month,
  }) async {
    try {
      final uri = _buildUri('/manager/sales-targets/achievement/check', {
        'outlet_id': outletId,
        'year': year,
        'month': month,
      });

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      print(response.body);

      final decodedBody = _handleResponse(response);

      return TargetAchievement.fromJson(decodedBody['data']);
    } catch (e) {
      throw Exception('Failed to load achievement: $e');
    }
  }

  // ------------------------------------------------------------------------------------------------------------------
  // --- UNIVERSAL RESPONSE AND ERROR HANDLER ---
  // ------------------------------------------------------------------------------------------------------------------
  dynamic _handleResponse(
    http.Response response, {
    int expectedStatusCode = 200,
    bool isDeletion = false,
  }) {
    // 1. Cek status kode
    if (isDeletion) {
      // Untuk DELETE, status 200 atau 204 (No Content) dianggap sukses
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Server returned status code ${response.statusCode}');
      }
      return null;
    }

    // Untuk GET/POST/PUT
    if (response.statusCode != expectedStatusCode) {
      throw Exception('Server returned status code ${response.statusCode}');
    }

    // 2. Decode JSON
    try {
      // Menangani kasus body kosong (misalnya jika API kadang mengembalikan 200 dengan body kosong)
      if (response.body.isEmpty) return {};

      final decodedBody = json.decode(response.body);

      // 3. Cek flag 'success' dari API
      if (decodedBody['success'] == true) {
        return decodedBody;
      } else {
        final message = decodedBody['message'] ?? 'Request failed.';
        throw Exception(message);
      }
    } on FormatException {
      throw Exception('Invalid response format (Not valid JSON).');
    } catch (e) {
      rethrow;
    }
  }
}
