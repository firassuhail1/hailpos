import 'package:flutter/material.dart';
import 'package:pos/models/payroll.dart';
import 'package:pos/services/payroll_services.dart';

class PayrollController extends ChangeNotifier {
  final PayrollService _payrollService = PayrollService();

  // State
  List<Payroll> _payrolls = [];
  Payroll? _selectedPayroll;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Payroll> get payrolls => _payrolls;
  Payroll? get selectedPayroll => _selectedPayroll;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load payrolls
  Future<void> loadPayrolls({
    int? outletId,
    int? userId,
    String? status,
    int page = 1,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _payrolls = await _payrollService.getPayrolls(
        outletId: outletId,
        userId: userId,
        status: status,
        page: page,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load payroll detail
  Future<void> loadPayrollDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedPayroll = await _payrollService.getPayrollDetail(id);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Generate payroll
  Future<bool> generatePayroll({
    required int userId,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final payroll = await _payrollService.generatePayroll(
        userId: userId,
        periodStart: periodStart,
        periodEnd: periodEnd,
      );

      _selectedPayroll = payroll;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error =
          _error = e.toString().replaceFirst(
            'Exception: Error: Exception:',
            '',
          );
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Approve payroll
  Future<bool> approvePayroll(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _payrollService.approvePayroll(id);

      // Reload detail
      await loadPayrollDetail(id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Mark as paid
  Future<bool> markAsPaid(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _payrollService.markAsPaid(id);

      // Reload detail
      await loadPayrollDetail(id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get slip URL
  String getSlipUrl(int payrollId) {
    return _payrollService.getSlipUrl(payrollId);
  }

  // Get slip download URL
  String getSlipDownloadUrl(int payrollId) {
    return _payrollService.getSlipDownloadUrl(payrollId);
  }

  // Filter by status
  List<Payroll> filterByStatus(String status) {
    return _payrolls.where((p) => p.status == status).toList();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Reset
  void reset() {
    _payrolls = [];
    _selectedPayroll = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
