import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/SalaryComponent.dart';
import 'package:pos/services/services.dart';

class SalaryComponentService {
  final MainServices _mainServices = MainServices();

  /// Get salary components by user
  Future<Map<String, dynamic>> getByUser(int userId) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${_mainServices.baseUrl}/salary-components/user/$userId'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'allowances':
              (data['data']['allowances'] as List)
                  .map((json) => SalaryComponent.fromJson(json))
                  .toList(),
          'deductions':
              (data['data']['deductions'] as List)
                  .map((json) => SalaryComponent.fromJson(json))
                  .toList(),
          'summary': data['data']['summary'],
        };
      } else {
        throw Exception('Failed to load salary components: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Create salary component
  Future<SalaryComponent> createComponent({
    required int userId,
    required int outletId,
    required String type,
    required String componentName,
    required String componentCode,
    required double amount,
    required String applicableTo,
    bool isActive = true,
    bool isTaxable = true,
    String? notes,
  }) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final body = {
        'user_id': userId,
        'outlet_id': outletId,
        'type': type,
        'component_name': componentName,
        'component_code': componentCode,
        'amount': amount,
        'applicable_to': applicableTo,
        'is_active': isActive,
        'is_taxable': isTaxable,
        if (notes != null) 'notes': notes,
      };

      final response = await http.post(
        Uri.parse('${_mainServices.baseUrl}/salary-components'),
        headers: headers,
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return SalaryComponent.fromJson(data['data']);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to create component');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Update salary component
  Future<void> updateComponent(int id, Map<String, dynamic> updates) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.put(
        Uri.parse('${_mainServices.baseUrl}/salary-components/$id'),
        headers: headers,
        body: jsonEncode(updates),
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to update component');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Toggle component status
  Future<void> toggleStatus(int id) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.post(
        Uri.parse(
          '${_mainServices.baseUrl}/salary-components/$id/toggle-status',
        ),
        headers: headers,
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to toggle status');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Delete salary component
  Future<void> deleteComponent(int id) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.delete(
        Uri.parse('${_mainServices.baseUrl}/salary-components/$id'),
        headers: headers,
      );

      if (response.statusCode != 200) {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to delete component');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get component templates
  Future<Map<String, dynamic>> getTemplates() async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${_mainServices.baseUrl}/salary-components/templates/list'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['data'];
      } else {
        throw Exception('Failed to load templates: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
