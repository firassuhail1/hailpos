import 'package:flutter/foundation.dart';
import 'package:pos/models/ProductPerformances.dart';
import 'package:pos/services/product_performances_services.dart';

class ProductPerformanceController with ChangeNotifier {
  final ProductPerformanceService _service = ProductPerformanceService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  ProductPerformanceData? _performanceData;

  String _selectedPeriod = 'this_month';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];
  List<int> _selectedCategoryIds = [];
  String _selectedRanking = 'best_seller';
  int _currentPage = 1;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  ProductPerformanceData? get performanceData => _performanceData;
  String get selectedPeriod => _selectedPeriod;
  String? get customStartDate => _customStartDate;
  String? get customEndDate => _customEndDate;
  List<int> get selectedOutletIds => _selectedOutletIds;
  List<int> get selectedCategoryIds => _selectedCategoryIds;
  String get selectedRanking => _selectedRanking;

  Future<void> loadProductPerformance({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
      _currentPage = 1;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getProductPerformance(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        categoryIds: _selectedCategoryIds.isEmpty ? null : _selectedCategoryIds,
        ranking: _selectedRanking,
        page: _currentPage,
      );

      if (response.success) {
        _performanceData = response.data;
      } else {
        _errorMessage = 'Failed to load product performance';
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
    loadProductPerformance();
  }

  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
    loadProductPerformance();
  }

  void updateOutletSelection(List<int> outletIds) {
    _selectedOutletIds = outletIds;
    notifyListeners();
    loadProductPerformance();
  }

  void updateCategorySelection(List<int> categoryIds) {
    _selectedCategoryIds = categoryIds;
    notifyListeners();
    loadProductPerformance();
  }

  void updateRanking(String ranking) {
    _selectedRanking = ranking;
    notifyListeners();
    loadProductPerformance();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
