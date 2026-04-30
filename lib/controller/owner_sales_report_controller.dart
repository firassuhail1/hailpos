import 'package:flutter/foundation.dart';
import 'package:pos/models/OwnerSalesReport.dart';
import 'package:pos/services/owner_sales_report_services.dart';

class OwnerSalesReportController with ChangeNotifier {
  final OwnerSalesReportService _service = OwnerSalesReportService();

  // State variables
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  SalesReportData? _reportData;
  PaginationData? _paginationData;

  // Filters
  String _selectedPeriod = 'today';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];
  String _productFilter = 'revenue';
  String _categoryFilter = 'revenue';
  String _outletFilter = 'average';
  String _timeView = 'daily';
  int _currentPage = 1;

  // Getters
  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  SalesReportData? get reportData => _reportData;
  PaginationData? get paginationData => _paginationData;
  String get selectedPeriod => _selectedPeriod;
  String? get customStartDate => _customStartDate;
  String? get customEndDate => _customEndDate;
  List<int> get selectedOutletIds => _selectedOutletIds;
  String get productFilter => _productFilter;
  String get categoryFilter => _categoryFilter;
  String get outletFilter => _outletFilter;
  String get timeView => _timeView;
  int get currentPage => _currentPage;

  // Load sales report
  Future<void> loadSalesReport({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
      _currentPage = 1;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getSalesReport(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        productFilter: _productFilter,
        categoryFilter: _categoryFilter,
        outletFilter: _outletFilter,
        timeView: _timeView,
        page: _currentPage,
      );

      if (response.success) {
        _reportData = response.data;
        _paginationData = response.pagination;
      } else {
        _errorMessage = 'Failed to load report';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      notifyListeners();
    }
  }

  // Load more transactions (pagination)
  Future<void> loadMoreTransactions() async {
    if (_paginationData == null || _currentPage >= _paginationData!.lastPage) {
      return;
    }

    _currentPage++;

    try {
      final response = await _service.getSalesReport(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        productFilter: _productFilter,
        categoryFilter: _categoryFilter,
        outletFilter: _outletFilter,
        timeView: _timeView,
        page: _currentPage,
      );

      if (response.success && _reportData != null) {
        // Append new transactions
        _reportData!.transactions.addAll(response.data.transactions);
        _paginationData = response.pagination;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      _currentPage--; // Revert page number on error
      notifyListeners();
    }
  }

  // Update period filter
  void updatePeriod(String period) {
    _selectedPeriod = period;
    if (period != 'custom') {
      _customStartDate = null;
      _customEndDate = null;
    }
    _currentPage = 1;
    notifyListeners();
    loadSalesReport();
  }

  // Update custom date range
  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    _currentPage = 1;
    notifyListeners();
    loadSalesReport();
  }

  // Update outlet selection
  void updateOutletSelection(List<int> outletIds) {
    _selectedOutletIds = outletIds;
    _currentPage = 1;
    notifyListeners();
    loadSalesReport();
  }

  // Update product filter
  void updateProductFilter(String filter) {
    _productFilter = filter;
    _currentPage = 1;
    notifyListeners();
    loadSalesReport();
  }

  // Update category filter
  void updateCategoryFilter(String filter) {
    _categoryFilter = filter;
    _currentPage = 1;
    notifyListeners();
    loadSalesReport();
  }

  // Update outlet comparison filter
  void updateOutletFilter(String filter) {
    _outletFilter = filter;
    _currentPage = 1;
    notifyListeners();
    loadSalesReport();
  }

  // Update time view
  void updateTimeView(String view) {
    _timeView = view;
    notifyListeners();
    loadSalesReport();
  }

  // Export Excel
  Future<void> exportExcel(String reportType, String format) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.exportExcel(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Export failed: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Export PDF
  Future<void> exportPdf() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.exportPdf(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Export failed: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
