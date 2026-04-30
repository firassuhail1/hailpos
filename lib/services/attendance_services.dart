// lib/features/attendance/data/attendance_service.dart (Updated with HTTP)

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/Schedule.dart';
import 'package:pos/services/services.dart';

class AttendanceService {
  final MainServices services = MainServices();

  // 1. Get Status Absensi
  Future<AttendanceStatus> getStatus() async {
    final uri = Uri.parse('${services.baseUrl}/attendance/status');

    try {
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return AttendanceStatus.fromJson(data);
      } else if (response.statusCode == 401) {
        // Penanganan Unauthorized
        throw Exception("Sesi berakhir. Silakan login kembali.");
      } else {
        // Penanganan Error dari API (misal 403, 500)
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ?? 'Gagal memuat status: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Penanganan Error Jaringan
      throw Exception('Kesalahan koneksi jaringan: ${e.toString()}');
    }
  }

  // 2. Proses Check-in / Check-out
  Future<String> processAttendance({
    required String type,
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse('${services.baseUrl}/attendance/process');
    final data = {
      'type': type,
      'timestamp': DateTime.now().toIso8601String(),
      'method': 'gps',
      'latitude': latitude,
      'longitude': longitude,
    };

    try {
      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
        body: json.encode(data), // Encode data menjadi JSON string
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['message'] ?? '$type Berhasil!';
      } else {
        // Tangkap pesan error dari Laravel (misal: "di luar radius", 403)
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ??
              'Proses absensi gagal: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Kesalahan saat memproses absensi: ${e.toString()}');
    }
  }

  // Get available schedules for swap
  Future<Map<String, dynamic>> getAvailableSchedules() async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/shift-swaps/available-schedules'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load schedules: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Get eligible target users for a schedule
  Future<Map<String, dynamic>> getEligibleTargets(int scheduleId) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/shift-swaps/eligible-targets/$scheduleId',
        ),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load eligible targets: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Create swap request
  Future<Map<String, dynamic>> createSwapRequest({
    required int requesterScheduleId,
    required int targetScheduleId,
    required int targetUserId,
    String? reason,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final body = json.encode({
        'requester_schedule_id': requesterScheduleId,
        'target_schedule_id': targetScheduleId,
        'target_user_id': targetUserId,
        'reason': reason,
      });

      final response = await http.post(
        Uri.parse('${services.baseUrl}/shift-swaps'),
        headers: headers,
        body: body,
      );

      final responseData = json.decode(response.body);

      print(responseData);
      if (response.statusCode == 201) {
        return responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create swap request',
        );
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Get my swap requests
  Future<Map<String, dynamic>> getMyRequests() async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/shift-swaps/my-requests'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load requests: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Get swap detail
  Future<Map<String, dynamic>> getSwapDetail(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/shift-swaps/$id'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load swap detail: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Cancel swap request
  Future<Map<String, dynamic>> cancelSwapRequest(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/shift-swaps/$id/cancel'),
        headers: headers,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to cancel');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Approve swap by target
  Future<Map<String, dynamic>> approveByTarget(int id) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/shift-swaps/$id/approve-target'),
        headers: headers,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to approve');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Reject swap by target
  Future<Map<String, dynamic>> rejectByTarget(int id, String reason) async {
    try {
      final headers = await services.getAuthHeaders();
      final body = json.encode({'rejection_reason': reason});

      final response = await http.post(
        Uri.parse('${services.baseUrl}/shift-swaps/$id/reject-target'),
        headers: headers,
        body: body,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to reject');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Get pending approvals for manager
  Future<Map<String, dynamic>> getPendingApprovals() async {
    try {
      final headers = await await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/shift-swaps/pending-approvals'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load pending approvals: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Approve swap by manager
  Future<Map<String, dynamic>> approveByManager(int id) async {
    try {
      final headers = await await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/shift-swaps/$id/approve-manager'),
        headers: headers,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to approve');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Reject swap by manager
  Future<Map<String, dynamic>> rejectByManager(int id, String reason) async {
    try {
      final headers = await await services.getAuthHeaders();
      final body = json.encode({'rejection_reason': reason});

      final response = await http.post(
        Uri.parse('${services.baseUrl}/shift-swaps/$id/reject-manager'),
        headers: headers,
        body: body,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Failed to reject');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
