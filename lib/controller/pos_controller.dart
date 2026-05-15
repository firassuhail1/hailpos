import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/CashierSession.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/models/OrderType.dart';
import 'package:pos/models/OutletTaxSettings.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductInventory.dart';
import 'package:pos/models/ProductInventoryBatch.dart';
import 'package:pos/models/ProductPricingTier.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:pos/services/outlet_tax_setting_services.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/database/local_database.dart' as db;
import 'package:pos/controller/promotion_controller.dart';
import 'package:pos/database/local_database_extensions.dart';

class PosController with ChangeNotifier {
  // Services
  final ProductServices _productServices = ProductServices();
  final MainServices _mainServices = MainServices();
  final CashierSessionServices _arusKasServices = CashierSessionServices();

  // ⭐ Database instance — gunakan singleton localDb agar tidak ada multiple instances
  final db.AppDatabase _database = db.localDb;

  PromotionController? _promotionController;

  void setPromotionController(PromotionController controller) {
    _promotionController = controller;
  }

  // ==================== STATE VARIABLES ====================
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  bool _isCalculatingPrice = false;
  bool get isCalculatingPrice => _isCalculatingPrice;

  bool _isDering = true;
  bool get isDering => _isDering;

  bool _isShiftOn = false;
  bool get isShiftOn => _isShiftOn;

  String _inventoryMethod = "";
  String get inventoryMethod => _inventoryMethod;

  double _taxPercentage = 0;
  double get taxPercentage => _taxPercentage;

  List<Product> _products = [];
  List<Product> get products => _products;

  List<Product> _filteredProducts = [];
  List<Product> get filteredProducts => _filteredProducts;

  List<CartItems> _cartItems = [];
  List<CartItems> get cartItems => _cartItems;

  CashierSession? _cashierSession;
  CashierSession? get cashierSession => _cashierSession;

  double _cartLevelPromoDiscount = 0.0;
  double? get cartLevelPromoDiscount => _cartLevelPromoDiscount;

  OutletTaxSettings? _defaultOutletTax;
  OutletTaxSettings? get defaultOutletTax => _defaultOutletTax;

  // ⭐ NEW: Flag untuk tracking data source
  bool _isUsingCachedData = false;
  bool get isUsingCachedData => _isUsingCachedData;

  Map<String, Map<String, dynamic>> _cachedPromoResults = {};

  // Computed properties tetap sama
  double get subTotal {
    return _cartItems.fold<double>(
      0.0,
      (sum, item) => sum + item.getBasePrice() * item.quantity,
    );
  }

  double get totalItemPromo {
    return _cartItems.fold<double>(
      0.0,
      (sum, item) => sum + (item.promoDiscountAmount ?? 0),
    );
  }

  double get totalTaxAmount {
    return _cartItems.fold(0, (sum, item) => sum + item.taxAmount);
  }

  double get totalServiceAmount {
    return _cartItems.fold(0, (sum, item) => sum + item.serviceAmount);
  }

  double get totalSubtotal {
    return _cartItems.fold(0, (sum, item) => sum + (item.totalHarga ?? 0));
  }

  double get grandTotal {
    double extraCharges = 0;
    for (var item in _cartItems) {
      extraCharges += item.serviceAmount;
      if (item.taxType == 'exclusive') {
        extraCharges += item.taxAmount;
      }
    }

    double result = (totalSubtotal - _cartLevelPromoDiscount) + extraCharges;
    return result < 0 ? 0 : result;
  }

  String? _message;
  String? get message => _message;

  String? _messageType;
  String? get messageType => _messageType;

  bool _isSuccess = false;
  bool get isSuccess => _isSuccess;

  bool _needShowStartDialog = false;
  bool get needShowStartDialog => _needShowStartDialog;

  bool _startDialogShown = true;
  bool get startDialogShown => _startDialogShown;

  bool _shouldClosePage = false;
  bool get shouldClosePage => _shouldClosePage;

  Product? _selectedProductForVariant;
  Product? get selectedProductForVariant => _selectedProductForVariant;

  OrderType _orderType = OrderType.dineIn;
  double _packagingFee = 0;

  OrderType get orderType => _orderType;
  double get packagingFee => _packagingFee;

  int? _selectedTableId;
  String? _selectedTableNumber;

  int? get selectedTableId => _selectedTableId;
  String? get selectedTableNumber => _selectedTableNumber;

  String _customerName = 'Guest Customer';
  String? _customerId; // null = guest

  String get customerName => _customerName;
  String? get customerId => _customerId;

  // ==================== ⭐ OPTIMIZED INITIALIZATION ====================

  /// ✅ STRATEGI OPTIMASI:
  /// 1. Load cache DULU (instant UI)
  /// 2. Jalankan semua fetch PARALLEL
  /// 3. Update UI secara incremental
  /// 4. Promo di-load LAZY (hanya saat dibutuhkan)
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      // ✅ PHASE 1: INSTANT - Load cached data immediately
      await _loadCachedProducts();

      // ✅ PHASE 2: PARALLEL - Fetch semua data sekaligus (NON-BLOCKING)
      await Future.wait([
        _fetchProductsWithCache(),
        checkAndStartCashierSession(),
        fetchTax(),
        _loadInventoryMethod(),
      ]);

      // ⚡ Status dering bisa diload synchronous (data lokal)
      getStatusDeringScan();

