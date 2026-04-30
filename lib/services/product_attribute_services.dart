import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/services/services.dart';

class ProductAttributeServices {
  final MainServices services = MainServices();

  Future<List<ProductAttribute>> fetchAttributes() async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/product-attributes'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          List<ProductAttribute> attributes =
              (data['data'] as List)
                  .map((item) => ProductAttribute.fromJson(item))
                  .toList();
          return attributes;
        }
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching attributes: $e');
      return [];
    }
  }

  Future<bool> createAttribute({
    required String name,
    required String displayName,
    required List<Map<String, dynamic>> values,
  }) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/product-attributes'),
        headers: headers,
        body: json.encode({
          'name': name,
          'display_name': displayName,
          'values': values,
        }),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      debugPrint('Error creating attribute: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> updateAttribute({
    required int id,
    required String name,
    required String displayName,
    required List<Map<String, dynamic>> values,
  }) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.put(
        Uri.parse('${services.baseUrl}/product-attributes/$id'),
        headers: headers,
        body: json.encode({
          'name': name,
          'display_name': displayName,
          'values': values,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Atribut berhasil diperbarui',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal memperbarui atribut',
        };
      }
    } catch (e) {
      debugPrint('Error updating attribute: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteAttribute(int id) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.delete(
        Uri.parse('${services.baseUrl}/product-attributes/$id'),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Atribut berhasil dihapus',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus atribut',
        };
      }
    } catch (e) {
      debugPrint('Error deleting attribute: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<Map<String, dynamic>> deleteAttributeValue(
    int attributeId,
    int valueId,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.delete(
        Uri.parse(
          '${services.baseUrl}/product-attributes/$attributeId/values/$valueId',
        ),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Nilai atribut berhasil dihapus',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus nilai atribut',
        };
      }
    } catch (e) {
      debugPrint('Error deleting attribute value: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }
}
