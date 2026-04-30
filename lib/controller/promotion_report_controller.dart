import 'package:flutter/material.dart';
import 'package:pos/models/PromotionReport.dart';
import 'package:pos/services/promotion_report_services.dart';

class PromotionReportController with ChangeNotifier {
  final PromotionReportService promotionReportService =
      PromotionReportService();

  PromotionReport? _reportData;
  bool _isLoading = false;
  String? _errorMessage;

  // Filter states
  String _selectedPeriod = 'this_month';
  DateTime? _startDate;
  DateTime? _endDate;
  int? _selectedOutletId;
  int? _selectedPromotionId;
  int? _selectedCategoryId;

  // Getters
  PromotionReport? get reportData => _reportData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedPeriod => _selectedPeriod;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  int? get selectedOutletId => _selectedOutletId;
  int? get selectedPromotionId => _selectedPromotionId;
  int? get selectedCategoryId => _selectedCategoryId;

  // Period options
  final List<Map<String, String>> periodOptions = [
    {'value': 'today', 'label': 'Hari Ini'},
    {'value': 'this_week', 'label': 'Minggu Ini'},
    {'value': 'last_week', 'label': 'Minggu Lalu'},
    {'value': 'this_month', 'label': 'Bulan Ini'},
    {'value': 'last_month', 'label': 'Bulan Lalu'},
    {'value': 'this_year', 'label': 'Tahun Ini'},
    {'value': 'last_year', 'label': 'Tahun Lalu'},
    {'value': 'custom', 'label': 'Custom'},
  ];

  Future<void> fetchReport() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? formattedStartDate;
      String? formattedEndDate;

      if (_selectedPeriod == 'custom' &&
          _startDate != null &&
          _endDate != null) {
        formattedStartDate = _startDate!.toIso8601String().split('T')[0];
        formattedEndDate = _endDate!.toIso8601String().split('T')[0];
      }

      _reportData = await promotionReportService.getPromotionReport(
        period: _selectedPeriod != 'custom' ? _selectedPeriod : null,
        startDate: formattedStartDate,
        endDate: formattedEndDate,
        outletId: _selectedOutletId,
        promotionId: _selectedPromotionId,
        categoryId: _selectedCategoryId,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  void setPeriod(String period) {
    _selectedPeriod = period;
    if (period != 'custom') {
      _startDate = null;
      _endDate = null;
    }
    notifyListeners();
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    if (start != null && end != null) {
      _selectedPeriod = 'custom';
    }
    notifyListeners();
  }

  void setOutletFilter(int? outletId) {
    _selectedOutletId = outletId;
    notifyListeners();
  }

  void setPromotionFilter(int? promotionId) {
    _selectedPromotionId = promotionId;
    notifyListeners();
  }

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void clearFilters() {
    _selectedPeriod = 'this_month';
    _startDate = null;
    _endDate = null;
    _selectedOutletId = null;
    _selectedPromotionId = null;
    _selectedCategoryId = null;
    notifyListeners();
  }

  void resetError() {
    _errorMessage = null;
    notifyListeners();
  }
}
