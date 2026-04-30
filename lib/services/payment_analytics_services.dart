import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/PaymentAnalytics.dart';
import 'package:pos/services/services.dart';

class PaymentAnalyticsService {
  final MainServices services = MainServices();

  Future<PaymentAnalyticsResponse> getPaymentAnalytics({
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    String? paymentMethod,
  }) async {
    try {
      final Map<String, String> queryParams = {'period': period};

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (paymentMethod != null) queryParams['payment_method'] = paymentMethod;

      String url = '${services.baseUrl}/owner/reports/sales/payment-analytics';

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
        return PaymentAnalyticsResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load payment analytics: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching payment analytics: $e');
    }
  }
}
