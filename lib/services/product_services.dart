import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:pos/database/local_database.dart' as db;
import 'package:pos/models/Category.dart' as models;
import 'package:pos/models/ImageData.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductBundleItem.dart';
import 'package:pos/models/ProductInventory.dart';
import 'package:pos/models/ProductInventoryBatch.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/services/services.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:http_parser/http_parser.dart';

class ProductServices {
  final MainServices services = MainServices();
  final _database = db.localDb;

  Future<List<Product>> fetchProducts(String tipe) async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();
    String? outletId = outlet?.id.toString();
    String? inventoryMethod = await services.getInventoryMethod();

    if (tipe == "for-kelola") headers["TIPE"] = "for-kelola";
    if (tipe == "for-list") headers["TIPE"] = "for-list";
    if (tipe == "for-kasir") headers["TIPE"] = "for-kasir";
    if (tipe == "for-owner") headers["TIPE"] = "for-owner";

    try {
      final response = await http
          .get(
            Uri.parse(
              "${services.baseUrl}/products?outlet_id=$outletId&inventory_method=$inventoryMethod",
            ),
            headers: headers,
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final List<dynamic> rawData = jsonData['data'];

        // ✅ Tambah log ini
        if (rawData.isNotEmpty) {
          print("=== SAMPLE PRODUCT KEYS: ${rawData[0].keys.toList()}");
          print("=== SAMPLE ATTRIBUTES: ${rawData[0]['attributes']}");
        }

        // --- PROSES LEGO 1: PECAH DATA & SIMPAN KE DRIFT ---
        List<db.Product> productsForDrift = [];
        List<db.CategoryLocalData> categoriesForDrift = [];
        List<db.ProductVariantLocalData> variantsForDrift = [];
        List<db.ProductInventoryLocalData> invsForDrift = [];
        List<db.ProductInventoryBatchesLocalData> batchesForDrift = [];
        List<db.ProductAttributeLocalData> attributesForDrift = [];

        // Map untuk mencegah duplikasi kategori (opsional tapi disarankan)
        final categoryIds = <int>{};
        final attributeLocalIds = <int>{};

        for (var item in rawData) {
          // ✅ Tambah log ini di baris pertama loop
          print(
            "=== PROCESSING PRODUCT: ${item['nama_product']}, attributes count: ${(item['attributes'] as List?)?.length ?? 0}",
          );

          try {
            productsForDrift.add(
              db.Product(
                id: item['id'],
                isSynced: true, // Data dari API sudah pasti sinkron
                kodeProduct:
                    item['kode_product'], // Sesuaikan dengan key dari Laravel
                namaProduct: item['nama_product'] ?? '',
                productType: item['product_type'] ?? 'single',
                image: item['image'],
                defaultSellingPrice: _toDouble(item['default_selling_price']),
                bundleServiceFee: _toDouble(item['bundle_service_fee']),
                bundleStockOverride:
                    item['bundle_stock_override'] == 1 ||
                    item['bundle_stock_override'] == true,
                bundleStockLimit: item['bundle_stock_limit'],
                unitOfMeasure: item['unit_of_measure'] ?? 'pcs',
                itemsPerUnit: _toDouble(item['items_per_unit']) ?? 1.0,
                keterangan: item['keterangan'],
                costingMethod: item['costing_method'] ?? 'avg',
                categoryId: item['category_id'] ?? 0,
                isActive: item['is_active'] == 1 || item['is_active'] == true,
                isStockTracked:
                    item['is_stock_tracked'] == 1 ||
                    item['is_stock_tracked'] == true,
                hasVariants:
                    item['has_variants'] == 1 || item['has_variants'] == true,
                hasTieredPricing:
                    item['has_tiered_pricing'] == 1 ||
                    item['has_tiered_pricing'] == true,

                isTaxable:
                    item['is_taxable'] == 1 || item['is_taxable'] == true,

                createdAt:
                    item['created_at'] != null
                        ? DateTime.parse(item['created_at'])
                        : null,
                updatedAt:
                    item['updated_at'] != null
                        ? DateTime.parse(item['updated_at'])
                        : null,
              ),
            );
          } catch (e, stackTrace) {
            print(e);
            print(stackTrace);
          }

          // --- 2. Ambil Data Kategori ---
          if (item['category'] != null) {
            final cat = item['category'];
            if (!categoryIds.contains(cat['id'])) {
              categoryIds.add(cat['id']);
              categoriesForDrift.add(
                db.CategoryLocalData(
                  id: cat['id'],
                  nameCategory: cat['name_category'] ?? cat['name'] ?? '',
                  // sesuaikan field lainnya
                ),
              );
            }
          }

          if (item['variants'] != null) {
            for (var variant in item['variants']) {
              try {
                variantsForDrift.add(
                  db.ProductVariantLocalData(
                    id: variant['id'],
                    productId: variant['product_id'],
                    sku: variant['sku'],
                    variantName: variant['variant_name'],
                    isActive:
                        variant['is_active'] == 1 ||
                        variant['is_active'] == true,
                    hasTieredPricing:
                        variant['has_tiered_pricing'] == 1 ||
                        variant['has_tiered_pricing'] == true,
                    // inventory
                    createdAt:
                        variant['created_at'] != null
                            ? DateTime.parse(variant['created_at'])
                            : null,
                    updatedAt:
                        variant['updated_at'] != null
                            ? DateTime.parse(variant['updated_at'])
                            : null,
                  ),
                );
              } catch (e, stackTrace) {
                print("Gagal menyimpan product variant : $e");
                print(
                  "Gagal menyimpan product variant, stack Trace : $stackTrace",
                );
              }
            }
          }

          if (item['product_inventories'] != null) {
            for (var inv in item['product_inventories']) {
              try {
                invsForDrift.add(
                  db.ProductInventoryLocalData(
                    id: inv['id'],
                    productId: inv['product_id'],
                    productVariantId: inv['product_variant_id'],
                    outletId: inv['outlet_id'],
                    // Gunakan _toDouble dan berikan default value ?? 0.0
                    currentStock:
                        _toDouble(inv['current_stock'])?.toInt() ??
                        0, // Jika di DB Int
                    minStockAlert:
                        _toDouble(inv['min_stock_alert'])?.toInt() ?? 0,
                    reservedForBundle:
                        _toDouble(inv['reserved_for_bundle']) ?? 0.0,
                    sellingPrice: _toDouble(inv['selling_price']) ?? 0.0,
                    costPrice: _toDouble(inv['cost_price']) ?? 0.0,
                    itemsPerUnit: _toDouble(inv['items_per_unit']) ?? 1.0,
                    // Handle Boolean dari 0/1 atau true/false
                    isAvailableInOutlet:
                        inv['is_available_in_outlet'] == 1 ||
                        inv['is_available_in_outlet'] == true,
                    createdAt:
                        inv['created_at'] != null
                            ? DateTime.parse(inv['created_at'])
                            : null,
                    updatedAt:
                        inv['updated_at'] != null
                            ? DateTime.parse(inv['updated_at'])
                            : null,
                  ),
                );
              } catch (e) {
                print("Gagal mapping Inventory ID ${inv['id']}: $e");
              }
            }
          }

          if (item['batches'] != null) {
            for (var b in item['batches']) {
              try {
                batchesForDrift.add(
                  db.ProductInventoryBatchesLocalData(
                    id: b['id'],
                    productId: b['product_id'],
                    productVariantId: b['product_variant_id'],
                    outletId: b['outlet_id'],
                    // Parsing Tanggal
                    entryDatetime:
                        b['entry_datetime'] != null
                            ? DateTime.parse(b['entry_datetime'])
                            : DateTime.now(),
                    sourceType: b['source_type'] ?? 'manual',
                    sourceId: b['source_id'],
                    // Gunakan _toDouble untuk semua field angka
                    sellingPrice: _toDouble(b['selling_price']) ?? 0.0,
                    quantityIn: _toDouble(b['quantity_in']) ?? 0.0,
                    quantityRemaining:
                        _toDouble(b['quantity_remaining']) ?? 0.0,
                    unitCost: _toDouble(b['unit_cost']) ?? 0.0,
                    notes: b['notes'],
                    createdAt:
                        b['created_at'] != null
                            ? DateTime.parse(b['created_at'])
                            : null,
                    updatedAt:
                        b['updated_at'] != null
                            ? DateTime.parse(b['updated_at'])
                            : null,
                  ),
                );
              } catch (e) {
                print("Gagal mapping Batch ID ${b['id']}: $e");
              }
            }
          }

          if (item['attributes'] != null) {
            for (var attr in item['attributes']) {
              try {
                final attrId = attr['id'] as int?;
                if (attrId != null && !attributeLocalIds.contains(attrId)) {
                  attributeLocalIds.add(attrId);
                  attributesForDrift.add(
                    db.ProductAttributeLocalData(
                      id: attrId,
                      name: attr['name'] ?? '',
                      displayName: attr['display_name'] ?? attr['name'] ?? '',
                      sortOrder: attr['sort_order'] ?? 0,
                      isActive:
                          attr['is_active'] == 1 || attr['is_active'] == true,
                      valuesJson: jsonEncode(attr['values'] ?? []),
                      createdAt:
                          attr['created_at'] != null
                              ? DateTime.parse(attr['created_at'])
                              : null,
                      updatedAt:
                          attr['updated_at'] != null
                              ? DateTime.parse(attr['updated_at'])
                              : null,
                    ),
                  );
                }
              } catch (e) {
                print("Gagal mapping attribute ID ${attr['id']}: $e");
              }
            }
          }
        }

        // Simpan secara massal ke masing-masing tabel
        try {
          await _database.upsertProducts(productsForDrift);
        } catch (e, stacktrace) {
          print('Upsert Gagal!');
          print('Pesan Error: $e'); // Ini akan memunculkan pesan SQLite asli
          print('Stacktrace: $stacktrace');
        }
        await _database.upsertCategories(categoriesForDrift);
        await _database.upsertProductVariants(variantsForDrift);
        await _database.upsertProductInventories(invsForDrift);
        await _database.upsertProductInventoryBatches(batchesForDrift);
        if (attributesForDrift.isNotEmpty) {
          await _database.upsertAttributes(attributesForDrift);
        }

        // Kembalikan model asli ke UI
        return rawData.map((json) => Product.fromJson(json)).toList();
      } else {
        throw "Server Error";
      }
    } catch (e) {
      print("Mode Offline Aktif: Menjahit data Lego...");

      // --- PROSES LEGO 2: AMBIL SEMUA DARI DRIFT ---
      final localProds = await _database.getAllProducts();
      final localProdVariants = await _database.getAllVariants();
      final localCategories = await _database.getAllCategories();
      final localInvs = await _database.getAllInventories();
      final localBatches = await _database.getAllBatches();

      if (localProds.isEmpty) throw "Database lokal kosong.";

      // --- PROSES LEGO 3: JAHIT KEMBALI MENJADI MODEL ASLI ---
      return localProds.map((p) {
        final myCatData = localCategories.firstWhereOrNull(
          (c) => c.id == p.categoryId,
        );

        // Konversi ke model asli Anda
        models.Category? myCategory;

        if (myCatData != null) {
          myCategory = models.Category(
            id: myCatData.id,
            name:
                myCatData
                    .nameCategory, // Sesuaikan dengan nama kolom di table Drift Anda
            // Jika ada field lain, masukkan di sini
          );
        }

        // Cari kepingan inventory milik produk ini
        final myInvs =
            localInvs
                .where((i) => i.productId == p.id)
                .map(
                  (i) => ProductInventory(
                    id: i.id,
                    productId: i.productId,
                    variantId: i.productVariantId,
                    outletId: i.outletId,
                    currentStock: i.currentStock.toDouble(),
                    reservedForBundle: i.reservedForBundle,
                    minStockAlert: i.minStockAlert.toDouble(),
                    sellingPrice: i.sellingPrice,
                    costPrice: i.costPrice,
                    itemsPerUnit: i.itemsPerUnit,
                    isAvailableInOutlet: i.isAvailableInOutlet,
                    createdAt: i.createdAt ?? DateTime.now(),
                    updatedAt: i.updatedAt ?? DateTime.now(),
                  ),
                )
                .toList();

        // Cari kepingan variants milik produk ini
        final myVariants =
            localProdVariants.where((v) => v.productId == p.id).map((v) {
              // 1. Cari semua inventory yang terkait dengan varian ini
              final matchingInventories =
                  myInvs.where((inv) => inv.variantId == v.id).toList();

              // 2. Ambil satu inventory utama (misal: index pertama) jika dibutuhkan untuk field 'inventory'
              // Jika field 'inventory' di model Anda tidak nullable, pastikan ada fallback-nya
              final primaryInventory =
                  matchingInventories.isNotEmpty
                      ? matchingInventories.first
                      : null; // atau inisialisasi objek kosong sesuai model Anda

              return ProductVariant(
                id: v.id,
                productId: v.productId,
                sku: v.sku,
                variantName: v.variantName,
                isActive: v.isActive,
                hasTieredPricing: v.hasTieredPricing,
                // ✅ Sekarang kita masukkan data yang sudah difilter tadi
                inventory: primaryInventory!,
                inventories: matchingInventories,
                minStockAlert: v.minStockAlert?.toDouble(),
                createdAt: v.createdAt ?? DateTime.now(),
                updatedAt: v.updatedAt ?? DateTime.now(),
              );
            }).toList();

        // Cari kepingan batch milik produk ini
        final myBatches =
            localBatches
                .where((b) => b.productId == p.id)
                .map(
                  (b) => ProductInventoryBatch(
                    id: b.id,
                    productId: b.productId ?? 0,
                    outletId: b.outletId,
                    entryDatetime: b.entryDatetime,
                    sourceType: b.sourceType,
                    sourceId: b.sourceId,
                    sellingPrice: b.sellingPrice,
                    quantityIn: b.quantityIn,
                    quantityRemaining: b.quantityRemaining,
                    unitCost: b.unitCost,
                    notes: b.notes,
                    createdAt: b.createdAt ?? DateTime.now(),
                    updatedAt: b.updatedAt ?? DateTime.now(),
                    outlet: outlet!, // Gunakan outlet saat ini
                  ),
                )
                .toList();

        return Product(
          id: p.id,
          namaProduct: p.namaProduct,
          kodeProduct: p.kodeProduct,
          productType: p.productType,
          image: p.image,
          defaultSellingPrice: p.defaultSellingPrice ?? 0,
          unitOfMeasure: p.unitOfMeasure,
          itemsPerUnit: p.itemsPerUnit,
          keterangan: p.keterangan,
          costingMethod: p.costingMethod,
          categoryId: p.categoryId,
          isActive: p.isActive,
          isStockTracked: p.isStockTracked,
          hasTieredPricing: p.hasTieredPricing,
          hasVariant: p.hasVariants,
          bundleServiceFee: p.bundleServiceFee,
          inventories: myInvs,
          inventory: myInvs.isNotEmpty ? myInvs.first : null,
          inventoryBatch: myBatches,
          variants: myVariants,
          isTaxable: true,
          category: myCategory,
        );
      }).toList();
    }
  }

  Future<Product> getProduct(String id) async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    final url = Uri.parse(
      "${services.baseUrl}/products/$id?outlet_id=${outlet?.id}",
    );

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);
      print('masuk ke get product;');
      print('masuk ke get product data ; ${jsonData['data']}');
      return Product.fromJson(jsonData['data']);
    } else {
      throw Exception("Failed to load products");
    }
  }

  Future<List<ProductBundleItem>> getBundleItems(int id) async {
    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    final url = Uri.parse(
      "${services.baseUrl}/products/bundle/$id/items?outlet_id=${outlet?.id}",
    );

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        print(
          'get bundle items : ${jsonData['data']['bundle']['bundle_items']}',
        );
        final List<ProductBundleItem> loadedProducts =
            (jsonData['data']['bundle']['bundle_items'] as List)
                .map((json) => ProductBundleItem.fromJson(json))
                .toList();

        return loadedProducts;
      } else {
        throw Exception("Failed to load products");
      }
    } else {
      throw Exception("Failed to load products");
    }
  }

  Future<Map<String, dynamic>> getProductFromSku(String kodeProduk) async {
    final headers = await services.getAuthHeaders();
    final url = Uri.parse("${services.baseUrl}/sku/$kodeProduk");

    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200) {
      Map<String, dynamic> jsonData = jsonDecode(response.body);
      if (jsonData["data"] != null) {
        return {
          "success": true,
          "kodeProduk": jsonData["data"]["kode_product"],
          "namaProduk": jsonData["data"]["nama_product"],
        };
      } else {
        return {"success": false};
      }
    } else {
      return {"success": false};
    }
  }

  Future<List<Map<String, dynamic>>> getProducibleProducts() async {
    final headers = await MainServices().getAuthHeaders();

    try {
      final response = await http.get(
        Uri.parse('${MainServices().baseUrl}/products/producible'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          List<Map<String, dynamic>> products = List<Map<String, dynamic>>.from(
            data['data'],
          );
          return products;
        }
      }
      throw Exception('Gagal memuat produk');
    } catch (e) {
      print('Error in getProducibleProducts: $e');
      throw Exception('Kesalahan server: $e');
    }
  }

  Future<Map<String, dynamic>> addProduct({
    required String kodeProduk,
    required String namaProduk,
    models.Category? category,
    required String productType,
    required String unitOfMeasure,
    String? costingMethod,
    required String hargaProduk,
    required String stock,
    String? hargaPokokPembelian,
    String? minStockAlert,
    required String jmlProdukPerBundling,
    required bool status,
    ImageData? imageData,
    bool hasVariants = false,
    required bool isStockTracked,
    List<int>? attributeIds,
    List<Map<String, dynamic>>? variants,
    bool hasTieredPricing = false,
    List<Map<String, dynamic>>? pricingTiers,

    // ✅ BUNDLE PARAMETERS
    String? bundleServiceFee,
    List<Map<String, dynamic>>? bundleItems,
    bool? bundleStockOverride,
    String? bundleStockLimit,
  }) async {
    String outletId = "";

    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    if (outlet != null) {
      outletId = outlet.id.toString();
    }

    try {
      var uri = Uri.parse('${services.baseUrl}/products');
      var request = http.MultipartRequest('POST', uri);

      // Data form biasa
      request.fields['outlet_id'] = outletId;
      request.fields['kode_product'] = kodeProduk;
      request.fields['nama_product'] = namaProduk;
      request.fields['category_id'] = category?.id.toString() ?? "";
      request.fields['product_type'] = productType;
      request.fields['default_selling_price'] = hargaProduk.replaceAll('.', '');
      request.fields['unit_of_measure'] = unitOfMeasure;
      request.fields['costing_method'] = costingMethod ?? "";
      request.fields['cost_price'] =
          hargaPokokPembelian?.replaceAll('.', '') ?? "";
      request.fields['stock'] = stock.replaceAll('.', '');
      request.fields['min_stock_alert'] = (minStockAlert ?? "0").replaceAll(
        '.',
        '',
      );
      request.fields['items_per_unit'] = jmlProdukPerBundling.replaceAll(
        '.',
        '',
      );
      request.fields['status'] = status ? '1' : '0';
      request.fields['is_stock_tracked'] = isStockTracked ? '1' : '0';

      // ✅ BUNDLE DATA
      if (bundleServiceFee != null) {
        request.fields['bundle_service_fee'] = bundleServiceFee.replaceAll(
          '.',
          '',
        );
      }

      if (bundleStockOverride != null) {
        request.fields['bundle_stock_override'] =
            bundleStockOverride ? '1' : '0';
      }

      if (bundleStockLimit != null && bundleStockLimit.isNotEmpty) {
        request.fields['bundle_stock_limit'] = bundleStockLimit.replaceAll(
          '.',
          '',
        );
      }

      if (bundleItems != null && bundleItems.isNotEmpty) {
        for (int i = 0; i < bundleItems.length; i++) {
          var item = bundleItems[i];

          if (item['product_id'] != null) {
            request.fields['bundle_items[$i][product_id]'] =
                item['product_id'].toString();
          }

          if (item['variant_id'] != null) {
            request.fields['bundle_items[$i][variant_id]'] =
                item['variant_id'].toString();
          }

          request.fields['bundle_items[$i][quantity]'] =
              item['quantity'].toString();

          if (item['notes'] != null && item['notes'].isNotEmpty) {
            request.fields['bundle_items[$i][notes]'] = item['notes'];
          }
        }
      }

      // Main image
      if (imageData != null && imageData.hasImage) {
        if (kIsWeb && imageData.bytes != null) {
          String? mimeType = lookupMimeType('', headerBytes: imageData.bytes);
          mimeType ??= 'image/jpeg';

          var multipartFile = http.MultipartFile.fromBytes(
            'image',
            imageData.bytes!,
            filename: imageData.name ?? 'product_image.jpg',
            contentType: MediaType.parse(mimeType),
          );
          request.files.add(multipartFile);
        } else if (!kIsWeb && imageData.file != null) {
          request.files.add(
            await http.MultipartFile.fromPath(
              'image',
              imageData.file!.path,
              filename: imageData.file!.path.split('/').last,
            ),
          );
        }
      }

      // Data variasi
      request.fields['has_variants'] = hasVariants ? '1' : '0';

      if (hasVariants && attributeIds != null && attributeIds.isNotEmpty) {
        for (int i = 0; i < attributeIds.length; i++) {
          request.fields['attributes[$i]'] = attributeIds[i].toString();
        }

        if (variants != null && variants.isNotEmpty) {
          for (int i = 0; i < variants.length; i++) {
            var variant = variants[i];
            request.fields['variants[$i][sku]'] = variant['sku'];
            request.fields['variants[$i][variant_name]'] =
                variant['variant_name'];
            request.fields['variants[$i][price]'] =
                variant['price']?.toString() ?? '';
            request.fields['variants[$i][cost_price]'] =
                variant['cost_price']?.toString() ?? '';
            request.fields['variants[$i][stock]'] =
                variant['stock']?.toString() ?? '0';
            request.fields['variants[$i][min_stock_alert]'] =
                variant['min_stock_alert']?.toString() ?? '';

            // // Attribute values
            // Map<String, dynamic> attrValues =
            //     variant['attribute_values'] as Map<String, dynamic>? ?? {};
            // attrValues.forEach((attrId, valueId) {
            //   request.fields['variants[$i][attribute_values][$attrId]'] =
            //       valueId.toString();
            // });

            var attrValues = variant['attribute_values'];
            if (attrValues != null) {
              if (attrValues is Map<String, dynamic>) {
                // Sudah dalam format yang benar
                attrValues.forEach((attrId, valueId) {
                  request.fields['variants[$i][attribute_values][$attrId]'] =
                      valueId.toString();
                });
              } else if (attrValues is Map) {
                // Konversi dari Map<int, int> atau Map lainnya ke String key
                attrValues.forEach((attrId, valueId) {
                  request.fields['variants[$i][attribute_values][${attrId.toString()}]'] =
                      valueId.toString();
                });
              }
            } else {
              // Jika attribute_values null, tetap kirim object kosong
              // Backend expect minimal array/object kosong
              print('WARNING: variant[$i] has null attribute_values');
            }

            // Variant image
            ImageData? variantImageData = variant['image_data'];
            if (variantImageData != null && variantImageData.hasImage) {
              if (kIsWeb && variantImageData.bytes != null) {
                String? mimeType = lookupMimeType(
                  '',
                  headerBytes: variantImageData.bytes,
                );
                mimeType ??= 'image/jpeg';

                var multipartFile = http.MultipartFile.fromBytes(
                  'variants[$i][image]',
                  variantImageData.bytes!,
                  filename: variantImageData.name ?? 'variant_${i}_image.jpg',
                  contentType: MediaType.parse(mimeType),
                );
                request.files.add(multipartFile);
              } else if (!kIsWeb && variantImageData.file != null) {
                request.files.add(
                  await http.MultipartFile.fromPath(
                    'variants[$i][image]',
                    variantImageData.file!.path,
                  ),
                );
              }
            }

            // 🎯 TIERED PRICING untuk VARIANT
            bool variantHasTieredPricing =
                variant['has_tiered_pricing'] ?? false;
            print('variant has tiered pricing : $variantHasTieredPricing');

            request.fields['variants[$i][has_tiered_pricing]'] =
                variantHasTieredPricing ? '1' : '0';

            if (variantHasTieredPricing) {
              List<Map<String, dynamic>> variantTiers =
                  variant['pricing_tiers'] ?? [];

              for (int j = 0; j < variantTiers.length; j++) {
                var tier = variantTiers[j];
                request.fields['variants[$i][pricing_tiers][$j][min_quantity]'] =
                    tier['min_quantity'].toString();
                request.fields['variants[$i][pricing_tiers][$j][price]'] =
                    tier['price'].toString();
              }
            }
          }
        }
      }

      // TIERED PRICING untuk PRODUK SINGLE
      request.fields['has_tiered_pricing'] = hasTieredPricing ? '1' : '0';

      if (hasTieredPricing && pricingTiers != null && pricingTiers.isNotEmpty) {
        for (int i = 0; i < pricingTiers.length; i++) {
          var tier = pricingTiers[i];
          request.fields['pricing_tiers[$i][min_quantity]'] =
              tier['min_quantity'].toString();
          request.fields['pricing_tiers[$i][price]'] = tier['price'].toString();
        }
      }

      request.headers.addAll(headers);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      final responseBody = json.decode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {"success": true, 'message': responseBody['data']};
      } else {
        final data = jsonDecode(response.body);
        String errorMessage = data['message'] ?? 'Validasi gagal';

        if (data['errors'] != null) {
          Map<String, dynamic> errors = data['errors'];
          errorMessage = errors.values.first[0];
        }

        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      print("Error: $e");
      return {'success': false, 'message': 'Gagal menambah produk'};
    }
  }

  /// Edit Product dengan support cross-platform
  Future<Map<String, dynamic>> editProduct({
    required int id,
    required String kodeProduk,
    required String namaProduk,
    required int category,
    required String productType,
    required String unitOfMeasure,
    String? costingMethod,
    required String hargaProduk,
    required String stock,
    String? hargaPokokPembelian,
    String? minStockAlert,
    required String jmlProdukPerBundling,
    required bool status,
    ImageData? imageData,
    String? existingImageUrl,
    bool hasVariants = false,
    required bool isStockTracked,
    List<int>? attributeIds,
    List<Map<String, dynamic>>? variants,
    bool hasTieredPricing = false,
    List<Map<String, dynamic>>? pricingTiers,

    // ✅ BUNDLE PARAMETERS
    String? bundleServiceFee,
    List<Map<String, dynamic>>? bundleItems,
    bool? bundleStockOverride,
    String? bundleStockLimit,
  }) async {
    String outletId = "";

    final headers = await services.getAuthHeaders();
    final outlet = await services.getOutlet();

    if (outlet != null) {
      outletId = outlet.id.toString();
    }

    try {
      var uri = Uri.parse('${services.baseUrl}/products/$id');
      var request = http.MultipartRequest('POST', uri);

      // Method spoofing untuk PUT/PATCH
      request.fields['_method'] = 'PUT';

      // Tambahkan data form biasa
      request.fields['outlet_id'] = outletId;
      request.fields['kode_product'] = kodeProduk;
      request.fields['nama_product'] = namaProduk;
      request.fields['category_id'] = category.toString();
      request.fields['product_type'] = productType;
      request.fields['default_selling_price'] = hargaProduk.replaceAll('.', '');
      request.fields['unit_of_measure'] = unitOfMeasure;
      request.fields['costing_method'] = costingMethod ?? "";
      request.fields['cost_price'] =
          hargaPokokPembelian?.replaceAll('.', '') ?? "";
      request.fields['stock'] = stock.replaceAll('.', '');
      request.fields['min_stock_alert'] = (minStockAlert ?? "0").replaceAll(
        '.',
        '',
      );
      request.fields['items_per_unit'] = jmlProdukPerBundling.replaceAll(
        '.',
        '',
      );
      request.fields['status'] = status ? '1' : '0';
      request.fields['is_stock_tracked'] = isStockTracked ? '1' : '0';

      // ✅ BUNDLE DATA
      if (bundleServiceFee != null) {
        request.fields['bundle_service_fee'] = bundleServiceFee.replaceAll(
          '.',
          '',
        );
      }

      if (bundleStockOverride != null) {
        request.fields['bundle_stock_override'] =
            bundleStockOverride ? '1' : '0';
      }

      if (bundleStockLimit != null && bundleStockLimit.isNotEmpty) {
        request.fields['bundle_stock_limit'] = bundleStockLimit.replaceAll(
          '.',
          '',
        );
      }

      if (bundleItems != null && bundleItems.isNotEmpty) {
        for (int i = 0; i < bundleItems.length; i++) {
          var item = bundleItems[i];

          // ✅ Include bundle item ID if exists (for update)
          if (item['id'] != null) {
            request.fields['bundle_items[$i][id]'] = item['id'].toString();
          }

          if (item['product_id'] != null) {
            request.fields['bundle_items[$i][product_id]'] =
                item['product_id'].toString();
          }

          if (item['variant_id'] != null) {
            request.fields['bundle_items[$i][variant_id]'] =
                item['variant_id'].toString();
          }

          request.fields['bundle_items[$i][quantity]'] =
              item['quantity'].toString();

          if (item['notes'] != null && item['notes'].isNotEmpty) {
            request.fields['bundle_items[$i][notes]'] = item['notes'];
          }
        }
      }

      // ============= HANDLE MAIN IMAGE CROSS-PLATFORM =============
      if (imageData != null && imageData.hasImage) {
        if (kIsWeb && imageData.bytes != null) {
          // Untuk WEB - gunakan bytes
          String? mimeType = lookupMimeType('', headerBytes: imageData.bytes);
          mimeType ??= 'image/jpeg';

          var multipartFile = http.MultipartFile.fromBytes(
            'image',
            imageData.bytes!,
            filename: imageData.name ?? 'product_image.jpg',
            contentType: MediaType.parse(mimeType),
          );
          request.files.add(multipartFile);
        } else if (!kIsWeb && imageData.file != null) {
          // Untuk MOBILE - gunakan file path
          request.files.add(
            await http.MultipartFile.fromPath(
              'image',
              imageData.file!.path,
              filename: imageData.file!.path.split('/').last,
            ),
          );
        }
      } else if (existingImageUrl != null && existingImageUrl.isNotEmpty) {
        // Kirim existing image URL jika tidak ada image baru
        request.fields['existing_image'] = existingImageUrl;
      }

      // Data variasi
      request.fields['has_variants'] = hasVariants ? '1' : '0';

      if (hasVariants) {
        // Kirim attribute IDs sebagai array (JANGAN kirim string '[]')
        if (attributeIds != null && attributeIds.isNotEmpty) {
          for (int i = 0; i < attributeIds.length; i++) {
            request.fields['attributes[$i]'] = attributeIds[i].toString();
          }
        }
        // JANGAN kirim 'attributes' = '[]' jika kosong, biarkan tidak ada field

        // Kirim variants data
        if (variants != null && variants.isNotEmpty) {
          for (int i = 0; i < variants.length; i++) {
            var variant = variants[i];

            // DEBUG: Print variant data
            print('Processing variant $i: ${variant['variant_name']}');
            print(
              'Attribute values type: ${variant['attribute_values'].runtimeType}',
            );
            print('Attribute values: ${variant['attribute_values']}');

            // Include variant ID if exists (for update)
            if (variant['id'] != null) {
              request.fields['variants[$i][id]'] = variant['id'].toString();
            }

            request.fields['variants[$i][sku]'] = variant['sku'];
            request.fields['variants[$i][variant_name]'] =
                variant['variant_name'];
            request.fields['variants[$i][price]'] =
                variant['price']?.toString() ?? '';
            request.fields['variants[$i][cost_price]'] =
                variant['cost_price']?.toString() ?? '';
            request.fields['variants[$i][stock]'] =
                variant['stock']?.toString() ?? '0';
            request.fields['variants[$i][min_stock_alert]'] =
                variant['min_stock_alert']?.toString() ?? '';

            // Attribute values untuk variant ini
            // PERBAIKAN: Konversi Map<int, int> ke format yang benar
            var attrValues = variant['attribute_values'];
            if (attrValues != null) {
              if (attrValues is Map<String, dynamic>) {
                // Sudah dalam format yang benar
                attrValues.forEach((attrId, valueId) {
                  request.fields['variants[$i][attribute_values][$attrId]'] =
                      valueId.toString();
                });
              } else if (attrValues is Map) {
                // Konversi dari Map<int, int> atau Map lainnya ke String key
                attrValues.forEach((attrId, valueId) {
                  request.fields['variants[$i][attribute_values][${attrId.toString()}]'] =
                      valueId.toString();
                });
              }
            } else {
              // Jika attribute_values null, tetap kirim object kosong
              // Backend expect minimal array/object kosong
              print('WARNING: variant[$i] has null attribute_values');
            }

            // ============= HANDLE VARIANT IMAGE CROSS-PLATFORM =============
            ImageData? variantImageData = variant['image_data'];
            String? existingVariantImageUrl = variant['existing_image_url'];

            if (variantImageData != null && variantImageData.hasImage) {
              if (kIsWeb && variantImageData.bytes != null) {
                // Untuk WEB
                String? mimeType = lookupMimeType(
                  '',
                  headerBytes: variantImageData.bytes,
                );
                mimeType ??= 'image/jpeg';

                var multipartFile = http.MultipartFile.fromBytes(
                  'variants[$i][image]',
                  variantImageData.bytes!,
                  filename: variantImageData.name ?? 'variant_${i}_image.jpg',
                  contentType: MediaType.parse(mimeType),
                );
                request.files.add(multipartFile);
              } else if (!kIsWeb && variantImageData.file != null) {
                // Untuk MOBILE
                request.files.add(
                  await http.MultipartFile.fromPath(
                    'variants[$i][image]',
                    variantImageData.file!.path,
                  ),
                );
              }
            } else if (existingVariantImageUrl != null &&
                existingVariantImageUrl.isNotEmpty) {
              // Kirim existing image URL jika tidak ada image baru
              request.fields['variants[$i][existing_image]'] =
                  existingVariantImageUrl;
            }

            // 🎯 TIERED PRICING untuk VARIANT (SAMA SEPERTI addProduct)
            bool variantHasTieredPricing =
                variant['has_tiered_pricing'] ?? false;
            print('variant $i has tiered pricing : $variantHasTieredPricing');

            request.fields['variants[$i][has_tiered_pricing]'] =
                variantHasTieredPricing ? '1' : '0';

            if (variantHasTieredPricing) {
              List<Map<String, dynamic>> variantTiers =
                  variant['pricing_tiers'] ?? [];

              print('variant $i tiers count: ${variantTiers.length}');

              for (int j = 0; j < variantTiers.length; j++) {
                var tier = variantTiers[j];

                // ✅ Include tier ID if exists (for update)
                if (tier['id'] != null) {
                  request.fields['variants[$i][pricing_tiers][$j][id]'] =
                      tier['id'].toString();
                  print('variant $i tier $j has ID: ${tier['id']}');
                }

                request.fields['variants[$i][pricing_tiers][$j][min_quantity]'] =
                    tier['min_quantity'].toString();
                request.fields['variants[$i][pricing_tiers][$j][price]'] =
                    tier['price'].toString();

                print(
                  'variant $i tier $j: min_qty=${tier['min_quantity']}, price=${tier['price']}',
                );
              }
            }
          }
        }
      }

      // ============= TIERED PRICING DATA untuk SINGLE PRODUCT =============
      request.fields['has_tiered_pricing'] = hasTieredPricing ? '1' : '0';

      if (hasTieredPricing && pricingTiers != null && pricingTiers.isNotEmpty) {
        print('Single product tiers count: ${pricingTiers.length}');

        for (int i = 0; i < pricingTiers.length; i++) {
          var tier = pricingTiers[i];

          // Include tier ID if exists (for update)
          if (tier['id'] != null) {
            request.fields['pricing_tiers[$i][id]'] = tier['id'].toString();
            print('Single product tier $i has ID: ${tier['id']}');
          }

          request.fields['pricing_tiers[$i][min_quantity]'] =
              tier['min_quantity'].toString();
          request.fields['pricing_tiers[$i][price]'] = tier['price'].toString();

          print(
            'Single product tier $i: min_qty=${tier['min_quantity']}, price=${tier['price']}',
          );
        }
      }

      // Tambahkan headers
      request.headers.addAll(headers);

      // DEBUG: Print all request fields before sending
      print('=== REQUEST FIELDS DEBUG ===');
      request.fields.forEach((key, value) {
        print('$key: $value');
      });
      print('=== END REQUEST FIELDS ===');

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("Berhasil update: ${response.body}");
        return {"success": true};
      } else {
        print("Gagal update: ${response.body}");

        // Decode JSON agar bisa ambil key 'message' saja
        try {
          final errorData = jsonDecode(response.body);
          return {
            "success": false,
            "message":
                errorData['message'] ?? "Terjadi kesalahan tidak dikenal",
          };
        } catch (e) {
          return {"success": false, "message": "Format error tidak dikenali"};
        }
      }
    } catch (e) {
      print("Error: $e");
      return {"success": false, "message": e};
    }
  }

  Future<bool> editProductHarga(
    int productId,
    int? outletId,
    double harga,
  ) async {
    final headers = await services.getAuthHeaders();

    try {
      final response = await http.put(
        Uri.parse('${services.baseUrl}/products/set-harga-jual'),
        body: jsonEncode({
          'product_id': productId,
          'outlet_id': outletId,
          'selling_price': harga,
        }),
        headers: headers,
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print(e);
      throw Exception('kesalahan server');
    }
  }

  Future<Map<String, dynamic>> deleteProduct(int id) async {
    final headers = await services.getAuthHeaders();

    final response = await http.delete(
      Uri.parse('${services.baseUrl}/products/$id'),
      headers: headers,
    );

    final jsonResponse = json.decode(response.body);
    if (response.statusCode == 200) {
      return {'success': true, 'message': jsonResponse['message']};
    } else {
      return {'success': false, 'message': jsonResponse['message']};
    }
  }

  Future<Map<String, dynamic>> deleteVariant(
    int productId,
    int variantId,
  ) async {
    try {
      final headers = await services.getAuthHeaders();

      final response = await http.delete(
        Uri.parse(
          '${services.baseUrl}/products/$productId/variants/$variantId',
        ),
        headers: headers,
      );

      final jsonResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': jsonResponse['message'],
          'remaining_variants': jsonResponse['remaining_variants'],
        };
      } else {
        return {
          'success': false,
          'message': jsonResponse['message'],
          'used_in_bundles': jsonResponse['used_in_bundles'],
        };
      }
    } catch (e) {
      print('Error deleting variant: $e');
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  Future<bool> editStatusProduct(int id, bool status) async {
    final headers = await services.getAuthHeaders();

    final response = await http.put(
      Uri.parse('${services.baseUrl}/products/$id'),
      body: jsonEncode({'id': id, 'status': status}),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<List<ProductVariant>> getProductVariants(int productId) async {
    try {
      final headers = await services.getAuthHeaders();
      final response = await http.get(
        Uri.parse('${services.baseUrl}/products/$productId/variants'),
        headers: headers,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Sesuaikan dengan struktur response API Anda
        // Jika response langsung array
        if (data is List) {
          return data.map((json) => ProductVariant.fromJson(json)).toList();
        }

        // Jika response wrapped dalam 'data'
        if (data['data'] != null) {
          final List<dynamic> variantsJson = data['data'];
          return variantsJson
              .map((json) => ProductVariant.fromJson(json))
              .toList();
        }

        return [];
      } else {
        throw Exception('Failed to load variants: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting product variants: $e');
      throw Exception('Error getting product variants: $e');
    }
  }

  Future<Map<String, dynamic>?> calculatePrice({
    required int productId,
    required double quantity,
    int? variantId,
  }) async {
    try {
      final headers =
          await services.getAuthHeaders(); // Gunakan method auth headers Anda

      var uri = Uri.parse('${services.baseUrl}/products/calculate-price');

      final outlet = await services.getOutlet();

      var response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode({
          'outlet_id': outlet?.id,
          'product_id': productId,
          'quantity': quantity,
          'variant_id': variantId,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }

      return null;
    } catch (e) {
      print('Error calculating price: $e');
      return null;
    }
  }

  /// Get all pricing tiers untuk display info
  Future<Map<String, dynamic>?> getPricingTiers(int productId) async {
    try {
      final headers = await services.getAuthHeaders();

      var uri = Uri.parse(
        '${services.baseUrl}/products/$productId/pricing-tiers',
      );

      var response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['data'];
        }
      }

      return null;
    } catch (e) {
      print('Error fetching pricing tiers: $e');
      return null;
    }
  }

  Future<String> generateVariantSku(
    String baseCode,
    String variantSuffix,
  ) async {
    // Format: BASECODE-SUFFIX (contoh: PRD000001-RED-M)
    return '$baseCode-$variantSuffix';
  }

  // inventory shrinkage
  // Record inventory shrinkage
  Future<Map<String, dynamic>> recordInventoryShrinkage({
    required int outletId,
    required int productId,
    int? productVariantId,
    required String reason,
    required double quantityLost,
    String? notes,
    String? photoPath,
    required DateTime shrinkageDate,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final url = Uri.parse('${services.baseUrl}/inventory-shrinkages');

      var request = http.MultipartRequest('POST', url);
      request.headers.addAll(headers);

      // Add fields
      request.fields['outlet_id'] = outletId.toString();
      request.fields['product_id'] = productId.toString();
      if (productVariantId != null) {
        request.fields['product_variant_id'] = productVariantId.toString();
      }
      request.fields['reason'] = reason;
      request.fields['quantity_lost'] = quantityLost.toString();
      request.fields['notes'] = notes ?? '';
      request.fields['shrinkage_date'] = shrinkageDate.toString().split(' ')[0];

      // Add photo if provided
      if (photoPath != null && photoPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', photoPath),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      final responseJson = json.decode(responseBody);
      print('Shrinkage Response: $responseBody');

      if (response.statusCode == 201) {
        print('Shrinkage recorded successfully');
        return {"success": true, "message": responseJson['message']};
      } else {
        print('Error recording shrinkage: ${response.statusCode}');
        return {
          "success": false,
          "message": responseJson['message'],
          "errors": responseJson['errors'],
        };
      }
    } catch (e) {
      print('Error in recordInventoryShrinkage: $e');
      return {"success": false};
    }
  }

  // Get shrinkage history
  Future<List<Map<String, dynamic>>> getShrinkageHistory({
    required int outletId,
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final url = Uri.parse(
        '${services.baseUrl}/inventory-shrinkages?outlet_id=$outletId&page=$page&per_page=$perPage',
      );

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'] ?? [];
        return data.map((e) => e as Map<String, dynamic>).toList();
      } else {
        print('Error fetching shrinkage history: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error in getShrinkageHistory: $e');
      return [];
    }
  }

  // Get single shrinkage detail
  Future<Map<String, dynamic>?> getShrinkageDetail(int shrinkageId) async {
    try {
      final headers = await services.getAuthHeaders();
      final url = Uri.parse(
        '${services.baseUrl}/inventory-shrinkages/$shrinkageId',
      );

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final data = json['data'];
        print('Shrinkage detail fetched: ${data['id']}');
        return data as Map<String, dynamic>;
      } else {
        print('Error fetching shrinkage detail: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in getShrinkageDetail: $e');
      return null;
    }
  }

  // Get shrinkage report
  Future<Map<String, dynamic>> getShrinkageReport({
    required int outletId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final headers = await services.getAuthHeaders();
      final url = Uri.parse(
        '${services.baseUrl}/inventory-shrinkages/report/summary?outlet_id=$outletId&start_date=${startDate.toString().split(' ')[0]}&end_date=${endDate.toString().split(' ')[0]}',
      );

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return json['data'] ?? {};
      } else {
        print('Error fetching shrinkage report: ${response.statusCode}');
        return {};
      }
    } catch (e) {
      print('Error in getShrinkageReport: $e');
      return {};
    }
  }

  // Delete shrinkage record
  Future<bool> deleteShrinkage(int shrinkageId) async {
    try {
      final headers = await services.getAuthHeaders();
      final url = Uri.parse(
        '${services.baseUrl}/inventory-shrinkages/$shrinkageId',
      );

      final response = await http.delete(url, headers: headers);

      if (response.statusCode == 200) {
        print('Shrinkage deleted successfully');
        return true;
      } else {
        print('Error deleting shrinkage: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error in deleteShrinkage: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> duplicateProduct(int productId) async {
    final url = Uri.parse("${services.baseUrl}/products/$productId/duplicate");

    final response = await http.post(
      url,
      headers: await services.getAuthHeaders(),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Gagal duplikat produk");
    }
  }

  // Gunakan helper sederhana ini atau tulis langsung:
  double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
