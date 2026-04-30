// Expense Model
import 'package:intl/intl.dart';
import 'package:pos/models/PaginationMeta.dart';
import 'package:pos/models/User.dart';

class Expense {
  final int id;
  final int outletId;
  final int expenseCategoryId;
  final String expenseCode;
  final String expenseDate;
  final double amount;
  final String? description;
  final String paymentMethod;
  final String? paymentAccount;
  final List<String>? receiptImages;
  final String status;
  final String? rejectionReason;
  final String createdAt;
  final String updatedAt;

  // Relationships
  final ExpenseCategory? category;
  final User createdByUser;
  final User? approvedByUser;

  Expense({
    required this.id,
    required this.outletId,
    required this.expenseCategoryId,
    required this.expenseCode,
    required this.expenseDate,
    required this.amount,
    this.description,
    required this.paymentMethod,
    this.paymentAccount,
    this.receiptImages,
    required this.status,
    this.rejectionReason,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    required this.createdByUser,
    this.approvedByUser,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    try {
      // 1. Ambil string created_at dari server (misalnya: "2025-12-16T16:00:00.000Z")
      final createdAtStringUtc = json['created_at'] as String;
      final expenseDateStringUtc = json['expense_date'] as String;

      // 2. Konversi String UTC menjadi Objek DateTime Lokal
      final createdAtLocal =
          DateTime.parse(createdAtStringUtc).toUtc().toLocal();
      final expenseDateLocal =
          DateTime.parse(expenseDateStringUtc).toUtc().toLocal();

      // 3. Konversi Objek DateTime Lokal menjadi String Lokal yang Diformat
      // Format yang digunakan: Tanggal/Bulan/Tahun, Jam:Menit (misal: 16 Des 2025, 23:00)
      final formatter = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
      final formattedCreatedAt = formatter.format(createdAtLocal);
      final formattedExpenseDate = formatter.format(expenseDateLocal);

      // Hasil: formattedCreatedAt bertipe String
      // Contoh hasil: "16 Des 2025, 23:00"

      return Expense(
        id: json['id'],
        outletId: json['outlet_id'],
        expenseCategoryId: json['expense_category_id'],
        expenseCode: json['expense_code'],
        expenseDate: formattedExpenseDate,

        // Menggunakan tryParse untuk keamanan konversi String ke double
        amount: double.tryParse(json['amount'].toString()) ?? 0.0,

        description: json['description'],
        paymentMethod: json['payment_method'],
        paymentAccount: json['payment_account'],
        receiptImages:
            json['receipt_images'] != null
                ? List<String>.from(json['receipt_images'])
                : null,
        status: json['status'],
        rejectionReason: json['rejection_reason'],

        // --- PROPERTI YANG DIMINTA ---
        createdAt:
            formattedCreatedAt, // Sekarang adalah String Lokal yang Diformat
        // -----------------------------
        updatedAt: json['updated_at'],

        // Parsing Objek Bersarang (Nested Object Parsing)
        category:
            json['expense_category'] != null
                ? ExpenseCategory.fromJson(json['expense_category'])
                : null,

        // Asumsi 'created_by' adalah field wajib (mandatory)
        createdByUser: User.fromJson(json['created_by']),

        approvedByUser:
            json['approved_by'] != null
                ? User.fromJson(json['approved_by'])
                : null,
      );
    } catch (e, stacktrace) {
      print('Error parsing Expense JSON: $e');
      print(stacktrace);
      // Anda bisa mengganti ini dengan logger atau error handling yang lebih baik
      throw Exception('Failed to parse Expense: $e');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'outlet_id': outletId,
      'expense_category_id': expenseCategoryId,
      'expense_date': expenseDate,
      'amount': amount,
      'description': description,
      'payment_method': paymentMethod,
      'payment_account': paymentAccount,
      'receipt_images': receiptImages,
    };
  }
}

// ExpenseCategory Model
class ExpenseCategory {
  final int id;
  final String name;
  final String code;
  final String? description;
  final bool isActive;

  ExpenseCategory({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    required this.isActive,
  });

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'],
      isActive: json['is_active'] ?? true,
    );
  }
}

// Expense List Response (with pagination)
class ExpenseListResponse {
  final List<Expense> data;
  final PaginationMeta meta;

  ExpenseListResponse({required this.data, required this.meta});

  factory ExpenseListResponse.fromJson(Map<String, dynamic> json) {
    return ExpenseListResponse(
      data: (json['data'] as List).map((e) => Expense.fromJson(e)).toList(),
      meta: PaginationMeta.fromJson(json['meta'] ?? json),
    );
  }
}

// Expense Form Data
class ExpenseFormData {
  final int outletId;
  final int expenseCategoryId;
  final String expenseDate;
  final double amount;
  final String? description;
  final String paymentMethod;
  final String? paymentAccount;
  final List<String>? receiptImages;

  ExpenseFormData({
    required this.outletId,
    required this.expenseCategoryId,
    required this.expenseDate,
    required this.amount,
    this.description,
    required this.paymentMethod,
    this.paymentAccount,
    this.receiptImages,
  });

  Map<String, dynamic> toJson() {
    return {
      'outlet_id': outletId,
      'expense_category_id': expenseCategoryId,
      'expense_date': expenseDate,
      'amount': amount,
      'description': description,
      'payment_method': paymentMethod,
      'payment_account': paymentAccount,
      'receipt_images': receiptImages,
    };
  }
}
