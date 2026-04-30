import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/services.dart';

class OwnerCashierSessionReportService {
  final MainServices services = MainServices();

  /// Get all outlets for owner
  Future<List<Outlet>> getOutlets() async {
    try {
      final uri = Uri.parse('${services.baseUrl}/outlets');
      final headers = await services.getAuthHeaders();
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> outletsJson = jsonData['data'];
        return outletsJson.map((json) => Outlet.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Failed to fetch outlets');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get cashier sessions report for owner (multi-outlet)
  ///
  /// [outletId] - ID outlet (optional, null = all outlets)
  /// [startDate] - Tanggal mulai filter (format: yyyy-MM-dd)
  /// [endDate] - Tanggal akhir filter (format: yyyy-MM-dd)
  /// [page] - Halaman yang diminta (default: 1)
  /// [perPage] - Jumlah item per halaman (default: 20)
  Future<CashierSessionReportResponse> getCashierSessions({
    int? outletId,
    String? startDate,
    String? endDate,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      if (outletId != null) {
        queryParams['outlet_id'] = outletId.toString();
      }

      if (startDate != null && startDate.isNotEmpty) {
        queryParams['start_date'] = startDate;
      }

      if (endDate != null && endDate.isNotEmpty) {
        queryParams['end_date'] = endDate;
      }

      final uri = Uri.parse(
        '${services.baseUrl}/owner/reports/cashier-sessions/report',
      ).replace(queryParameters: queryParams);

      final headers = await services.getAuthHeaders();
      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return CashierSessionReportResponse.fromJson(jsonData);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ?? 'Failed to fetch cashier sessionss',
        );
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
