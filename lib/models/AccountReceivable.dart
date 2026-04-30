import 'dart:ui';

import 'package:pos/models/Transaksi.dart';
import 'package:pos/models/AccountReceivablePayment.dart';

class AccountReceivable {
  final int id;
  final int outletId;
  final int? transactionId;
  final String invoiceNumber;
  final String customerName;
  final String? customerContact;
  final DateTime invoiceDate;
  final DateTime dueDate;
  final double totalAmount;
  final double receivedAmount;
  final double outstandingAmount;
  final String status; // unpaid, partially_paid, paid, overdue
  final String? description;
  final double lateFeePercentage;
  final String lateFeeType; // daily, one_time
  final double totalLateFee;
  final double? minimumDpAmount;
  final double? minimumDpPercentage;
  final DateTime createdAt;

  // Relationships (optional)
  final Transaksi? transaction;
  final List<AccountReceivablePayment>? payments;

  AccountReceivable({
    required this.id,
    required this.outletId,
    this.transactionId,
    required this.invoiceNumber,
    required this.customerName,
    this.customerContact,
    required this.invoiceDate,
    required this.dueDate,
    required this.totalAmount,
    required this.receivedAmount,
    required this.outstandingAmount,
    required this.status,
    this.description,
    required this.lateFeePercentage,
    required this.lateFeeType,
    required this.totalLateFee,
    this.minimumDpAmount,
    this.minimumDpPercentage,
    required this.createdAt,
    this.transaction,
    this.payments,
  });

  factory AccountReceivable.fromJson(Map<String, dynamic> json) {
    try {
      return AccountReceivable(
        id: json['id'] ?? 0,
        outletId: json['outlet_id'] ?? 0,
        transactionId: json['transaction_id'],
        invoiceNumber: json['invoice_number'] ?? '',
        customerName: json['customer_name'] ?? '-',
        customerContact: json['customer_contact'],

        invoiceDate:
            json['invoice_date'] != null
                ? DateTime.parse(json['invoice_date'].toString())
                : DateTime.now(),

        dueDate:
            json['due_date'] != null
                ? DateTime.parse(json['due_date'].toString())
                : DateTime.now(),

        totalAmount:
            double.tryParse(json['total_amount']?.toString() ?? '0') ?? 0,

        receivedAmount:
            double.tryParse(json['received_amount']?.toString() ?? '0') ?? 0,

        outstandingAmount:
            double.tryParse(json['outstanding_amount']?.toString() ?? '0') ?? 0,

        status: json['status'] ?? 'unknown',
        description: json['description'],

        lateFeePercentage:
            double.tryParse(json['late_fee_percentage']?.toString() ?? '0') ??
            0,

        lateFeeType: json['late_fee_type'] ?? 'daily',

        totalLateFee:
            double.tryParse(json['total_late_fee']?.toString() ?? '0') ?? 0,

        minimumDpAmount:
            json['minimum_dp_amount'] != null
                ? double.tryParse(json['minimum_dp_amount'].toString())
                : null,

        minimumDpPercentage:
            json['minimum_dp_percentage'] != null
                ? double.tryParse(json['minimum_dp_percentage'].toString())
                : null,

        createdAt:
            json['created_at'] != null
                ? DateTime.parse(json['created_at'].toString())
                : DateTime.now(),

        // transaction:
        //     json['transaction'] != null && json['transaction'] is Map
        //         ? Transaksi.fromJson(json['transaction'])
        //         : null,
        payments:
            json['payments'] != null && json['payments'] is List
                ? (json['payments'] as List)
                    .whereType<Map<String, dynamic>>()
                    .map((p) => AccountReceivablePayment.fromJson(p))
                    .toList()
                : [],
      );
    } catch (e, stackTrace) {
      print('Error parsing AccountReceivable');
      print('Raw JSON: $json');
      print('Error: $e');
      print('StackTrace:\n$stackTrace');

      // Fallback object agar aplikasi tidak crash
      return AccountReceivable(
        id: 0,
        outletId: 0,
        transactionId: null,
        invoiceNumber: '',
        customerName: '-',
        customerContact: null,
        invoiceDate: DateTime.now(),
        dueDate: DateTime.now(),
        totalAmount: 0,
        receivedAmount: 0,
        outstandingAmount: 0,
        status: 'error',
        description: null,
        lateFeePercentage: 0,
        lateFeeType: 'daily',
        totalLateFee: 0,
        minimumDpAmount: null,
        minimumDpPercentage: null,
        createdAt: DateTime.now(),
        transaction: null,
        payments: [],
      );
    }
  }

  // Helper: Check if overdue
  bool get isOverdue {
    return DateTime.now().isAfter(dueDate) && status != 'paid';
  }

  // Helper: Days overdue
  int get daysOverdue {
    if (!isOverdue) return 0;
    return DateTime.now().difference(dueDate).inDays;
  }

  // Helper: Status color
  Color getStatusColor() {
    switch (status) {
      case 'paid':
        return Color(0xFF10B981); // Green
      case 'partially_paid':
        return Color(0xFFF59E0B); // Orange
      case 'overdue':
        return Color(0xFFEF4444); // Red
      default:
        return Color(0xFF6B7280); // Gray
    }
  }

  // Helper: Status text
  String getStatusText() {
    switch (status) {
      case 'paid':
        return 'Lunas';
      case 'partially_paid':
        return 'Dibayar Sebagian';
      case 'overdue':
        return 'Terlambat';
      case 'unpaid':
        return 'Belum Dibayar';
      default:
        return status;
    }
  }
}
