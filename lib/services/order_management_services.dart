import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/services/services.dart';

class OrderManagementService {
  final MainServices services = MainServices();

  /// Get pending orders (status: paid, waiting approval)
  Future<Map<String, dynamic>> getPendingOrders() async {
    try {
      final outlet = await services.getOutlet();
      if (outlet == null) {
        return {'success': false, 'message': 'Outlet tidak ditemukan'};
      }

      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/orders/pending?outlet_id=${outlet.id}'),
        headers: headers,
      );

      print('Get Pending Orders Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal mengambil data order'};
    } catch (e) {
      print('Get pending orders error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get orders by status
  Future<Map<String, dynamic>> getOrdersByStatus({
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final outlet = await services.getOutlet();
      if (outlet == null) {
        return {'success': false, 'message': 'Outlet tidak ditemukan'};
      }

      final headers = await services.getAuthHeaders();

      String url =
          '${services.baseUrl}/orders?outlet_id=${outlet.id}&page=$page&per_page=$perPage';
      if (status != null && status.isNotEmpty) {
        url += '&status=$status';
      }

      final response = await http.get(Uri.parse(url), headers: headers);

      print('Get Orders By Status Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal mengambil data order'};
    } catch (e) {
      print('Get orders by status error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get order detail
  Future<Map<String, dynamic>> getOrderDetail(int orderId) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/orders/$orderId'),
        headers: headers,
      );

      print('Get Order Detail Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal mengambil detail order'};
    } catch (e) {
      print('Get order detail error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Get order statistics
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final outlet = await services.getOutlet();
      if (outlet == null) {
        return {'success': false, 'message': 'Outlet tidak ditemukan'};
      }

      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse(
          '${services.baseUrl}/orders/statistics?outlet_id=${outlet.id}',
        ),
        headers: headers,
      );

      print('Get Statistics Response: ${response.statusCode}');
      print('Get Statistics Response: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal mengambil statistik'};
    } catch (e) {
      print('Get statistics error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Approve order
  Future<Map<String, dynamic>> approveOrder(int orderId) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/orders/$orderId/approve'),
        headers: headers,
      );

      print('Approve Order Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      // Handle error response
      final errorBody = jsonDecode(response.body);
      return {
        'success': false,
        'message': errorBody['message'] ?? 'Gagal menyetujui order',
      };
    } catch (e) {
      print('Approve order error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Reject order
  Future<Map<String, dynamic>> rejectOrder({
    required int orderId,
    required String reason,
    required String refundType, // 'full' or 'partial'
    double? refundAmount,
  }) async {
    try {
      final headers = await services.getAuthHeaders();

      final body = {'reason': reason, 'refund_type': refundType};

      if (refundType == 'partial' && refundAmount != null) {
        body['refund_amount'] = refundAmount.toString();
      }

      final response = await http.post(
        Uri.parse('${services.baseUrl}/orders/$orderId/reject'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Reject Order Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      final errorBody = jsonDecode(response.body);
      return {
        'success': false,
        'message': errorBody['message'] ?? 'Gagal menolak order',
      };
    } catch (e) {
      print('Reject order error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Complete order
  Future<Map<String, dynamic>> completeOrder(int orderId) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/orders/$orderId/complete'),
        headers: headers,
      );

      print('Complete Order Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      final errorBody = jsonDecode(response.body);
      return {
        'success': false,
        'message': errorBody['message'] ?? 'Gagal menyelesaikan order',
      };
    } catch (e) {
      print('Complete order error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Validate stock before approval
  Future<Map<String, dynamic>> validateStock(int orderId) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/orders/$orderId/validate-stock'),
        headers: headers,
      );

      print('Validate Stock Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal validasi stok'};
    } catch (e) {
      print('Validate stock error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Register device token for FCM
  Future<Map<String, dynamic>> registerDeviceToken({
    required String deviceToken,
    required String deviceType, // 'android', 'ios', 'web'
    String? deviceName,
    String? deviceModel,
    String? osVersion,
    String? appVersion,
  }) async {
    try {
      final headers = await services.getAuthHeaders();

      final body = {
        'device_token': deviceToken,
        'device_type': deviceType,
        'device_name': deviceName,
        'device_model': deviceModel,
        'os_version': osVersion,
        'app_version': appVersion,
      };

      final response = await http.post(
        Uri.parse('${services.baseUrl}/device-token/register'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('Register Device Token Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal mendaftarkan device token'};
    } catch (e) {
      print('Register device token error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Unregister device token
  Future<Map<String, dynamic>> unregisterDeviceToken(String deviceToken) async {
    try {
      final headers = await services.getAuthHeaders();

      final response = await http.post(
        Uri.parse('${services.baseUrl}/device-token/unregister'),
        headers: headers,
        body: jsonEncode({'device_token': deviceToken}),
      );

      print('Unregister Device Token Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal menghapus device token'};
    } catch (e) {
      print('Unregister device token error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  /// Test notification
  Future<Map<String, dynamic>> testNotification() async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.post(
        Uri.parse('${services.baseUrl}/notification/test'),
        headers: headers,
      );

      print('Test Notification Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return {'success': false, 'message': 'Gagal mengirim test notification'};
    } catch (e) {
      print('Test notification error: $e');
      return {'success': false, 'message': 'Error: $e'};
    }
  }
}
