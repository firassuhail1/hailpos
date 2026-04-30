import 'package:pos/models/RawMaterialInventory.dart';
import 'package:pos/models/RawMaterialInventoryBatch.dart';

class RawMaterial {
  final int id;
  final String? kodeBahanBaku;
  final String namaBahanBaku;
  final String unitOfMeasure;
  final double standartCostPrice;

  final String? image;
  final bool isActive;

  final List<RawMaterialInventory> bahanBakuInventories;
  final List<RawMaterialInventoryBatch> bahanBakuInventoryBatch;

  RawMaterial({
    required this.id,
    this.kodeBahanBaku,
    required this.namaBahanBaku,
    required this.unitOfMeasure,
    required this.standartCostPrice,
    this.image,
    required this.isActive,
    required this.bahanBakuInventories,
    required this.bahanBakuInventoryBatch,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RawMaterial &&
          runtimeType == other.runtimeType &&
          id == other.id;

  factory RawMaterial.fromJson(Map<String, dynamic> json) {
    print('parsing bahan baku');

    List<RawMaterialInventory> items = [];
    print(json['inventories']);
    try {
      final List<dynamic> decodedItems = json['inventories'];
      items =
          decodedItems
              .map((item) => RawMaterialInventory.fromJson(item))
              .toList();
    } catch (e) {
      print('Error parsing bahan baku inventories: $e');
    }

    List<RawMaterialInventoryBatch> item_batches = [];
    try {
      final List<dynamic> decodedItems = json['batches'];
      item_batches =
          decodedItems
              .map((item) => RawMaterialInventoryBatch.fromJson(item))
              .toList();
    } catch (e) {
      print('Error parsing bahan baku batches: $e');
    }

    return RawMaterial(
      id: json['id'] ?? 0,
      kodeBahanBaku: json['sku'],
      namaBahanBaku: json['nama'] ?? "",
      unitOfMeasure: json['unit_of_measure'] ?? "",
      standartCostPrice: double.parse(json['standart_cost_price']),

      image: json['image'],
      isActive: json['is_active'] == 1 ? true : false,
      bahanBakuInventories:
          items, // kenapa list, karna satu bahan baku bisa memiliki beberapa inventory dari beberapa outlet
      bahanBakuInventoryBatch: item_batches,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': kodeBahanBaku,
      'nama': namaBahanBaku,
      'unit_of_measure': unitOfMeasure,
      'standart_cost_price': standartCostPrice,
    };
  }

  RawMaterialInventory? getInventoryForOutlet(int outletId) {
    // Cari di dalam list bahanBakuInventories (list dari semua outlet)
    // yang memiliki outletId sama dengan outletId yang sedang login
    print(outletId);
    print(bahanBakuInventories);
    return bahanBakuInventories.firstWhere(
      (inventory) => inventory.outletId == outletId,
      orElse: null,
    );
  }
}
