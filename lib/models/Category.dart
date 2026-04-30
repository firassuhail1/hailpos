import 'package:pos/models/OutletTaxSettings.dart';

class Category {
  final int id;
  final String? name;
  final OutletTaxSettings? taxSetting;

  Category({required this.id, this.name, this.taxSetting});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name_category'],
      taxSetting:
          json['tax_setting'] != null
              ? OutletTaxSettings.fromJson(json['tax_setting'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name_category': name};
  }
}
