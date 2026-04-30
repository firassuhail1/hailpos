import 'package:flutter/material.dart';
import 'package:pos/models/SalesTarget.dart';
import 'package:pos/services/sales_target_services.dart';

class SalesTargetController extends ChangeNotifier {
  final SalesTargetService salesTargetServices = SalesTargetService();

  // State
  bool _isLoading = false;
  String? _error;

  // Data
  List<SalesTarget> _targets = [];
  SalesTarget? _selectedTarget;
  TargetAchievement? _achievement;

  // Filters
  int _currentOutletId = 1;
  int? _filterYear;
  int? _filterMonth;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<SalesTarget> get targets => _targets;
  SalesTarget? get selectedTarget => _selectedTarget;
  TargetAchievement? get achievement => _achievement;

  int get currentOutletId => _currentOutletId;
  int? get filterYear => _filterYear;
  int? get filterMonth => _filterMonth;

  // Setters
  void setOutletId(int outletId) {
    _currentOutletId = outletId;
    notifyListeners();
  }

  void setFilters({int? year, int? month}) {
    _filterYear = year;
    _filterMonth = month;
    notifyListeners();
  }

  // Load targets list
  Future<void> loadTargets({int? outletId, int? year, int? month}) async {
    _setLoading(true);
    _clearError();

    final outlet = await services.getOutlet();
    try {
      _targets = await salesTargetServices.getTargets(
        outletId: outletId ?? outlet!.id,
        year: year ?? _filterYear,
        month: month ?? _filterMonth,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Load target detail
  Future<void> loadTargetDetail(int id) async {
    _setLoading(true);
    _clearError();

    try {
      _selectedTarget = await salesTargetServices.getTargetDetail(id);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create target
  Future<bool> createTarget(SalesTargetFormData formData) async {
    _setLoading(true);
    _clearError();

    try {
      final target = await salesTargetServices.createTarget(formData);
      _targets.insert(0, target);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Update target
  Future<bool> updateTarget(int id, SalesTargetFormData formData) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedTarget = await salesTargetServices.updateTarget(
        id,
        formData,
      );

      final index = _targets.indexWhere((t) => t.id == id);
      if (index != -1) {
        _targets[index] = updatedTarget;
      }

      if (_selectedTarget?.id == id) {
        _selectedTarget = updatedTarget;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete target
  Future<bool> deleteTarget(int id) async {
    _setLoading(true);
    _clearError();

    try {
      await salesTargetServices.deleteTarget(id);
      _targets.removeWhere((t) => t.id == id);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Load achievement
  Future<void> loadAchievement({
    int? outletId,
    required int year,
    required int month,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      _achievement = await salesTargetServices.getAchievement(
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

  // Clear selected target
  void clearSelectedTarget() {
    _selectedTarget = null;
    notifyListeners();
  }

  // Clear achievement
  void clearAchievement() {
    _achievement = null;
    notifyListeners();
  }

  // Clear data
  void clearData() {
    _targets = [];
    _selectedTarget = null;
    _achievement = null;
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
