import 'package:pos/models/Outlet.dart';

class ProductInventory {
  final int id;
  final int? productId;
  final int? variantId;
  final int outletId;
  final double currentStock;
  final double reservedForBundle;
  final double minStockAlert;
  double sellingPrice;
  final double costPrice;
  final double itemsPerUnit;
  bool isAvailableInOutlet;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Outlet? outlet;

  ProductInventory({
    required this.id,
    this.productId,
    this.variantId,
    required this.outletId,
    required this.currentStock,
    required this.reservedForBundle,
    required this.minStockAlert,
    required this.sellingPrice,
    required this.costPrice,
    required this.itemsPerUnit,
    required this.isAvailableInOutlet,
    required this.createdAt,
    required this.updatedAt,
    this.outlet,
  });

  factory ProductInventory.fromJson(Map<String, dynamic> json) {
    print('parsing product inventories');

    try {
      return ProductInventory(
        id: json['id'],
        productId: json['product_id'],
        variantId: json['product_variant_id'],
        outletId: json['outlet_id'],
        currentStock: double.parse(json['current_stock'].toString()),
        reservedForBundle: double.parse(json['reserved_for_bundle'].toString()),
        minStockAlert: double.parse(
          json['min_stock_alert'].toString(),
        ), // ini akan bisa menjadi masalah jika tipe data di product inventories yang int dan double saya ubah menjadi decimal
        sellingPrice: double.parse(
          json['selling_price'].toString(),
        ), // ini akan bisa menjadi masalah jika tipe data di product inventories yang int dan double saya ubah menjadi decimal
        costPrice: double.parse(
          json['cost_price'].toString(),
        ), // ini akan bisa menjadi masalah jika tipe data di product inventories yang int dan double saya ubah menjadi decimal
        itemsPerUnit: double.parse(json['items_per_unit']),
        isAvailableInOutlet: json['is_available_in_outlet'] == 1 ? true : false,
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        outlet: json['outlet'] != null ? Outlet.fromJson(json['outlet']) : null,
      );
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      throw Exception(e);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'outlet_id': outletId,
      'current_stock': currentStock,
      'min_stock_alert': minStockAlert,
      'selling_price': sellingPrice,
      'cost_price': costPrice,
      'items_per_unit': itemsPerUnit,
      'is_available_in_outlet': isAvailableInOutlet,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // ✅ HELPER
  double get availableStock => currentStock - reservedForBundle;
}
