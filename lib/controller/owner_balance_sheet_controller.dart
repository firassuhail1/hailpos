import 'package:flutter/foundation.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:pos/services/owner_financial_dashboard_services.dart';

class OwnerBalanceSheetController with ChangeNotifier {
  final OwnerFinancialDashboardService _service =
      OwnerFinancialDashboardService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  BalanceSheetData? _balanceSheetData;

  String? _asOfDate;
  List<int> _selectedOutletIds = [];

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  BalanceSheetData? get balanceSheetData => _balanceSheetData;
  String? get asOfDate => _asOfDate;

  Future<void> loadBalanceSheet({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getBalanceSheet(
        asOfDate: _asOfDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
      );

      if (response.success) {
        _balanceSheetData = response.data;
      } else {
        _errorMessage = 'Failed to load balance sheet';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  void updateAsOfDate(String? date) {
    _asOfDate = date;
    notifyListeners();
    loadBalanceSheet();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
