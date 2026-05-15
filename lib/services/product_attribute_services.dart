import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pos/database/local_database.dart' as db;
import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/services/services.dart';

class ProductAttributeServices {
  final MainServices services = MainServices();
  final _database = db.localDb;

  Future<List<ProductAttribute>> fetchAttributes() async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http
          .get(
            Uri.parse('${services.baseUrl}/product-attributes'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          final List<dynamic> rawData = data['data'];

          // ✅ Simpan ke Drift
          final attributesForDrift =
              rawData.map((item) {
                return db.ProductAttributeLocalData(
                  id: item['id'],
                  name: item['name'] ?? '',
                  displayName: item['display_name'] ?? item['name'] ?? '',
                  sortOrder: item['sort_order'] ?? 0,
                  isActive: item['is_active'] == 1 || item['is_active'] == true,
                  valuesJson: json.encode(item['values'] ?? []),
                  createdAt:
                      item['created_at'] != null
                          ? DateTime.parse(item['created_at'])
                          : null,
                  updatedAt:
                      item['updated_at'] != null
                          ? DateTime.parse(item['updated_at'])
                          : null,
                );
              }).toList();

          await _database.upsertAttributes(attributesForDrift);

          return rawData
              .map((item) => ProductAttribute.fromJson(item))
              .toList();
        }
      }
      throw Exception("Server error");
    } catch (e) {
      debugPrint('fetchAttributes offline fallback: $e');

      // ✅ Fallback ke Drift
      final localAttrs = await _database.getAllAttributes();
      if (localAttrs.isEmpty) return [];

      return localAttrs.map((a) {
        // Parse values_json kembali ke List
        List<dynamic> valuesRaw = [];
        try {
          valuesRaw = json.decode(a.valuesJson);
        } catch (_) {}

        return ProductAttribute.fromJson({
          'id': a.id,
          'name': a.name,
          'display_name': a.displayName,
          'sort_order': a.sortOrder,
          'is_active': a.isActive,
          'values': valuesRaw,
        });
      }).toList();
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
