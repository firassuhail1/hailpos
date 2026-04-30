import 'package:flutter/material.dart';
import 'package:pos/models/SalaryComponent.dart';
import 'package:pos/services/salary_component_services.dart';

class SalaryComponentController extends ChangeNotifier {
  final SalaryComponentService _service = SalaryComponentService();

  // State
  List<SalaryComponent> _allowances = [];
  List<SalaryComponent> _deductions = [];
  Map<String, dynamic>? _summary;
  Map<String, dynamic>? _templates;
  bool _isLoading = false;
  String? _error;

  // Getters
  List<SalaryComponent> get allowances => _allowances;
  List<SalaryComponent> get deductions => _deductions;
  Map<String, dynamic>? get summary => _summary;
  Map<String, dynamic>? get templates => _templates;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load components by user
  Future<void> loadByUser(int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _service.getByUser(userId);

      _allowances = data['allowances'];
      _deductions = data['deductions'];
      _summary = data['summary'];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create component
  Future<bool> createComponent({
    required int userId,
    required int outletId,
    required String type,
    required String componentName,
    required String componentCode,
    required double amount,
    required String applicableTo,
    bool isActive = true,
    bool isTaxable = true,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final component = await _service.createComponent(
        userId: userId,
        outletId: outletId,
        type: type,
        componentName: componentName,
        componentCode: componentCode,
        amount: amount,
        applicableTo: applicableTo,
        isActive: isActive,
        isTaxable: isTaxable,
        notes: notes,
      );

      // Add to local state
      if (component.isAllowance) {
        _allowances.add(component);
      } else {
        _deductions.add(component);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update component
  Future<bool> updateComponent(int id, Map<String, dynamic> updates) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.updateComponent(id, updates);

      // Reload to get updated data
      // You need to pass userId, you might want to store it

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Toggle status
  Future<bool> toggleStatus(int id, int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.toggleStatus(id);

      // Reload data
      await loadByUser(userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete component
  Future<bool> deleteComponent(int id, int userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _service.deleteComponent(id);

      // Remove from local state
      _allowances.removeWhere((c) => c.id == id);
      _deductions.removeWhere((c) => c.id == id);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Load templates
  Future<void> loadTemplates() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _templates = await _service.getTemplates();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get total allowances
  double get totalAllowances {
    return _allowances
        .where((c) => c.isActive)
        .fold(0, (sum, c) => sum + c.amount);
  }

  // Get total deductions
  double get totalDeductions {
    return _deductions
        .where((c) => c.isActive)
        .fold(0, (sum, c) => sum + c.amount);
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Reset
  void reset() {
    _allowances = [];
    _deductions = [];
    _summary = null;
    _templates = null;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}
