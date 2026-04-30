import 'package:pos/models/Outlet.dart';

class TransactionSetting {
  final int id;
  final int outletId;
  final int refundDays;
  final int cancellationDays;
  final int autoCompleteHours;
  final double minOrderAmount;
  final int maxRefundPercentage;
  final bool requireRefundReason;
  final bool autoRefundApproval;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Outlet? outlet; // Optional, jika include outlet info

  TransactionSetting({
    required this.id,
    required this.outletId,
    required this.refundDays,
    required this.cancellationDays,
    required this.autoCompleteHours,
    required this.minOrderAmount,
    required this.maxRefundPercentage,
    required this.requireRefundReason,
    required this.autoRefundApproval,
    required this.createdAt,
    required this.updatedAt,
    this.outlet,
  });

  factory TransactionSetting.fromJson(Map<String, dynamic> json) {
    return TransactionSetting(
      id: json['id'],
      outletId: json['outlet_id'],
      refundDays: json['refund_days'],
      cancellationDays: json['cancellation_days'],
      autoCompleteHours: json['auto_complete_hours'],
      minOrderAmount: double.parse(json['min_order_amount'].toString()),
      maxRefundPercentage: json['max_refund_percentage'],
      requireRefundReason:
          json['require_refund_reason'] == 1 ||
          json['require_refund_reason'] == true,
      autoRefundApproval:
          json['auto_refund_approval'] == 1 ||
          json['auto_refund_approval'] == true,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      outlet: json['outlet'] != null ? Outlet.fromJson(json['outlet']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'outlet_id': outletId,
      'refund_days': refundDays,
      'cancellation_days': cancellationDays,
      'auto_complete_hours': autoCompleteHours,
      'min_order_amount': minOrderAmount,
      'max_refund_percentage': maxRefundPercentage,
      'require_refund_reason': requireRefundReason,
      'auto_refund_approval': autoRefundApproval,
    };
  }

  TransactionSetting copyWith({
    int? id,
    int? outletId,
    int? refundDays,
    int? cancellationDays,
    int? autoCompleteHours,
    double? minOrderAmount,
    int? maxRefundPercentage,
    bool? requireRefundReason,
    bool? autoRefundApproval,
    DateTime? createdAt,
    DateTime? updatedAt,
    Outlet? outlet,
  }) {
    return TransactionSetting(
      id: id ?? this.id,
      outletId: outletId ?? this.outletId,
      refundDays: refundDays ?? this.refundDays,
      cancellationDays: cancellationDays ?? this.cancellationDays,
      autoCompleteHours: autoCompleteHours ?? this.autoCompleteHours,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      maxRefundPercentage: maxRefundPercentage ?? this.maxRefundPercentage,
      requireRefundReason: requireRefundReason ?? this.requireRefundReason,
      autoRefundApproval: autoRefundApproval ?? this.autoRefundApproval,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      outlet: outlet ?? this.outlet,
    );
  }
}
