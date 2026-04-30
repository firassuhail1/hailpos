import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/ProductPerformances.dart';
import 'package:pos/services/services.dart';

class ProductPerformanceService {
  final MainServices services = MainServices();

  Future<ProductPerformanceResponse> getProductPerformance({
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    List<int>? categoryIds,
    String ranking = 'best_seller',
    int page = 1,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'period': period,
        'ranking': ranking,
        'page': page.toString(),
      };

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      String url =
          '${services.baseUrl}/owner/reports/sales/product-performance';

      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      if (categoryIds != null && categoryIds.isNotEmpty) {
        for (int i = 0; i < categoryIds.length; i++) {
          queryParams['category_ids[$i]'] = categoryIds[i].toString();
        }
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return ProductPerformanceResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load product performance: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching product performance: $e');
    }
  }

  Future<ProductDetailResponse> getProductDetail(
    int productId, {
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
  }) async {
    try {
      final Map<String, String> queryParams = {'period': period};

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      String url =
          '${services.baseUrl}/owner/reports/sales/product-performance/$productId';

      if (outletIds != null && outletIds.isNotEmpty) {
        for (int i = 0; i < outletIds.length; i++) {
          queryParams['outlet_ids[$i]'] = outletIds[i].toString();
        }
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return ProductDetailResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load product detail: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching product detail: $e');
    }
  }
}
