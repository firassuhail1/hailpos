import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/OpenNota.dart';
import 'package:pos/models/OrderType.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:pos/services/services.dart';

class OpenNotaService {
  final MainServices services = MainServices();
  final CashierSessionServices cashierSessionServices =
      CashierSessionServices();

  // ==========================================
  // GET ALL OPEN NOTAS
  // ==========================================
  Future<List<OpenNota>> getOpenNotas({
    String? customerName,
    String? tableNumber,
    String? transactionCode,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (customerName != null && customerName.isNotEmpty) {
        queryParams['customer_name'] = customerName;
      }
      if (tableNumber != null && tableNumber.isNotEmpty) {
        queryParams['table_number'] = tableNumber;
      }
      if (transactionCode != null && transactionCode.isNotEmpty) {
        queryParams['transaction_code'] = transactionCode;
      }
      if (startDate != null && startDate.isNotEmpty) {
        queryParams['start_date'] = startDate;
      }
      if (endDate != null && endDate.isNotEmpty) {
        queryParams['end_date'] = endDate;
      }

      final outlet = await services.getOutlet();

      final uri = Uri.parse(
        '${services.baseUrl}/open-notas?outlet_id=${outlet?.id}',
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List)
            .map((json) => OpenNota.fromJson(json))
            .toList();
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to load open notas');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==========================================
  // SEARCH OPEN NOTAS
  // ==========================================
  Future<List<OpenNota>> searchOpenNotas(String search) async {
    try {
      final uri = Uri.parse(
        '${services.baseUrl}/open-notas/search',
      ).replace(queryParameters: {'search': search});

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List)
            .map((json) => OpenNota.fromJson(json))
            .toList();
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to search open notas');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==========================================
  // GET OPEN NOTA DETAIL
  // ==========================================
  Future<OpenNota> getOpenNotaDetail(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/open-notas/$id'),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return OpenNota.fromJson(data['data']);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to load open nota detail');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==========================================
  // CREATE OPEN NOTA
  // ==========================================
  Future<Map<String, dynamic>> createOpenNota({
    String? customerName,
    required OrderType orderType,
    String? tableNumber,
    required List<CartItems> items,
    List<FreeItem>? freeItems,
    double discount = 0,
    double tax = 0,
    double totalAmount = 0,
    double downPayment = 0,
    required int paymentMethodId,
    String paymentMethod = 'cash',
    required String paymentMethodPayment,
    String? bank,
    String? ewalletType,
    String? referenceNumber,
    String? notes,
    required double cartPromoDiscount,
  }) async {
    final cashierSession = await cashierSessionServices.getCashierSession();
    final outlet = await services.getOutlet();

    // 🔴 PENTING: Transform items dengan benar
    final transformedItems =
        items.map((item) {
          // Hitung base price dengan priority: variant > inventory > product
          double basePrice = 0;
          double sellingPrice = 0;
          double costPrice = 0;
          int? variantId;

          if (item.variant != null) {
            variantId = item.variant!.id;
            // Ambil harga dari inventory variant
            basePrice =
                item.inventory?.sellingPrice ??
                item.variant!.inventory.sellingPrice;
            sellingPrice =
                item.inventory?.sellingPrice ??
                item.variant!.inventory.sellingPrice;
            costPrice =
                item.inventory?.costPrice ?? item.variant!.inventory.costPrice;
          } else {
            // Product tanpa variant
            basePrice =
                item.inventory?.sellingPrice ??
                item.product.inventory?.sellingPrice ??
                0;
            sellingPrice =
                item.inventory?.sellingPrice ??
                item.product.inventory?.sellingPrice ??
                0;
            costPrice =
                item.inventory?.costPrice ??
                item.product.inventory?.costPrice ??
                0;
          }

          if (item.appliedTier != null) {
            sellingPrice = item.appliedTier?.price ?? 0;
          }

          if ((item.product.bundleServiceFee ?? 0) > 0) {
            costPrice += item.product.bundleServiceFee ?? 0;
          }

          Map<String, dynamic> itemData = {
            'is_manual': item.isManual,
            'product_id': item.product.id,
            'product_name': item.product.namaProduct,
            'variant_id': variantId,
            'quantity': item.quantity,
            'selling_price': sellingPrice,
            'base_price': basePrice,
            'cost_price': costPrice,
            'subtotal': basePrice * item.quantity,
            'total_amount': item.totalHarga,

            // Extra info untuk bundle
            'is_bundle': item.product.productType == 'bundle',

            // Promo info
            'promotion_id': item.promotionId,
            'promo_discount': item.promoDiscountAmount ?? 0,

            // Tier pricing info
            'tier_id': item.appliedTier?.id,
            'discount':
                item.appliedTier != null
                    ? (basePrice - (item.appliedTier?.price ?? 0)) *
                        item.quantity
                    : 0, // ini adalah discount tier
            'tier_price':
                item.appliedTier != null ? item.appliedTier?.price ?? 0 : 0,
            'tier_min_quantity':
                item.appliedTier != null
                    ? item.appliedTier?.minQuantity ?? 0
                    : 0,

            // // Notes
            // 'notes': item.notes,
          };

          // // 🔴 BUNDLE: Tambahkan bundle items
          // if (item.product.productType == 'bundle' &&
          //     item.bundleItems != null) {
          //   itemData['bundle_items'] =
          //       item.bundleItems!.map((bundleItem) {
          //         return {
          //           'product_id': bundleItem.product?.id,
          //           'variant_id': bundleItem.selectedVariant?.id,
          //           'quantity': bundleItem.quantity,
          //         };
          //       }).toList();
          // }

          return itemData;
        }).toList();

    final freeItemsPayload =
        freeItems?.map((freeItem) {
          return {
            'product_id': freeItem.productId,
            'variant_id': freeItem.variantId,
            'quantity': freeItem.quantity,
            'original_price': freeItem.originalPrice,
            'discount_amount': freeItem.discountAmount,
            'promotion_id': freeItem.promotionId,
            'promotion_code': freeItem.promotionCode,
            'note': freeItem.note,
          };
        }).toList();

    // Hitung totals
    double subtotal = transformedItems.fold(
      0.0,
      (sum, item) => sum + (item['base_price'] * item['quantity']),
    );

    double discount = transformedItems.fold(
      0.0, // Nilai awal (initial value)
      (accumulator, item) {
        // 1. Ambil nilai diskon dari item saat ini.
        // Gunakan null-aware operator (?? 0.0) untuk memastikan nilai bertipe double.
        // Jika data dari JSON, Anda mungkin perlu memastikan casting yang benar.

        // Pastikan nilai adalah double/num sebelum diolah
        final double promoDiscount =
            (item['promo_discount'] as num?)?.toDouble() ?? 0.0;
        final double tierDiscount =
            (item['discount'] as num?)?.toDouble() ?? 0.0;

        // 2. Hitung total diskon UNTUK ITEM SAAT INI (dijumlahkan)
        final double itemDiscount = promoDiscount + tierDiscount;

        // 3. Tambahkan ke akumulator
        return accumulator + itemDiscount;
      },
    );

    double totalAmount = subtotal - discount;

    try {
      final body = {
        'outlet_id': outlet?.id,
        'cashier_session_id': cashierSession?.id,
        'customer_name': customerName,
        'order_type': orderType.value,
        'table_number': tableNumber,
        'items': transformedItems,
        'free_items': freeItemsPayload,
        'subtotal': subtotal,
        'discount': discount,
        'tax': tax,
        'total_amount': totalAmount,
        'down_payment': downPayment,
        'payment_method_id': paymentMethodId,
        'payment_method': paymentMethod,
        'payment_method_payment': paymentMethodPayment,
        'bank': bank,
        'ewallet_type': ewalletType,
        'reference_number': referenceNumber,
        'notes': notes,
        'cart_promo_discount': cartPromoDiscount,
      };

      final response = await http.post(
        Uri.parse('${services.baseUrl}/open-notas'),
        headers: await services.getAuthHeaders(),
        body: json.encode(body),
      );

      print('ress : ${response.body}');
      if (response.statusCode == 201) {
        // ✅ Return data transaksi dari server
        final data = json.decode(response.body);
        return {
          'success': true,
          'data': data['data'], // berisi 'transaction', dll
          'offline': false,
        };
      } else {
        final error = json.decode(response.body);
        throw (error['error'] ??
            error['message'] ??
            'Failed to create open nota');
      }
    } catch (e) {
      throw ('$e');
    }
  }

  Future<void> updateItems({
    required int id,
    required List<CartItems> items,
    double discount = 0,
    double tax = 0,
  }) async {
    try {
      // 1. TRANSFORM ITEMS
      final transformedItems =
          items.map((item) {
            // Hitung base price dengan priority: variant > inventory > product
            double basePrice = 0;
            double sellingPrice = 0;
            double costPrice = 0;
            int? variantId;
            String? productName;
            String? variantName;
            String? sku;
            String? unitOfMeasure;

            if (item.variant != null) {
              variantId = item.variant!.id;
              variantName = item.variant!.variantName;
              sku = item.variant!.sku;

              // Ambil harga dari inventory variant
              basePrice =
                  item.inventory?.sellingPrice ??
                  item.variant!.inventory.sellingPrice;
              sellingPrice =
                  item.inventory?.sellingPrice ??
                  item.variant!.inventory.sellingPrice;
              costPrice =
                  item.inventory?.costPrice ??
                  item.variant!.inventory.costPrice;
            } else {
              // Product tanpa variant
              sku = item.product.kodeProduct;
              basePrice =
                  item.inventory?.sellingPrice ??
                  item.product.inventory?.sellingPrice ??
                  item.product.defaultSellingPrice;
              sellingPrice =
                  item.inventory?.sellingPrice ??
                  item.product.inventory?.sellingPrice ??
                  item.product.defaultSellingPrice;
              costPrice =
                  item.inventory?.costPrice ??
                  item.product.inventory?.costPrice ??
                  0;
            }

            productName = item.product.namaProduct;
            unitOfMeasure = item.product.unitOfMeasure;

            // 2. Terapkan Tier Pricing jika ada
            if (item.appliedTier != null) {
              sellingPrice = item.appliedTier!.price;
            }

            // 3. Tambahkan Bundle Service Fee ke Cost Price (jika ada)
            if ((item.product.bundleServiceFee ?? 0) > 0) {
              costPrice += item.product.bundleServiceFee!;
            }

            // 4. Hitung Tier Discount
            final double tierDiscountAmount =
                item.appliedTier != null
                    ? (basePrice - item.appliedTier!.price) * item.quantity
                    : 0;

            // 5. Build Item Data - LENGKAPI SEMUA FIELD
            Map<String, dynamic> itemData = {
              'product_id': item.product.id,
              'variant_id': variantId,
              'product_name': productName,
              'variant_name': variantName,
              'sku': sku,
              'quantity': item.quantity,
              'base_price': basePrice,
              'selling_price': sellingPrice,
              'cost_price': costPrice,
              'subtotal': item.totalHarga,
              'unit_of_measure': unitOfMeasure,

              // Tier pricing info
              'tier_id': item.appliedTier?.id,
              'tier_min_quantity': item.appliedTier?.minQuantity,
              'tier_price': item.appliedTier?.price,
              'discount_amount': tierDiscountAmount,

              // Promo info
              'promotion_id': item.promotionId,
              'promo_discount_amount': item.promoDiscountAmount ?? 0,
              'applied_promotion': item.appliedPromotion,

              // Extra info
              'is_bundle': item.product.productType == 'bundle',
            };

            return itemData;
          }).toList();

      // 6. HITUNG ULANG SUBTOTAL
      double subtotal = transformedItems.fold(
        0.0,
        (sum, item) =>
            sum + (item['base_price'] * item['quantity'] as num).toDouble(),
      );

      // 7. HITUNG ULANG TOTAL DISKON
      double totalDiscount = transformedItems.fold(0.0, (accumulator, item) {
        final double promoDiscount =
            (item['promo_discount_amount'] as num?)?.toDouble() ?? 0.0;
        final double tierDiscount =
            (item['discount_amount'] as num?)?.toDouble() ?? 0.0;
        return accumulator + promoDiscount + tierDiscount;
      });

      // 8. HITUNG TOTAL AMOUNT AKHIR
      double totalAmount = subtotal - totalDiscount + tax;

      // 9. Kirim ke API
      final body = {
        'items': transformedItems,
        'subtotal': subtotal,
        'discount': totalDiscount,
        'tax': tax,
        'total_amount': totalAmount,
      };

      print('=== SENDING TO API ===');
      print('Items count: ${transformedItems.length}');
      print('Subtotal: $subtotal');
      print('Discount: $totalDiscount');
      print('Tax: $tax');
      print('Total Amount: $totalAmount');

      final response = await http.put(
        Uri.parse('${services.baseUrl}/open-notas/$id/update-items'),
        headers: await services.getAuthHeaders(),
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        print('✅ Update items success');
      } else {
        final error = json.decode(response.body);
        print('❌ Update items failed: ${error['message']}');
        throw Exception(error['message'] ?? 'Failed to update items');
      }
    } catch (e) {
      print('❌ Error updating items: $e');
      throw Exception('Error: $e');
    }
  }

  // ==========================================
  // ADD PAYMENT (Cicilan)
  // ==========================================
  Future<Map<String, dynamic>> addPayment({
    required int notaId,
    required double amount,
    required int paymentMethodId,
  }) async {
    final url = Uri.parse("${services.baseUrl}/open-notas/$notaId/add-payment");
    final cashier = await cashierSessionServices.getCashierSession();

    try {
      final response = await http.post(
        url,
        headers: await services.getAuthHeaders(),
        body: jsonEncode({
          'cashier_session_id': cashier?.id,
          'amount': amount,
          'payment_method_id': paymentMethodId,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to add payment');
      }
    } catch (e) {
      throw Exception('Error adding payment: $e');
    }
  }

  // Check payment status
  Future<Map<String, dynamic>> checkPaymentStatus(int paymentId) async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/open-notas/payment/$paymentId/status'),
        headers: await services.getAuthHeaders(),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Gagal mengecek status');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==========================================
  // CLOSE OPEN NOTA (Pelunasan)
  // ==========================================
  Future<Map<String, dynamic>> closeOpenNota({
    required int notaId,
    required int paymentMethodId,
  }) async {
    final url = Uri.parse("${services.baseUrl}/open-notas/$notaId/close");
    final cashier = await cashierSessionServices.getCashierSession();

    try {
      final response = await http.post(
        url,
        headers: await services.getAuthHeaders(),
        body: jsonEncode({
          'payment_method_id': paymentMethodId,
          'cashier_session_id': cashier?.id,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to close nota');
      }
    } catch (e) {
      throw Exception('Error closing nota: $e');
    }
  }

  // ==========================================
  // CANCEL OPEN NOTA
  // ==========================================
  Future<void> cancelOpenNota({required int id, String? reason}) async {
    try {
      final body = {'reason': reason};

      final response = await http.post(
        Uri.parse('${services.baseUrl}/open-notas/$id/cancel'),
        headers: await services.getAuthHeaders(),
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        // final data = json.decode(response.body);
        // return OpenNota.fromJson(data['data']);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to cancel open nota');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // ==========================================
  // GET STATISTICS
  // ==========================================
  Future<OpenNotaStatistics> getStatistics() async {
    try {
      final response = await http.get(
        Uri.parse('${services.baseUrl}/open-notas/statistics'),
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return OpenNotaStatistics.fromJson(data['data']);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to load statistics');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
