class KpiSummary {
  final String totalWorkHours;
  final String totalOvertimeHours;
  final String laborCostRatio;

  KpiSummary({
    required this.totalWorkHours,
    required this.totalOvertimeHours,
    required this.laborCostRatio,
  });

  factory KpiSummary.fromJson(Map<String, dynamic> json) {
    return KpiSummary(
      totalWorkHours: json['total_work_hours'] ?? '00:00',
      totalOvertimeHours: json['total_overtime_hours'] ?? '00:00',
      laborCostRatio: json['labor_cost_ratio'] ?? 'N/A',
    );
  }
}

class OvertimeAlert {
  final int userId;
  final String userName;
  final String outletName;
  final String overtimeHours;
  final int overtimeMinutes;

  OvertimeAlert({
    required this.userId,
    required this.userName,
    required this.outletName,
    required this.overtimeHours,
    required this.overtimeMinutes,
  });

  factory OvertimeAlert.fromJson(Map<String, dynamic> json) {
    return OvertimeAlert(
      userId: json['user_id'] as int,
      userName: json['user_name'] ?? 'N/A',
      outletName: json['outlet_name'] ?? 'N/A',
      overtimeHours: json['overtime_hours'] ?? '00:00',
      overtimeMinutes: json['overtime_minutes'] as int? ?? 0,
    );
  }
}

class OutletSummary {
  final int outletId;
  final String name;
  final String workHours;
  final String overtimeHours;

  OutletSummary({
    required this.outletId,
    required this.name,
    required this.workHours,
    required this.overtimeHours,
  });

  factory OutletSummary.fromJson(Map<String, dynamic> json) {
    print('work hours: ${json['work_hours']}');

    return OutletSummary(
      outletId: json['outlet_id'] as int,
      name: json['name'] ?? 'N/A',
      workHours: json['work_hours'] ?? '00:00',
      overtimeHours: json['overtime_hours'] ?? '00:00',
    );
  }
}

class OwnerScheduleSummary {
  final KpiSummary kpiSummary;
  final List<OvertimeAlert> overtimeAlerts;
  final List<OutletSummary> outletsSummary;

  OwnerScheduleSummary({
    required this.kpiSummary,
    required this.overtimeAlerts,
    required this.outletsSummary,
  });

  factory OwnerScheduleSummary.fromJson(Map<String, dynamic> json) {
    return OwnerScheduleSummary(
      kpiSummary: KpiSummary.fromJson(json['kpi_summary']),
      overtimeAlerts:
          (json['anomalies']['overtime_alerts'] as List)
              .map((i) => OvertimeAlert.fromJson(i))
              .toList(),
      outletsSummary:
          (json['outlets_summary'] as List)
              .map((i) => OutletSummary.fromJson(i))
              .toList(),
    );
  }
}
