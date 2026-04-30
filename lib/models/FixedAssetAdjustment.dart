class FixedAssetAdjustment {
  final int id;
  final int fixedAssetId;
  final String adjustmentType;
  final String fieldName;
  final String? oldValue;
  final String? newValue;
  final String reason;
  final bool isRetroactive;
  final int adjustedBy;
  final DateTime adjustedAt;

  FixedAssetAdjustment({
    required this.id,
    required this.fixedAssetId,
    required this.adjustmentType,
    required this.fieldName,
    this.oldValue,
    this.newValue,
    required this.reason,
    required this.isRetroactive,
    required this.adjustedBy,
    required this.adjustedAt,
  });

  factory FixedAssetAdjustment.fromJson(Map<String, dynamic> json) {
    return FixedAssetAdjustment(
      id: json['id'],
      fixedAssetId: json['fixed_asset_id'],
      adjustmentType: json['adjustment_type'],
      fieldName: json['field_name'],
      oldValue: json['old_value'],
      newValue: json['new_value'],
      reason: json['reason'],
      isRetroactive:
          json['is_retroactive'] == true || json['is_retroactive'] == 1,
      adjustedBy: json['adjusted_by'],
      adjustedAt: DateTime.parse(json['adjusted_at']),
    );
  }

  String get adjustmentTypeLabel {
    const labels = {
      'useful_life_correction': 'Koreksi Umur Ekonomis',
      'purchase_price_correction': 'Koreksi Harga Beli',
      'salvage_value_correction': 'Koreksi Nilai Sisa',
      'asset_type_change': 'Perubahan Tipe Asset',
      'depreciation_method_change': 'Perubahan Metode Depresiasi',
      'other': 'Lainnya',
    };
    return labels[adjustmentType] ?? adjustmentType;
  }
}
