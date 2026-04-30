import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pos/models/LeaveRequest.dart';
import 'package:pos/services/leave_request_services.dart';

class LeaveRequestController extends ChangeNotifier {
  final LeaveRequestService _service = LeaveRequestService();

  // State
  bool _isLoading = false;
  String? _error;
  List<LeaveRequest> _leaveRequests = [];
  LeaveRequestStatistics? _statistics;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<LeaveRequest> get leaveRequests => _leaveRequests;
  LeaveRequestStatistics? get statistics => _statistics;

  // Filter getters
  List<LeaveRequest> get pendingRequests =>
      _leaveRequests.where((req) => req.status == 'pending').toList();

  List<LeaveRequest> get approvedRequests =>
      _leaveRequests.where((req) => req.status == 'approved').toList();

  List<LeaveRequest> get rejectedRequests =>
      _leaveRequests.where((req) => req.status == 'rejected').toList();

  /// Fetch all leave requests
  Future<void> fetchLeaveRequests() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _leaveRequests = await _service.getLeaveRequests();
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _leaveRequests = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch statistics
  Future<void> fetchStatistics({int? year, int? month}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _statistics = await _service.getStatistics(year: year, month: month);
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _statistics = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create new leave request
  Future<bool> createLeaveRequest({
    required String type,
    required String startDate,
    required String endDate,
    required String reason,
    File? attachment,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final newRequest = await _service.createLeaveRequest(
        type: type,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        attachment: attachment,
      );

      // Add to local list
      _leaveRequests.insert(0, newRequest);
      _error = null;
      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();

      return false;
    }
  }

  /// Get detail of leave request
  Future<LeaveRequest?> getLeaveRequestDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final detail = await _service.getLeaveRequestDetail(id);
      _error = null;
      _isLoading = false;
      notifyListeners();

      return detail;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();

      return null;
    }
  }

  /// Cancel leave request
  Future<bool> cancelLeaveRequest(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.cancelLeaveRequest(id);

      // Remove from local list
      _leaveRequests.removeWhere((req) => req.id == id);

      _error = null;
      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();

      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset state
  void reset() {
    _isLoading = false;
    _error = null;
    _leaveRequests = [];
    _statistics = null;
    notifyListeners();
  }
}
