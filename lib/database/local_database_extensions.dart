// File: lib/database/local_database_extensions.dart
// Extension methods untuk AppDatabase - VERSI FIXED

import 'package:collection/collection.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/models/Product.dart' as models;
import 'package:pos/models/ProductInventory.dart' as models;
import 'package:pos/models/Category.dart' as models;
import 'package:pos/models/ProductVariant.dart' as models;
import 'package:pos/services/services.dart';

extension AppDatabaseExtensions on AppDatabase {
  /// ⚡ FAST: Get products dari cache untuk kasir
  Future<List<models.Product>> getProductsForKasir() async {
    try {
      final outlet = await MainServices().getOutlet();

      // Query semua produk
      final productList = await select(products).get();

      // Ambil semua variants dan inventories dulu
      final variantsList = await select(productVariantLocal).get();

      // Query category
      final categoryList = await select(categoryLocal).get();

      // Query semua inventories
      final inventoriesList = await select(productInventoryLocal).get();

      // Query semua batches
      final batchesList = await select(productInventoryBatchesLocal).get();

      // Convert ke model Product asli Anda
      return productList.map((productData) {
        // Cari variants untuk produk ini
        final productVariantsList =
            variantsList
                .where((variant) => variant.productId == productData.id)
                .toList();

        // Cari inventories untuk produk ini
        final productInventoriesList =
            inventoriesList
                .where((inv) => inv.productId == productData.id)
                .toList();

        // Cari batches untuk produk ini
        final productBatchesList =
            batchesList
                .where((batch) => batch.productId == productData.id)
                .toList();

        // CARI KATEGORI: Cocokkan ID kategori di produk dengan List kategori
        final driftCategory = categoryList.firstWhereOrNull(
          (c) => c.id == productData.categoryId,
        );

        // KONVERSI KATEGORI: Ubah dari Drift Class ke Model Kamu
        models.Category? myCategoryModel;
        if (driftCategory != null) {
          myCategoryModel = models.Category(
            id: driftCategory.id,
            name: driftCategory.nameCategory,
            // Ambil data pajak dari kategori untuk Tax Report nanti
            // taxSetting: productData.
          );
        }

        return _convertToProductModel(
          productData,
          myCategoryModel ?? null,
          productVariantsList,
          productInventoriesList,
          productBatchesList,
          outlet?.id,
        );
      }).toList();
    } catch (e, stackTrace) {
      print('⚠️ Error loading cachedd products: $e');
      print('⚠️ Error loading cachedd products: $stackTrace');
      return [];
    }
  }

