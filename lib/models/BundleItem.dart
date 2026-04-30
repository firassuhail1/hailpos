// import 'package:pos/models/Product.dart';
// import 'package:pos/models/ProductVariant.dart';

// class BundleItem {
//   final int id;
//   final int bundleProductId;
//   final int? itemProductId;
//   final int? itemVariantId;
//   final double quantity;
//   final String? notes;

//   // Relationship data (jika di-load dari backend)
//   final Product? itemProduct;
//   final ProductVariant? itemVariant;

//   BundleItem({
//     required this.id,
//     required this.bundleProductId,
//     this.itemProductId,
//     this.itemVariantId,
//     required this.quantity,
//     this.notes,
//     this.itemProduct,
//     this.itemVariant,
//   });

//   factory BundleItem.fromJson(Map<String, dynamic> json) {
//     return BundleItem(
//       id: json['id'],
//       bundleProductId: json['bundle_product_id'],
//       itemProductId: json['item_product_id'],
//       itemVariantId: json['item_variant_id'],
//       quantity: double.tryParse(json['quantity'].toString()) ?? 1.0,
//       notes: json['notes'],
//       itemProduct:
//           json['item_product'] != null
//               ? Product.fromJson(json['item_product'])
//               : null,
//       itemVariant:
//           json['item_variant'] != null
//               ? ProductVariant.fromJson(json['item_variant'])
//               : null,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'bundle_product_id': bundleProductId,
//       'item_product_id': itemProductId,
//       'item_variant_id': itemVariantId,
//       'quantity': quantity,
//       'notes': notes,
//     };
//   }

//   String get displayName {
//     if (itemVariant != null && itemProduct != null) {
//       return '${itemProduct!.namaProduct} (${itemVariant!.variantName})';
//     } else if (itemProduct != null) {
//       return itemProduct!.namaProduct;
//     }
//     return 'Unknown Item';
//   }
// }
