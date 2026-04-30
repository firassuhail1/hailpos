import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/payroll.dart';
import 'package:pos/services/services.dart';

class PayrollService {
  final MainServices _mainServices = MainServices();

  /// Get list payrolls with filters
  Future<List<Payroll>> getPayrolls({
    int? outletId,
    int? userId,
    String? status,
    int page = 1,
  }) async {
    final outlet = await _mainServices.getOutlet();
    try {
      final headers = await _mainServices.getAuthHeaders();

      String endpoint = '/payrolls?page=$page'; // nnti ganti outlet_code
      if (outlet != null) endpoint += '&outlet_id=${outlet.id}';
      if (userId != null) endpoint += '&user_id=$userId';
      if (status != null) endpoint += '&status=$status';

      final response = await http.get(
        Uri.parse('${_mainServices.baseUrl}$endpoint'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> payrollsJson = data['data']['data'];
        return payrollsJson.map((json) => Payroll.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load payrolls: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get payroll detail
  Future<Payroll> getPayrollDetail(int id) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${_mainServices.baseUrl}/payrolls/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Payroll.fromJson(data['data']);
      } else {
        throw Exception('Failed to load payroll detail: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Generate payroll
  Future<Payroll> generatePayroll({
    required int userId,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    try {
      final outlet = await _mainServices.getOutlet();
      final headers = await _mainServices.getAuthHeaders();

      final body = {
        'outlet_id': outlet?.id,
        'user_id': userId,
        'period_start': periodStart.toIso8601String().split('T')[0],
        'period_end': periodEnd.toIso8601String().split('T')[0],
      };

      final response = await http.post(
        Uri.parse('${_mainServices.baseUrl}/payrolls/generate'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return Payroll.fromJson(data['data']);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to generate payroll');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Approve payroll
  Future<void> approvePayroll(int id) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.post(
        Uri.parse('${_mainServices.baseUrl}/payrolls/$id/approve'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to approve payroll');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Mark as paid
  Future<void> markAsPaid(int id) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.post(
        Uri.parse('${_mainServices.baseUrl}/payrolls/$id/pay'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to mark as paid');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get slip PDF URL
  String getSlipUrl(int payrollId) {
    return '${_mainServices.url}/payrolls/$payrollId/slip';
  }

  /// Get slip download URL
  String getSlipDownloadUrl(int payrollId) {
    return '${_mainServices.url}/payrolls/$payrollId/slip/download';
  }
}
