import 'package:pos/models/Product.dart';
import 'package:pos/models/User.dart';

class InventoryShrinkage {
  int id;
  int outletId;
  String shrinkageType; // 'product' or 'raw_material'
  int? productId;
  int? productVariantId;
  int? rawMaterialId;
  String reason; // damage, expired, missing, miscalculation, expense, other
  double quantityLost;
  double unitCost;
  double totalCost;
  String? notes;
  String? photo;
  DateTime shrinkageDate;
  int? productInventoryBatchId;
  int? rawMaterialInventoryBatchId;
  int createdBy;
  DateTime createdAt;
  DateTime updatedAt;

  // Relations
  Product? product;
  User? creator;

  InventoryShrinkage({
    required this.id,
    required this.outletId,
    required this.shrinkageType,
    this.productId,
    this.productVariantId,
    this.rawMaterialId,
    required this.reason,
    required this.quantityLost,
    required this.unitCost,
    required this.totalCost,
    this.notes,
    this.photo,
    required this.shrinkageDate,
    this.productInventoryBatchId,
    this.rawMaterialInventoryBatchId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.product,
    this.creator,
  });

  factory InventoryShrinkage.fromJson(Map<String, dynamic> json) {
    return InventoryShrinkage(
      id: json['id'] as int,
      outletId: json['outlet_id'] as int,
      shrinkageType: json['shrinkage_type'] as String,
      productId: json['product_id'] as int?,
      productVariantId: json['product_variant_id'] as int?,
      rawMaterialId: json['raw_material_id'] as int?,
      reason: json['reason'] as String,
      quantityLost: double.parse(json['quantity_lost'].toString()),
      unitCost: double.parse(json['unit_cost'].toString()),
      totalCost: double.parse(json['total_cost'].toString()),
      notes: json['notes'] as String?,
      photo: json['photo'] as String?,
      shrinkageDate: DateTime.parse(json['shrinkage_date'] as String),
      productInventoryBatchId: json['product_inventory_batch_id'] as int?,
      rawMaterialInventoryBatchId:
          json['raw_material_inventory_batch_id'] as int?,
      createdBy: json['created_by'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      product:
          json['product'] != null
              ? Product.fromJson(json['product'] as Map<String, dynamic>)
              : null,
      creator:
          json['creator'] != null
              ? User.fromJson(json['creator'] as Map<String, dynamic>)
              : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'outlet_id': outletId,
    'shrinkage_type': shrinkageType,
    'product_id': productId,
    'product_variant_id': productVariantId,
    'raw_material_id': rawMaterialId,
    'reason': reason,
    'quantity_lost': quantityLost,
    'unit_cost': unitCost,
    'total_cost': totalCost,
    'notes': notes,
    'photo': photo,
    'shrinkage_date': shrinkageDate.toIso8601String(),
    'product_inventory_batch_id': productInventoryBatchId,
    'raw_material_inventory_batch_id': rawMaterialInventoryBatchId,
    'created_by': createdBy,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'product': product?.toJson(),
    'creator': creator?.toJson(),
  };
}