  /// 🔄 Convert Drift data ke Product model asli Anda
  models.Product _convertToProductModel(
    Product productData,
    Category? category,
    List<ProductVariantLocalData> variants,
    List<ProductInventoryLocalData> inventories,
    List<ProductInventoryBatchesLocalData> batches,
    int? outletId,
  ) {
    // Convert inventories dari Drift ke model Anda
    final inventoriesModel =
        inventories.map((inv) {
          return models.ProductInventory(
            id: inv.id,
            productId: inv.productId,
            variantId: inv.productVariantId,
            outletId: inv.outletId,
            currentStock: inv.currentStock.toDouble(),
            reservedForBundle: inv.reservedForBundle,
            // availableStock:
            //     (inv.currentStock - inv.reservedForBundle).toDouble(),
            minStockAlert: inv.minStockAlert.toDouble(),
            sellingPrice: inv.sellingPrice,
            costPrice: inv.costPrice,
            itemsPerUnit: inv.itemsPerUnit,
            isAvailableInOutlet: inv.isAvailableInOutlet,
            createdAt: inv.createdAt ?? DateTime.now(),
            updatedAt: inv.updatedAt ?? DateTime.now(),
          );
        }).toList();

    // Convert variants dari Drift ke model Anda
    final variantsModel =
        variants.map((variant) {
          // 1. Cari semua inventory yang terkait dengan varian ini
          final matchingInventories =
              inventoriesModel.where((inv) {
                if (inv.variantId != null) {
                  return inv.variantId == variant.id;
                }
                // Data lama/corrupt: fallback ke productId
                return inv.productId == variant.productId;
              }).toList();

          // 2. Ambil satu inventory utama (misal: index pertama) jika dibutuhkan untuk field 'inventory'
          // Jika field 'inventory' di model Anda tidak nullable, pastikan ada fallback-nya
          final primaryInventory =
              matchingInventories.isNotEmpty
                  ? matchingInventories.first
                  : null; // atau inisialisasi objek kosong sesuai model Anda

          return models.ProductVariant(
            id: variant.id,
            productId: variant.productId,
            sku: variant.sku,
            variantName: variant.variantName,
            isActive: variant.isActive,
            hasTieredPricing: variant.hasTieredPricing,
            inventory: primaryInventory!,
            inventories: matchingInventories,
            createdAt: variant.createdAt ?? DateTime.now(),
            updatedAt: variant.updatedAt ?? DateTime.now(),
          );
        }).toList();

    // Convert batches dari Drift ke model Anda
    // final batchesModel =
    //     batches.map((batch) {
    //       return models.InventoryBatch(
    //         id: batch.id,
    //         productId: batch.productId,
    //         productVariantId: batch.productVariantId,
    //         outletId: batch.outletId,
    //         entryDatetime: batch.entryDatetime,
    //         sourceType: batch.sourceType,
    //         sourceId: batch.sourceId,
    //         quantityIn: batch.quantityIn,
    //         quantityRemaining: batch.quantityRemaining,
    //         unitCost: batch.unitCost,
    //         sellingPrice: batch.sellingPrice,
    //         notes: batch.notes,
    //         createdAt: batch.createdAt,
    //         updatedAt: batch.updatedAt,
    //       );
    //     }).toList();

    // Return Product model asli Anda
    return models.Product(
      id: productData.id,
      namaProduct: productData.namaProduct,
      kodeProduct: productData.kodeProduct ?? '',
      productType: productData.productType,
      image: productData.image,
      defaultSellingPrice: productData.defaultSellingPrice ?? 0,
      unitOfMeasure: productData.unitOfMeasure,
      itemsPerUnit: productData.itemsPerUnit,
      keterangan: productData.keterangan,
      categoryId: productData.categoryId,
      isActive: productData.isActive,
      isStockTracked: productData.isStockTracked,
      hasVariant: productData.hasVariants,
      hasTieredPricing: productData.hasTieredPricing,
      inventories: inventoriesModel,
      inventory: inventoriesModel.firstWhereOrNull(
        (inv) => inv.outletId == outletId && inv.isAvailableInOutlet,
      ),
      // inventoryBatch: batchesModel,
      inventoryBatch: [],
      // Field yang tidak ada di cache, set default
      variants: variantsModel,
      category: category,
      pricingTiers: null,
      isTaxable: true,
      createdAt: productData.createdAt ?? DateTime.now(),
      updatedAt: productData.updatedAt ?? DateTime.now(),
    );
  }

  /// 💾 BACKGROUND: Save products ke cache
  // Future<void> saveProductsForKasir(List<models.Product> productList) async {
  //   try {
  //     await transaction(() async {
  //       // Clear old cache
  //       await delete(products).go();
  //       await delete(categoryLocal).go();
  //       await delete(productInventoryLocal).go();
  //       await delete(productInventoryBatchesLocal).go();

