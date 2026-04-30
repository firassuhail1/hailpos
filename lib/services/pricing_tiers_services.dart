import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/ProductPricingTier.dart';
import 'package:pos/services/services.dart';

class PricingTierServices {
  final MainServices _mainServices = MainServices();

  /// Fetch pricing tiers untuk product atau variant
  ///
  /// [productId] - ID produk (wajib)
  /// [variantId] - ID variant (opsional, hanya jika product punya variant)
  Future<PricingTierResponse?> fetchPricingTiers({
    required int productId,
    int? variantId,
  }) async {
    try {
      // Prepare request body
      Map<String, dynamic> requestBody = {'product_id': productId};

      if (variantId != null) {
        requestBody['variant_id'] = variantId;
      }

      final response = await http.post(
        Uri.parse('${_mainServices.baseUrl}/products/pricing-tiers'),
        headers: await _mainServices.getAuthHeaders(),
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);

        if (jsonResponse['success'] == true) {
          return PricingTierResponse.fromJson(jsonResponse['data']);
        } else {
          throw Exception(
            jsonResponse['message'] ?? 'Gagal memuat pricing tiers',
          );
        }
      } else if (response.statusCode == 404) {
        final jsonResponse = jsonDecode(response.body);
        throw Exception(jsonResponse['message'] ?? 'Produk tidak ditemukan');
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching pricing tiers: $e');
      rethrow;
    }
  }

  /// Delete a specific pricing tier (using POST with _method)
  /// Returns true if successful, false otherwise
  Future<bool> deletePricingTier({
    required int tierId,
    required int productId,
    int? variantId,
  }) async {
    try {
      final headers = await _mainServices.getAuthHeaders();

      // Build URL dengan query parameters
      String url = '${_mainServices.baseUrl}/products/pricing-tiers/$tierId';

      final uri = Uri.parse(url).replace(
        queryParameters: {
          'product_id': productId.toString(),
          if (variantId != null) 'variant_id': variantId.toString(),
        },
      );

      print('Deleting tier: $uri');

      final response = await http.delete(uri, headers: headers);

      print('Delete response status: ${response.statusCode}');
      print('Delete response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        print('Failed to delete tier: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error deleting pricing tier: $e');
      return false;
    }
  }

  /// Get calculated price berdasarkan quantity
  double getCalculatedPrice({
    required List<ProductPricingTier> tiers,
    required int quantity,
    required double defaultPrice,
  }) {
    if (tiers.isEmpty) {
      return defaultPrice;
    }

    // Sort tiers by min_quantity descending
    List<ProductPricingTier> sortedTiers = List.from(tiers);
    sortedTiers.sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

    // Find applicable tier
    for (var tier in sortedTiers) {
      if (quantity >= tier.minQuantity) {
        return tier.price;
      }
    }

    return defaultPrice;
  }

  /// Format currency untuk tampilan
  String formatCurrency(double amount) {
    return 'Rp ${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
  }
}
