import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/PaginationMeta.dart';
import 'package:pos/services/owner_cashier_session_report_services.dart';

class OwnerCashierSessionReportController extends ChangeNotifier {
  final OwnerCashierSessionReportService _service =
      OwnerCashierSessionReportService();

  // State variables
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  List<CashierSessionItem> _sessions = [];
  List<Outlet> _outlets = [];
  PaginationMeta? _paginationMeta;
  int? _selectedOutletId;

  // Filter states
  DateTime? _startDate;
  DateTime? _endDate;
  String _filterType = 'today';
  int _currentPage = 1;
  final int _perPage = 20;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;
  List<CashierSessionItem> get sessions => _sessions;
  List<Outlet> get outlets => _outlets;
  PaginationMeta? get paginationMeta => _paginationMeta;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get filterType => _filterType;
  int get currentPage => _currentPage;
  int? get selectedOutletId => _selectedOutletId;
  bool get hasMorePages =>
      _paginationMeta != null && _currentPage < _paginationMeta!.lastPage;

  /// Load outlets for owner
  Future<void> loadOutlets() async {
    try {
      _outlets = await _service.getOutlets();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
    }
  }

  /// Select outlet
  Future<void> selectOutlet(int? outletId) async {
    _selectedOutletId = outletId;
    await loadSessions(isRefresh: true);
  }

  /// Load cashier sessions with current filter
  Future<void> loadSessions({bool isRefresh = true}) async {
    if (isRefresh) {
      _currentPage = 1;
      _isLoading = true;
      _errorMessage = null;
    } else {
      _isLoadingMore = true;
    }

    notifyListeners();

    try {
      final response = await _service.getCashierSessions(
        outletId: _selectedOutletId, // null = all outlets
        startDate:
            _startDate != null
                ? DateFormat('yyyy-MM-dd').format(_startDate!)
                : null,
        endDate:
            _endDate != null
                ? DateFormat('yyyy-MM-dd').format(_endDate!)
                : null,
        page: _currentPage,
        perPage: _perPage,
      );

      if (isRefresh) {
        _sessions = response.data;
      } else {
        _sessions.addAll(response.data);
      }

      _paginationMeta = response.pagination;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      if (isRefresh) {
        _sessions = [];
      }
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Load more sessions (pagination)
  Future<void> loadMoreSessions() async {
    if (!hasMorePages || _isLoadingMore) return;

    _currentPage++;
    await loadSessions(isRefresh: false);
  }

  /// Set filter to today
  Future<void> setFilterToday() async {
    _filterType = 'today';
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(now.year, now.month, now.day);
    await loadSessions(isRefresh: true);
  }

  /// Set filter to this week
  Future<void> setFilterThisWeek() async {
    _filterType = 'week';
    final now = DateTime.now();
    final weekday = now.weekday;

    _startDate = now.subtract(Duration(days: weekday - 1));
    _startDate = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);

    _endDate = _startDate!.add(const Duration(days: 6));
    _endDate = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);

    await loadSessions(isRefresh: true);
  }

  /// Set filter to this month
  Future<void> setFilterThisMonth() async {
    _filterType = 'month';
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
    await loadSessions(isRefresh: true);
  }

  /// Set custom date range filter
  Future<void> setCustomFilter(DateTime startDate, DateTime endDate) async {
    _filterType = 'custom';
    _startDate = DateTime(startDate.year, startDate.month, startDate.day);
    _endDate = DateTime(endDate.year, endDate.month, endDate.day);
    await loadSessions(isRefresh: true);
  }

  /// Refresh data
  Future<void> refresh() async {
    await loadSessions(isRefresh: true);
  }

  /// Group sessions by date
  Map<String, List<CashierSessionItem>> get groupedSessions {
    final Map<String, List<CashierSessionItem>> grouped = {};

    for (var session in _sessions) {
      final date = session.shiftDate;
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(session);
    }

    return grouped;
  }

  /// Get formatted date header
  String getFormattedDateHeader(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) {
        return 'Hari Ini, ${DateFormat('dd MMMM yyyy', 'id_ID').format(date)}';
      } else if (dateOnly == yesterday) {
        return 'Kemarin, ${DateFormat('dd MMMM yyyy', 'id_ID').format(date)}';
      } else {
        return DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(date);
      }
    } catch (e) {
      return dateString;
    }
  }

  /// Calculate summary statistics
  Map<String, dynamic> getSummaryStats() {
    if (_sessions.isEmpty) {
      return {
        'total_sessions': 0,
        'total_sales': 0.0,
        'total_difference': 0.0,
        'sessions_with_difference': 0,
      };
    }

    double totalSales = 0;
    double totalDifference = 0;
    int sessionsWithDifference = 0;

    for (var session in _sessions) {
      totalSales += session.totalSales;
      totalDifference += session.cashDifference;
      if (session.hasDifference) {
        sessionsWithDifference++;
      }
    }

    return {
      'total_sessions': _sessions.length,
      'total_sales': totalSales,
      'total_difference': totalDifference,
      'sessions_with_difference': sessionsWithDifference,
    };
  }

  @override
  void dispose() {
    super.dispose();
  }
}
