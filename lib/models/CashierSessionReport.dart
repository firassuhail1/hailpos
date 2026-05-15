import 'package:pos/models/PaginationMeta.dart';

/// Response model for cashier session report list
class CashierSessionReportResponse {
  final bool success;
  final String message;
  final List<CashierSessionItem> data;
  final PaginationMeta pagination;

  CashierSessionReportResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
  });

  factory CashierSessionReportResponse.fromJson(Map<String, dynamic> json) {
    return CashierSessionReportResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List?)
              ?.map((item) => CashierSessionItem.fromJson(item))
              .toList() ??
          [],
      pagination: PaginationMeta.fromJson(json['pagination'] ?? {}),
    );
  }
}

/// Model for cashier session item in list
class CashierSessionItem {
  final int id;
  final String? localId;
  final String cashierName;
  final String? cashierImage;
  final String shiftDate;
  final String shiftStartTime;
  final String? shiftEndTime;
  final double durationHours;
  final double startingCash;
  final double totalSales;
  final double endingCashExpected;
  final double endingCashActual;
  final double cashDifference;
  final bool hasDifference;
  final String status;
  final String? notes;

  // Tambahan untuk Owner (Multi-outlet)
  final int? outletId;
  final String? outletName;
  final String? outletCode;

  CashierSessionItem({
    required this.id,
    this.localId,
    required this.cashierName,
    this.cashierImage,
    required this.shiftDate,
    required this.shiftStartTime,
    this.shiftEndTime,
    required this.durationHours,
    required this.startingCash,
    required this.totalSales,
    required this.endingCashExpected,
    required this.endingCashActual,
    required this.cashDifference,
    required this.hasDifference,
    required this.status,
    this.notes,
    this.outletId,
    this.outletName,
    this.outletCode,
  });

  factory CashierSessionItem.fromJson(Map<String, dynamic> json) {
    return CashierSessionItem(
      id: (json['id'] as int?) ?? 0, // ← ini biang keroknya
      localId: json['local_id']?.toString(),
      cashierName: json['cashier_name']?.toString() ?? '-',
      cashierImage: json['cashier_image']?.toString(),
      shiftDate: json['shift_date']?.toString() ?? '',
      shiftStartTime: json['shift_start_time']?.toString() ?? '',
      shiftEndTime: json['shift_end_time']?.toString(),
      durationHours: (json['duration_hours'] ?? 0).toDouble(),
      startingCash:
          (json['starting_cash'] ?? json['starting_cash_amount'] ?? 0)
              .toDouble(),
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      endingCashExpected: (json['ending_cash_expected'] ?? 0).toDouble(),
      endingCashActual:
          (json['ending_cash_actual'] ?? json['ending_cash_amount'] ?? 0)
              .toDouble(),
      cashDifference: (json['cash_difference'] ?? 0).toDouble(),
      hasDifference: json['has_difference'] ?? false,
      status: json['status']?.toString() ?? 'open',
      notes: json['notes']?.toString(),
      outletId: (json['outlet_id'] as int?) ?? (json['outlet']?['id'] as int?),
      outletName:
          json['outlet_name']?.toString() ??
          json['outlet']?['name']?.toString(),
      outletCode: json['outlet_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cashier_name': cashierName,
      'cashier_image': cashierImage,
      'shift_date': shiftDate,
      'shift_start_time': shiftStartTime,
      'shift_end_time': shiftEndTime,
      'duration_hours': durationHours,
      'starting_cash': startingCash,
      'total_sales': totalSales,
      'ending_cash_expected': endingCashExpected,
      'ending_cash_actual': endingCashActual,
      'cash_difference': cashDifference,
      'has_difference': hasDifference,
      'status': status,
      'notes': notes,
      'outlet_id': outletId,
      'outlet_name': outletName,
      'outlet_code': outletCode,
    };
  }
}

class CashierSessionDetail {
  final int id;
  final OutletInfo outlet;
  final CashierInfo cashier;
  final ShiftInfo shiftInfo;
  final CashSummary cashSummary;
  final SalesSummary salesSummary;
  final List<CashMovementItem> cashMovements;
  final String status;
  final String? notes;
  final String createdAt;

  CashierSessionDetail({
    required this.id,
    required this.outlet,
    required this.cashier,
    required this.shiftInfo,
    required this.cashSummary,
    required this.salesSummary,
    required this.cashMovements,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory CashierSessionDetail.fromJson(Map<String, dynamic> json) {
    print('melakukan parsing cashier session detail');
    try {
      return CashierSessionDetail(
        id: json['id'] ?? 0,
        outlet: OutletInfo.fromJson(json['outlet'] ?? {}),
        cashier: CashierInfo.fromJson(json['cashier'] ?? {}),
        shiftInfo: ShiftInfo.fromJson(json['shift_info'] ?? {}),
        cashSummary: CashSummary.fromJson(json['cash_summary'] ?? {}),
        salesSummary: SalesSummary.fromJson(json['sales_summary'] ?? {}),
        cashMovements:
            (json['cash_movements'] as List?)
                ?.map((item) => CashMovementItem.fromJson(item))
                .toList() ??
            [],
        status: json['status'] ?? 'closed',
        notes: json['notes'],
        createdAt: json['created_at'] ?? '',
      );
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      rethrow;
    }
  }
}

class OutletInfo {
  final int id;
  final String name;
  final String code;

  OutletInfo({required this.id, required this.name, required this.code});

  factory OutletInfo.fromJson(Map<String, dynamic> json) {
    return OutletInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
    );
  }
}

class CashierInfo {
  final int id;
  final String name;
  final String phone;
  final String? image;

