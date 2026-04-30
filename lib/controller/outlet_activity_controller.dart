import 'package:flutter/material.dart';
import 'package:pos/models/OutletActivity.dart';
import 'package:pos/services/outlet_activity_services.dart';

class OutletActivityController with ChangeNotifier {
  final OutletActivityService outletActivityService = OutletActivityService();
  // State untuk recent activities (dashboard)
  List<OutletActivity> _recentActivities = [];
  bool _isLoadingRecent = false;
  String? _recentError;

  // State untuk all activities (halaman lihat semua)
  List<OutletActivity> _allActivities = [];
  bool _isLoadingAll = false;
  String? _allError;
  ActivityMeta? _meta;

  // Current filter
  String _currentFilter = 'today';
  String? _currentActivityType;
  String? _customStartDate;
  String? _customEndDate;

  // Getters
  List<OutletActivity> get recentActivities => _recentActivities;
  bool get isLoadingRecent => _isLoadingRecent;
  String? get recentError => _recentError;

  List<OutletActivity> get allActivities => _allActivities;
  bool get isLoadingAll => _isLoadingAll;
  String? get allError => _allError;
  ActivityMeta? get meta => _meta;

  String get currentFilter => _currentFilter;
  String? get currentActivityType => _currentActivityType;

  /// Load recent activities untuk dashboard
  Future<void> loadRecentActivities() async {
    _isLoadingRecent = true;
    _recentError = null;
    notifyListeners();

    try {
      final response = await outletActivityService.getRecentActivities();

      if (response.success) {
        _recentActivities = response.data;
        _recentError = null;
      } else {
        _recentError = response.message;
      }
    } catch (e) {
      _recentError = e.toString();
    } finally {
      _isLoadingRecent = false;
      notifyListeners();
    }
  }

  /// Load all activities dengan filter
  Future<void> loadAllActivities({
    String? filter,
    String? activityType,
    String? startDate,
    String? endDate,
    int page = 1,
    int perPage = 20,
    bool append = false, // untuk infinite scroll
  }) async {
    _isLoadingAll = true;
    _allError = null;

    if (filter != null) _currentFilter = filter;
    if (activityType != null) _currentActivityType = activityType;
    if (startDate != null) _customStartDate = startDate;
    if (endDate != null) _customEndDate = endDate;

    notifyListeners();

    try {
      final response = await outletActivityService.getAllActivities(
        filter: _currentFilter,
        activityType: _currentActivityType,
        startDate: _customStartDate,
        endDate: _customEndDate,
        page: page,
        perPage: perPage,
      );

      if (response.success) {
        if (append) {
          _allActivities.addAll(response.data);
        } else {
          _allActivities = response.data;
        }
        _meta = response.meta;
        _allError = null;
      } else {
        _allError = response.message;
      }
    } catch (e) {
      _allError = e.toString();
    } finally {
      _isLoadingAll = false;
      notifyListeners();
    }
  }

  /// Refresh activities
  Future<void> refreshRecentActivities() async {
    await loadRecentActivities();
  }

  Future<void> refreshAllActivities() async {
    await loadAllActivities(page: 1);
  }

  /// Load next page (untuk pagination/infinite scroll)
  Future<void> loadNextPage() async {
    if (_meta != null && _meta!.currentPage < _meta!.lastPage) {
      await loadAllActivities(page: _meta!.currentPage + 1, append: true);
    }
  }

  /// Reset filter
  void resetFilter() {
    _currentFilter = 'today';
    _currentActivityType = null;
    _customStartDate = null;
    _customEndDate = null;
    notifyListeners();
  }

  /// Clear all data
  void clearData() {
    _recentActivities = [];
    _allActivities = [];
    _meta = null;
    _recentError = null;
    _allError = null;
    notifyListeners();
  }
}
