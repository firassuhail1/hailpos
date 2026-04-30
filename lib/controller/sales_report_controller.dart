import 'package:flutter/material.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/services/sales_report_services.dart';

class SalesReportController extends ChangeNotifier {
  final SalesReportService _service = SalesReportService();

  // State management
  bool _isLoading = false;
  String? _error;

  // Data
  DashboardData? _dashboardData;
  SalesSummary? _salesSummary;
  List<DailySales> _dailySales = [];
  List<HourlySales> _hourlySales = [];
  List<PaymentMethodSales> _paymentSales = [];
  List<CategorySales> _categorySales = [];
  List<CashierSales> _cashierSales = [];
  List<TopProduct> _topProducts = [];
  List<SlowMovingProduct> _slowMovingProducts = [];
  TransactionListResponse? _transactionList;
  TransactionDetail? _transactionDetail;
  TargetComparison? _targetComparison;

  // Filters
  int _currentOutletId = 1;
  String _currentPeriod = 'today';
  String? _startDate;
  String? _endDate;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  DashboardData? get dashboardData => _dashboardData;
  SalesSummary? get salesSummary => _salesSummary;
  List<DailySales> get dailySales => _dailySales;
  List<HourlySales> get hourlySales => _hourlySales;
  List<PaymentMethodSales> get paymentSales => _paymentSales;
  List<CategorySales> get categorySales => _categorySales;
  List<CashierSales> get cashierSales => _cashierSales;
  List<TopProduct> get topProducts => _topProducts;
  List<SlowMovingProduct> get slowMovingProducts => _slowMovingProducts;
  TransactionListResponse? get transactionList => _transactionList;
  TransactionDetail? get transactionDetail => _transactionDetail;
  TargetComparison? get targetComparison => _targetComparison;

  int get currentOutletId => _currentOutletId;
  String get currentPeriod => _currentPeriod;
  String? get startDate => _startDate;
  String? get endDate => _endDate;

  // Setters
  void setOutletId(int outletId) {
    _currentOutletId = outletId;
    notifyListeners();
  }

  void setPeriod(String period) {
    _currentPeriod = period;
    notifyListeners();
  }

  void setDateRange(String? start, String? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners();
  }

