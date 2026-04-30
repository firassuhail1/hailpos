import 'package:pos/models/Outlet.dart';

class ProductInventoryBatch {
  final int id;
  final int productId;
  final int? variantId;
  final int outletId;
  final DateTime entryDatetime;
  final String sourceType; // production, purchase, transfer_in, initial_stock
  final int? sourceId;
  final double sellingPrice;
  final double quantityIn;
  final double quantityRemaining;
  final double unitCost;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Outlet outlet;

  ProductInventoryBatch({
    required this.id,
    required this.productId,
    this.variantId,
    required this.outletId,
    required this.entryDatetime,
    required this.sourceType,
    this.sourceId,
    required this.sellingPrice,
    required this.quantityIn,
    required this.quantityRemaining,
    required this.unitCost,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.outlet,
  });

  factory ProductInventoryBatch.fromJson(Map<String, dynamic> json) {
    print('parsing product inventory batch');

    try {
      return ProductInventoryBatch(
        id: json['id'],
        productId: json['product_id'],
        variantId: json['product_variant_id'],
        outletId: json['outlet_id'],
        entryDatetime: DateTime.parse(json['entry_datetime']),
        sourceType: json['source_type'],
        sourceId: json['source_id'],
        sellingPrice: double.parse(json['selling_price'] ?? "0"),
        quantityIn: double.parse(json['quantity_in'].toString()),
        quantityRemaining: double.parse(json['quantity_remaining'].toString()),
        unitCost: double.parse(json['unit_cost'].toString()),
        notes: json['notes'],
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
        outlet: Outlet.fromJson(json['outlet']),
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
      'entry_datetime': entryDatetime.toIso8601String(),
      'source_type': sourceType,
      'source_id': sourceId,
      'selling_price': sellingPrice,
      'quantity_in': quantityIn,
      'quantity_remaining': quantityRemaining,
      'unit_cost': unitCost,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
