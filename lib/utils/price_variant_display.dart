import 'package:pos/models/Product.dart';
import 'package:pos/utils/formatter.dart';

String priceVariantDisplay(Product product) {
  // Hitung total stock jika ada variant
  String priceDisplay = '';

  if (product.variants != null &&
      product.variants != null &&
      product.variants!.isNotEmpty) {
    // Tampilkan range harga
    final prices =
        product.variants!
            // .where((v) => v.price != null)
            .map((v) => v.inventory.sellingPrice)
            .toList();

    if (prices.isNotEmpty) {
      final minPrice = prices.reduce((a, b) => a < b ? a : b);
      final maxPrice = prices.reduce((a, b) => a > b ? a : b);

      if (minPrice == maxPrice) {
        priceDisplay = 'Rp${formatter(minPrice)}';
      } else {
        priceDisplay = 'Rp${formatter(minPrice)} - Rp${formatter(maxPrice)}';
      }
    } else {
      priceDisplay = 'Rp${formatter(product.defaultSellingPrice)}';
    }
  } else {
    priceDisplay = 'Rp${formatter(product.defaultSellingPrice)}';
  }

  return priceDisplay;
}
