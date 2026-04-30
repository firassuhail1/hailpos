class OutletTaxSettings {
  final int id;
  final String taxName;
  final double taxPercentage;
  final String taxType; // inclusive / exclusive
  final double serviceChargePercentage;

  OutletTaxSettings({
    required this.id,
    required this.taxName,
    required this.taxPercentage,
    required this.taxType,
    required this.serviceChargePercentage,
  });

  factory OutletTaxSettings.fromJson(Map<String, dynamic> json) {
    return OutletTaxSettings(
      id: json['id'],
      taxName: json['tax_name'] ?? 'PPN',
      taxPercentage: double.tryParse(json['tax_percentage'].toString()) ?? 0,
      taxType: json['tax_type'] ?? 'exclusive',
      serviceChargePercentage:
          double.tryParse(json['service_charge_percentage'].toString()) ?? 0,
    );
  }
}
