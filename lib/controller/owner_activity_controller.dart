import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:pos/models/OwnerActivity.dart';
import 'package:pos/services/services.dart';

class OwnerActivityController extends ChangeNotifier {
  final MainServices services = MainServices();

  // --- State Variables ---

  // Recent Activities State
  List<OwnerActivity> _recentActivities = [];
  bool _isLoadingRecent = false;
  String? _recentError;

  // All Activities State
  List<OwnerActivity> _allActivities = [];
  bool _isLoadingAll = false;
  String? _allError;
  int _currentPage = 1;
  int _lastPage = 1;
  int _totalItems = 0;

  // Filters
  int? _selectedOutletId;
  String? _selectedPriority;
  String? _selectedActivityType;
  String? _searchQuery;

  // --- Getters ---
  List<OwnerActivity> get recentActivities => _recentActivities;
  bool get isLoadingRecent => _isLoadingRecent;
  String? get recentError => _recentError;

  List<OwnerActivity> get allActivities => _allActivities;
  bool get isLoadingAll => _isLoadingAll;
  String? get allError => _allError;
  int get currentPage => _currentPage;
  int get lastPage => _lastPage;
  int get totalItems => _totalItems;
  bool get hasMorePages => _currentPage < _lastPage;

  int? get selectedOutletId => _selectedOutletId;
  String? get selectedPriority => _selectedPriority;
  String? get selectedActivityType => _selectedActivityType;
  String? get searchQuery => _searchQuery;

  // --- Core Methods ---

  /// Load recent activities (for dashboard widget)
  Future<void> loadRecentActivities() async {
    _isLoadingRecent = true;
    _recentError = null;
    notifyListeners();

    try {
      final url = Uri.parse('${services.baseUrl}/activities/recent');
      final response = await http.get(
        url,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final dataJson = json.decode(response.body);

        if (dataJson['success'] == true) {
          final List<dynamic> data = dataJson['data'];
          _recentActivities =
              data.map((json) => OwnerActivity.fromJson(json)).toList();
          _recentError = null;
        } else {
          _recentError = dataJson['message'] ?? 'Failed to load activities';
        }
      } else {
        // Handle non-200 status codes
        final errorJson = json.decode(response.body);
        _recentError =
            errorJson['message'] ?? 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      _recentError = 'An unexpected error occurred: $e';
    } finally {
      _isLoadingRecent = false;
      notifyListeners();
    }
  }

  /// Load all activities with pagination and filters
  Future<void> loadAllActivities({bool loadMore = false}) async {
    if (loadMore && !hasMorePages) return;
    if (_isLoadingAll) return;

    _isLoadingAll = true;
    _allError = null;

    final int requestedPage = loadMore ? _currentPage + 1 : 1;

    if (!loadMore) {
      _allActivities = [];
    }

    notifyListeners();

    try {
      final queryParams = <String, String>{
        'page': requestedPage.toString(),
        'per_page': '20',
      };

      if (_selectedOutletId != null) {
        queryParams['outlet_id'] = _selectedOutletId.toString();
      }
      if (_selectedPriority != null) {
        queryParams['priority'] = _selectedPriority!;
      }
      if (_selectedActivityType != null) {
        queryParams['activity_type'] = _selectedActivityType!;
      }
      if (_searchQuery != null && _searchQuery!.isNotEmpty) {
        queryParams['search'] = _searchQuery!;
      }

      final uri = Uri.parse(
        '${services.baseUrl}/activities',
      ).replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );

      if (response.statusCode == 200) {
        final dataJson = json.decode(response.body);

        if (dataJson['success'] == true) {
          final List<dynamic> data = dataJson['data'];
          final pagination = dataJson['pagination'];

          final newActivities =
              data.map((json) => OwnerActivity.fromJson(json)).toList();

          if (loadMore) {
            _allActivities.addAll(newActivities);
            _currentPage = requestedPage;
          } else {
            _allActivities = newActivities;
            _currentPage = 1; // Reset to 1 for initial load
          }

          _lastPage = pagination['last_page'];
          _totalItems = pagination['total'];
          _allError = null;
        } else {
          _allError = dataJson['message'] ?? 'Failed to load activities';
          if (loadMore) _currentPage = requestedPage - 1; // Revert on failure
        }
      } else {
        // Handle non-200 status codes
        final errorJson = json.decode(response.body);
        _allError =
            errorJson['message'] ?? 'Server error: ${response.statusCode}';
        if (loadMore) _currentPage = requestedPage - 1; // Revert page increment
      }
    } catch (e) {
      _allError = 'An unexpected error occurred: $e';
      if (!loadMore) {
        _allActivities = [];
      } else {
        _currentPage = requestedPage - 1; // Revert page increment
      }
    } finally {
      _isLoadingAll = false;
      notifyListeners();
    }
  }

  /// Set filters and reload
  void setFilters({
    int? outletId,
    String? priority,
    String? activityType,
    String? search,
  }) {
    _selectedOutletId = outletId;
    _selectedPriority = priority;
    _selectedActivityType = activityType;
    _searchQuery = search;
    // Panggil loadAllActivities untuk memuat ulang dengan filter baru (loadMore=false)
    loadAllActivities();
  }

  /// Clear all filters
  void clearFilters() {
    _selectedOutletId = null;
    _selectedPriority = null;
    _selectedActivityType = null;
    _searchQuery = null;
    loadAllActivities();
  }

  /// Refresh recent activities
  Future<void> refreshRecent() async {
    await loadRecentActivities();
  }

  /// Refresh all activities
  Future<void> refreshAll() async {
    await loadAllActivities();
  }
}
