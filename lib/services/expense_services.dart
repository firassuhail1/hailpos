import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pos/models/Expense.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/server_exception.dart';

class ExpenseService {
  final MainServices services = MainServices();

  // Helper method to handle response
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(response.body);
    } else {
      final data = json.decode(response.body);
      throw Exception(
        data['message'] ?? 'Request failed with status: ${response.statusCode}',
      );
    }
  }

  // Get expenses list with filters
  Future<ExpenseListResponse> getExpenses({
    required int outletId,
    String? startDate,
    String? endDate,
    String? status,
    int? categoryId,
    String? search,
    int perPage = 20,
    int page = 1,
  }) async {
    try {
      final queryParams = {
        'outlet_id': outletId.toString(),
        'per_page': perPage.toString(),
        'page': page.toString(),
        if (startDate != null) 'start_date': startDate,
        if (endDate != null) 'end_date': endDate,
        if (status != null) 'status': status,
        if (categoryId != null) 'category_id': categoryId.toString(),
        if (search != null) 'search': search,
      };

      final uri = Uri.parse(
        '${services.baseUrl}/manager/expenses',
      ).replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        return ExpenseListResponse.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to load expenses');
      }
    } catch (e) {
      throw Exception('Failed to load expenses: ${e.toString()}');
    }
  }

  // Get expense detail
  Future<Expense> getExpenseDetail(int id) async {
    try {
      final uri = Uri.parse('${services.baseUrl}/manager/expenses/$id');
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        return Expense.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to load expense detail');
      }
    } catch (e) {
      throw Exception('Failed to load expense detail: ${e.toString()}');
    }
  }

  // Create new expense
  Future<Expense> createExpense(ExpenseFormData formData) async {
    try {
      final uri = Uri.parse('${services.baseUrl}/manager/expenses');
      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
        body: json.encode(formData.toJson()),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        return Expense.fromJson(data['data']);
      } else {
        throw ServerException(data['message'] ?? 'Failed to create expense');
      }
    } catch (e) {
      String cleanMessage;
      cleanMessage = e.toString().replaceFirst('Exception: ', '');
      throw ServerException(cleanMessage);
    }
  }

  // Update expense
  Future<Expense> updateExpense(int id, ExpenseFormData formData) async {
    try {
      final uri = Uri.parse('${services.baseUrl}/manager/expenses/$id');
      final response = await http.put(
        uri,
        headers: await services.getAuthHeaders(),
        body: json.encode(formData.toJson()),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        return Expense.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to update expense');
      }
    } catch (e) {
      throw Exception('Failed to update expense: ${e.toString()}');
    }
  }

  // Delete expense
  Future<void> deleteExpense(int id) async {
    try {
      final uri = Uri.parse('${services.baseUrl}/manager/expenses/$id');
      final response = await http.delete(
        uri,
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      if (!data['success']) {
        throw Exception(data['message'] ?? 'Failed to delete expense');
      }
    } catch (e) {
      throw Exception('Failed to delete expense: ${e.toString()}');
    }
  }

  // Approve expense
  Future<Expense> approveExpense(int id) async {
    try {
      final uri = Uri.parse('${services.baseUrl}/manager/expenses/$id/approve');
      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        return Expense.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to approve expense');
      }
    } catch (e) {
      throw Exception('Failed to approve expense: ${e.toString()}');
    }
  }

  // Reject expense
  Future<Expense> rejectExpense(int id, String rejectionReason) async {
    try {
      final uri = Uri.parse('${services.baseUrl}/manager/expenses/$id/reject');
      final response = await http.post(
        uri,
        headers: await services.getAuthHeaders(),
        body: json.encode({'rejection_reason': rejectionReason}),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        return Expense.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to reject expense');
      }
    } catch (e) {
      throw Exception('Failed to reject expense: ${e.toString()}');
    }
  }

  // Get expense categories
  Future<List<ExpenseCategory>> getCategories() async {
    try {
      final uri = Uri.parse('${services.baseUrl}/expense-categories');
      final response = await http.get(
        uri,
        headers: await services.getAuthHeaders(),
      );
      final data = _handleResponse(response);

      if (data['success']) {
        final List<dynamic> categories = data['data'];
        return categories
            .map((json) => ExpenseCategory.fromJson(json))
            .toList();
      } else {
        throw Exception(data['message'] ?? 'Failed to load categories');
      }
    } catch (e) {
      throw Exception('Failed to load categories: ${e.toString()}');
    }
  }
}