  //       // Insert products
  //       for (var product in productList) {
  //         // Insert product
  //         await into(products).insert(
  //           ProductsCompanion.insert(
  //             id: Value(product.id),
  //             isSynced: const Value(true),
  //             kodeProduct: Value(product.kodeProduct),
  //             namaProduct: product.namaProduct,
  //             productType: Value(product.productType),
  //             image: Value(product.image),
  //             defaultSellingPrice: Value(product.defaultSellingPrice),
  //             unitOfMeasure: Value(product.unitOfMeasure),
  //             itemsPerUnit: Value(product.itemsPerUnit ?? 0.0),
  //             keterangan: Value(product.keterangan),
  //             categoryId: Value(product.categoryId ?? 1),
  //             isActive: Value(product.isActive),
  //             isStockTracked: Value(product.isStockTracked),
  //             hasVariants: Value(product.hasVariant),
  //             hasTieredPricing: Value(product.hasTieredPricing),
  //             createdAt: Value(product.createdAt),
  //             updatedAt: Value(product.updatedAt),
  //           ),
  //           mode: InsertMode.insertOrReplace,
  //         );

  //         // print('save categgory name : ${product.category?.name}');

  //         await into(categoryLocal).insert(
  //           CategoryLocalCompanion.insert(
  //             id: Value(product.categoryId ?? 1),
  //             nameCategory: Value(product.category?.name),
  //           ),
  //           mode: InsertMode.insertOrReplace,
  //         );

  //         // Insert inventories
  //         for (var inv in product.inventories) {
  //           await into(productInventoryLocal).insert(
  //             ProductInventoryLocalCompanion.insert(
  //               id: Value(inv.id),
  //               productId: Value(inv.productId),
  //               productVariantId: Value(inv.variantId),
  //               outletId: inv.outletId,
  //               currentStock: Value(inv.currentStock.toInt()),
  //               minStockAlert: Value(inv.minStockAlert.toInt()),
  //               sellingPrice: Value(inv.sellingPrice),
  //               costPrice: Value(inv.costPrice),
  //               itemsPerUnit: Value(inv.itemsPerUnit),
  //               isAvailableInOutlet: Value(inv.isAvailableInOutlet),
  //               createdAt: Value(inv.createdAt),
  //               updatedAt: Value(inv.updatedAt),
  //             ),
  //             mode: InsertMode.insertOrReplace,
  //           );
  //         }

  //         // Insert batches
  //         for (var batch in product.inventoryBatch) {
  //           await into(productInventoryBatchesLocal).insert(
  //             ProductInventoryBatchesLocalCompanion.insert(
  //               id: Value(batch.id),
  //               productId: Value(batch.productId),
  //               productVariantId: Value(batch.variantId),
  //               outletId: batch.outletId,
  //               entryDatetime: batch.entryDatetime,
  //               sourceType: batch.sourceType,
  //               sourceId: Value(batch.sourceId),
  //               quantityIn: Value(batch.quantityIn),
  //               quantityRemaining: Value(batch.quantityRemaining),
  //               unitCost: Value(batch.unitCost),
  //               sellingPrice: Value(batch.sellingPrice),
  //               notes: Value(batch.notes),
  //               createdAt: Value(batch.createdAt),
  //               updatedAt: Value(batch.updatedAt),
  //             ),
  //             mode: InsertMode.insertOrReplace,
  //           );
  //         }
  //       }
  //     });

  //     print('✅ Saved ${productList.length} products to cache');
  //   } catch (e) {
  //     print('⚠️ Error saving products to cache: $e');
  //     print('Stack trace: ${StackTrace.current}');
  //   }
  // }

  /// 🔍 FAST: Search products in cache
  // Future<List<models.Product>> searchProductsInCache(String query) async {
  //   try {
  //     final outlet = await MainServices().getOutlet();

  //     final searchQuery = '%${query.toLowerCase()}%';

  //     final productList =
  //         await (select(products)..where(
  //           (p) =>
  //               p.namaProduct.lower().like(searchQuery) |
  //               p.kodeProduct.like(searchQuery),
  //         )).get();

  //     if (productList.isEmpty) return [];

  //     // Get inventories dan batches untuk products yang ketemu
  //     final productIds = productList.map((p) => p.id).toList();

  //     // Ambil semua variants dan inventories dulu
  //     final variantsList = await select(productVariantLocal).get();

