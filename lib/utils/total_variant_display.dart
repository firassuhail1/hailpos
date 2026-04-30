import 'package:pos/models/Product.dart';

double totalVariantDisplay(Product product) {
  // Hitung total stock jika ada variant
  double totalStock = 0;

  if (product.variants != null &&
      product.variants != null &&
      product.variants!.isNotEmpty) {
    // Tampilkan range harga
    totalStock = product.variants!.fold(
      0.0,
      (sum, v) => sum + v.inventory.currentStock,
    );
  } else {
    totalStock = product.inventory?.currentStock ?? 0;
  }

  return totalStock;
}

double totalVariantDisplayBundle(Product product) {
  // Hitung total stock jika ada variant
  double totalStock = 0;

  if (product.variants != null &&
      product.variants != null &&
      product.variants!.isNotEmpty) {
    // Tampilkan range harga
    totalStock = product.variants!.fold(
      0.0,
      (sum, v) => sum + v.inventory.reservedForBundle,
    );
  } else {
    totalStock = product.inventory?.reservedForBundle ?? 0;
  }

  return totalStock;
}
