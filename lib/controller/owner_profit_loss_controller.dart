import 'package:flutter/foundation.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:pos/services/owner_financial_dashboard_services.dart';

class OwnerProfitLossController with ChangeNotifier {
  final OwnerFinancialDashboardService _service =
      OwnerFinancialDashboardService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  ProfitLossData? _profitLossData;

  String _selectedPeriod = 'this_month';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];
  bool _showComparison = true;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  ProfitLossData? get profitLossData => _profitLossData;
  String get selectedPeriod => _selectedPeriod;
  bool get showComparison => _showComparison;

  Future<void> loadProfitLoss({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getProfitLoss(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        comparison: _showComparison,
      );

      if (response.success) {
        _profitLossData = response.data;
      } else {
        _errorMessage = 'Failed to load P&L statement';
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
    loadProfitLoss();
  }

  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
    loadProfitLoss();
  }

  void toggleComparison() {
    _showComparison = !_showComparison;
    notifyListeners();
    loadProfitLoss();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
