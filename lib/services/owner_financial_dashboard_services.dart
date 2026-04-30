import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:pos/services/services.dart';

class OwnerFinancialDashboardService {
  final MainServices services = MainServices();

  Future<FinancialDashboardResponse> getFinancialDashboard({
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
  }) async {
    try {
      final Map<String, String> queryParams = {'period': period};

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      String url = '${services.baseUrl}/owner/reports/financial/dashboard';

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

      print(response.body);
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return FinancialDashboardResponse.fromJson(jsonData);
      } else {
        throw Exception(
          'Failed to load financial dashboard: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching financial dashboard: $e');
    }
  }

  Future<ProfitLossResponse> getProfitLoss({
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
    bool comparison = false,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'period': period,
        'comparison': comparison ? '1' : '0',
      };

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      String url = '${services.baseUrl}/owner/reports/financial/profit-loss';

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
        return ProfitLossResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load P&L: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching P&L: $e');
    }
  }

  Future<CashFlowResponse> getCashFlow({
    String period = 'this_month',
    String? startDate,
    String? endDate,
    List<int>? outletIds,
  }) async {
    try {
      final Map<String, String> queryParams = {'period': period};

      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      String url = '${services.baseUrl}/owner/reports/financial/cash-flow';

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
        return CashFlowResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load cash flow: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching cash flow: $e');
    }
  }

  Future<BalanceSheetResponse> getBalanceSheet({
    String? asOfDate,
    List<int>? outletIds,
  }) async {
    try {
      final Map<String, String> queryParams = {};

      if (asOfDate != null) queryParams['as_of_date'] = asOfDate;

      String url = '${services.baseUrl}/owner/reports/financial/balance-sheet';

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

      print(response.body);
      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return BalanceSheetResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to load balance sheet: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching balance sheet: $e');
    }
  }
}
