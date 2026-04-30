import 'package:flutter/foundation.dart';
import 'package:pos/models/CashierPerformances.dart';
import 'package:pos/services/cashier_performances_services.dart';

class CashierPerformanceController with ChangeNotifier {
  final CashierPerformanceService _service = CashierPerformanceService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  CashierPerformanceData? _performanceData;

  String _selectedPeriod = 'this_month';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];
  int? _selectedCashierId;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  CashierPerformanceData? get performanceData => _performanceData;
  String get selectedPeriod => _selectedPeriod;

  Future<void> loadCashierPerformance({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getCashierPerformance(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        cashierId: _selectedCashierId,
      );

      if (response.success) {
        _performanceData = response.data;
      } else {
        _errorMessage = 'Failed to load cashier performance';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void updatePeriod(String period) {
    _selectedPeriod = period;
    if (period != 'custom') {
      _customStartDate = null;
      _customEndDate = null;
    }
    notifyListeners();
    loadCashierPerformance();
  }

  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
    loadCashierPerformance();
  }

  void updateOutletSelection(List<int> outletIds) {
    _selectedOutletIds = outletIds;
    notifyListeners();
    loadCashierPerformance();
  }

  void updateCashierSelection(int? cashierId) {
    _selectedCashierId = cashierId;
    notifyListeners();
    loadCashierPerformance();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
