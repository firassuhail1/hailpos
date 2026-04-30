// lib/services/fixed_asset_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/FixedAsset.dart';
import 'package:pos/models/FixedAssetDepreciation.dart';
import 'package:pos/services/services.dart';

class FixedAssetService {
  final MainServices _mainServices = MainServices();

  String get _baseUrl => _mainServices.baseUrl;

  Future<Map<String, String>> get _headers async {
    return await _mainServices.getAuthHeaders();
  }

  // Get all fixed assets with filters
  Future<Map<String, dynamic>> getFixedAssets({
    int? outletId,
    String? assetType,
    String? category,
    String? status,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final headers = await _headers;

      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
        'sort_by': sortBy,
        'sort_order': sortOrder,
      };

      if (outletId != null) queryParams['outlet_id'] = outletId.toString();
      if (assetType != null) queryParams['asset_type'] = assetType;
      if (category != null) queryParams['category'] = category;
      if (status != null) queryParams['status'] = status;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      final uri = Uri.parse(
        '$_baseUrl/fixed-assets',
      ).replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
        throw Exception(data['message'] ?? 'Failed to fetch assets');
      }
      throw Exception('Failed to fetch assets: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching assets: $e');
    }
  }

  // Get single asset detail
  Future<Map<String, dynamic>> getAssetDetail(int id) async {
    try {
      final headers = await _headers;
      final response = await http.get(
        Uri.parse('$_baseUrl/fixed-assets/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
        throw Exception(data['message'] ?? 'Failed to fetch asset detail');
      }
      throw Exception('Failed to fetch asset detail: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching asset detail: $e');
    }
  }

  // Create new asset
  Future<FixedAsset> createAsset(Map<String, dynamic> assetData) async {
    try {
      final headers = await _headers;
      final response = await http.post(
        Uri.parse('$_baseUrl/fixed-assets'),
        headers: headers,
        body: json.encode(assetData),
      );

      print(response.body);
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return FixedAsset.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to create asset');
      } else if (response.statusCode == 422) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Validation error');
      }
      throw Exception('Failed to create asset: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error creating asset: $e');
    }
  }

  // Update asset
  Future<FixedAsset> updateAsset(int id, Map<String, dynamic> assetData) async {
    try {
      final headers = await _headers;
      final response = await http.put(
        Uri.parse('$_baseUrl/fixed-assets/$id'),
        headers: headers,
        body: json.encode(assetData),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return FixedAsset.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to update asset');
      } else if (response.statusCode == 422) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Validation error');
      }
      throw Exception('Failed to update asset: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error updating asset: $e');
    }
  }

  // Adjust asset (useful life, price, etc)
  Future<FixedAsset> adjustAsset(
    int id,
    Map<String, dynamic> adjustmentData,
  ) async {
    try {
      final headers = await _headers;
      final response = await http.post(
        Uri.parse('$_baseUrl/fixed-assets/$id/adjust'),
        headers: headers,
        body: json.encode(adjustmentData),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return FixedAsset.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to adjust asset');
      } else if (response.statusCode == 422) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Validation error');
      }
      throw Exception('Failed to adjust asset: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error adjusting asset: $e');
    }
  }

  // Dispose asset
  Future<FixedAsset> disposeAsset(
    int id,
    Map<String, dynamic> disposalData,
  ) async {
    try {
      final headers = await _headers;
      final response = await http.post(
        Uri.parse('$_baseUrl/fixed-assets/$id/dispose'),
        headers: headers,
        body: json.encode(disposalData),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return FixedAsset.fromJson(data['data']);
        }
        throw Exception(data['message'] ?? 'Failed to dispose asset');
      } else if (response.statusCode == 422) {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Validation error');
      }
      throw Exception('Failed to dispose asset: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error disposing asset: $e');
    }
  }

  // Get depreciation history
  Future<List<FixedAssetDepreciation>> getDepreciationHistory(
    int assetId,
  ) async {
    try {
      final headers = await _headers;
      final response = await http.get(
        Uri.parse('$_baseUrl/fixed-assets/$assetId/depreciation-history'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return (data['data'] as List)
              .map((json) => FixedAssetDepreciation.fromJson(json))
              .toList();
        }
        throw Exception(
          data['message'] ?? 'Failed to fetch depreciation history',
        );
      }
      throw Exception(
        'Failed to fetch depreciation history: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Error fetching depreciation history: $e');
    }
  }

  // Get asset statistics
  Future<Map<String, dynamic>> getStatistics({int? outletId}) async {
    try {
      final headers = await _headers;

      final queryParams = <String, String>{};
      if (outletId != null) queryParams['outlet_id'] = outletId.toString();

      final uri = Uri.parse(
        '$_baseUrl/fixed-assets/statistics',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
        throw Exception(data['message'] ?? 'Failed to fetch statistics');
      }
      throw Exception('Failed to fetch statistics: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error fetching statistics: $e');
    }
  }

  // Get monthly depreciation (for P&L report)
  Future<Map<String, dynamic>> getMonthlyDepreciation({
    required int year,
    required int month,
    int? outletId,
  }) async {
    try {
      final headers = await _headers;

      final queryParams = <String, String>{
        'year': year.toString(),
        'month': month.toString(),
      };
      if (outletId != null) queryParams['outlet_id'] = outletId.toString();

      final uri = Uri.parse(
        '$_baseUrl/fixed-assets/depreciation/monthly',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
        throw Exception(
          data['message'] ?? 'Failed to fetch monthly depreciation',
        );
      }
      throw Exception(
        'Failed to fetch monthly depreciation: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Error fetching monthly depreciation: $e');
    }
  }
}
