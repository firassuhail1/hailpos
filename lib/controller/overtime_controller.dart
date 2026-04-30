import 'package:flutter/material.dart';
import 'package:pos/models/Overtime.dart';
import 'package:pos/services/overtime_services.dart';

class OvertimeController extends ChangeNotifier {
  OvertimeController();

  final OvertimeService _service = OvertimeService();
  // State
  List<Overtime> _overtimes = [];
  List<Overtime> _pendingApprovals = [];
  Overtime? _selectedOvertime;
  OvertimeStatistics? _statistics;

  bool _isLoading = false;
  String? _error;

  // Getters
  List<Overtime> get overtimes => _overtimes;
  List<Overtime> get pendingApprovals => _pendingApprovals;
  Overtime? get selectedOvertime => _selectedOvertime;
  OvertimeStatistics? get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Filtered overtimes by status
  List<Overtime> get pendingOvertimes =>
      _overtimes.where((o) => o.status == 'pending').toList();
  List<Overtime> get approvedOvertimes =>
      _overtimes.where((o) => o.status == 'approved').toList();
  List<Overtime> get rejectedOvertimes =>
      _overtimes.where((o) => o.status == 'rejected').toList();

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Load overtimes
  Future<void> loadOvertimes({
    int? outletId,
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      _overtimes = await _service.getOvertimes(
        outletId: outletId,
        status: status,
        startDate: startDate,
        endDate: endDate,
      );

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load pending approvals
  Future<void> loadPendingApprovals({int? outletId}) async {
    try {
      _setLoading(true);
      _setError(null);

      _pendingApprovals = await _service.getPendingApprovals(
        outletId: outletId,
      );

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load overtime detail
  Future<void> loadOvertimeDetail(int id) async {
    try {
      _setLoading(true);
      _setError(null);

      _selectedOvertime = await _service.getOvertimeDetail(id);

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create overtime
  Future<bool> createOvertime({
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
      _setLoading(true);
      _setError(null);

      final overtime = await _service.createOvertime(
        userId: userId,
        outletId: outletId,
        scheduleId: scheduleId,
        overtimeDate: overtimeDate,
        startTime: startTime,
        endTime: endTime,
        overtimeType: overtimeType,
        notes: notes,
      );

      // Add to list
      _overtimes.insert(0, overtime);

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Approve overtime
  Future<bool> approveOvertime(int id) async {
    try {
      _setLoading(true);
      _setError(null);

      final updatedOvertime = await _service.approveOvertime(id);

      // Update in list
      final index = _overtimes.indexWhere((o) => o.id == id);
      if (index != -1) {
        _overtimes[index] = updatedOvertime;
      }

      // Update in pending approvals
      _pendingApprovals.removeWhere((o) => o.id == id);

      // Update selected if same
      if (_selectedOvertime?.id == id) {
        _selectedOvertime = updatedOvertime;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Reject overtime
  Future<bool> rejectOvertime(int id, String reason) async {
    try {
      _setLoading(true);
      _setError(null);

      final updatedOvertime = await _service.rejectOvertime(id, reason);

      // Update in list
      final index = _overtimes.indexWhere((o) => o.id == id);
      if (index != -1) {
        _overtimes[index] = updatedOvertime;
      }

      // Update in pending approvals
      _pendingApprovals.removeWhere((o) => o.id == id);

      // Update selected if same
      if (_selectedOvertime?.id == id) {
        _selectedOvertime = updatedOvertime;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete overtime
  Future<bool> deleteOvertime(int id) async {
    try {
      _setLoading(true);
      _setError(null);

      await _service.deleteOvertime(id);

      // Remove from list
      _overtimes.removeWhere((o) => o.id == id);
      _pendingApprovals.removeWhere((o) => o.id == id);

      // Clear selected if same
      if (_selectedOvertime?.id == id) {
        _selectedOvertime = null;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Load statistics
  Future<void> loadStatistics({int? outletId, String? month}) async {
    try {
      _setLoading(true);
      _setError(null);

      _statistics = await _service.getStatistics(
        outletId: outletId,
        month: month,
      );

      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Clear error
  void clearError() {
    _setError(null);
  }

  // Clear selected overtime
  void clearSelectedOvertime() {
    _selectedOvertime = null;
    notifyListeners();
  }

  // Refresh all data
  Future<void> refresh({int? outletId}) async {
    await Future.wait([
      loadOvertimes(outletId: outletId),
      loadPendingApprovals(outletId: outletId),
      loadStatistics(outletId: outletId),
    ]);
  }
}
