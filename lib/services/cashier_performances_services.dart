import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/CashierPerformances.dart';
import 'package:pos/services/services.dart';

class CashierPerformanceService {
  final MainServices services = MainServices();

  Future<CashierPerformanceResponse> getCashierPerformance({
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    int? cashierId,
    int page = 1,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'period': period,
        'page': page.toString(),
      };

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (cashierId != null) queryParams['cashier_id'] = cashierId.toString();

      String url =
          '${services.baseUrl}/owner/reports/sales/cashier-performance';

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
        return CashierPerformanceResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load cashier performance: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching cashier performance: $e');
    }
  }
}
