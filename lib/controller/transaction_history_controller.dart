import 'package:flutter/foundation.dart';
import 'package:pos/models/OwnerTransactionReport.dart';
import 'package:pos/services/owner_transaction_report_services.dart';

class TransactionHistoryController with ChangeNotifier {
  final TransactionHistoryService _service = TransactionHistoryService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  TransactionHistoryData? _historyData;
  PaginationData? _paginationData;

  String _selectedPeriod = 'today';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];
  List<int> _selectedCashierIds = [];
  List<String> _selectedPaymentMethods = [];
  String? _selectedStatus;
  String _sortBy = 'date';
  String _sortOrder = 'desc';
  String? _searchQuery;
  int _currentPage = 1;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  TransactionHistoryData? get historyData => _historyData;
  PaginationData? get paginationData => _paginationData;
  String get selectedPeriod => _selectedPeriod;
  String get sortBy => _sortBy;
  String get sortOrder => _sortOrder;
  List<String> get selectedPaymentMethods => _selectedPaymentMethods;
  String? get selectedStatus => _selectedStatus;

  Future<void> loadTransactionHistory({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
      _currentPage = 1;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getTransactions(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        cashierIds: _selectedCashierIds.isEmpty ? null : _selectedCashierIds,
        paymentMethods:
            _selectedPaymentMethods.isEmpty ? null : _selectedPaymentMethods,
        status: _selectedStatus,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        search: _searchQuery,
        page: _currentPage,
      );

      if (response.success) {
        if (isRefresh || _currentPage == 1) {
          _historyData = response.data;
        } else {
          // Append for pagination
          if (_historyData != null) {
            _historyData!.transactions.addAll(response.data.transactions);
          }
        }
        _paginationData = response.pagination;
      } else {
        _errorMessage = 'Failed to load transactions';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      _isRefreshing = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreTransactions() async {
    if (_paginationData == null ||
        !_paginationData!.hasMorePages ||
        _isLoadingMore) {
      return;
    }

    _isLoadingMore = true;
    _currentPage++;
    notifyListeners();

    await loadTransactionHistory();
  }

  void updatePeriod(String period) {
    _selectedPeriod = period;
    if (period != 'custom') {
      _customStartDate = null;
      _customEndDate = null;
    }
    _currentPage = 1;
    notifyListeners();
    loadTransactionHistory();
  }

  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    _currentPage = 1;
    notifyListeners();
    loadTransactionHistory();
  }

  void updatePaymentMethodFilter(List<String> methods) {
    _selectedPaymentMethods = methods;
    _currentPage = 1;
    notifyListeners();
    loadTransactionHistory();
  }

  void updateStatusFilter(String? status) {
    _selectedStatus = status;
    _currentPage = 1;
    notifyListeners();
    loadTransactionHistory();
  }

  void updateSorting(String sortBy, String sortOrder) {
    _sortBy = sortBy;
    _sortOrder = sortOrder;
    _currentPage = 1;
    notifyListeners();
    loadTransactionHistory();
  }

  void updateSearch(String? query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
    loadTransactionHistory();
  }

  Future<void> exportExcel(String reportType, String format) async {
    try {
      await _service.exportExcel(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        cashierIds: _selectedCashierIds.isEmpty ? null : _selectedCashierIds,
        paymentMethods:
            _selectedPaymentMethods.isEmpty ? null : _selectedPaymentMethods,
        status: _selectedStatus,
        reportType: reportType,
        format: format,
      );
    } catch (e) {
      _errorMessage = 'Export failed: $e';
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
