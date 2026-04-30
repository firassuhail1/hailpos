class OwnerActivity {
  final int id;
  final int? relatedOutletId;
  final String outletName;
  final String activityType;
  final String priority;
  final String title;
  final String description;
  final Map<String, dynamic>? properties;
  final String icon;
  final String color;
  final String? causerName;
  final String? causerRole;
  final DateTime createdAt;
  final String timeAgo;

  OwnerActivity({
    required this.id,
    this.relatedOutletId,
    required this.outletName,
    required this.activityType,
    required this.priority,
    required this.title,
    required this.description,
    this.properties,
    required this.icon,
    required this.color,
    this.causerName,
    this.causerRole,
    required this.createdAt,
    required this.timeAgo,
  });

  factory OwnerActivity.fromJson(Map<String, dynamic> json) {
    return OwnerActivity(
      id: json['id'],
      relatedOutletId: json['related_outlet_id'],
      outletName: json['outlet_name'] ?? 'N/A',
      activityType: json['activity_type'],
      priority: json['priority'],
      title: json['title'],
      description: json['description'],
      properties: json['properties'],
      icon: json['icon'],
      color: json['color'],
      causerName: json['causer_name'],
      causerRole: json['causer_role'],
      createdAt: DateTime.parse(json['created_at']),
      timeAgo: json['time_ago'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'related_outlet_id': relatedOutletId,
      'outlet_name': outletName,
      'activity_type': activityType,
      'priority': priority,
      'title': title,
      'description': description,
      'properties': properties,
      'icon': icon,
      'color': color,
      'causer_name': causerName,
      'causer_role': causerRole,
      'created_at': createdAt.toIso8601String(),
      'time_ago': timeAgo,
    };
  }

  // Helper getters
  bool get isCritical => priority == 'critical';
  bool get isWarning => priority == 'warning';
  bool get isInfo => priority == 'info';

  bool get isCashierClose =>
      activityType == 'cashier_closed' ||
      activityType == 'cashier_closed_with_variance';
  bool get isLargeCashMovement => activityType == 'large_cash_withdrawal';

  // Get formatted amount from properties
  String? get formattedAmount {
    if (properties == null) return null;
    final amount = properties!['amount'];
    if (amount == null) return null;
    return 'Rp ${_formatNumber(amount)}';
  }

  // Get formatted revenue (for cashier close)
  String? get formattedRevenue {
    if (properties == null) return null;
    final totalSales = properties!['total_sales'];
    if (totalSales == null) return null;
    return 'Rp ${_formatNumber(totalSales)}';
  }

  // Get formatted gross profit (for cashier close)
  String? get formattedGrossProfit {
    if (properties == null) return null;
    final grossProfit = properties!['gross_profit'];
    if (grossProfit == null) return null;
    return 'Rp ${_formatNumber(grossProfit)}';
  }

  // Get formatted variance (for cashier close)
  String? get formattedVariance {
    if (properties == null) return null;
    final variance = properties!['variance'];
    if (variance == null) return null;
    return 'Rp ${_formatNumber(variance)}';
  }

  String _formatNumber(dynamic number) {
    if (number == null) return '0';
    final value =
        number is String ? double.tryParse(number) ?? 0 : number.toDouble();
    return value
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
