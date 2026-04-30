class Overtime {
  final int id;
  final int userId;
  final int outletId;
  final int? scheduleId;
  final DateTime overtimeDate;
  final String startTime;
  final String endTime;
  final int totalMinutes;
  final double totalHours;
  final String overtimeType;
  final double multiplier;
  final double hourlyRate;
  final double overtimeAmount;
  final String status;
  final int? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final int? payrollId;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relations
  final UserModel? user;
  final OutletModel? outlet;
  final UserModel? approver;
  final ScheduleModel? schedule;

  // Computed
  final String statusLabel;
  final String formattedAmount;

  Overtime({
    required this.id,
    required this.userId,
    required this.outletId,
    this.scheduleId,
    required this.overtimeDate,
    required this.startTime,
    required this.endTime,
    required this.totalMinutes,
    required this.totalHours,
    required this.overtimeType,
    required this.multiplier,
    required this.hourlyRate,
    required this.overtimeAmount,
    required this.status,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.payrollId,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.user,
    this.outlet,
    this.approver,
    this.schedule,
    required this.statusLabel,
    required this.formattedAmount,
  });

  factory Overtime.fromJson(Map<String, dynamic> json) {
    return Overtime(
      id: json['id'],
      userId: json['user_id'],
      outletId: json['outlet_id'],
      scheduleId: json['schedule_id'],
      overtimeDate: DateTime.parse(json['overtime_date']),
      startTime: json['start_time'],
      endTime: json['end_time'],
      totalMinutes: json['total_minutes'],
      totalHours: double.parse(json['total_hours'].toString()),
      overtimeType: json['overtime_type'],
      multiplier: double.parse(json['multiplier'].toString()),
      hourlyRate: double.parse(json['hourly_rate'].toString()),
      overtimeAmount: double.parse(json['overtime_amount'].toString()),
      status: json['status'],
      approvedBy: json['approved_by'],
      approvedAt:
          json['approved_at'] != null
              ? DateTime.parse(json['approved_at'])
              : null,
      rejectionReason: json['rejection_reason'],
      payrollId: json['payroll_id'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      outlet:
          json['outlet'] != null ? OutletModel.fromJson(json['outlet']) : null,
      approver:
          json['approved_by_user'] != null
              ? UserModel.fromJson(json['approved_by_user'])
              : null,
      schedule:
          json['schedule'] != null
              ? ScheduleModel.fromJson(json['schedule'])
              : null,
      statusLabel: json['status_label'] ?? '',
      formattedAmount: json['formatted_amount'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'outlet_id': outletId,
      'schedule_id': scheduleId,
      'overtime_date': overtimeDate.toIso8601String().split('T')[0],
      'start_time': startTime,
      'end_time': endTime,
      'total_minutes': totalMinutes,
      'total_hours': totalHours,
      'overtime_type': overtimeType,
      'multiplier': multiplier,
      'hourly_rate': hourlyRate,
      'overtime_amount': overtimeAmount,
      'status': status,
      'approved_by': approvedBy,
      'approved_at': approvedAt?.toIso8601String(),
      'rejection_reason': rejectionReason,
      'payroll_id': payrollId,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

// Simplified models for relations (adjust based on your existing models)
class UserModel {
  final int id;
  final String name;
  final String? email;
  final String phone;
  final String? image;

  UserModel({
    required this.id,
    required this.name,
    this.email,
    required this.phone,
    this.image,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      image: json['image'],
    );
  }
}

class OutletModel {
  final int id;
  final String outletName;
  final String outletCode;

  OutletModel({
    required this.id,
    required this.outletName,
    required this.outletCode,
  });

  factory OutletModel.fromJson(Map<String, dynamic> json) {
    return OutletModel(
      id: json['id'],
      outletName: json['outlet_name'],
      outletCode: json['outlet_code'],
    );
  }
}

class ScheduleModel {
  final int id;
  final DateTime shiftDate;
  final String plannedStart;
  final String plannedEnd;

  ScheduleModel({
    required this.id,
    required this.shiftDate,
    required this.plannedStart,
    required this.plannedEnd,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id'],
      shiftDate: DateTime.parse(json['shift_date']),
      plannedStart: json['planned_start'],
      plannedEnd: json['planned_end'],
    );
  }
}

class OvertimeStatistics {
  final int totalRequests;
  final int pending;
  final int approved;
  final int rejected;
  final int paid;
  final double totalHours;
  final double totalAmount;

  OvertimeStatistics({
    required this.totalRequests,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.paid,
    required this.totalHours,
    required this.totalAmount,
  });

  factory OvertimeStatistics.fromJson(Map<String, dynamic> json) {
    return OvertimeStatistics(
      totalRequests: json['total_requests'] ?? 0,
      pending: json['pending'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
      paid: json['paid'] ?? 0,
      totalHours: double.parse((json['total_hours'] ?? 0).toString()),
      totalAmount: double.parse((json['total_amount'] ?? 0).toString()),
    );
  }
}
