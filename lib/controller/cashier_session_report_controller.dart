import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/CashierSession.dart';
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/models/PaginationMeta.dart';
import 'package:pos/services/cashier_session_report_services.dart';
import 'package:pos/services/services.dart';

class CashierSessionReportController extends ChangeNotifier {
  final CashierSessionReportService _service = CashierSessionReportService();

  // State variables
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isPaginating = false;
  bool _isRefreshingHistory = false;
  bool _isOfflineHistoryData = false;
  String? _paginationErrorMessage;
  DateTime? _lastHistorySyncAt;

  List<CashierSessionItem> _sessions = [];
  PaginationMeta? _paginationMeta;
  CashierSessionDetail? _selectedSessionDetail;
  List<CashierSession> _history = [];
  CashierSession? _currentSession;

  bool _isInitialized = false;

  // Filter states
  DateTime? _startDate;
  DateTime? _endDate;
  String _filterType = 'today'; // today, week, month, custom
  int _currentPage = 1;
  final int _perPage = 20;
  int? _currentOutletId;

  // Getters
  List<CashierSession> get history => _history;
  CashierSession? get currentSession => _currentSession;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isPaginating => _isPaginating;
  bool get isRefreshingHistory => _isRefreshingHistory;
  bool get isOfflineHistoryData => _isOfflineHistoryData;
  String? get paginationErrorMessage => _paginationErrorMessage;
  DateTime? get lastHistorySyncAt => _lastHistorySyncAt;
  String? get errorMessage => _errorMessage;
  List<CashierSessionItem> get sessions => _sessions;
  PaginationMeta? get paginationMeta => _paginationMeta;
  CashierSessionDetail? get selectedSessionDetail => _selectedSessionDetail;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get filterType => _filterType;
  int get currentPage => _currentPage;
  bool get hasMorePages =>
      _paginationMeta != null && _currentPage < _paginationMeta!.lastPage;

  // Tambahkan di level class controller
  int _loadSessionsVersion = 0; // ← token untuk cancel request lama

  // ✅ Debounce 300ms + version token
  Timer? _debounceTimer;

  /// Initialize with outlet ID
  void setOutletId(int outletId) {
    _currentOutletId = outletId;
  }

  /// Load cashier sessions with current filter
  Future<void> loadSessions({bool isRefresh = true, int? version}) async {
    if (_currentOutletId == null) {
      final outlet = await MainServices().getOutlet();
      _currentOutletId = outlet?.id;
      if (_currentOutletId == null) {
        _errorMessage = 'Outlet ID not set';
        notifyListeners();
        return;
      }
    }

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
        outletId: _currentOutletId!,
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

      // ✅ Cek versi — buang hasil jika sudah ada request lebih baru
      if (version != null && version != _loadSessionsVersion) {
        print(
          'DEBUG: Discard result version $version, current: $_loadSessionsVersion',
        );
        return;
      }

      if (isRefresh) {
        _sessions = response.data;
      } else {
        _sessions.addAll(response.data);
      }

      _paginationMeta = response.pagination;
      _errorMessage = null;
    } catch (e) {
      // ✅ Cek versi juga di catch
      if (version != null && version != _loadSessionsVersion) {
        print(
          'DEBUG: Discard error version $version, current: $_loadSessionsVersion',
        );
        return;
      }

      // if (_sessions.isEmpty) {
      //   _errorMessage = e.toString().replaceAll('Exception: ', '');
      // }

      // ✅ Selalu set error, bukan hanya saat sessions kosong
      _errorMessage = e.toString().replaceAll('Exception: ', '');

      // ✅ Kosongkan data lama agar tidak menampilkan data stale
      if (isRefresh) {
        _sessions = [];
      }
    } finally {
      // ✅ Hanya update state jika versi masih relevan
      if (version == null || version == _loadSessionsVersion) {
        _isLoading = false;
        _isLoadingMore = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMoreSessions() async {
    if (!hasMorePages || _isLoadingMore) return;
    _currentPage++;
    await loadSessions(isRefresh: false);
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> setFilterToday() async {
    _filterType = 'today';
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    _endDate = DateTime(now.year, now.month, now.day);
    notifyListeners(); // ← update UI chip dulu biar responsif
    await _debouncedLoadSessions();
  }

  Future<void> setFilterThisWeek() async {
    _filterType = 'week';
    final now = DateTime.now();
    final weekday = now.weekday;
    _startDate = now.subtract(Duration(days: weekday - 1));
    _startDate = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
    _endDate = _startDate!.add(const Duration(days: 6));
    _endDate = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);
    notifyListeners();
    await _debouncedLoadSessions();
  }

  Future<void> setFilterThisMonth() async {
    _filterType = 'month';
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
    notifyListeners();
    await _debouncedLoadSessions();
  }

  Future<void> setCustomFilter(DateTime startDate, DateTime endDate) async {
    _filterType = 'custom';
    _startDate = DateTime(startDate.year, startDate.month, startDate.day);
    _endDate = DateTime(endDate.year, endDate.month, endDate.day);
    notifyListeners();
    await _debouncedLoadSessions();
  }

  Future<void> clearFilter() async {
    _filterType = 'today';
    _startDate = null;
    _endDate = null;
    notifyListeners();
    await _debouncedLoadSessions();
  }

  Future<void> _debouncedLoadSessions() async {
    _debounceTimer?.cancel();

    final completer = Completer<void>();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      // Ambil versi saat ini sebelum request dimulai
      _loadSessionsVersion++;
      final currentVersion = _loadSessionsVersion;

      print('DEBUG: Start load version $currentVersion, filter: $_filterType');

      await loadSessions(isRefresh: true, version: currentVersion);

      completer.complete();
    });

    return completer.future;
  }

