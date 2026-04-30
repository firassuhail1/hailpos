import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/services/services.dart';

class ScheduleService {
  final MainServices services = MainServices();

  /// Get my schedules with optional filters
  /// [startDate] - Format: YYYY-MM-DD (default: start of current week)
  /// [endDate] - Format: YYYY-MM-DD (default: end of current week)
  /// [status] - Optional: planned, completed, canceled, absent
  Future<Map<String, dynamic>> getMySchedules({
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    try {
      final headers = await services.getAuthHeaders();

      // Build query parameters
      final queryParams = <String, String>{};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (status != null) queryParams['status'] = status;

      final uri = Uri.parse(
        '${services.baseUrl}/my-schedules/',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load schedules: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get schedule detail by ID
  // Future<Map<String, dynamic>> getScheduleDetail(int id) async {
  //   try {
  //     print('awefawef');
  //     final headers = await services.getAuthHeaders();
  //     final response = await http.get(
  //       Uri.parse('${services.baseUrl}/my-schedules/$id'),
  //       headers: headers,
  //     );

  //     if (response.statusCode == 200) {
  //       return json.decode(response.body);
  //     } else {
  //       throw Exception('Failed to load schedule: ${response.body}');
  //     }
  //   } catch (e) {
  //     throw Exception('Error: $e');
  //   }
  // }

  /// Get schedules by custom date range
  Future<Map<String, dynamic>> getSchedulesByDateRange({
    required String startDate,
    required String endDate,
    String? status,
  }) async {
    try {
      final headers = await services.getAuthHeaders();

      final queryParams = {
        'start_date': startDate,
        'end_date': endDate,
        if (status != null) 'status': status,
      };

      final uri = Uri.parse(
        '${services.baseUrl}/my-schedules/date-range',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load schedules: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
