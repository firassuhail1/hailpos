class RawMaterialInventory {
  final int id;
  // final String locationType;
  final int outletId;
  final double costPrice;
  final double stock;
  final double? minStockAlert;
  final double? stockAllocated;
  final DateTime createdAt;
  final DateTime updatedAt;

  RawMaterialInventory({
    required this.id,
    // required this.locationType,
    required this.outletId,
    required this.costPrice,
    required this.stock,
    this.minStockAlert,
    required this.stockAllocated,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RawMaterialInventory.fromJson(Map<String, dynamic> json) {
    print('parsing bahan baku inventory');

    try {
      return RawMaterialInventory(
        id: json['id'] ?? 0,
        // locationType: json['location_type'] ?? "",
        outletId: json['outlet_id'] ?? 1,
        costPrice:
            double.tryParse(json['cost_price']?.toString() ?? '0') ?? 0.0,
        stock: double.parse(json['current_stock']),
        minStockAlert: double.tryParse(json['min_stock_alert'] ?? "1"),
        stockAllocated:
            json['quantity_allocated'] != null
                ? double.parse(json['quantity_allocated'].toString())
                : 0,
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
      );
    } catch (e, stackTrace) {
      print(stackTrace);
      throw Exception(e);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      // 'raw_material_id': bahanBaku.id,
      // 'location_type': locationType,
      'cost_price': costPrice,
      'current_stock': stock,
      'quantity_allocated': stockAllocated,
      'min_stock_alert': minStockAlert,
    };
  }
}
