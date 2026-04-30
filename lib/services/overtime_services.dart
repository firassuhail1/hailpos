import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/Overtime.dart';
import 'package:pos/services/services.dart';

class OvertimeService {
  final MainServices services = MainServices();

  // Get all overtimes
  Future<List<Overtime>> getOvertimes({
    int? outletId,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final queryParams = <String, String>{};

      if (outletId != null) queryParams['outlet_id'] = outletId.toString();
      if (status != null) queryParams['status'] = status;
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;

      final uri = Uri.parse(
        '${services.baseUrl}/overtimes',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List overtimesJson = data['data'];
          return overtimesJson.map((json) => Overtime.fromJson(json)).toList();
        }
      }

      throw Exception('Failed to load overtimes');
    } catch (e) {
      throw Exception('Error fetching overtimes: $e');
    }
  }

  // Get pending overtimes for approval
  Future<List<Overtime>> getPendingApprovals({int? outletId}) async {
    try {
      final headers = await services.getAuthHeaders();
      final queryParams = <String, String>{};

      if (outletId != null) queryParams['outlet_id'] = outletId.toString();

      final uri = Uri.parse(
        '${services.baseUrl}/overtimes/pending-approvals',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List overtimesJson = data['data'];
          return overtimesJson.map((json) => Overtime.fromJson(json)).toList();
        }
      }

      throw Exception('Failed to load pending approvals');
    } catch (e) {
      throw Exception('Error fetching pending approvals: $e');
    }
  }

  // Get single overtime detail
  Future<Overtime> getOvertimeDetail(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/overtimes/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return Overtime.fromJson(data['data']);
        }
      }

      throw Exception('Failed to load overtime detail');
    } catch (e) {
      throw Exception('Error fetching overtime detail: $e');
    }
  }

  // Create overtime request
  Future<Overtime> createOvertime({
    required int userId,
    required int outletId,
    int? scheduleId,
    required DateTime overtimeDate,
    required String startTime,
    required String endTime,
    String? overtimeType,
    String? notes,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final body = json.encode({
        'user_id': userId,
        'outlet_id': outletId,
        'schedule_id': scheduleId,
        'overtime_date': overtimeDate.toIso8601String().split('T')[0],
        'start_time': startTime,
        'end_time': endTime,
        'overtime_type': overtimeType,
        'notes': notes,
      });

      final response = await http.post(
        Uri.parse('${services.baseUrl}/overtimes'),
        headers: headers,
        body: body,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        return Overtime.fromJson(data['data']);
      }

      throw Exception(data['message'] ?? 'Failed to create overtime');
    } catch (e) {
      throw Exception('Error creating overtime: $e');
    }
  }

  // Approve overtime
  Future<Overtime> approveOvertime(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/overtimes/$id/approve'),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return Overtime.fromJson(data['data']);
      }

      throw Exception(data['message'] ?? 'Failed to approve overtime');
    } catch (e) {
      throw Exception('Error approving overtime: $e');
    }
  }

  // Reject overtime
  Future<Overtime> rejectOvertime(int id, String reason) async {
    try {
      final headers = await services.getAuthHeaders();
      final body = json.encode({'rejection_reason': reason});

      final response = await http.post(
        Uri.parse('${services.baseUrl}/overtimes/$id/reject'),
        headers: headers,
        body: body,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return Overtime.fromJson(data['data']);
      }

      throw Exception(data['message'] ?? 'Failed to reject overtime');
    } catch (e) {
      throw Exception('Error rejecting overtime: $e');
    }
  }

  // Delete overtime
  Future<void> deleteOvertime(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.delete(
        Uri.parse('${services.baseUrl}/overtimes/$id'),
        headers: headers,
      );

      final data = json.decode(response.body);

      if (response.statusCode != 200 || data['success'] != true) {
        throw Exception(data['message'] ?? 'Failed to delete overtime');
      }
    } catch (e) {
      throw Exception('Error deleting overtime: $e');
    }
  }

  // Get statistics
  Future<OvertimeStatistics> getStatistics({
    int? outletId,
    String? month, // Format: YYYY-MM
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final queryParams = <String, String>{};

      if (outletId != null) queryParams['outlet_id'] = outletId.toString();
      if (month != null) queryParams['month'] = month;

      final uri = Uri.parse(
        '${services.baseUrl}/overtimes/statistics',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return OvertimeStatistics.fromJson(data['data']);
        }
      }

      throw Exception('Failed to load statistics');
    } catch (e) {
      throw Exception('Error fetching statistics: $e');
    }
  }

  // Get all overtimes for monitoring (Finance/Owner only)
  Future<Map<String, dynamic>> getMonitoring({
    int? outletId,
    String? status,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final queryParams = <String, String>{};

      if (outletId != null) queryParams['outlet_id'] = outletId.toString();
      if (status != null) queryParams['status'] = status;

      final uri = Uri.parse(
        '${services.baseUrl}/overtimes/monitoring',
      ).replace(queryParameters: queryParams);

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final List overtimesJson = data['data'];
          final overtimes =
              overtimesJson.map((json) => Overtime.fromJson(json)).toList();

          return {'overtimes': overtimes, 'summary': data['summary']};
        }
      }

      throw Exception('Failed to load monitoring data');
    } catch (e) {
      throw Exception('Error fetching monitoring data: $e');
    }
  }

  // Override approved overtime (Finance/Owner only)
  Future<Overtime> overrideApproval(int id, String reason) async {
    try {
      final headers = await services.getAuthHeaders();
      final body = json.encode({'reason': reason});

      final response = await http.post(
        Uri.parse('${services.baseUrl}/overtimes/$id/override'),
        headers: headers,
        body: body,
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return Overtime.fromJson(data['data']);
      }

      throw Exception(data['message'] ?? 'Failed to override overtime');
    } catch (e) {
      throw Exception('Error overriding overtime: $e');
    }
  }
}