  CashierInfo({
    required this.id,
    required this.name,
    required this.phone,
    this.image,
  });

  factory CashierInfo.fromJson(Map<String, dynamic> json) {
    return CashierInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      image: json['image'],
    );
  }
}

class ShiftInfo {
  final String startTime;
  final String? endTime;
  final double durationHours;
  final String durationText;

  ShiftInfo({
    required this.startTime,
    this.endTime,
    required this.durationHours,
    required this.durationText,
  });

  factory ShiftInfo.fromJson(Map<String, dynamic> json) {
    return ShiftInfo(
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'],
      durationHours: (json['duration_hours'] ?? 0).toDouble(),
      durationText: json['duration_text'] ?? '-',
    );
  }
}

class CashSummary {
  final double startingCash;
  final double totalCashIn;
  final double totalCashOut;
  final double endingCashExpected;
  final double endingCashActual;
  final double cashDifference;

  CashSummary({
    required this.startingCash,
    required this.totalCashIn,
    required this.totalCashOut,
    required this.endingCashExpected,
    required this.endingCashActual,
    required this.cashDifference,
  });

  factory CashSummary.fromJson(Map<String, dynamic> json) {
    return CashSummary(
      startingCash: (json['starting_cash'] ?? 0).toDouble(),
      totalCashIn: (json['total_cash_in'] ?? 0).toDouble(),
      totalCashOut: (json['total_cash_out'] ?? 0).toDouble(),
      endingCashExpected: (json['ending_cash_expected'] ?? 0).toDouble(),
      endingCashActual: (json['ending_cash_actual'] ?? 0).toDouble(),
      cashDifference: (json['cash_difference'] ?? 0).toDouble(),
    );
  }
}

class SalesSummary {
  final int totalTransactions;
  final double totalSales;
  final double cash;
  final double eWallet;
  final double transferBank;
  final double qris;
  final double gerai;

  SalesSummary({
    required this.totalTransactions,
    required this.totalSales,
    required this.cash,
    required this.eWallet,
    required this.transferBank,
    required this.qris,
    required this.gerai,
  });

  factory SalesSummary.fromJson(Map<String, dynamic> json) {
    return SalesSummary(
      totalTransactions: json['total_transactions'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      cash: (json['cash'] ?? 0).toDouble(),
      eWallet: (json['e_wallet'] ?? 0).toDouble(),
      transferBank: (json['bank_transfer'] ?? 0).toDouble(),
      qris: (json['qris'] ?? 0).toDouble(),
      gerai: (json['gerai'] ?? 0).toDouble(),
    );
  }
}

class CashMovementItem {
  final int id;
  final String type;
  final double amount;
  final String description;
  final String userName;
  final String? receiptImage;
  final String createdAt;

  CashMovementItem({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.userName,
    this.receiptImage,
    required this.createdAt,
  });

  factory CashMovementItem.fromJson(Map<String, dynamic> json) {
    try {
      return CashMovementItem(
        id: json['id'] ?? 0,
        type: json['type'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        description: json['description'] ?? '',
        userName: json['user_name'] ?? '-',
        receiptImage: json['receipt_image'],
        createdAt: json['created_at'] ?? '',
      );
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      rethrow;
    }
  }
}

/// Response model for adjustment
class AdjustmentResponse {
  final bool success;
  final String message;
  final AdjustmentData? data;

  AdjustmentResponse({required this.success, required this.message, this.data});

  factory AdjustmentResponse.fromJson(Map<String, dynamic> json) {
    return AdjustmentResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? AdjustmentData.fromJson(json['data']) : null,
    );
  }
}

class AdjustmentData {
  final double oldDifference;
  final double newDifference;
  final double adjustment;
  final double oldEndingAmount;
  final double newEndingAmount;

  AdjustmentData({
    required this.oldDifference,
    required this.newDifference,
    required this.adjustment,
    required this.oldEndingAmount,
    required this.newEndingAmount,
  });

  factory AdjustmentData.fromJson(Map<String, dynamic> json) {
    return AdjustmentData(
      oldDifference: (json['old_difference'] ?? 0).toDouble(),
      newDifference: (json['new_difference'] ?? 0).toDouble(),
      adjustment: (json['adjustment'] ?? 0).toDouble(),
      oldEndingAmount: (json['old_ending_amount'] ?? 0).toDouble(),
      newEndingAmount: (json['new_ending_amount'] ?? 0).toDouble(),
    );
  }
}
