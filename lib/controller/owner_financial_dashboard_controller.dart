import 'package:flutter/foundation.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/services/owner_financial_dashboard_services.dart';

class OwnerFinancialDashboardController with ChangeNotifier {
  // Loading states
  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingOutlets = false;

  // Error handling
  String? _errorMessage;

  // Data
  FinancialDashboardData? _dashboardData;
  List<Outlet> _availableOutlets = [];

  // Filter states
  String _selectedPeriod = 'this_month';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];

  // Getters
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingOutlets => _isLoadingOutlets;
  String? get errorMessage => _errorMessage;
  FinancialDashboardData? get dashboardData => _dashboardData;
  String get selectedPeriod => _selectedPeriod;
  List<Outlet> get availableOutlets => _availableOutlets;
  List<int> get selectedOutletIds => _selectedOutletIds;

  String? get customStartDate => _customStartDate;
  String? get customEndDate => _customEndDate;

  // Check if all outlets are selected (empty list means all)
  bool get isAllOutletsSelected => _selectedOutletIds.isEmpty;

  /// Load available outlets from API
  Future<void> loadOutlets() async {
    _isLoadingOutlets = true;
    notifyListeners();

    try {
      final List<Outlet> outlets = await OutletService().getAllOutlets();

      print('outletssss : $outlets');
      _availableOutlets = outlets;
    } catch (e) {
      print('Error loading outlets: $e');
      _errorMessage = 'Error loading outlets: $e';
    } finally {
      _isLoadingOutlets = false;
      notifyListeners();
    }
  }

  /// Load financial dashboard data
  Future<void> loadFinancialDashboard({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await OwnerFinancialDashboardService()
          .getFinancialDashboard(
            period: _selectedPeriod,
            startDate: _customStartDate,
            endDate: _customEndDate,
            outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
          );

      if (response.success) {
        _dashboardData = response.data;
      } else {
        _errorMessage = 'Failed to load financial dashboard';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  /// Update period filter
  void updatePeriod(String period) {
    _selectedPeriod = period;
    if (period != 'custom') {
      _customStartDate = null;
      _customEndDate = null;
    }
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Update custom date range
  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Update outlet selection (replace all)
  void updateSelectedOutlets(List<int> outletIds) {
    _selectedOutletIds = outletIds;
    // _saveOutletSelection();
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Toggle single outlet selection
  void toggleOutlet(int outletId) {
    if (_selectedOutletIds.contains(outletId)) {
      _selectedOutletIds.remove(outletId);
    } else {
      _selectedOutletIds.add(outletId);
    }
    // _saveOutletSelection();
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Select all outlets (clear selection)
  void selectAllOutlets() {
    _selectedOutletIds.clear();
    // _saveOutletSelection();
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Deselect all outlets
  void deselectAllOutlets() {
    _selectedOutletIds.clear();
    // _saveOutletSelection();
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Check if specific outlet is selected
  bool isOutletSelected(int outletId) {
    return _selectedOutletIds.contains(outletId);
  }

  /// Get selected outlets count
  int get selectedOutletsCount => _selectedOutletIds.length;

  /// Get selected outlet names
  String getSelectedOutletNames() {
    if (_selectedOutletIds.isEmpty) {
      return 'Semua Outlet';
    }

    final selectedOutlets =
        _availableOutlets
            .where((outlet) => _selectedOutletIds.contains(outlet.id))
            .map((outlet) => outlet.outletName)
            .toList();

    if (selectedOutlets.isEmpty) {
      return 'Semua Outlet';
    }

    if (selectedOutlets.length == 1) {
      return selectedOutlets.first;
    }

    return selectedOutlets.join(', ');
  }

  /// Save outlet selection to local storage
  // Future<void> _saveOutletSelection() async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     await prefs.setStringList(
  //       'selected_outlet_ids',
  //       _selectedOutletIds.map((id) => id.toString()).toList(),
  //     );
  //   } catch (e) {
  //     print('Error saving outlet selection: $e');
  //   }
  // }

  /// Load saved outlet selection from local storage
  // Future<void> _loadSavedOutletSelection() async {
  //   try {
  //     final prefs = await SharedPreferences.getInstance();
  //     final savedIds = prefs.getStringList('selected_outlet_ids');

  //     if (savedIds != null && savedIds.isNotEmpty) {
  //       _selectedOutletIds =
  //           savedIds
  //               .map((id) => int.tryParse(id))
  //               .where((id) => id != null)
  //               .cast<int>()
  //               .toList();

  //       // Validate that saved outlets still exist
  //       _selectedOutletIds =
  //           _selectedOutletIds
  //               .where(
  //                 (id) => _availableOutlets.any((outlet) => outlet.id == id),
  //               )
  //               .toList();
  //     }
  //   } catch (e) {
  //     print('Error loading saved outlet selection: $e');
  //   }
  // }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Reset all filters to default
  void resetFilters() {
    _selectedPeriod = 'this_month';
    _customStartDate = null;
    _customEndDate = null;
    _selectedOutletIds.clear();
    // _saveOutletSelection();
    notifyListeners();
    loadFinancialDashboard();
  }

  /// Refresh all data (outlets + dashboard)
  Future<void> refreshAll() async {
    await loadOutlets();
    await loadFinancialDashboard(isRefresh: true);
  }

  /// Dispose method to clean up
  @override
  void dispose() {
    super.dispose();
  }
}