      // ✅ PHASE 3: LAZY - Promo hanya di-load saat user scroll/interact
      // Tidak di-load saat init untuk mempercepat startup
      _schedulePromotionLoad();
    } catch (e) {
      debugPrint("❌ Error during initialization: $e");
      _setError("Gagal memuat data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ⚡ INSTANT: Load produk dari cache SQLite
  Future<void> _loadCachedProducts() async {
    try {
      final outlet = await MainServices().getOutlet();
      final localProds = await _database.getAllProducts();
      if (localProds.isEmpty) return;

      final localInvs = await _database.getAllInventories();
      final localVariants = await _database.getAllVariants();
      final localCategories = await _database.getAllCategories();
      final localBatches = await _database.getAllBatches();

      _products =
          localProds.map((p) {
            final myCatData = localCategories.firstWhereOrNull(
              (c) => c.id == p.categoryId,
            );

            final myCategory =
                myCatData != null
                    ? Category(id: myCatData.id, name: myCatData.nameCategory)
                    : null;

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

            final myVariants =
                localVariants.where((v) => v.productId == p.id).map((v) {
                  final matchingInventories =
                      myInvs.where((inv) => inv.variantId == v.id).toList();
                  final primaryInventory =
                      matchingInventories.isNotEmpty
                          ? matchingInventories.first
                          : null;

                  return ProductVariant(
                    id: v.id,
                    productId: v.productId,
                    sku: v.sku,
                    variantName: v.variantName,
                    isActive: v.isActive,
                    hasTieredPricing: v.hasTieredPricing,
                    inventory: primaryInventory!,
                    inventories: matchingInventories,
                    minStockAlert: v.minStockAlert?.toDouble(),
                    createdAt: v.createdAt ?? DateTime.now(),
                    updatedAt: v.updatedAt ?? DateTime.now(),
                  );
                }).toList();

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
                        outlet: outlet!,
                      ),
                    )
                    .toList();

            return Product(
              id: p.id,
              kodeProduct: p.kodeProduct,
              namaProduct: p.namaProduct,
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
              bundleItems: null, // tidak disimpan di Drift kasir
              inventories: myInvs,
              inventory: myInvs.isNotEmpty ? myInvs.first : null,
              inventoryBatch: myBatches,
              category: myCategory,
              variants: myVariants,
              pricingTiers: null, // tidak disimpan di Drift
              attributeIds: null,
              attributes: null,
              isTaxable: p.isTaxable,
              taxSetting: null, // load terpisah via fetchTax()
              createdAt: p.createdAt,
              updatedAt: p.updatedAt,
            );
          }).toList();

      _filteredProducts = _products;
      _isUsingCachedData = true;
      notifyListeners();
    } catch (e) {
      debugPrint("⚠️ Load cached products failed: $e");
    }
  }

  /// 🔄 BACKGROUND: Fetch produk dari API + update cache
  Future<void> _fetchProductsWithCache() async {
    try {
      final freshProducts = await _productServices.fetchProducts("for-kasir");

      // Update state
      _products = freshProducts;
      _filteredProducts = freshProducts;
      _isUsingCachedData = false;

      debugPrint("✅ Fetched ${freshProducts.length} fresh products from API");

      // ⚡ Update cache di background (non-blocking)
      _updateCacheInBackground(freshProducts);

      notifyListeners();
    } catch (e) {
      debugPrint("⚠️ API fetch failed: $e");
      // Jika fetch gagal tapi ada cache, tetap bisa jalan
      if (_products.isEmpty) {
        print('gagal memuat produk : $e');
        _setError("Gagal memuat produk");
      } else {
        // Ada cache, kasih warning ringan saja
        // _setWarning("Menggunakan data offline. Koneksi internet bermasalah.");
      }
    }
  }

  /// 🔄 BACKGROUND: Update cache tanpa blocking UI
  Future<void> _updateCacheInBackground(List<Product> products) async {
    try {
      final outlet = await MainServices().getOutlet();

      List<db.Product> productsForDrift = [];
      List<db.CategoryLocalData> categoriesForDrift = [];
      List<db.ProductVariantLocalData> variantsForDrift = [];
      List<db.ProductInventoryLocalData> invsForDrift = [];
      List<db.ProductInventoryBatchesLocalData> batchesForDrift = [];

      final categoryIds = <int>{};

      for (var p in products) {
        productsForDrift.add(
          db.Product(
            id: p.id,
            isSynced: true,
            kodeProduct: p.kodeProduct,
            namaProduct: p.namaProduct,
            productType: p.productType,
            image: p.image,
            defaultSellingPrice: p.defaultSellingPrice,
            bundleServiceFee: p.bundleServiceFee,
            bundleStockOverride: false,
            bundleStockLimit: null,
            unitOfMeasure: p.unitOfMeasure,
            itemsPerUnit: p.itemsPerUnit ?? 1.0,
            keterangan: p.keterangan,
            costingMethod: p.costingMethod ?? 'avg',
            categoryId: p.categoryId ?? 0,
            isActive: p.isActive,
            isStockTracked: p.isStockTracked,
            hasVariants: p.hasVariant,
            hasTieredPricing: p.hasTieredPricing,
            isTaxable: p.isTaxable,
            createdAt: p.createdAt,
            updatedAt: p.updatedAt,
          ),
        );

        // Kategori
        if (p.category != null && p.categoryId != null) {
          if (!categoryIds.contains(p.categoryId)) {
            categoryIds.add(p.categoryId!);
            categoriesForDrift.add(
              db.CategoryLocalData(
                id: p.categoryId!,
                nameCategory: p.category?.name,
                taxSettingId: null,
              ),
            );
          }
        }

        // Variants
        if (p.variants != null) {
          for (var v in p.variants!) {
            variantsForDrift.add(
              db.ProductVariantLocalData(
                id: v.id!,
                productId: v.productId,
                sku: v.sku,
                variantName: v.variantName,
                isActive: v.isActive,
                hasTieredPricing: v.hasTieredPricing,
                minStockAlert: v.minStockAlert,
                image: v.image,
                createdAt: v.createdAt,
                updatedAt: v.updatedAt,
              ),
            );
          }
        }

        // Inventories
        for (var inv in p.inventories) {
          invsForDrift.add(
            db.ProductInventoryLocalData(
              id: inv.id,
              productId: inv.productId,
              productVariantId: inv.variantId,
              outletId: inv.outletId,
              currentStock: inv.currentStock.toInt(),
              minStockAlert: inv.minStockAlert.toInt(),
              reservedForBundle: inv.reservedForBundle,
              sellingPrice: inv.sellingPrice,
              costPrice: inv.costPrice,
              itemsPerUnit: inv.itemsPerUnit,
              isAvailableInOutlet: inv.isAvailableInOutlet,
              createdAt: inv.createdAt,
              updatedAt: inv.updatedAt,
            ),
          );
        }

        // Batches
        for (var b in p.inventoryBatch) {
          batchesForDrift.add(
            db.ProductInventoryBatchesLocalData(
              id: b.id,
              productId: b.productId,
              productVariantId: b.variantId,
              outletId: b.outletId,
              entryDatetime: b.entryDatetime,
              sourceType: b.sourceType,
              sourceId: b.sourceId,
              sellingPrice: b.sellingPrice,
              quantityIn: b.quantityIn,
              quantityRemaining: b.quantityRemaining,
              unitCost: b.unitCost,
              notes: b.notes,
              createdAt: b.createdAt,
              updatedAt: b.updatedAt,
            ),
          );
        }
      }

      // Upsert semua — tidak ada delete, aman untuk offline-first
      await _database.upsertProducts(productsForDrift);
      await _database.upsertCategories(categoriesForDrift);
      await _database.upsertProductVariants(variantsForDrift);
      await _database.upsertProductInventories(invsForDrift);
      await _database.upsertProductInventoryBatches(batchesForDrift);

      debugPrint("✅ Cache updated with ${products.length} products");
    } catch (e) {
      debugPrint("⚠️ Cache update failed: $e");
    }
  }

  /// ⚡ Separate inventory method loading
  Future<void> _loadInventoryMethod() async {
    try {
      _inventoryMethod = await _mainServices.getInventoryMethod() ?? "";
    } catch (e) {
      debugPrint("⚠️ Inventory method load failed: $e");
    }
  }

  /// ⏰ LAZY: Schedule promo loading setelah UI stable
  void _schedulePromotionLoad() {
    if (_promotionController == null) return;

    // Tunggu 500ms setelah UI render
    Future.delayed(const Duration(milliseconds: 500), () {
      _promotionController!.fetchActivePromotions();
      debugPrint("✅ Promotions loaded lazily");
    });
  }

  /// ♻️ REFRESH: Manual refresh dengan optimasi
  Future<void> refreshData() async {
    try {
      // Tampilkan indikator loading ringan
      _isProcessing = true;
      notifyListeners();

      await Future.wait([
        _fetchProductsWithCache(),
        fetchTax(),
        checkAndStartCashierSession(),
      ]);

      // Refresh promo jika sudah pernah di-load
      if (_promotionController != null) {
        await _promotionController!.fetchActivePromotions();
      }
    } catch (e) {
      _setError("Gagal refresh: $e");
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // ==================== EXISTING METHODS (tetap sama) ====================

  OutletTaxSettings? getEffectiveTax(Product product) {
    if (!product.isTaxable) return null;
    if (product.taxSetting != null) return product.taxSetting;
    if (product.category?.taxSetting != null)
      return product.category!.taxSetting;
    return _defaultOutletTax;
  }

  void updateItemCalculation(CartItems item) {
    final taxSetting = getEffectiveTax(item.product);
    double pureSubtotal = item.getPrice() * item.quantity;

    item.subtotal = pureSubtotal;
    item.taxSettingId = taxSetting?.id;
    item.taxType = taxSetting?.taxType ?? 'exclusive';

    if (taxSetting != null) {
      double taxPercent =
          double.tryParse(taxSetting.taxPercentage.toString()) ?? 0;
      double servicePercent =
          double.tryParse(taxSetting.serviceChargePercentage.toString()) ?? 0;

      item.serviceAmount = pureSubtotal * (servicePercent / 100);
      double baseForTax = pureSubtotal + item.serviceAmount;

      if (item.taxType == 'exclusive') {
        item.taxAmount = baseForTax * (taxPercent / 100);
      } else {
        double dppAsli = baseForTax / (1 + (taxPercent / 100));
        item.taxAmount = baseForTax - dppAsli;
      }
    } else {
      item.taxAmount = 0;
      item.serviceAmount = 0;
    }
  }

  Future<void> fetchTax() async {
    try {
      final outlet = await MainServices().getOutlet();
      if (outlet == null) return;

      final result = await TaxSettingsService().getDefaultTaxSettings(
        outlet.id,
      );

      if (result != null) {
        // Pastikan OutletTaxSettings.fromJson bisa menangani error internal
        _defaultOutletTax = OutletTaxSettings.fromJson(result);
        _taxPercentage = _defaultOutletTax?.taxPercentage ?? 0;
      } else {
        // JIKA KOSONG: Reset semua ke nol/null tanpa melempar error
        _defaultOutletTax = null;
        _taxPercentage = 0;
      }
    } catch (e) {
      // Reset ke default jika terjadi error tak terduga
      _defaultOutletTax = null;
      _taxPercentage = 0;
      debugPrint("⚠️ Tax fetch failed: $e");
    }
    notifyListeners();
  }

  Future<void> getStatusDeringScan() async {
    try {
      String? tenant = await storage.read(key: '_tenant');
      if (tenant != null) {
        Map<String, dynamic> tenantData = jsonDecode(tenant);
        _isDering = tenantData["dering_scan"] == 1;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("⚠️ Dering scan status failed: $e");
    }
  }

  Future<void> checkAndStartCashierSession() async {
    try {
      _cashierSession = await _arusKasServices.getCashierSession();

      if (_cashierSession != null && _cashierSession?.status == 'open') {
        _isShiftOn = true;
        _needShowStartDialog = false;
        _startDialogShown = false;
      } else {
        _isShiftOn = false;
        _needShowStartDialog = true;
      }
    } catch (e) {
      _isShiftOn = false;
      _needShowStartDialog = true;
      debugPrint("⚠️ Cashier session check failed: $e");
    }

    notifyListeners();
  }

  // ⭐ OPTIMIZED: Debounced promotion application
  // ⭐ OPTIMIZED: Debounced promotion application
  DateTime? _lastPromoUpdate;
  // Tambahkan di level class
  int _promoVersion = 0;
  Future<void> applyPromotionsAfterCartUpdate() async {
    if (_cartItems.isEmpty) return;
    if (_promotionController == null) return;

    // ✅ Layer 1: Apply cache dulu agar UI langsung update
    _applyCachedPromoResults();
    notifyListeners();

    // ✅ Layer 2: Debounce sebelum hit server
    final now = DateTime.now();
    _lastPromoUpdate = now;

    await Future.delayed(const Duration(milliseconds: 300));

    if (_lastPromoUpdate != now) return;

    // ✅ Layer 3: Version token untuk cancel response lama
    _promoVersion++;
    final currentVersion = _promoVersion;

    _cartLevelPromoDiscount = 0.0;

    try {
      final cartItemsForApi =
          _cartItems.map((item) {
            if (item.isManual) {
              return {
                'product_id': null,
                'is_manual': true,
                'product_name': item.manualName,
                'quantity': item.quantity,
                'base_price': item.subtotal,
                'selling_price': item.subtotal,
                'cost_price': item.manualCostPrice ?? 0,
              };
            }

            return {
              'product_id': item.product.id,
              'variant_id': item.variant?.id,
              'product_name': item.product.namaProduct,
              'variant_name': item.variant?.variantName,
              'sku': item.variant?.sku ?? item.product.kodeProduct,
              'quantity': item.quantity,
              'base_price': item.getBasePrice(),
              'selling_price': item.getEffectivePrice(),
              'cost_price': item.product.inventory?.costPrice ?? 0,
              'unit_of_measure': item.product.unitOfMeasure,
              'has_tier_discount': item.appliedTier != null,
              'tier_min_quantity': item.appliedTier?.minQuantity,
              'tier_price': item.appliedTier?.price,
              'discount_amount':
                  item.appliedTier != null
                      ? (item.getBasePrice() - item.getEffectivePrice()) *
                          item.quantity
                      : 0,
            };
          }).toList();

      final result = await _promotionController!.applyPromotionsToCart(
        cartItems: cartItemsForApi,
        customerId: null,
      );

      if (currentVersion != _promoVersion) {
        debugPrint(
          '🗑️ Discard promo result version $currentVersion, current: $_promoVersion',
        );
        return;
      }

      if (result != null) {
        if (result.items.isNotEmpty) {
          for (var i = 0; i < _cartItems.length; i++) {
            final cartItem = _cartItems[i];
            if (cartItem.isManual) continue;

            final resultItem = result.items.firstWhere(
              (item) =>
                  item['product_id'] == cartItem.product.id &&
                  (cartItem.variant == null ||
                      item['variant_id'] == cartItem.variant?.id),
              orElse: () => <String, dynamic>{},
            );

            if (resultItem.isNotEmpty) {
              // ✅ Update cache dengan quantity saat ini
              final cacheEntry = Map<String, dynamic>.from(resultItem);
              cacheEntry['quantity'] = cartItem.quantity;
              _cachedPromoResults[_getCacheKey(cartItem)] = cacheEntry;

              cartItem.promoDiscountAmount = _toDouble(
                resultItem['promo_discount_amount'],
              );
              cartItem.promotionId = resultItem['promotion_id'];
              cartItem.appliedPromotion = resultItem['applied_promotion'];
              cartItem.totalHarga = _toDouble(resultItem['final_price']);
            }
          }
        }

        _cartLevelPromoDiscount = result.cartDiscount;
        if (_cartLevelPromoDiscount < 0) {
          _cartLevelPromoDiscount = 0.0;
        }
      }

      notifyListeners();
    } catch (e) {
      debugPrint("❌ Promotion apply error: $e");
    }
  }

  // ==================== REST OF THE CODE (unchanged) ====================
  // [Semua method lainnya tetap sama seperti kode asli...]

  Future<void> startCashier(String? startingCashAmount) async {
    notifyListeners();

    try {
      final result = await _arusKasServices.startCashier(
        startingCashAmount ?? "0",
      );
      if (result['success']) {
        _isShiftOn = true;
        _setSuccess(result['message'] ?? "Berhasil membuka kasir");
      } else {
        _setError(result['message'] ?? "Gagal membuka kasir");
      }
    } catch (e) {
      _setError("Terjadi kesalahan: $e");
    } finally {
      notifyListeners();
    }
  }

  Future<void> closeCashier(
    String? endingCashAmount,
    BuildContext context,
  ) async {
    if (endingCashAmount == null || endingCashAmount.isEmpty) {
      _setError("Uang tutup kasir harus diisi dulu");
      return;
    }

    notifyListeners();

    try {
      final sessionToClose = await _checkCashierSession();
      if (sessionToClose == null) {
        notifyListeners();
        return;
      }

      final result = await _arusKasServices.closeCashier(
        endingCashAmount,
        sessionToClose,
      );

      if (result['success']) {
        _isShiftOn = false;
        _cashierSession = null;
        // await _arusKasServices.deleteCashierSession();

        _setSuccess(result['message'] ?? 'Berhasil melakukan tutup kasir.');

        if (result['data'] != null) {
          final data = result['data'];
          double? cashDifference;

          if (data is Map) {
            cashDifference = double.tryParse(
              data['cash_difference']?.toString() ?? '0',
            );
          } else if (data is db.CashierSessionLocalData) {
            cashDifference = data.cashDifference;
          }

          if (cashDifference != null && cashDifference != 0) {
            debugPrint('Selisih Kas: Rp ${formatter(cashDifference)}');
          }
        }
      } else {
        _setSuccess(result['message'] ?? 'Gagal melakukan tutup kasir.');
      }
    } catch (e) {
      _setError("Terjadi kesalahan: $e");
    } finally {
      notifyListeners();
    }
  }

  Future<void> cashMovement(
    String? amount,
    String? description,
    String type, {
    File? imageFile,
    String? category,
  }) async {
    if (amount == null || amount.isEmpty) {
      _setError("Nominal harus diisi dahulu.");
      return;
    }

    if (description == null || description.isEmpty) {
      _setError("Deskripsi harus diisi dahulu");
      return;
    }

    _isProcessing = true;
    notifyListeners();

    try {
      final cek = await _checkCashierSession();
      if (cek == null) return;

      final result = await _arusKasServices.cashMovement(
        amount,
        description,
        type,
        imageFile: imageFile,
        category: category,
      );

      if (result["success"]) {
        _setSuccess(
          "Berhasil ${type == 'in' ? 'memasukkan' : 'mengeluarkan'} uang",
        );
      } else {
        _setError(result['message'] ?? "Gagal melakukan transaksi");
      }
    } catch (e) {
      _setError("Terjadi kesalahan: $e");
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<CashierSession?> _checkCashierSession() async {
    final currentSession = await _arusKasServices.getCashierSession();

    if (currentSession == null || currentSession.status == "closed") {
      _setError(
        "Tidak ada sesi kasir aktif. Silahkan buka kasir terlebih dahulu.",
      );
      return null;
    }

    return currentSession;
  }

  void triggerStartDialogFromSwitch() {
    if (!_isShiftOn) {
      _needShowStartDialog = true;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> _calculatePriceWithTier({
    required int productId,
    required double quantity,
    int? variantId,
  }) async {
    try {
      _isCalculatingPrice = true;
      notifyListeners();

      // Menambahkan timeout 3 detik
      final result = await _productServices
          .calculatePrice(
            productId: productId,
            quantity: quantity,
            variantId: variantId,
          )
          .timeout(
            const Duration(seconds: 3),
            onTimeout: () {
              // Logika ketika waktu habis
              debugPrint("Perhitungan harga timeout (lebih dari 3 detik)");
              throw TimeoutException(
                "Koneksi terlalu lambat, silakan coba lagi.",
              );
            },
          );

      return result;
    } catch (e) {
      debugPrint("Error calculating price: $e");
      return null;
    } finally {
      _isCalculatingPrice = false;
      notifyListeners();
    }
  }

  Future<void> recalculateCartPrices() async {
    for (var cartItem in _cartItems) {
      await _updateCartItemPrice(cartItem);
    }
    notifyListeners();
  }

  Future<void> _updateCartItemPrice(CartItems cartItem) async {
    _isCalculatingPrice = true;
    notifyListeners();

    try {
      final int productId = cartItem.product.id;
      final int? variantId = cartItem.variant?.id;

      if (cartItem.variant != null) {
        // Variant logic
      }

      if (cartItem.variant == null &&
          cartItem.product.hasTieredPricing != true) {
        _isCalculatingPrice = false;
        notifyListeners();
        return;
      }

      final priceData = await _calculatePriceWithTier(
        productId: productId,
        quantity: cartItem.quantity,
        variantId: variantId,
      );

      if (priceData != null) {
        cartItem.subtotal = _toDouble(priceData['real_price']);
        cartItem.totalHarga = _toDouble(priceData['subtotal']);

        if (priceData['applied_tier'] != null) {
          final tierData = priceData['applied_tier'];

          cartItem.appliedTier = ProductPricingTier(
            id: _toInt(tierData['id']),
            productId: productId,
            productVariantId: variantId,
            minQuantity: _toInt(tierData['min_quantity']),
            price: _toDouble(tierData['price']),
          );
        } else {
          cartItem.appliedTier = null;
        }
      }
    } catch (e) {
      debugPrint('Error updating cart item price: $e');
    } finally {
      _isCalculatingPrice = false;
      notifyListeners();
    }
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  void handleProductTap(Product product) {
    if (!_isShiftOn) {
      _setError("Silakan buka kasir terlebih dahulu");
      return;
    }

    if (product.hasVariant) {
      _selectedProductForVariant = product;
      debugPrint('✅ Product with variant selected: ${product.namaProduct}');
      notifyListeners();
    } else {
      addToCart(product, variant: null);
    }
  }

  void clearSelectedProductForVariant() {
    _selectedProductForVariant = null;
    debugPrint('🔄 Cleared selected product for variant');
  }

  void addToCart(Product product, {ProductVariant? variant}) async {
    final activeOutletId = _cashierSession?.outletId ?? 1;

    if (product.hasVariants()) {
      if (variant == null) {
        _setError("Silakan pilih variant terlebih dahulu");
        return;
      }

      final isStockTracked = product.isStockTracked;

      if (isStockTracked) {
        final variantStock = variant.inventory.availableStock;
        if (variantStock < 1) {
          _setWarning("Stok variant habis");
          return;
        }
      }

      final existingItem = _cartItems.firstWhereOrNull(
        (item) =>
            item.product.id == product.id &&
            item.variant?.id == variant.id &&
            item.outletId == activeOutletId,
      );

      if (existingItem != null) {
        if (isStockTracked) {
          final variantStock = variant.inventory.availableStock;
          if (existingItem.quantity + 1 > variantStock) {
            _setWarning(
              "Stok tidak mencukupi. Stok tersedia: ${variantStock.toStringAsFixed(0)}",
            );
            return;
          }
        }

        existingItem.quantity++;

        if (variant.hasTieredPricing == true) {
          await _updateCartItemPrice(existingItem);
        } else {
          existingItem.totalHarga =
              variant.inventory.sellingPrice * existingItem.quantity;
        }

        updateItemCalculation(existingItem);
      } else {
        final newItem = CartItems(
          product: product,
          variant: variant,
          outletId: activeOutletId,
          quantity: 1,
          subtotal: variant.inventory.sellingPrice,
          totalHarga: variant.inventory.sellingPrice,
          isPlusMinusInvisible: true,
          inventory: variant.inventory,
        );

        _cartItems.add(newItem);
        updateItemCalculation(newItem);

        if (variant.hasTieredPricing == true) {
          await _updateCartItemPrice(newItem);
          updateItemCalculation(newItem);
        }
      }
    } else {
      final inventory = product.inventory;

      if (inventory == null) {
        _setError("Produk tidak tersedia di outlet ini");
        return;
      }

      final isStockTracked = product.isStockTracked;

      if (isStockTracked) {
        if (inventory.availableStock < 1) {
          _setWarning("Stok produk kosong");
          return;
        }
      }

      final existingItem = _cartItems.firstWhereOrNull(
        (item) =>
            item.product.id == product.id &&
            item.variant == null &&
            item.outletId == activeOutletId,
      );

      if (existingItem != null) {
        if (isStockTracked) {
          if (existingItem.quantity + 1 > inventory.availableStock) {
            _setWarning(
              "Stok tidak mencukupi. Stok tersedia: ${inventory.availableStock.toStringAsFixed(0)}",
            );
            return;
          }
        }

        existingItem.quantity++;

        if (product.hasTieredPricing == true) {
          await _updateCartItemPrice(existingItem);
        } else {
          existingItem.totalHarga =
              inventory.sellingPrice * existingItem.quantity;
        }

        updateItemCalculation(existingItem);
      } else {
        final newItem = CartItems(
          product: product,
          variant: null,
          outletId: activeOutletId,
          quantity: 1,
          subtotal: inventory.sellingPrice,
          totalHarga: inventory.sellingPrice,
          isPlusMinusInvisible: true,
          inventory: inventory,
        );

        _cartItems.add(newItem);
        updateItemCalculation(newItem);

        if (product.hasTieredPricing == true) {
          await _updateCartItemPrice(newItem);
          updateItemCalculation(newItem);
        }
      }
    }

    // ✅ Update UI lokal dulu (instant)
    notifyListeners();

    // ✅ Background: apply promo dengan debounce + version token
    applyPromotionsAfterCartUpdate();
  }

  Future<void> addToCartWithQuantity(
    Product product, {
    ProductVariant? variant,
    int quantity = 1,
  }) async {
    final activeOutletId = _cashierSession?.outletId ?? 1;

    if (product.hasVariants()) {
      if (variant == null) {
        _setError("Silakan pilih variant terlebih dahulu");
        return;
      }

      final isStockTracked = product.isStockTracked;

      if (isStockTracked) {
        final variantStock = variant.inventory.availableStock;
        if (variantStock < quantity) {
          _setWarning(
            "Stok tidak mencukupi. Stok tersedia: ${variantStock.toStringAsFixed(0)}, diminta: $quantity",
          );
          return;
        }
      }

      final existingItem = _cartItems.firstWhereOrNull(
        (item) =>
            item.product.id == product.id &&
            item.variant?.id == variant.id &&
            item.outletId == activeOutletId,
      );

      if (existingItem != null) {
        final newQuantity = existingItem.quantity + quantity;

        if (isStockTracked) {
          final variantStock = variant.inventory.availableStock;
          if (newQuantity > variantStock) {
            _setWarning(
              "Stok tidak mencukupi. Stok tersedia: ${variantStock.toStringAsFixed(0)}",
            );
            return;
          }
        }

        existingItem.quantity = newQuantity;

        if (variant.hasTieredPricing == true) {
          await _updateCartItemPrice(existingItem);
        } else {
          existingItem.totalHarga =
              variant.inventory.sellingPrice * existingItem.quantity;
        }

        updateItemCalculation(existingItem);
      } else {
        final newItem = CartItems(
          product: product,
          variant: variant,
          outletId: activeOutletId,
          quantity: quantity.toDouble(),
          subtotal: variant.inventory.sellingPrice * quantity,
          totalHarga: variant.inventory.sellingPrice * quantity,
          isPlusMinusInvisible: true,
          inventory: variant.inventory,
        );

        _cartItems.add(newItem);
        updateItemCalculation(newItem);

        if (variant.hasTieredPricing == true) {
          await _updateCartItemPrice(newItem);
          updateItemCalculation(newItem);
        }
      }
    } else {
      final inventory = product.inventory;

      if (inventory == null) {
        _setError("Produk tidak tersedia di outlet ini");
        return;
      }

      final isStockTracked = product.isStockTracked;

      if (isStockTracked) {
        if (inventory.availableStock < quantity) {
          _setWarning(
            "Stok tidak mencukupi. Stok tersedia: ${inventory.availableStock.toStringAsFixed(0)}",
          );
          return;
        }
      }

      final existingItem = _cartItems.firstWhereOrNull(
        (item) =>
            item.product.id == product.id &&
            item.variant == null &&
            item.outletId == activeOutletId,
      );

      if (existingItem != null) {
        final newQuantity = existingItem.quantity + quantity;

        if (isStockTracked) {
          if (newQuantity > inventory.availableStock) {
            _setWarning(
              "Stok tidak mencukupi. Stok tersedia: ${inventory.availableStock.toStringAsFixed(0)}",
            );
            return;
          }
        }

        existingItem.quantity = newQuantity;

        if (product.hasTieredPricing == true) {
          await _updateCartItemPrice(existingItem);
        } else {
          existingItem.totalHarga =
              inventory.sellingPrice * existingItem.quantity;
        }

        updateItemCalculation(existingItem);
      } else {
        final newItem = CartItems(
          product: product,
          variant: null,
          outletId: activeOutletId,
          quantity: quantity.toDouble(),
          subtotal: inventory.sellingPrice * quantity,
          totalHarga: inventory.sellingPrice * quantity,
          isPlusMinusInvisible: true,
          inventory: inventory,
        );

        _cartItems.add(newItem);
        updateItemCalculation(newItem);

        if (product.hasTieredPricing == true) {
          await _updateCartItemPrice(newItem);
          updateItemCalculation(newItem);
        }
      }
    }

    // ✅ Update UI lokal dulu (instant)
    notifyListeners();

    // ✅ Background: apply promo dengan debounce + version token
    applyPromotionsAfterCartUpdate();
  }

  CartPromotionResult? getCartPromotionResult() {
    return _promotionController?.cartPromotionResult;
  }

  List<FreeItem> getFreeItems() {
    final result = getCartPromotionResult();
    return result?.freeItems ?? [];
  }

  bool hasFreeItems() {
    return getFreeItems().isNotEmpty;
  }

  double getTotalPromoDiscount() {
    final itemPromoDiscount = _cartItems.fold(
      0.0,
      (total, item) => total + (item.promoDiscountAmount ?? 0),
    );

    final freeItemsDiscount = getFreeItems().fold(
      0.0,
      (total, item) => total + item.discountAmount,
    );

    return itemPromoDiscount + freeItemsDiscount;
  }

  double getGrandTotal() {
    return _cartItems.fold(0, (total, item) => total + (item.totalHarga ?? 0));
  }

  String _getCacheKey(CartItems item) {
    return '${item.product.id}_${item.variant?.id ?? 'null'}';
  }

  void _applyCachedPromoResults() {
    for (var cartItem in _cartItems) {
      if (cartItem.isManual) continue;

      final cached = _cachedPromoResults[_getCacheKey(cartItem)];
      if (cached != null) {
        final cachedQty = _toDouble(cached['quantity']);
        final promoDiscountPerUnit =
            cachedQty > 0
                ? _toDouble(cached['promo_discount_amount']) / cachedQty
                : 0.0;

        cartItem.promoDiscountAmount = promoDiscountPerUnit * cartItem.quantity;
        cartItem.promotionId = cached['promotion_id'];
        cartItem.appliedPromotion = cached['applied_promotion'];
        cartItem.totalHarga =
            (cartItem.getEffectivePrice() - promoDiscountPerUnit) *
            cartItem.quantity;
      }
    }
  }

  void incrementCartItem(CartItems cartItem) async {
    final product = cartItem.product;
    final isStockTracked = product.isStockTracked;

    double currentStock = 0;
    if (cartItem.isManual) {
      currentStock = 999999;
    } else if (cartItem.variant != null) {
      currentStock = cartItem.variant!.inventory.currentStock;
    } else {
      currentStock = cartItem.inventory?.currentStock ?? 0;
    }

    if (!cartItem.isManual && isStockTracked) {
      if (cartItem.quantity + 1 > currentStock) {
        _setWarning(
          "Stok tidak mencukupi. Stok tersedia: ${currentStock.toStringAsFixed(0)}",
        );
        return;
      }
    }

    cartItem.quantity++;

    // ✅ Update harga lokal DULU (instant, tanpa tunggu server)
    if (cartItem.isManual) {
      cartItem.totalHarga =
          cartItem.product.defaultSellingPrice * cartItem.quantity;
    } else {
      cartItem.totalHarga = cartItem.getEffectivePrice() * cartItem.quantity;
    }

    updateItemCalculation(cartItem);

    // ✅ Update UI langsung
    notifyListeners();

    // ✅ Update tiered pricing jika perlu (background)
    if (!cartItem.isManual && product.hasTieredPricing == true) {
      await _updateCartItemPrice(cartItem);
      updateItemCalculation(cartItem);
      notifyListeners();
    }

    // ✅ Apply promo background (debounce + version token)
    applyPromotionsAfterCartUpdate();
  }

  void decrementCartItem(CartItems cartItem) async {
    if (cartItem.quantity > 1) {
      cartItem.quantity--;
    } else {
      _cartItems.remove(cartItem);
      // ✅ Hapus cache item yang dihapus
      _cachedPromoResults.remove(_getCacheKey(cartItem));
    }

    if (_cartItems.isEmpty) {
      _cartLevelPromoDiscount = 0.0;
      notifyListeners();
      return;
    }

    // ✅ Update harga lokal DULU (instant, tanpa tunggu server)
    for (var item in _cartItems) {
      if (item.isManual) {
        item.totalHarga = item.product.defaultSellingPrice * item.quantity;
      } else {
        item.totalHarga = item.getEffectivePrice() * item.quantity;
      }
      updateItemCalculation(item);
    }

    // ✅ Update UI langsung
    notifyListeners();

    // ✅ Update tiered pricing jika perlu (background)
    if (cartItem.quantity > 0 &&
        !cartItem.isManual &&
        cartItem.product.hasTieredPricing == true) {
      await _updateCartItemPrice(cartItem);
      updateItemCalculation(cartItem);
      notifyListeners();
    }

    // ✅ Apply promo background (debounce + version token)
    applyPromotionsAfterCartUpdate();
  }

  void updateCartItemQuantity(CartItems cartItem, double newQuantity) async {
    if (newQuantity < 1) {
      _cartItems.remove(cartItem);
      notifyListeners();
      return;
    }

    final product = cartItem.product;
    final isStockTracked = product.isStockTracked;

    double currentStock;
    double price;

    if (cartItem.variant != null) {
      currentStock = cartItem.variant!.inventory.currentStock;
      price = cartItem.variant!.inventory.sellingPrice;
    } else {
      currentStock = cartItem.inventory?.currentStock ?? 0;
      price = cartItem.inventory?.sellingPrice ?? 0;
    }

    if (isStockTracked) {
      if (newQuantity > currentStock) {
        _setWarning(
          "Jumlah melebihi stok tersedia: ${currentStock.toStringAsFixed(0)}",
        );
        return;
      }
    }

    cartItem.quantity = newQuantity;

    if (cartItem.variant == null && product.hasTieredPricing == true) {
      await _updateCartItemPrice(cartItem);
    } else {
      cartItem.totalHarga = price * newQuantity;
    }

    notifyListeners();
  }

  void toggleCartItemVisibility(CartItems cartItem) {
    cartItem.isPlusMinusInvisible = !cartItem.isPlusMinusInvisible;
    notifyListeners();
  }

  void clearCart() {
    _cartItems.clear();
    _promoVersion = 0;
    _cachedPromoResults.clear();
    _cartLevelPromoDiscount =
        0.0; // ini saya tambahkan sendiri, bukan suruhan ai
    _lastPromoUpdate = null; // ini saya tambahkan sendiri, bukan suruhan ai
    notifyListeners();
  }

  double getSubtotal() {
    return _cartItems.fold(
      0.0,
      (total, item) => total + ((item.getBasePrice()) * (item.quantity)),
    );
  }

  double getTotalHarga() {
    return _cartItems.fold(0, (total, item) => total + (item.totalHarga ?? 0));
  }

  bool hasActivePromotion(int productId, {int? variantId}) {
    if (_promotionController == null) return false;

    final promos = _promotionController!.getProductPromotions(
      productId,
      variantId: variantId,
    );

    return promos.isNotEmpty;
  }

  void filterProducts(String query) {
    if (query.isEmpty) {
      _filteredProducts = _products;
    } else {
      _filteredProducts =
          _products.where((product) {
            if (product.namaProduct.toLowerCase().contains(
              query.toLowerCase(),
            )) {
              return true;
            }

            if (product.kodeProduct == query) {
              return true;
            }

            if (product.hasVariants()) {
              final matchedVariant =
                  product.variants?.any(
                    (variant) =>
                        variant.sku.toLowerCase().contains(
                          query.toLowerCase(),
                        ) ||
                        variant.variantName.toLowerCase().contains(
                          query.toLowerCase(),
                        ),
                  ) ??
                  false;

              if (matchedVariant) return true;
            }

            return false;
          }).toList();
    }
    notifyListeners();
  }

  void updateFilteredProducts(List<Product> products) {
    _filteredProducts = products;
    notifyListeners();
  }

  List<dynamic> getRelevantBatches(Product product) {
    if (product.isStockTracked == false) {
      return [];
    }

    if (product.inventoryBatch.isEmpty) {
      return [];
    }

    final relevantBatches =
        product.inventoryBatch
            .where(
              (element) =>
                  element.productId == product.id &&
                  element.outletId == (_cashierSession?.outletId ?? 1) &&
                  element.quantityRemaining > 0,
            )
            .toList();

    if (_inventoryMethod == "fifo") {
      relevantBatches.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (_inventoryMethod == "lifo") {
      relevantBatches.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    }

    return relevantBatches;
  }

  void sortBatchesByMethod(Product product) {
    if (product.isStockTracked == false) {
      return;
    }

    if (product.inventoryBatch.isEmpty) {
      return;
    }

    final relevantBatches = getRelevantBatches(product);

    if (relevantBatches.isNotEmpty && product.inventory != null) {
      product.inventory!.sellingPrice = relevantBatches.first.sellingPrice;
    }
  }

  void addManualItem({
    required String name,
    required double price,
    required double costPrice,
    required double qty,
  }) {
    final activeOutletId = _cashierSession?.outletId ?? 1;

    final manualProduct = Product(
      id: 0,
      namaProduct: name,
      kodeProduct: 'MANUAL',
      isStockTracked: false,
      defaultSellingPrice: price,
      hasTieredPricing: false,
      hasVariant: false,
      inventories: [],
      inventoryBatch: [],
      isActive: true,
      productType: 'single',
      unitOfMeasure: 'pcs',
      isTaxable: true,
    );

    final newItem = CartItems(
      product: manualProduct,
      outletId: activeOutletId,
      quantity: qty,
      subtotal: price * qty,
      totalHarga: price * qty,
      isManual: true,
      manualCostPrice: costPrice,
      isPlusMinusInvisible: true,
      manualName: name,
    );

    _cartItems.add(newItem);
    notifyListeners();
  }

  void setCustomer({required String name, String? id}) {
    _customerName = name;
    _customerId = id;
    notifyListeners();
  }

  void clearCustomer() {
    _customerName = 'Guest Customer';
    _customerId = null;
    notifyListeners();
  }

  void setTable(int id, String number) {
    _selectedTableId = id;
    _selectedTableNumber = number;
    notifyListeners();
  }

  void clearTable() {
    _selectedTableId = null;
    _selectedTableNumber = null;
    notifyListeners();
  }

  void setOrderType(OrderType type) {
    if (_orderType == type) return;
    _orderType = type;
    notifyListeners();
  }

  void resetAfterTransaction() {
    _cartItems.clear();
    _message = null;
    _isSuccess = false;
    _messageType = null;
    _selectedProductForVariant = null;
    notifyListeners();
  }

  void _setSuccess(String msg) {
    _isSuccess = true;
    _message = msg;
    _messageType = 'success';
    notifyListeners();
  }

  void _setError(String msg) {
    _isSuccess = false;
    _message = msg;
    _messageType = 'error';
    notifyListeners();
  }

  void _setWarning(String msg) {
    _isSuccess = false;
    _message = msg;
    _messageType = 'warning';
    notifyListeners();
  }

  void reset() {
    _message = null;
    _isSuccess = false;
    _messageType = null;
    notifyListeners();
  }

  void resetClosePageFlag() {
    _shouldClosePage = false;
    notifyListeners();
  }

  void resetStartDialogFlag() {
    _needShowStartDialog = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }
}
