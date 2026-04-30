import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:pos/models/LeaveRequest.dart';
import 'package:pos/models/PendingLeaveRequest.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/secure_storage.dart';

class LeaveRequestService {
  final MainServices services = MainServices();

  /// Get all leave requests for user
  Future<List<LeaveRequest>> getLeaveRequests() async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/leave-requests'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          List<LeaveRequest> requests =
              (data['data'] as List)
                  .map((json) => LeaveRequest.fromJson(json))
                  .toList();
          return requests;
        } else {
          throw Exception(data['message'] ?? 'Gagal mengambil data');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get leave request statistics
  Future<LeaveRequestStatistics> getStatistics({int? year, int? month}) async {
    try {
      final headers = await services.getAuthHeaders();

      String url = '${services.baseUrl}/leave-requests/statistics';
      if (year != null) url += '?year=$year';
      if (month != null) url += '${year != null ? '&' : '?'}month=$month';

      final response = await http.get(Uri.parse(url), headers: headers);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return LeaveRequestStatistics.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Gagal mengambil statistik');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Create new leave request
  Future<LeaveRequest> createLeaveRequest({
    required String type,
    required String startDate,
    required String endDate,
    required String reason,
    File? attachment,
  }) async {
    try {
      String? token = await storage.read(key: '_token');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${services.baseUrl}/leave-requests'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      request.fields['type'] = type;
      request.fields['start_date'] = startDate;
      request.fields['end_date'] = endDate;
      request.fields['reason'] = reason;

      if (attachment != null) {
        request.files.add(
          await http.MultipartFile.fromPath('attachment', attachment.path),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return LeaveRequest.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Gagal membuat pengajuan');
        }
      } else if (response.statusCode == 422) {
        final data = jsonDecode(response.body);
        String errorMessage = data['message'] ?? 'Validasi gagal';

        if (data['errors'] != null) {
          Map<String, dynamic> errors = data['errors'];
          errorMessage = errors.values.first[0];
        }

        throw Exception(errorMessage);
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Get detail of leave request
  Future<LeaveRequest> getLeaveRequestDetail(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/leave-requests/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return LeaveRequest.fromJson(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Gagal mengambil detail');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  /// Cancel leave request
  Future<void> cancelLeaveRequest(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.delete(
        Uri.parse('${services.baseUrl}/leave-requests/$id/cancel'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) {
          throw Exception(data['message'] ?? 'Gagal membatalkan');
        }
      } else if (response.statusCode == 404) {
        final data = jsonDecode(response.body);
        throw Exception(data['message'] ?? 'Data tidak ditemukan');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Get all pending leave requests (for manager / admin)
  Future<List<PendingLeaveRequest>> getPendingRequests() async {
    try {
      final url = Uri.parse(
        '${services.baseUrl}/leave-requests/manage/pending',
      );
      final response = await http.get(
        url,
        headers: await services.getAuthHeaders(),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final List<dynamic> data = jsonResponse['data'];
        return data.map((item) => PendingLeaveRequest.fromJson(item)).toList();
      } else {
        throw Exception(jsonResponse['message'] ?? 'Gagal mengambil data');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Approve leave request
  Future<void> approveLeaveRequest(int id) async {
    try {
      final url = Uri.parse(
        '${services.baseUrl}/leave-requests/manage/$id/status',
      );

      final response = await http.put(
        url,
        headers: await services.getAuthHeaders(),
        body: jsonEncode({'status': 'approved'}),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return;
      } else {
        throw Exception(
          jsonResponse['message'] ?? 'Gagal menyetujui pengajuan',
        );
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Reject leave request
  Future<void> rejectLeaveRequest(int id, String reason) async {
    try {
      final url = Uri.parse(
        '${services.baseUrl}/leave-requests/manage/$id/status',
      );

      final response = await http.put(
        url,
        headers: await services.getAuthHeaders(),
        body: jsonEncode({'status': 'rejected', 'rejection_reason': reason}),
      );

      final jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return;
      } else {
        throw Exception(jsonResponse['message'] ?? 'Gagal menolak pengajuan');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
