class SalaryComponent {
  final int id;
  final int userId;
  final String type;
  final String componentName;
  final String componentCode;
  final double amount;
  final bool isActive;
  final bool isTaxable;
  final String? notes;

  // Getter helper
  bool get isAllowance => type == 'allowance';
  bool get isDeduction => type == 'deduction';

  SalaryComponent({
    required this.id,
    required this.userId,
    required this.type,
    required this.componentName,
    required this.componentCode,
    required this.amount,
    required this.isActive,
    required this.isTaxable,
    this.notes,
  });

  factory SalaryComponent.fromJson(Map<String, dynamic> json) {
    return SalaryComponent(
      id: json['id'],
      userId: json['user_id'],
      type: json['type'],
      componentName: json['component_name'],
      componentCode: json['component_code'],
      amount: double.parse(json['amount'].toString()),
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      isTaxable: json['is_taxable'] == 1 || json['is_taxable'] == true,
      notes: json['notes'],
    );
  }
}