  // Load Dashboard Data
  Future<void> loadDashboard({
    int? outletId,
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _dashboardData = await _service.getDashboardData(
        outletId: outletId ?? _currentOutletId,
        period: period ?? _currentPeriod,
        startDate: startDate ?? _startDate,
        endDate: endDate ?? _endDate,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Sales Summary
  Future<void> loadSalesSummary({
    int? outletId,
    String? startDate,
    String? endDate,
  }) async {
    if (startDate == null || endDate == null) {
      _setError('Start date and end date are required');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _salesSummary = await _service.getSalesSummary(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Daily Sales
  Future<void> loadDailySales({
    int? outletId,
    String? startDate,
    String? endDate,
  }) async {
    if (startDate == null || endDate == null) {
      _setError('Start date and end date are required');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _dailySales = await _service.getDailySales(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Hourly Sales
  Future<void> loadHourlySales({int? outletId, required String date}) async {
    _setLoading(true);
    _clearError();

    try {
      _hourlySales = await _service.getHourlySales(
        outletId: outletId ?? _currentOutletId,
        date: date,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Sales by Payment
  Future<void> loadSalesByPayment({
    int? outletId,
    String? startDate,
    String? endDate,
  }) async {
    if (startDate == null || endDate == null) {
      _setError('Start date and end date are required');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _paymentSales = await _service.getSalesByPayment(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Sales by Category
  Future<void> loadSalesByCategory({
    int? outletId,
    String? startDate,
    String? endDate,
  }) async {
    if (startDate == null || endDate == null) {
      _setError('Start date and end date are required');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _categorySales = await _service.getSalesByCategory(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Sales by Cashier
  Future<void> loadSalesByCashier({
    int? outletId,
    String? startDate,
    String? endDate,
  }) async {
    if (startDate == null || endDate == null) {
      _setError('Start date and end date are required');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _cashierSales = await _service.getSalesByCashier(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Top Products
  Future<void> loadTopProducts({
    int? outletId,
    String? startDate,
    String? endDate,
    int limit = 10,
    String sortBy = 'revenue',
  }) async {
    if (startDate == null || endDate == null) {
      _setError('Start date and end date are required');
      return;
    }

    _setLoading(true);
    _clearError();

    try {
      _topProducts = await _service.getTopProducts(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
        limit: limit,
        sortBy: sortBy,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Slow Moving Products
  Future<void> loadSlowMovingProducts({
    int? outletId,
    int days = 30,
    int limit = 20,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _slowMovingProducts = await _service.getSlowMovingProducts(
        outletId: outletId ?? _currentOutletId,
        days: days,
        limit: limit,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load Transaction List
  Future<void> loadTransactionList({
    int? outletId,
    String? startDate,
    String? endDate,
    String? status,
    String? paymentMethod,
    String? search,
    int perPage = 20,
    int page = 1,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _transactionList = await _service.getTransactionList(
        startDate: startDate,
        endDate: endDate,
        status: status,
        paymentMethod: paymentMethod,
        search: search,
        perPage: perPage,
        page: page,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Future<void> loadCashierTransactionList({
  //   int? outletId,
  //   String? startDate,
  //   String? endDate,
  //   String? status,
  //   String? paymentMethod,
  //   String? search,
  //   int perPage = 20,
  //   int page = 1,
  //   int? cashierSessionId,
  //   String? cashierSessionLocalId,
  //   String type = 'cashier_transactions',
  // }) async {
  //   _setLoading(true);
  //   _clearError();

  //   try {
  //     _transactionList = await _service.getCashierTransactionList(
  //       outletId: outletId,
  //       startDate: startDate,
  //       endDate: endDate,
  //       status: status,
  //       paymentMethod: paymentMethod,
  //       search: search,
  //       perPage: perPage,
  //       page: page,
  //       cashierSessionId: cashierSessionId,
  //       cashierSessionLocalId: cashierSessionLocalId,
  //       type: type,
  //     );
  //     _setLoading(false);
  //   } catch (e) {
  //     print("Error in Controller: $e");
  //     // Hanya set error jika list benar-benar kosong
  //     if (_transactionList!.data.isEmpty) {
  //       _setError(e.toString());
  //     }
  //     _setLoading(false);
  //   }
  // }

  Future<void> loadCashierTransactionList({
    int? outletId,
    String? startDate,
    String? endDate,
    String? status,
    String? paymentMethod,
    String? search,
    int perPage = 20,
    int page = 1,
    int? cashierSessionId,
    String? cashierSessionLocalId,
    String type = 'cashier_transactions',
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final result = await _service.getCashierTransactionList(
        outletId: outletId,
        startDate: startDate,
        endDate: endDate,
        status: status,
        paymentMethod: paymentMethod,
        search: search,
        perPage: perPage,
        page: page,
        cashierSessionId: cashierSessionId,
        cashierSessionLocalId: cashierSessionLocalId,
        type: type,
      );

      if (page == 1) {
        // Reset data untuk page pertama (filter baru / refresh)
        _transactionList = result;
      } else {
        // Append data untuk pagination
        if (_transactionList != null) {
          _transactionList = TransactionListResponse(
            data: [..._transactionList!.data, ...result.data],
            pagination: result.pagination, // Update pagination info
            summary: result.summary ?? _transactionList!.summary,
          );
        } else {
          _transactionList = result;
        }
      }

      _setLoading(false);
    } catch (e) {
      print("Error in Controller: $e");
      if (_transactionList == null || _transactionList!.data.isEmpty) {
        _setError(e.toString());
      }
      _setLoading(false);
    }
  }

  // Load Transaction Detail
  Future<void> loadTransactionDetail(
    dynamic transactionId, {
    String? transactionCode,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      // Kirim ID dan Code ke service
      _transactionDetail = await _service.getTransactionDetail(
        transactionId,
        transactionCode: transactionCode,
      );
      _error = null;
      print('transaction detail get : $_transactionDetail');
    } catch (e) {
      print('ew $e');
      if (_transactionDetail == null) _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load Target Comparison
  Future<void> loadTargetComparison({
    int? outletId,
    required int year,
    required int month,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _targetComparison = await _service.compareWithTarget(
        outletId: outletId ?? _currentOutletId,
        year: year,
        month: month,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Export Report
  Future<void> exportReport({
    int? outletId,
    required String startDate,
    required String endDate,
    required String format,
    required String reportType,
    required BuildContext context,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _service.exportReport(
        context: context,
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
        format: format,
        reportType: reportType,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Clear data
  void clearData() {
    _dashboardData = null;
    _salesSummary = null;
    _dailySales = [];
    _hourlySales = [];
    _paymentSales = [];
    _categorySales = [];
    _cashierSales = [];
    _topProducts = [];
    _slowMovingProducts = [];
    _transactionList = null;
    _transactionDetail = null;
    _targetComparison = null;
    notifyListeners();
  }

  // Private methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }
}
