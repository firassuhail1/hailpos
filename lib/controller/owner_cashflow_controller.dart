import 'package:flutter/foundation.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:pos/services/owner_financial_dashboard_services.dart';

class OwnerCashFlowController with ChangeNotifier {
  final OwnerFinancialDashboardService _service =
      OwnerFinancialDashboardService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  CashFlowData? _cashFlowData;

  String _selectedPeriod = 'this_month';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  CashFlowData? get cashFlowData => _cashFlowData;
  String get selectedPeriod => _selectedPeriod;
  String? get customStartDate => _customStartDate;
  String? get customEndDate => _customEndDate;

  Future<void> loadCashFlow({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getCashFlow(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
      );

      if (response.success) {
        _cashFlowData = response.data;
      } else {
        _errorMessage = 'Failed to load cash flow statement';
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
    loadCashFlow();
  }

  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
    loadCashFlow();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
