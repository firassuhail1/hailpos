import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/CartItems.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:pos/services/services.dart';

class TransaksiServices {
  final MainServices services = MainServices();

  /// Pembayaran Cash (Original)
  Future<Map<String, dynamic>> pembayaran(
    List<CartItems>? cartItems,
    double totalAmount,
    double cashAmount,
    double changeAmount,
  ) async {
    if (cartItems == null || cartItems.isEmpty) return {"success": false};

    try {
      final headers = await services.getAuthHeaders();
      final outlet = await services.getOutlet();
      final cashierSession = await CashierSessionServices().getCashierSession();

      if (outlet == null || cashierSession == null) return {"success": false};

      // Prepare items data
      List<Map<String, dynamic>> items =
          cartItems.map((item) {
            return {
              'product_id': item.product.id,
              'variant_id': item.variant?.id,
              'quantity': item.quantity,
              'selling_price': item.getEffectivePrice(),
              'cost_price':
                  item.variant?.inventory.costPrice ??
                  item.inventory?.costPrice ??
                  0,
              'subtotal': item.totalHarga,
              'has_tier_discount': item.appliedTier != null,
              'tier_info':
                  item.appliedTier != null
                      ? {
                        'min_quantity': item.appliedTier!.minQuantity,
                        'price': item.appliedTier!.price,
                      }
                      : null,
              'promo_discount_amount': item.promoDiscountAmount,
              'promotion_id': item.promotionId,
            };
          }).toList();

      var uri = Uri.parse('${services.baseUrl}/transactions');

      var response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode({
          'outlet_id': outlet.id,
          'cashier_session_id': cashierSession.id,
          'items': items,
          'total_amount': totalAmount,
          'payment_method': 'cash',
          'amount_paid': cashAmount,
          'change_amount': changeAmount,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return {"success": true, "data": data['data']};
      }
      print(response.body);
      return {"success": false};
    } catch (e) {
      print('Error pembayaran: $e');
      return {"success": false};
    }
  }

  /// Pembayaran Non-Cash (Transfer Bank, QRIS, E-Wallet)
  Future<Map<String, dynamic>?> processNonCashPayment({
    required List<CartItems> cartItems,
    required double totalAmount,
    required String paymentMethod,
    String? bank,
    String? ewalletType,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final outlet = await services.getOutlet();
      final cashierSession = await CashierSessionServices().getCashierSession();

      if (outlet == null || cashierSession == null) return null;

      // Prepare items data
      List<Map<String, dynamic>> items =
          cartItems.map((item) {
            return {
              'product_id': item.product.id,
              'variant_id': item.variant?.id,
              'quantity': item.quantity,
              'selling_price': item.getEffectivePrice(),
              'cost_price':
                  item.variant?.inventory.costPrice ??
                  item.inventory?.costPrice ??
                  0,
              'subtotal': item.totalHarga,
              'has_tier_discount': item.appliedTier != null,
              'tier_info':
                  item.appliedTier != null
                      ? {
                        'min_quantity': item.appliedTier!.minQuantity,
                        'price': item.appliedTier!.price,
                      }
                      : null,
              'promo_discount_amount': item.promoDiscountAmount,
              'promotion_id': item.promotionId,
            };
          }).toList();

      var uri = Uri.parse('${services.baseUrl}/transactions');

      var response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode({
          'outlet_id': outlet.id,
          'cashier_session_id': cashierSession.id,
          'items': items,
          'total_amount': totalAmount,
          'payment_method': paymentMethod,
          'bank': bank,
          'ewallet_type': ewalletType,
          'amount_paid': totalAmount, // Non-cash always exact amount
          'change_amount': 0,
        }),
      );

      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }

      return null;
    } catch (e) {
      print('Error process non-cash payment: $e');
      return null;
    }
  }

  /// Create transaction with receivable (DP/Credit)
  Future<Map<String, dynamic>> createReceivableTransaction({
    required List<CartItems> cartItems,
    required double totalAmount,
    required String customerName,
    String? customerContact,
    required double dpAmount,
    required String paymentMethod,
    String? bank,
    String? ewalletType,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final outlet = await services.getOutlet();
      final user = await services.getUser();
      final cashierSession = await CashierSessionServices().getCashierSession();

      if (outlet == null || user == null || cashierSession == null) {
        throw Exception('Data tidak lengkap');
      }

      // Prepare cart items data
      List<Map<String, dynamic>> itemsData =
          cartItems.map((item) {
            return {
              'product_id': item.product.id,
              'variant_id': item.variant?.id,
              'quantity': item.quantity.toString(),
              'selling_price': item.getPrice().toString(),
              'cost_price': item.inventory?.costPrice.toString() ?? '0',
              'subtotal': item.subtotal.toString(),
              'discount_amount': item.promoDiscountAmount?.toString() ?? '0',
              'promotion_id': item.promotionId?.toString() ?? '',
            };
          }).toList();

      // Prepare request body
      final body = jsonEncode({
        'outlet_id': outlet.id.toString(),
        'cashier_session_id': cashierSession.id.toString(),
        'items': itemsData,
        'total_amount': totalAmount.toString(),
        'payment_method': paymentMethod,
        'bank': bank ?? '',
        'ewallet_type': ewalletType ?? '',

        // Receivable data
        'customer_name': customerName,
        'customer_contact': customerContact ?? '',
        'dp_amount': dpAmount.toString(),
      });

      print('Creating receivable transaction: $body');

      final response = await http.post(
        Uri.parse('${services.baseUrl}/receivables'),
        headers: headers,
        body: body,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return {'success': true, 'data': data['data']};
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Gagal membuat piutang');
      }
    } catch (e) {
      print('Error createReceivableTransaction: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// Check payment status (untuk polling)
  Future<String> checkPaymentStatus(String transactionCode) async {
    try {
      final headers = await services.getAuthHeaders();

      var uri = Uri.parse(
        '${services.baseUrl}/transactions/check-status/$transactionCode',
      );

      var response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['status']; // pending, completed, cancelled, expired
        }
      }

      return 'error';
    } catch (e) {
      print('Error check payment status: $e');
      return 'error';
    }
  }
}