  //     // Query category
  //     final categoryList = await select(categoryLocal).get();

  //     final inventoriesList =
  //         await (select(productInventoryLocal)
  //           ..where((inv) => inv.productId.isIn(productIds))).get();

  //     final batchesList =
  //         await (select(productInventoryBatchesLocal)
  //           ..where((batch) => batch.productId.isIn(productIds))).get();

  //     // Convert ke model
  //     return productList.map((productData) {
  //       // ✅ Filter variants by productId (sama seperti inventories)
  //       final productVariantsList =
  //           variantsList.where((v) => v.productId == productData.id).toList();

  //       final productInventoriesList =
  //           inventoriesList
  //               .where((inv) => inv.productId == productData.id)
  //               .toList();

  //       final productBatchesList =
  //           batchesList
  //               .where((batch) => batch.productId == productData.id)
  //               .toList();

  //       // CARI KATEGORI: Cocokkan ID kategori di produk dengan List kategori
  //       final driftCategory = categoryList.firstWhereOrNull(
  //         (c) => c.id == productData.categoryId,
  //       );

  //       // KONVERSI KATEGORI: Ubah dari Drift Class ke Model Kamu
  //       models.Category? myCategoryModel;
  //       if (driftCategory != null) {
  //         myCategoryModel = models.Category(
  //           id: driftCategory.id,
  //           name: driftCategory.nameCategory,
  //           // Ambil data pajak dari kategori untuk Tax Report nanti
  //           // taxSetting: productData.
  //         );
  //       }

  //       return _convertToProductModel(
  //         productData,
  //         myCategoryModel ?? null,
  //         productVariantsList,
  //         productInventoriesList,
  //         productBatchesList,
  //         outlet?.id,
  //       );
  //     }).toList();
  //   } catch (e) {
  //     print('⚠️ Error searching cached products: $e');
  //     return [];
  //   }
  // }

  /// 🗑️ Clear product cache
  // Future<void> clearProductCache() async {
  //   try {
  //     await transaction(() async {
  //       await delete(products).go();
  //       await delete(productInventoryLocal).go();
  //       await delete(productInventoryBatchesLocal).go();
  //     });
  //     print('✅ Product cache cleared');
  //   } catch (e) {
  //     print('⚠️ Error clearing cache: $e');
  //   }
  // }

  /// 📊 Get cache statistics
  // Future<Map<String, int>> getCacheStats() async {
  //   try {
  //     final productCount =
  //         await (selectOnly(products)..addColumns([
  //           products.id.count(),
  //         ])).map((row) => row.read(products.id.count()) ?? 0).getSingle();

  //     final inventoryCount =
  //         await (selectOnly(productInventoryLocal)
  //               ..addColumns([productInventoryLocal.id.count()]))
  //             .map((row) => row.read(productInventoryLocal.id.count()) ?? 0)
  //             .getSingle();

  //     final batchCount =
  //         await (selectOnly(productInventoryBatchesLocal)
  //               ..addColumns([productInventoryBatchesLocal.id.count()]))
  //             .map(
  //               (row) => row.read(productInventoryBatchesLocal.id.count()) ?? 0,
  //             )
  //             .getSingle();

  //     return {
  //       'products': productCount,
  //       'inventories': inventoryCount,
  //       'batches': batchCount,
  //     };
  //   } catch (e) {
  //     print('⚠️ Error getting cache stats: $e');
  //     return {};
  //   }
  // }

  /// ⚡ Quick check: Apakah cache sudah ada data?
  // Future<bool> hasCachedProducts() async {
  //   try {
  //     final count =
  //         await (selectOnly(products)..addColumns([
  //           products.id.count(),
  //         ])).map((row) => row.read(products.id.count()) ?? 0).getSingle();

  //     return count > 0;
  //   } catch (e) {
  //     print('⚠️ Error checking cache: $e');
  //     return false;
  //   }
  // }
}
