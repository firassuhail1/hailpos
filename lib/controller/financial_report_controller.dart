import 'package:flutter/material.dart';
import 'package:pos/models/AccountBalances.dart';
import 'package:pos/models/FinancialReport.dart';
import 'package:pos/services/financial_report_services.dart';

class FinancialReportController extends ChangeNotifier {
  // Services
  final FinancialReportService financialReportServices =
      FinancialReportService();

  // State
  bool _isLoading = false;
  String? _error;

  // Data
  FinancialSummary? _financialSummary;
  ProfitLossStatement? _profitLoss;
  CashFlowReport? _cashFlow;
  AccountBalancesWithSum? _accountBalances;

  // Filters
  int _currentOutletId = 1;
  String _currentPeriod = 'today';
  String? _startDate;
  String? _endDate;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  FinancialSummary? get financialSummary => _financialSummary;
  ProfitLossStatement? get profitLoss => _profitLoss;
  CashFlowReport? get cashFlow => _cashFlow;
  AccountBalancesWithSum? get accountBalances => _accountBalances;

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

  // Load financial summary
  Future<void> loadFinancialSummary({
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
      _financialSummary = await financialReportServices.getFinancialSummary(
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
      );
      print(_financialSummary);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load profit & loss
  Future<void> loadProfitLoss({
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
      _profitLoss = await financialReportServices.getProfitLoss(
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

  // Load cash flow
  Future<void> loadCashFlow({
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
      _cashFlow = await financialReportServices.getCashFlow(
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

  // Load account balances
  Future<void> loadAccountBalances({int? outletId}) async {
    _setLoading(true);
    _clearError();

    try {
      _accountBalances = await financialReportServices.getAccountBalances(
        outletId: outletId ?? _currentOutletId,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load all financial data at once
  Future<void> loadAllFinancialData({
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
      await Future.wait([
        loadFinancialSummary(
          outletId: outletId,
          startDate: startDate,
          endDate: endDate,
        ),
        loadAccountBalances(outletId: outletId),
      ]);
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
      await financialReportServices.exportReport(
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
    _financialSummary = null;
    _profitLoss = null;
    _cashFlow = null;
    _accountBalances = null;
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
