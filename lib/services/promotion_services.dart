import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/Promotion.dart';
import 'package:pos/services/services.dart';

class PromotionServices {
  final MainServices services = MainServices();

  // Get active promotions for POS
  Future<List<Promotion>> getActivePromotions() async {
    try {
      final outlet = await services.getOutlet();
      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/pos/promotions/active?outlet_id=${outlet?.id}',
        ),
        headers: await services.getAuthHeaders(),
      );

      print(response.body);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          List<Promotion> promotions =
              (data['data'] as List)
                  .map((json) => Promotion.fromJson(json))
                  .toList();
          return promotions;
        }
      }

      return [];
    } catch (e) {
      print('Error getting active promotions: $e');
      return [];
    }
  }

  // Get promotions for specific product
  Future<List<Promotion>> getProductPromotions(
    int productId, {
    int? variantId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${services.baseUrl}/pos/promotions/product'),
        headers: await services.getAuthHeaders(),
        body: json.encode({'product_id': productId, 'variant_id': variantId}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          List<Promotion> promotions =
              (data['data'] as List)
                  .map((json) => Promotion.fromJson(json))
                  .toList();
          return promotions;
        }
      }

      return [];
    } catch (e) {
      print('Error getting product promotions: $e');
      return [];
    }
  }

  // Validate promo code
  Future<Map<String, dynamic>> validatePromoCode(
    String promoCode, {
    int? customerId,
  }) async {
    try {
      final outlet = await services.getOutlet();
      final response = await http.post(
        Uri.parse(
          '${services.baseUrl}/pos/promotions/validate?outlet_id=${outlet?.id}',
        ),
        headers: await services.getAuthHeaders(),
        body: json.encode({'promo_code': promoCode, 'customer_id': customerId}),
      );

      final data = json.decode(response.body);

      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Terjadi kesalahan',
        'promotion':
            data['data'] != null ? Promotion.fromJson(data['data']) : null,
      };
    } catch (e) {
      print('Error validating promo code: $e');
      return {
        'success': false,
        'message': 'Gagal validasi kode promo',
        'promotion': null,
      };
    }
  }

  // Apply promotions to cart
  Future<CartPromotionResult?> applyPromotionsToCart({
    required List<Map<String, dynamic>> cartItems,
    int? customerId,
    List<String>? promoCodes,
  }) async {
    try {
      print('kesinio');
      final outlet = await services.getOutlet();
      final response = await http.post(
        Uri.parse(
          '${services.baseUrl}/pos/promotions/apply?outlet_id=${outlet?.id}',
        ),
        headers: await services.getAuthHeaders(),
        body: json.encode({
          'cart_items': cartItems,
          'customer_id': customerId,
          'promo_codes': promoCodes ?? [],
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          print('kesiniio : ${data['data']}');
          return CartPromotionResult.fromJson(data['data']);
        }
      }

      return null;
    } catch (e) {
      print('Errorr applying promotions to cart: $e');
      return null;
    }
  }

  // Get all promotions (for admin)
  Future<Map<String, dynamic>> getAllPromotions({
    int page = 1,
    int perPage = 15,
    String? search,
    bool? isActive,
    String? promotionType,
  }) async {
    try {
      final outlet = await services.getOutlet();
      Map<String, dynamic> queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
        'outlet_id': outlet?.id,
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (isActive != null) {
        queryParams['is_active'] = isActive ? '1' : '0';
      }
      if (promotionType != null) {
        queryParams['promotion_type'] = promotionType;
      }

      final uri = Uri.parse(
        '${services.baseUrl}/promotions?page=${page.toString()}&per_page=${perPage.toString()}&outlet_id=${outlet?.id}',
      );

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          return {'success': true, 'data': data['data']};
        }
      }

      return {'success': false, 'message': 'Gagal mengambil data promo'};
    } catch (e) {
      print('Error getting all promotions: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Create promotion (for admin)
  Future<Map<String, dynamic>> createPromotion(
    Map<String, dynamic> promotionData,
  ) async {
    try {
      final outlet = await services.getOutlet();
      promotionData['outlet_id'] = outlet?.id;
      final response = await http.post(
        Uri.parse('${services.baseUrl}/promotions'),
        headers: await services.getAuthHeaders(),
        body: json.encode(promotionData),
      );

      final data = json.decode(response.body);

      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Terjadi kesalahan',
        'data': data['data'],
      };
    } catch (e) {
      print('Error creating promotion: $e');
      return {'success': false, 'message': 'Gagal membuat promo: $e'};
    }
  }

  // Update promotion (for admin)
  Future<Map<String, dynamic>> updatePromotion(
    int promotionId,
    Map<String, dynamic> promotionData,
  ) async {
    try {
      final response = await http.put(
        Uri.parse('${services.baseUrl}/promotions/$promotionId'),
        headers: await services.getAuthHeaders(),
        body: json.encode(promotionData),
      );

      final data = json.decode(response.body);

      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Terjadi kesalahan',
        'data': data['data'],
      };
    } catch (e) {
      print('Error updating promotion: $e');
      return {'success': false, 'message': 'Gagal mengupdate promo: $e'};
    }
  }

  // Delete promotion (for admin)
  Future<Map<String, dynamic>> deletePromotion(int promotionId) async {
    try {
      final outlet = await services.getOutlet();

      final response = await http.delete(
        Uri.parse(
          '${services.baseUrl}/promotions/$promotionId?outlet_id=${outlet?.id}',
        ),
        headers: await services.getAuthHeaders(),
      );

      final data = json.decode(response.body);

      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Terjadi kesalahan',
      };
    } catch (e) {
      print('Error deleting promotion: $e');
      return {'success': false, 'message': 'Gagal menghapus promo: $e'};
    }
  }

  // Toggle promotion status (for admin)
  Future<Map<String, dynamic>> togglePromotionStatus(int promotionId) async {
    try {
      final outlet = await services.getOutlet();

      final response = await http.patch(
        Uri.parse(
          '${services.baseUrl}/promotions/$promotionId/toggle-status?outlet_id=${outlet?.id}',
        ),
        headers: await services.getAuthHeaders(),
      );

      final data = json.decode(response.body);

      return {
        'success': data['success'] ?? false,
        'message': data['message'] ?? 'Terjadi kesalahan',
        'data': data['data'],
      };
    } catch (e) {
      print('Error toggling promotion status: $e');
      return {'success': false, 'message': 'Gagal mengubah status promo: $e'};
    }
  }

  // Get promotion statistics (for admin)
  Future<Map<String, dynamic>> getPromotionStats(
    int promotionId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Map<String, String> queryParams = {};
      if (startDate != null) {
        queryParams['start_date'] = startDate.toIso8601String();
      }
      if (endDate != null) {
        queryParams['end_date'] = endDate.toIso8601String();
      }

      final uri = Uri.parse(
        '${services.baseUrl}/promotions/$promotionId/stats',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          return {'success': true, 'data': data['data']};
        }
      }

      return {'success': false, 'message': 'Gagal mengambil statistik'};
    } catch (e) {
      print('Error getting promotion stats: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Method untuk get detail promotion
  Future<Map<String, dynamic>> getPromotionDetail(int id) async {
    try {
      final outlet = await services.getOutlet();

      final url = Uri.parse(
        '${services.baseUrl}/promotions/$id?outlet_id=${outlet?.id}',
      );

      final response = await http.get(
        url,
        headers: await services.getAuthHeaders(),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['success'] == true) {
        Promotion promotion = Promotion.fromJson(responseData['data']);
        return {'success': true, 'data': promotion};
      } else {
        return {'success': false, 'data': 'Gagal mengambil data'};
      }
    } catch (e) {
      print('Error getting promotion detail: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: ${e.toString()}',
      };
    }
  }
}