  /// Refresh data
  Future<void> refresh() async {
    await loadSessions(isRefresh: true);
  }

  /// Get detail of specific session
  Future<void> getSessionDetail(int sessionId, {String? localId}) async {
    if (_currentOutletId == null) {
      final outlet = await MainServices().getOutlet();
      _currentOutletId = outlet?.id;
      if (_currentOutletId == null) {
        _errorMessage = 'Outlet ID not set';
        notifyListeners();
        return;
      }
    }

    _isLoading = true;
    _errorMessage = null;
    _selectedSessionDetail = null;
    notifyListeners();

    try {
      // Service sudah menangani offline fallback (internet check + lokal DB).
      // Exception hanya terjadi jika data benar-benar tidak ada di lokal maupun server.
      _selectedSessionDetail = await _service.getCashierSessionDetail(
        sessionId: sessionId,
        outletId: _currentOutletId!,
        localId: localId,
      );
      _errorMessage = null;
    } catch (e, stackTrace) {
      print("❌ Error Detail Sesi (tidak ada data lokal maupun server): $e");
      print(
        "❌ Error Detail Sesi (tidak ada data lokal maupun server): $stackTrace",
      );
      // Error hanya ditampilkan jika benar-benar tidak ada data sama sekali
      _errorMessage = 'Data sesi tidak ditemukan. Periksa koneksi Anda.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Adjust cash difference
  Future<bool> adjustCashDifference({
    required int sessionId,
    required double correctEndingAmount,
    required String adjustmentReason,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.adjustCashDifference(
        sessionId: sessionId,
        correctEndingAmount: correctEndingAmount,
        adjustmentReason: adjustmentReason,
      );

      if (response.success) {
        // Refresh session detail after adjustment
        await getSessionDetail(sessionId);

        // Also refresh list
        await loadSessions(isRefresh: true);

        _errorMessage = null;
        return true;
      } else {
        _errorMessage = response.message;
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchInitialHistory({bool isRefresh = false}) async {
    if ((_isLoading && !isRefresh) || _isRefreshingHistory) return;

    if (isRefresh) {
      _isRefreshingHistory = true;
    } else {
      _isLoading = true;
      _history = [];
      _paginationMeta = null;
      _errorMessage = null;
    }
    _paginationErrorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getHistory(1);

      final fetched =
          (response['data'] as List)
              .map(
                (json) => CashierSession.fromJson(json as Map<String, dynamic>),
              )
              .toList();

      _history = fetched;
      _paginationMeta = PaginationMeta.fromJson(
        response['meta'] as Map<String, dynamic>,
      );

      _isOfflineHistoryData = _detectOfflineHistory(response, fetched);
      _lastHistorySyncAt = DateTime.now();
      _errorMessage = null;
    } catch (e) {
      if (_history.isEmpty) {
        _errorMessage = 'Gagal memuat riwayat. Periksa koneksi Anda.';
      }
    } finally {
      _isLoading = false;
      _isRefreshingHistory = false;
      notifyListeners();
    }
  }

  Future<void> fetchCurrentSession({int? outletId}) async {
    try {
      final response = await _service.getCurrentSession(outletId: outletId);
      final data = response['data'];

      if (data is List && data.isNotEmpty) {
        _currentSession = CashierSession.fromJson(
          data.first as Map<String, dynamic>,
        );
      } else {
        _currentSession = null;
      }

      notifyListeners();
    } catch (e) {
      _currentSession = null;
      notifyListeners();
    }
  }

  // 2. Load More (untuk Pagination)
  Future<void> loadMoreHistory() async {
    if (_isPaginating || !hasMorePages) return;

    _isPaginating = true;
    _paginationErrorMessage = null;
    final nextPage = (_paginationMeta?.currentPage ?? 0) + 1;
    notifyListeners();

    try {
      final response = await _service.getHistory(nextPage);

      final newSessions =
          (response['data'] as List)
              .map(
                (json) => CashierSession.fromJson(json as Map<String, dynamic>),
              )
              .toList();

      _history.addAll(newSessions);
      _paginationMeta = PaginationMeta.fromJson(
        response['meta'] as Map<String, dynamic>,
      );
      _isOfflineHistoryData = _detectOfflineHistory(response, _history);
      _lastHistorySyncAt = DateTime.now();
      _paginationErrorMessage = null;
    } catch (e) {
      _paginationErrorMessage =
          'Koneksi tidak stabil. Data lanjutan belum termuat.';
    } finally {
      _isPaginating = false;
      notifyListeners();
    }
  }

  Future<void> retryLoadMoreHistory() async {
    if (_isPaginating || !hasMorePages) return;
    await loadMoreHistory();
  }

  bool _detectOfflineHistory(
    Map<String, dynamic> response,
    List<CashierSession> data,
  ) {
    final source = (response['source'] ?? '').toString().toLowerCase();
    if (source == 'local' || source == 'offline') return true;

    final meta = response['meta'];
    if (meta is Map<String, dynamic>) {
      final total = meta['total'];
      if (total is int && total > data.length && data.isNotEmpty) {
        return false;
      }
    }
    return false;
  }

  Future<void> initFromLocal() async {
    if (_isInitialized) return;

    try {
      // Load dari Drift dulu sebelum apapun
      final localSession = await _service.getLocalCurrentSession();
      if (localSession != null) {
        _currentSession = localSession;
        notifyListeners(); // UI langsung dapat data, tidak ada flicker
      }
    } catch (e) {
      print('initFromLocal error: $e');
    }

    _isInitialized = true;
  }

  /// Clear selected session detail
  void clearSelectedDetail() {
    _selectedSessionDetail = null;
    notifyListeners();
  }

  /// Get formatted date range text
  String getDateRangeText() {
    if (_startDate == null || _endDate == null) {
      return 'Semua Data';
    }

    final formatter = DateFormat('dd MMM yyyy', 'id_ID');

    if (_startDate!.isAtSameMomentAs(_endDate!)) {
      return formatter.format(_startDate!);
    }

    return '${formatter.format(_startDate!)} - ${formatter.format(_endDate!)}';
  }

  /// Get filter type display text
  String getFilterTypeText() {
    switch (_filterType) {
      case 'today':
        return 'Hari Ini';
      case 'week':
        return 'Minggu Ini';
      case 'month':
        return 'Bulan Ini';
      case 'custom':
        return 'Kustom';
      default:
        return 'Semua';
    }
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
    // Clean up
    super.dispose();
  }
}
