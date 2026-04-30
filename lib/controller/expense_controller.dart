import 'package:flutter/material.dart';
import 'package:pos/models/Expense.dart';
import 'package:pos/models/PaginationMeta.dart';
import 'package:pos/services/expense_services.dart';
import 'package:pos/services/financial_report_services.dart';

class ExpenseController extends ChangeNotifier {
  // Services
  final ExpenseService expenseServices = ExpenseService();

  // State
  bool _isLoading = false;
  String? _error;

  // Data
  List<Expense> _expenses = [];
  PaginationMeta? _paginationMeta;
  Expense? _selectedExpense;
  List<ExpenseCategory> _categories = [];

  // Filters
  int _currentOutletId = 1;
  String? _statusFilter;
  int? _categoryFilter;
  String? _startDate;
  String? _endDate;
  String? _searchQuery;
  int _currentPage = 1;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Expense> get expenses => _expenses;
  PaginationMeta? get paginationMeta => _paginationMeta;
  Expense? get selectedExpense => _selectedExpense;
  List<ExpenseCategory> get categories => _categories;

  int get currentOutletId => _currentOutletId;
  String? get statusFilter => _statusFilter;
  int? get categoryFilter => _categoryFilter;
  String? get startDate => _startDate;
  String? get endDate => _endDate;
  String? get searchQuery => _searchQuery;
  int get currentPage => _currentPage;

  // Computed
  bool get hasMore =>
      _paginationMeta != null && _currentPage < _paginationMeta!.lastPage;

  double get totalExpensesAmount =>
      _expenses.fold(0.0, (sum, expense) => sum + expense.amount);

  // Setters
  void setOutletId(int outletId) {
    _currentOutletId = outletId;
    notifyListeners();
  }

  void setFilters({
    String? status,
    int? category,
    String? startDate,
    String? endDate,
    String? search,
  }) {
    _statusFilter = status;
    _categoryFilter = category;
    _startDate = startDate;
    _endDate = endDate;
    _searchQuery = search;
    _currentPage = 1;
    notifyListeners();
  }

  void clearFilters() {
    _statusFilter = null;
    _categoryFilter = null;
    _startDate = null;
    _endDate = null;
    _searchQuery = null;
    _currentPage = 1;
    notifyListeners();
  }

  // Load expenses list
  Future<void> loadExpenses({int? outletId, bool loadMore = false}) async {
    if (loadMore) {
      if (!hasMore || _isLoading) return;
      _currentPage++;
    } else {
      _currentPage = 1;
      _setLoading(true);
    }

    _clearError();

    try {
      final response = await expenseServices.getExpenses(
        outletId: outletId ?? _currentOutletId,
        startDate: _startDate,
        endDate: _endDate,
        status: _statusFilter,
        categoryId: _categoryFilter,
        search: _searchQuery,
        page: _currentPage,
      );

      if (loadMore) {
        _expenses.addAll(response.data);
      } else {
        _expenses = response.data;
      }

      _paginationMeta = response.meta;
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      if (loadMore) _currentPage--;
    }
  }

  // Load expense detail
  Future<void> loadExpenseDetail(int id) async {
    _setLoading(true);
    _clearError();

    try {
      _selectedExpense = await expenseServices.getExpenseDetail(id);
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Create expense
  Future<bool> createExpense(ExpenseFormData formData) async {
    _setLoading(true);
    _clearError();

    try {
      final expense = await expenseServices.createExpense(formData);
      _expenses.insert(0, expense);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Update expense
  Future<bool> updateExpense(int id, ExpenseFormData formData) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedExpense = await expenseServices.updateExpense(id, formData);

      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index] = updatedExpense;
      }

      if (_selectedExpense?.id == id) {
        _selectedExpense = updatedExpense;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Delete expense
  Future<bool> deleteExpense(int id) async {
    _setLoading(true);
    _clearError();

    try {
      await expenseServices.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Approve expense
  Future<bool> approveExpense(int id) async {
    _setLoading(true);
    _clearError();

    try {
      final approvedExpense = await expenseServices.approveExpense(id);

      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index] = approvedExpense;
      }

      if (_selectedExpense?.id == id) {
        _selectedExpense = approvedExpense;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Reject expense
  Future<bool> rejectExpense(int id, String reason) async {
    _setLoading(true);
    _clearError();

    try {
      final rejectedExpense = await expenseServices.rejectExpense(id, reason);

      final index = _expenses.indexWhere((e) => e.id == id);
      if (index != -1) {
        _expenses[index] = rejectedExpense;
      }

      if (_selectedExpense?.id == id) {
        _selectedExpense = rejectedExpense;
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      _categories = await expenseServices.getCategories();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Export Report
  Future<void> exportReport({
    int? outletId,
    required String startDate,
    required String endDate,
    required String format,
    required String reportType,
    required BuildContext context,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await FinancialReportService().exportReport(
        context: context,
        outletId: outletId ?? _currentOutletId,
        startDate: startDate,
        endDate: endDate,
        format: format,
        reportType: reportType,
      );
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  // Set date range filter
  void setDateRange(String? start, String? end) {
    _startDate = start;
    _endDate = end;
    _currentPage = 1;
    notifyListeners();
  }

  // Clear selected expense
  void clearSelectedExpense() {
    _selectedExpense = null;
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
