import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/AccountReceivable.dart';
import 'package:pos/models/AccountReceivablePayment.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:pos/services/services.dart';

class ReceivableService {
  final MainServices services = MainServices();

  /// Get all receivables
  Future<List<AccountReceivable>> getAllReceivables({
    String? status,
    String? customerName,
  }) async {
    try {
      final outlet = await services.getOutlet();
      final headers = await services.getAuthHeaders();

      var url = '${services.baseUrl}/receivables?outlet_id=${outlet?.id}';
      if (status != null) url += '&status=$status';
      if (customerName != null) url += '&customer_name=$customerName';

      final response = await http.get(Uri.parse(url), headers: headers);

      print(response.body);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['data'] as List)
            .map((item) => AccountReceivable.fromJson(item))
            .toList();
      } else {
        throw Exception('Failed to load receivables');
      }
    } catch (e) {
      print('Error getAllReceivables: $e');
      throw Exception('Kesalahan server');
    }
  }

  /// Get receivable detail
  Future<AccountReceivable> getReceivableDetail(int id) async {
    try {
      final headers = await services.getAuthHeaders();

      final response = await http.get(
        Uri.parse('${services.baseUrl}/receivables/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AccountReceivable.fromJson(data['data']);
      } else {
        throw Exception('Failed to load receivable detail');
      }
    } catch (e) {
      print('Error getReceivableDetail: $e');
      throw Exception('Kesalahan server');
    }
  }

  /// Create receivable (from transaction)
  Future<AccountReceivable> createReceivable({
    required int transactionId,
    required int outletId,
    required String customerName,
    String? customerContact,
    required double dpAmount,
    required String paymentMethod,
    String? bank,
    String? ewalletType,
    String? description,
    required double cartPromoDiscount,
  }) async {
    try {
      final headers = await services.getAuthHeaders();

      final body = jsonEncode({
        'transaction_id': transactionId.toString(),
        'outlet_id': outletId.toString(),
        'customer_name': customerName,
        'customer_contact': customerContact ?? '',
        'dp_amount': dpAmount.toString(),
        'payment_method': paymentMethod,
        'bank': bank ?? '',
        'ewallet_type': ewalletType ?? '',
        'description': description ?? '',
      });

      final response = await http.post(
        Uri.parse('${services.baseUrl}/receivables'),
        headers: headers,
        body: body,
      );

      print('Create Receivable Response: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return AccountReceivable.fromJson(data['data']);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Gagal membuat piutang');
      }
    } catch (e) {
      print('Error createReceivable: $e');
      throw Exception(e.toString());
    }
  }

  /// Create payment (cicilan/pelunasan)
  Future<AccountReceivablePayment> createPayment({
    required int receivableId,
    required double paymentAmount,
    required String paymentMethod,
    String? bank,
    String? ewalletType,
    String? notes,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final cashier = await CashierSessionServices().getCashierSession();

      final body = jsonEncode({
        'cashier_session_id': cashier?.id,
        'payment_amount': paymentAmount.toString(),
        'payment_method': paymentMethod,
        'bank': bank ?? '',
        'ewallet_type': ewalletType ?? '',
        'notes': notes ?? '',
      });

      final response = await http.post(
        Uri.parse('${services.baseUrl}/receivables/$receivableId/payments'),
        headers: headers,
        body: body,
      );

      print('Create Payment Response: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return AccountReceivablePayment.fromJson(data['data']);
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Gagal membuat pembayaran');
      }
    } catch (e) {
      print('Error createPayment: $e');
      throw Exception(e.toString());
    }
  }
}
