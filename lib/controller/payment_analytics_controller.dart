import 'package:flutter/foundation.dart';
import 'package:pos/models/PaymentAnalytics.dart';
import 'package:pos/services/payment_analytics_services.dart';

class PaymentAnalyticsController with ChangeNotifier {
  final PaymentAnalyticsService _service = PaymentAnalyticsService();

  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _errorMessage;
  PaymentAnalyticsData? _analyticsData;

  String _selectedPeriod = 'this_month';
  String? _customStartDate;
  String? _customEndDate;
  List<int> _selectedOutletIds = [];
  String? _selectedPaymentMethod;

  bool get isLoading => _isLoading;
  bool get isRefreshing => _isRefreshing;
  String? get errorMessage => _errorMessage;
  PaymentAnalyticsData? get analyticsData => _analyticsData;
  String get selectedPeriod => _selectedPeriod;
  String? get selectedPaymentMethod => _selectedPaymentMethod;

  Future<void> loadPaymentAnalytics({bool isRefresh = false}) async {
    if (isRefresh) {
      _isRefreshing = true;
    } else {
      _isLoading = true;
    }
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getPaymentAnalytics(
        period: _selectedPeriod,
        startDate: _customStartDate,
        endDate: _customEndDate,
        outletIds: _selectedOutletIds.isEmpty ? null : _selectedOutletIds,
        paymentMethod: _selectedPaymentMethod,
      );

      if (response.success) {
        _analyticsData = response.data;
      } else {
        _errorMessage = 'Failed to load payment analytics';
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
    loadPaymentAnalytics();
  }

  void updateCustomDateRange(String startDate, String endDate) {
    _selectedPeriod = 'custom';
    _customStartDate = startDate;
    _customEndDate = endDate;
    notifyListeners();
    loadPaymentAnalytics();
  }

  void updatePaymentMethodFilter(String? method) {
    _selectedPaymentMethod = method;
    notifyListeners();
    loadPaymentAnalytics();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
