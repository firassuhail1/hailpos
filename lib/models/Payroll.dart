import 'package:pos/models/User.dart';

class Payroll {
  final int id;
  final String payrollNumber;
  final int userId;
  final int outletId;
  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime paymentDate;
  final String status;
  final double grossSalary;
  final double totalDeductions;
  final double netSalary;
  final int? totalWorkingDays;
  final int? totalPresentDays;
  final int? totalLateDays;
  final int? totalAbsentDays;
  final double? totalOvertimeHours;
  final User? user;
  final List<PayrollComponent>? components;

  Payroll({
    required this.id,
    required this.payrollNumber,
    required this.userId,
    required this.outletId,
    required this.periodStart,
    required this.periodEnd,
    required this.paymentDate,
    required this.status,
    required this.grossSalary,
    required this.totalDeductions,
    required this.netSalary,
    this.totalWorkingDays,
    this.totalPresentDays,
    this.totalLateDays,
    this.totalAbsentDays,
    this.totalOvertimeHours,
    this.user,
    this.components,
  });

  factory Payroll.fromJson(Map<String, dynamic> json) {
    return Payroll(
      id: json['id'],
      payrollNumber: json['payroll_number'],
      userId: json['user_id'],
      outletId: json['outlet_id'],
      periodStart: DateTime.parse(json['period_start']),
      periodEnd: DateTime.parse(json['period_end']),
      paymentDate: DateTime.parse(json['payment_date']),
      status: json['status'],
      grossSalary: double.parse(json['gross_salary'].toString()),
      totalDeductions: double.parse(json['total_deductions'].toString()),
      netSalary: double.parse(json['net_salary'].toString()),
      totalWorkingDays: json['total_working_days'],
      totalPresentDays: json['total_present_days'],
      totalLateDays: json['total_late_days'],
      totalAbsentDays: json['total_absent_days'],
      totalOvertimeHours:
          json['total_overtime_hours'] != null
              ? double.parse(json['total_overtime_hours'].toString())
              : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      components:
          json['components'] != null
              ? (json['components'] as List)
                  .map((c) => PayrollComponent.fromJson(c))
                  .toList()
              : null,
    );
  }
}

class PayrollComponent {
  final int id;
  final String type;
  final String category;
  final String componentName;
  final String? description;
  final double amount;
  final String? calculationNote;

  // Getter helper
  bool get isEarning => type == 'earning';
  bool get isDeduction => type == 'deduction';

  PayrollComponent({
    required this.id,
    required this.type,
    required this.category,
    required this.componentName,
    this.description,
    required this.amount,
    this.calculationNote,
  });

  factory PayrollComponent.fromJson(Map<String, dynamic> json) {
    return PayrollComponent(
      id: json['id'],
      type: json['type'],
      category: json['category'],
      componentName: json['component_name'],
      description: json['description'],
      amount: double.parse(json['amount'].toString()),
      calculationNote: json['calculation_note'],
    );
  }
}
