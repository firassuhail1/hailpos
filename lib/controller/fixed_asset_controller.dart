import 'package:flutter/material.dart';
import 'package:pos/models/FixedAsset.dart';
import 'package:pos/models/FixedAssetDepreciation.dart';
import 'package:pos/services/fixed_asset_services.dart';

class FixedAssetController extends ChangeNotifier {
  final FixedAssetService _service = FixedAssetService();

  // State variables
  List<FixedAsset> _assets = [];
  FixedAsset? _selectedAsset;
  List<DepreciationSchedule> _depreciationSchedule = [];
  List<FixedAssetDepreciation> _depreciationHistory = [];
  Map<String, dynamic>? _statistics;

  bool _isLoading = false;
  String? _error;

  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  int _perPage = 15;

  // Getters
  List<FixedAsset> get assets => _assets;
  FixedAsset? get selectedAsset => _selectedAsset;
  List<DepreciationSchedule> get depreciationSchedule => _depreciationSchedule;
  List<FixedAssetDepreciation> get depreciationHistory => _depreciationHistory;
  Map<String, dynamic>? get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _currentPage < _totalPages;

  // Fetch assets with filters
  Future<void> fetchAssets({
    int? outletId,
    String? assetType,
    String? category,
    String? status,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
    int page = 1,
    bool loadMore = false,
  }) async {
    if (!loadMore) {
      _isLoading = true;
      _error = null;
      _currentPage = 1;
      notifyListeners();
    }

    try {
      final response = await _service.getFixedAssets(
        outletId: outletId,
        assetType: assetType,
        category: category,
        status: status,
        search: search,
        sortBy: sortBy,
        sortOrder: sortOrder,
        page: page,
        perPage: _perPage,
      );

      final List<dynamic> data = response['data'];
      final List<FixedAsset> fetchedAssets =
          data.map((json) => FixedAsset.fromJson(json)).toList();

      if (loadMore) {
        _assets.addAll(fetchedAssets);
      } else {
        _assets = fetchedAssets;
      }

      _currentPage = response['current_page'] ?? 1;
      _totalPages = response['last_page'] ?? 1;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load more assets (pagination)
  Future<void> loadMoreAssets({
    int? outletId,
    String? assetType,
    String? category,
    String? status,
    String? search,
    String sortBy = 'created_at',
    String sortOrder = 'desc',
  }) async {
    if (!hasMore || _isLoading) return;

    await fetchAssets(
      outletId: outletId,
      assetType: assetType,
      category: category,
      status: status,
      search: search,
      sortBy: sortBy,
      sortOrder: sortOrder,
      page: _currentPage + 1,
      loadMore: true,
    );
  }

  // Get asset detail
  Future<void> fetchAssetDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _service.getAssetDetail(id);

      _selectedAsset = FixedAsset.fromJson(response['asset']);

      if (response['depreciation_schedule'] != null) {
        _depreciationSchedule =
            (response['depreciation_schedule'] as List)
                .map((json) => DepreciationSchedule.fromJson(json))
                .toList();
      }
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create asset
  Future<String> createAsset(Map<String, dynamic> assetData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    String message = '';

    try {
      await _service.createAsset(assetData);
      message = 'Asset berhasil ditambahkan';

      // Refresh list
      await fetchAssets();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      message = '';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return message;
  }

  // Update asset
  Future<String> updateAsset(int id, Map<String, dynamic> assetData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    String message = '';

    try {
      final asset = await _service.updateAsset(id, assetData);
      message = 'Asset berhasil diupdate';

      // Update selected asset
      _selectedAsset = asset;

      // Refresh list
      await fetchAssets();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      message = '';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return message;
  }

  // Adjust asset
  Future<String> adjustAsset(
    int id,
    Map<String, dynamic> adjustmentData,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    String message = '';

    try {
      final asset = await _service.adjustAsset(id, adjustmentData);
      message = 'Asset berhasil disesuaikan';

      // Update selected asset
      _selectedAsset = asset;

      // Refresh detail to get new depreciation schedule
      await fetchAssetDetail(id);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      message = '';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return message;
  }

  // Dispose asset
  Future<String> disposeAsset(int id, Map<String, dynamic> disposalData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    String message = '';

    try {
      final asset = await _service.disposeAsset(id, disposalData);
      message = 'Asset berhasil di-disposal';

      // Update selected asset
      _selectedAsset = asset;

      // Refresh list
      await fetchAssets();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      message = '';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return message;
  }

  // Get depreciation history
  Future<void> fetchDepreciationHistory(int assetId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _depreciationHistory = await _service.getDepreciationHistory(assetId);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get statistics
  Future<void> fetchStatistics({int? outletId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _statistics = await _service.getStatistics(outletId: outletId);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear selected asset
  void clearSelectedAsset() {
    _selectedAsset = null;
    _depreciationSchedule = [];
    _depreciationHistory = [];
    notifyListeners();
  }
}
