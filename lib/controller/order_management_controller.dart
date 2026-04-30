import 'package:flutter/material.dart';
import 'package:pos/services/order_management_services.dart';

class OrderManagementController extends ChangeNotifier {
  final OrderManagementService _service = OrderManagementService();

  // State
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;

  List<dynamic> _pendingOrders = [];
  List<dynamic> _approvedOrders = [];
  List<dynamic> _completedOrders = [];

  Map<String, dynamic>? _statistics;
  Map<String, dynamic>? _selectedOrder;

  // Getters
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;

  List<dynamic> get pendingOrders => _pendingOrders;
  List<dynamic> get approvedOrders => _approvedOrders;
  List<dynamic> get completedOrders => _completedOrders;

  Map<String, dynamic>? get statistics => _statistics;
  Map<String, dynamic>? get selectedOrder => _selectedOrder;

  int get pendingCount => _pendingOrders.length;
  int get approvedCount => _approvedOrders.length;
  int get completedCount => _completedOrders.length;

  /// Fetch pending orders
  Future<void> fetchPendingOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getPendingOrders();

      if (response['success'] == true) {
        _pendingOrders = response['data'] ?? [];
        print('Pending orders fetched: ${_pendingOrders.length}');
      } else {
        _errorMessage = response['message'] ?? 'Gagal mengambil data order';
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      print('Fetch pending orders error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh pending orders (pull to refresh)
  Future<void> refreshPendingOrders() async {
    _isRefreshing = true;
    notifyListeners();

    try {
      final response = await _service.getPendingOrders();

      if (response['success'] == true) {
        _pendingOrders = response['data'] ?? [];
        print('Pending orders refreshed: ${_pendingOrders.length}');
      }
    } catch (e) {
      print('Refresh pending orders error: $e');
    } finally {
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Fetch orders by status
  Future<void> fetchOrdersByStatus(String status) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getOrdersByStatus(status: status);

      if (response['success'] == true) {
        final data = response['data'];
        List<dynamic> orders = [];

        if (data is Map && data.containsKey('data')) {
          orders = data['data'] ?? [];
        } else if (data is List) {
          orders = data;
        }

        switch (status) {
          case 'approved':
            _approvedOrders = orders;
            break;
          case 'completed':
            _completedOrders = orders;
            break;
          default:
            break;
        }
      } else {
        _errorMessage = response['message'];
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      print('Fetch orders by status error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get order detail
  // Future<void> fetchOrderDetail(int orderId) async {
  //   try {
  //     final response = await _service.getOrderDetail(orderId);

  //     if (response['success'] == true) {
  //       _selectedOrder = response['data'];
  //       notifyListeners();
  //     }
  //   } catch (e) {
  //     print('Fetch order detail error: $e');
  //   }
  // }

  /// Fetch statistics
  Future<void> fetchStatistics() async {
    try {
      final response = await _service.getStatistics();

      if (response['success'] == true) {
        _statistics = response['data'];
        notifyListeners();
      }
    } catch (e) {
      print('Fetch statistics error: $e');
    }
  }

  /// Approve order
  Future<bool> approveOrder(int orderId) async {
    try {
      final response = await _service.approveOrder(orderId);

      if (response['success'] == true) {
        // Remove from pending list
        _pendingOrders.removeWhere((order) => order['id'] == orderId);

        // Refresh data
        await fetchPendingOrders();
        await fetchStatistics();

        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      notifyListeners();
      print('Approve order error: $e');
      return false;
    }
  }

  /// Reject order
  Future<bool> rejectOrder({
    required int orderId,
    required String reason,
    required String refundType,
    double? refundAmount,
  }) async {
    try {
      final response = await _service.rejectOrder(
        orderId: orderId,
        reason: reason,
        refundType: refundType,
        refundAmount: refundAmount,
      );

      if (response['success'] == true) {
        // Remove from pending list
        _pendingOrders.removeWhere((order) => order['id'] == orderId);

        // Refresh data
        await fetchPendingOrders();
        await fetchStatistics();

        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      notifyListeners();
      print('Reject order error: $e');
      return false;
    }
  }

  /// Complete order
  Future<bool> completeOrder(int orderId) async {
    try {
      final response = await _service.completeOrder(orderId);

      if (response['success'] == true) {
        // Remove from approved list
        _approvedOrders.removeWhere((order) => order['id'] == orderId);

        // Refresh data
        await fetchOrdersByStatus('approved');
        await fetchStatistics();

        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: $e';
      notifyListeners();
      print('Complete order error: $e');
      return false;
    }
  }

  /// Validate stock
  Future<Map<String, dynamic>?> validateStock(int orderId) async {
    try {
      final response = await _service.validateStock(orderId);

      if (response['success'] == true) {
        return response['data'];
      }
      return null;
    } catch (e) {
      print('Validate stock error: $e');
      return null;
    }
  }

  /// Register device token for FCM
  Future<bool> registerDeviceToken({
    required String deviceToken,
    required String deviceType,
    String? deviceName,
    String? deviceModel,
    String? osVersion,
    String? appVersion,
  }) async {
    try {
      final response = await _service.registerDeviceToken(
        deviceToken: deviceToken,
        deviceType: deviceType,
        deviceName: deviceName,
        deviceModel: deviceModel,
        osVersion: osVersion,
        appVersion: appVersion,
      );

      if (response['success'] == true) {
        print('Device token registered successfully');
        return true;
      }

      return false;
    } catch (e) {
      print('Register device token error: $e');
      return false;
    }
  }

  /// Test notification
  Future<bool> testNotification() async {
    try {
      final response = await _service.testNotification();
      return response['success'] == true;
    } catch (e) {
      print('Test notification error: $e');
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear selected order
  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }

  /// Set selected order
  void setSelectedOrder(Map<String, dynamic> order) {
    _selectedOrder = order;
    notifyListeners();
  }
}
