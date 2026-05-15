import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:pos/database/local_database.dart' as db;

part 'local_database.g.dart';

// ========== PRODUCTS TABLE ==========
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('is_synced')
  BoolColumn get isSynced => boolean().withDefault(const Constant(true))(); // Default true karena produk biasanya datang dari server

  @JsonKey('kode_product')
  TextColumn get kodeProduct => text().nullable().unique()();
  @JsonKey('nama_product')
  TextColumn get namaProduct => text()();
  @JsonKey('product_type')
  TextColumn get productType => text().withDefault(const Constant('single'))();
  TextColumn get image => text().nullable()();
  @JsonKey('default_selling_price')
  RealColumn get defaultSellingPrice =>
      real().nullable().withDefault(const Constant(0))();

  @JsonKey('bundle_service_fee')
  RealColumn get bundleServiceFee =>
      real().nullable().withDefault(const Constant(0))();
  @JsonKey('bundle_stock_override')
  BoolColumn get bundleStockOverride =>
      boolean().withDefault(const Constant(false))();
  @JsonKey('bundle_stock_limit')
  IntColumn get bundleStockLimit => integer().nullable()();

  @JsonKey('unit_of_measure')
  TextColumn get unitOfMeasure => text().withDefault(const Constant('pcs'))();
  @JsonKey('items_per_unit')
  RealColumn get itemsPerUnit => real().withDefault(const Constant(1))();
  TextColumn get keterangan => text().nullable()();
  @JsonKey('costing_method')
  TextColumn get costingMethod =>
      text().withDefault(const Constant('weighted_average'))();

  @JsonKey('category_id')
  IntColumn get categoryId => integer().withDefault(const Constant(1))();
  @JsonKey('is_active')
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  @JsonKey('is_stock_tracked')
  BoolColumn get isStockTracked =>
      boolean().withDefault(const Constant(true))();
  @JsonKey('has_variants')
  BoolColumn get hasVariants => boolean().withDefault(const Constant(true))();
  @JsonKey('has_tiered_pricing')
  BoolColumn get hasTieredPricing =>
      boolean().withDefault(const Constant(false))();

  @JsonKey('is_taxable') // Tambahkan kolom ini ke tabel
  BoolColumn get isTaxable => boolean().withDefault(const Constant(true))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime().nullable()();
  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class ProductWithAllRelations {
  final Product product; // Ini class yang di-generate Drift dari tabel Products
  final CategoryLocalData? category;
  final List<ProductVariantLocalData> variants;
  final List<ProductAttributeLocalData> attributes;
  final List<ProductBundleItemLocalData>? bundleItems;

  ProductWithAllRelations({
    required this.product,
    this.category,
    this.variants = const [],
    this.attributes = const [],
    this.bundleItems,
  });
}

class VariantWithInventory {
  final ProductVariantLocal variant;
  final ProductInventoryLocalData? inventory;
  final List<ProductInventoryLocalData>? inventories;

  VariantWithInventory({
    required this.variant,
    this.inventory,
    this.inventories,
  });
}

class CategoryLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('name_category')
  TextColumn get nameCategory => text().nullable()(); // Default true karena produk biasanya datang dari server
  @JsonKey('tax_setting_id')
  IntColumn get taxSettingId => integer().nullable()();
}

// ========== PRODUCT INVENTORIES TABLE ==========
class ProductInventoryLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('product_id')
  IntColumn get productId => integer().nullable()();
  @JsonKey('product_variant_id')
  IntColumn get productVariantId => integer().nullable()();
  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();

  @JsonKey('current_stock')
  IntColumn get currentStock => integer().withDefault(const Constant(0))();
  @JsonKey('min_stock_alert')
  IntColumn get minStockAlert => integer().withDefault(const Constant(3))();
  @JsonKey('reserved_for_bundle')
  RealColumn get reservedForBundle => real().withDefault(const Constant(0))();

  @JsonKey('selling_price')
  RealColumn get sellingPrice => real().withDefault(const Constant(0))();
  @JsonKey('cost_price')
  RealColumn get costPrice => real().withDefault(const Constant(0))();
  @JsonKey('items_per_unit')
  RealColumn get itemsPerUnit => real().withDefault(const Constant(1))();

  @JsonKey('is_available_in_outlet')
  BoolColumn get isAvailableInOutlet =>
      boolean().withDefault(const Constant(true))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime().nullable()();
  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

// ========== PRODUCT INVENTORY BATCHES TABLE ==========
class ProductInventoryBatchesLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('product_id')
  IntColumn get productId => integer().nullable()();
  @JsonKey('product_variant_id')
  IntColumn get productVariantId => integer().nullable()();
  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();

  @JsonKey('entry_datetime')
  DateTimeColumn get entryDatetime => dateTime()();
  @JsonKey('source_type')
  TextColumn get sourceType => text()(); // 'production', 'purchase', 'transfer_in', 'initial_stock'
  @JsonKey('source_id')
  IntColumn get sourceId => integer().nullable()();

  @JsonKey('selling_price')
  RealColumn get sellingPrice => real().withDefault(const Constant(0))();
  @JsonKey('quantity_in')
  RealColumn get quantityIn => real().withDefault(const Constant(0))();
  @JsonKey('quantity_remaining')
  RealColumn get quantityRemaining => real().withDefault(const Constant(0))();
  @JsonKey('unit_cost')
  RealColumn get unitCost => real().withDefault(const Constant(0))();

  TextColumn get notes => text().nullable()();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime().nullable()();
  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class ProductVariantLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('product_id')
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();

  @JsonKey('sku')
  TextColumn get sku => text().unique()(); // Menjaga integritas agar tidak ada SKU duplikat

  @JsonKey('variant_name')
  TextColumn get variantName => text()();

  @JsonKey('min_stock_alert')
  RealColumn get minStockAlert =>
      real().nullable().withDefault(const Constant(0))();

  TextColumn get image => text().nullable()();

  @JsonKey('is_active')
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @JsonKey('has_tiered_pricing')
  BoolColumn get hasTieredPricing =>
      boolean().withDefault(const Constant(false))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime().nullable()();

  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class ProductAttributeLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()(); // Contoh: "color"

  @JsonKey('display_name')
  TextColumn get displayName => text()(); // Contoh: "Pilih Warna"

  @JsonKey('sort_order')
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @JsonKey('is_active')
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  // ✅ simpan values sebagai JSON string
  @JsonKey('values_json')
  TextColumn get valuesJson => text().withDefault(const Constant('[]'))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime().nullable()();

  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

class ProductBundleItemLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('bundle_product_id')
  // Letakkan di sini, sebelum "IntColumn get..."
  @ReferenceName('bundleProductRefs')
  IntColumn get bundleProductId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();

  @JsonKey('item_product_id')
  // Dan di sini untuk membedakannya
  @ReferenceName('itemProductRefs')
  IntColumn get itemProductId =>
      integer().nullable().references(Products, #id)();

  @JsonKey('item_variant_id')
  IntColumn get itemVariantId =>
      integer().nullable().references(ProductVariantLocal, #id)();

  RealColumn get quantity => real().withDefault(const Constant(1))();

  TextColumn get notes => text().nullable()();
}

// ================== PAYMENT METHOD =====================
class PaymentMethods extends Table {
  IntColumn get id => integer()();
  TextColumn get type =>
      text()(); // qris_static, qris_dynamic, bank_transfer, cash, open_nota, credit
  TextColumn get name => text()();
  TextColumn get qr_image => text().nullable()();
  TextColumn get bank_name => text().nullable()();
  TextColumn get account_number => text().nullable()();
  TextColumn get account_name => text().nullable()();
  BoolColumn get is_active => boolean().withDefault(const Constant(true))();
  IntColumn get sort_order => integer().withDefault(const Constant(0))();
  DateTimeColumn get created_at => dateTime().nullable()();
  DateTimeColumn get updated_at => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ================== CASHIER SESSION ====================
class CashierSessionLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  // serverId digunakan untuk menyimpan ID asli dari MySQL setelah sinkronisasi.
  // Jika masih null, berarti sesi ini baru dibuat di HP dan belum ada di server.
  @JsonKey('server_id')
  IntColumn get serverId => integer().nullable()();

  @JsonKey('local_id')
  TextColumn get localId => text().nullable()();

  @JsonKey('user_id')
  IntColumn get userId => integer()();
  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();

  @JsonKey('shift_start_time')
  DateTimeColumn get shiftStartTime => dateTime()();
  @JsonKey('shift_end_time')
  DateTimeColumn get shiftEndTime => dateTime().nullable()();

  @JsonKey('starting_cash_amount')
  RealColumn get startingCashAmount => real()();
  @JsonKey('ending_cash_amount')
  RealColumn get endingCashAmount => real().nullable()();

  // Field untuk ringkasan penjualan (diupdate setiap ada transaksi offline)
  @JsonKey('total_sales_cash')
  RealColumn get totalSalesCash => real().withDefault(const Constant(0.0))();
  @JsonKey('total_refund_cash')
  RealColumn get totalRefundCash => real().withDefault(const Constant(0.0))();

  @JsonKey('total_sales_e_wallet')
  RealColumn get totalSalesEWallet => real().withDefault(const Constant(0.0))();
  @JsonKey('total_refund_e_wallet')
  RealColumn get totalRefundEWallet =>
      real().withDefault(const Constant(0.0))();

  @JsonKey('total_sales_bank_transfer')
  RealColumn get totalSalesBankTransfer =>
      real().withDefault(const Constant(0.0))();
  @JsonKey('total_refund_bank_transfer')
  RealColumn get totalRefundBankTransfer =>
      real().withDefault(const Constant(0.0))();

  @JsonKey('total_sales_qris')
  RealColumn get totalSalesQris => real().withDefault(const Constant(0.0))();
  @JsonKey('total_refund_qris')
  RealColumn get totalRefundQris => real().withDefault(const Constant(0.0))();

  @JsonKey('total_cash_in')
  RealColumn get totalCashIn => real().withDefault(const Constant(0.0))();
  @JsonKey('total_cash_out')
  RealColumn get totalCashOut => real().withDefault(const Constant(0.0))();

  TextColumn get notes => text().nullable()();
  @JsonKey('cash_difference')
  RealColumn get cashDifference => real().nullable()();

  @JsonKey('device_name')
  TextColumn get deviceName => text().nullable()();

  // Status: 'open', 'closed', 'abandoned', 'pending_approval'
  TextColumn get status => text().withDefault(const Constant('open'))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime()();
  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime()();

  // Flag untuk membantu proses sinkronisasi background
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
}

class CashMovementsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('server_id')
  IntColumn get serverId => integer().nullable()(); // ID dari MySQL setelah sync

  @JsonKey('local_id')
  TextColumn get localId => text()(); // UUID unik dari HP

  @JsonKey('cashier_session_id') // ID session di server
  IntColumn get cashierSessionId => integer().nullable()();

  @JsonKey(
    'cashier_session_local_id',
  ) // Relasi ke localId di CashierSessionLocal
  TextColumn get cashierSessionLocalId => text().nullable()();

  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();

  @JsonKey('user_id')
  IntColumn get userId => integer()();

  TextColumn get category =>
      text().withDefault(
        const Constant('other'),
      )(); // expense, owner_withdrawal, etc
  TextColumn get type => text()(); // in, out

  RealColumn get amount => real()();
  TextColumn get description => text()();

  @JsonKey('receipt_image')
  TextColumn get receiptImage => text().nullable()(); // URL dari server

  @JsonKey('local_image_path')
  TextColumn get localImagePath => text().nullable()(); // Path file di HP

  @JsonKey('is_synced')
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime()();
}

// ================== TAX TABLE ====================================
class OutletTaxSettingsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();
  @JsonKey('tax_name')
  TextColumn get taxName => text().withDefault(const Constant('PPN'))();
  @JsonKey('tax_percentage')
  RealColumn get taxPercentage => real().withDefault(const Constant(0.0))();

  @JsonKey('tax_type')
  // Kita simpan enum sebagai Text (inclusive / exclusive)
  TextColumn get taxType => text().withDefault(const Constant('exclusive'))();

  @JsonKey('service_charge_percentage')
  RealColumn get serviceChargePercentage =>
      real().withDefault(const Constant(0.0))();
  @JsonKey('is_active')
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime().nullable()();
  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime().nullable()();
}

// ================== TRANSACTION TABLE ==================
class TransactionsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('transaction_code')
  TextColumn get transactionCode => text().unique()();

  // Relasi & Kaitan User
  @JsonKey('user_id')
  IntColumn get userId => integer().nullable()();
  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();
  @JsonKey('cashier_session_id')
  IntColumn get cashierSessionId => integer()();

  @JsonKey('cashier_session_local_id')
  TextColumn get cashierSessionLocalId => text().nullable()();

  // Detail Pelanggan & Meja (Penting untuk Resto/Cafe)
  @JsonKey('customer_name')
  TextColumn get customerName => text().nullable()();
  @JsonKey('table_number')
  TextColumn get tableNumber => text().nullable()();

  // Tracking Open Nota (Opsional tapi baik untuk sinkronisasi status)
  @JsonKey('opened_by_user_id')
  IntColumn get openedByUserId => integer().nullable()();
  @JsonKey('opened_at')
  DateTimeColumn get openedAt => dateTime().nullable()();

  // Detail Order & Financials
  @JsonKey('order_type')
  TextColumn get orderType => text()(); // dine_in, take_away
  @JsonKey('subtotal')
  RealColumn get subtotal => real().withDefault(const Constant(0.0))();
  @JsonKey('discount')
  RealColumn get discount => real().withDefault(const Constant(0.0))();

  // Pajak & Service (Lengkap)
  @JsonKey('tax_amount')
  RealColumn get taxAmount => real().withDefault(const Constant(0.0))();
  @JsonKey('service_charge_amount')
  RealColumn get serviceChargeAmount =>
      real().withDefault(const Constant(0.0))();
  @JsonKey('total_amount')
  RealColumn get totalAmount => real()();

  // Profitability (Untuk Laporan Laba Kotor Offline)
  @JsonKey('total_cost')
  RealColumn get totalCost => real().withDefault(const Constant(0.0))();
  @JsonKey('gross_profit')
  RealColumn get grossProfit => real().withDefault(const Constant(0.0))();

  // Info Pembayaran
  @JsonKey('payment_method')
  TextColumn get paymentMethod => text()();
  @JsonKey('bank')
  TextColumn get bank => text().nullable()();
  @JsonKey('ewallet_type')
  TextColumn get ewalletType => text().nullable()();
  @JsonKey('amount_paid')
  RealColumn get amountPaid => real()();
  @JsonKey('change_amount')
  RealColumn get changeAmount => real().withDefault(const Constant(0.0))();

  // Status & Notes
  @JsonKey('status')
  TextColumn get status => text().withDefault(const Constant('completed'))();
  TextColumn get notes => text().nullable()();

  // Simpan JSON Mentah Items (Untuk mempermudah re-print struk offline)
  @JsonKey('items_json')
  TextColumn get itemsJson => text()();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime()();
  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime()();
}

class TransactionItemsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  @JsonKey('transaction_code')
  TextColumn get transactionCode => text()(); // Foreign Key ke TransactionsLocal

  @JsonKey('product_id')
  IntColumn get productId => integer().nullable()();
  @JsonKey('product_variant_id')
  IntColumn get productVariantId => integer().nullable()();

  @JsonKey('product_name')
  TextColumn get productName => text()();
  @JsonKey('variant_name')
  TextColumn get variantName => text().nullable()();

  // Pricing & Tax Snapshot
  @JsonKey('base_price')
  RealColumn get basePrice => real()();
  @JsonKey('selling_price')
  RealColumn get sellingPrice => real()();
  @JsonKey('cost_price')
  RealColumn get costPrice => real().withDefault(const Constant(0.0))();
  @JsonKey('quantity')
  RealColumn get quantity => real()();

  @JsonKey('tax_amount')
  RealColumn get taxAmount => real().withDefault(const Constant(0.0))();
  @JsonKey('service_charge_amount')
  RealColumn get serviceChargeAmount =>
      real().withDefault(const Constant(0.0))();

  @JsonKey('subtotal')
  RealColumn get subtotal => real()();
  @JsonKey('total_amount')
  RealColumn get totalAmount => real().nullable()();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime()();
}

class RefundsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  // ID dari server (nullable karena bisa dibuat offline dulu)
  @JsonKey('server_id')
  IntColumn get serverId => integer().nullable()();

  // Kode unik refund: RFD-YYYYMMDD-XXXXX
  @JsonKey('refund_code')
  TextColumn get refundCode => text().unique()();

  // Relasi ke transaksi — pakai transactionCode (string) sebagai FK lokal
  // karena TransactionsLocal menggunakan transactionCode bukan integer id
  @JsonKey('transaction_code')
  TextColumn get transactionCode => text()();

  // Server IDs untuk sinkronisasi
  @JsonKey('transaction_id')
  IntColumn get transactionId => integer().nullable()();

  @JsonKey('outlet_id')
  IntColumn get outletId => integer()();

  @JsonKey('cashier_session_id')
  IntColumn get cashierSessionId => integer().nullable()();

  @JsonKey('cashier_session_local_id')
  TextColumn get cashierSessionLocalId => text().nullable()();

  // User tracking
  @JsonKey('requested_by_user_id')
  IntColumn get requestedByUserId => integer().nullable()();

  @JsonKey('approved_by_user_id')
  IntColumn get approvedByUserId => integer().nullable()();

  // Refund type: full | partial
  @JsonKey('refund_type')
  TextColumn get refundType => text()();

  // Finansial — sesuai server schema
  @JsonKey('subtotal_refund')
  RealColumn get subtotalRefund => real().withDefault(const Constant(0.0))();

  @JsonKey('tax_refund')
  RealColumn get taxRefund => real().withDefault(const Constant(0.0))();

  @JsonKey('service_charge_refund')
  RealColumn get serviceChargeRefund =>
      real().withDefault(const Constant(0.0))();

  @JsonKey('total_refund_amount')
  RealColumn get totalRefundAmount => real().withDefault(const Constant(0.0))();

  // Metode pembayaran original
  // cash | bank_transfer | e_wallet | qris_static | qris_dynamic | credit
  @JsonKey('original_payment_method')
  TextColumn get originalPaymentMethod => text()();

  // Metode pengembalian uang
  // cash | qris_static | qris_dynamic | bank_transfer | e_wallet
  @JsonKey('refund_payment_method')
  TextColumn get refundPaymentMethod =>
      text().withDefault(const Constant('cash'))();

  // Settings
  @JsonKey('restock_inventory')
  BoolColumn get restockInventory =>
      boolean().withDefault(const Constant(false))();

  @JsonKey('reason')
  TextColumn get reason => text().nullable()();

  // Status: pending | approved | rejected | completed
  @JsonKey('status')
  TextColumn get status => text().withDefault(const Constant('pending'))();

  @JsonKey('rejection_reason')
  TextColumn get rejectionReason => text().nullable()();

  @JsonKey('approved_at')
  DateTimeColumn get approvedAt => dateTime().nullable()();

  @JsonKey('completed_at')
  DateTimeColumn get completedAt => dateTime().nullable()();

  // Flag sinkronisasi (tidak ada di server, hanya untuk lokal)
  @JsonKey('is_synced')
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();

  @JsonKey('synced_at')
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime()();

  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime()();
}

class RefundItemsLocal extends Table {
  IntColumn get id => integer().autoIncrement()();

  // ID dari server
  @JsonKey('server_id')
  IntColumn get serverId => integer().nullable()();

  // FK ke RefundsLocal.id (PK lokal)
  @JsonKey('refund_local_id')
  IntColumn get refundLocalId => integer()();

  // FK ke server refunds.id (untuk sinkronisasi)
  @JsonKey('refund_id')
  IntColumn get refundId => integer().nullable()();

  // FK ke TransactionItemsLocal
  // Pakai transaction_code + product info sebagai FK lokal
  // karena transaction_item_id bisa null sebelum sync
  @JsonKey('transaction_code')
  TextColumn get transactionCode => text()();

  @JsonKey('transaction_item_id')
  IntColumn get transactionItemId => integer().nullable()();

  // Product references (nullable — server set null on delete)
  @JsonKey('product_id')
  IntColumn get productId => integer().nullable()();

  @JsonKey('product_variant_id')
  IntColumn get productVariantId => integer().nullable()();

  // Snapshot produk — sesuai server schema
  @JsonKey('product_name')
  TextColumn get productName => text()();

  @JsonKey('variant_name')
  TextColumn get variantName => text().nullable()();

  // Quantity
  @JsonKey('refund_quantity')
  RealColumn get refundQuantity => real()();

  @JsonKey('original_quantity')
  RealColumn get originalQuantity => real()();

  // Harga
  @JsonKey('price_per_unit')
  RealColumn get pricePerUnit => real()();

  @JsonKey('cost_price_per_unit')
  RealColumn get costPricePerUnit => real()();

  // subtotal = refund_quantity * price_per_unit
  @JsonKey('subtotal')
  RealColumn get subtotal => real()();

  // batch_returned disimpan sebagai JSON string (Drift tidak support json native)
  @JsonKey('batch_returned')
  TextColumn get batchReturned => text().nullable()();

  @JsonKey('created_at')
  DateTimeColumn get createdAt => dateTime()();

  @JsonKey('updated_at')
  DateTimeColumn get updatedAt => dateTime()();
}

class PendingRequest extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get url => text()();
  TextColumn get body => text()();
  TextColumn get category =>
      text()(); // Contoh: 'OPEN_SHIFT', 'CASH_MOVE', 'TRANSACTION'
  DateTimeColumn get createdAt => dateTime()();
}

class SettingsTransaction extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get lastQueueNumber => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastQueueDate => dateTime().nullable()();
}

// ========== OUTLETS TABLE ==========
class OutletsLocal extends Table {
  IntColumn get id => integer()();
  @JsonKey('outlet_name')
  TextColumn get name => text()();
  @JsonKey('outlet_code')
  TextColumn get outletCode => text().nullable()();
  @JsonKey('location_type')
  TextColumn get locationType => text().withDefault(const Constant('outlet'))();
  TextColumn get image => text().nullable()(); // URL original
  BlobColumn get logoBytes =>
      blob().nullable()(); // Kolom penyimpan bytes gambar

  @override
  Set<Column> get primaryKey => {id};
}

// class Outlets extends Table {
//   IntColumn get id => integer().autoIncrement()();

//   TextColumn get outletName => text()();
//   TextColumn get outletCode => text()();
//   TextColumn get slug => text()();

//   TextColumn get locationType => text().withDefault(const Constant('outlet'))();

//   // Detail Lokasi Terstruktur
//   TextColumn get province => text().nullable()();
//   TextColumn get city => text().nullable()();
//   TextColumn get district => text().nullable()();
//   TextColumn get village => text().nullable()();
//   TextColumn get streetAddress => text().nullable()();
//   TextColumn get postalCode => text().nullable()();

//   TextColumn get email => text().nullable()();
//   TextColumn get noHp => text().nullable()();
//   BoolColumn get statusActive => boolean().withDefault(const Constant(true))();
//   BoolColumn get pembulatanHarga =>
//       boolean().withDefault(const Constant(true))();
//   BoolColumn get deringScan => boolean().withDefault(const Constant(true))();
//   TextColumn get imageOutlet => text().nullable()();
//   BlobColumn get logoBytes =>
//       blob().nullable()(); // Kolom penyimpan bytes gambar
//   TextColumn get note1Struk => text().nullable()();
//   TextColumn get note2Struk => text().nullable()();
//   TextColumn get note3Struk => text().nullable()();

//   TextColumn get latitude => text().nullable()();
//   TextColumn get longitude => text().nullable()();
//   RealColumn get radiusMeters => real().nullable()();

//   // ========== PAYROLL SETTINGS ==========
//   // Overtime Settings
//   BoolColumn get overtimeEnabled =>
//       boolean().withDefault(const Constant(false))();
//   RealColumn get overtimeWeekdayMultiplier =>
//       real().withDefault(const Constant(1.5))();
//   RealColumn get overtimeWeekendMultiplier =>
//       real().withDefault(const Constant(2.0))();
//   RealColumn get overtimeHolidayMultiplier =>
//       real().withDefault(const Constant(3.0))();
//   IntColumn get overtimeStartAfterMinutes =>
//       integer().withDefault(const Constant(480))();

//   // Deduction Settings
//   BoolColumn get lateDeductionEnabled =>
//       boolean().withDefault(const Constant(true))();
//   RealColumn get lateDeductionPerMinute =>
//       real().withDefault(const Constant(0))();
//   RealColumn get absenceDeductionPerDay =>
//       real().withDefault(const Constant(0))();

//   // BPJS Settings
//   BoolColumn get bpjsKesehatanEnabled =>
//       boolean().withDefault(const Constant(true))();
//   RealColumn get bpjsKesehatanPercentage =>
//       real().withDefault(const Constant(1.0))();
//   BoolColumn get bpjsKetenagakerjaanEnabled =>
//       boolean().withDefault(const Constant(true))();
//   RealColumn get bpjsKetenagakerjaanPercentage =>
//       real().withDefault(const Constant(2.0))();

//   // Tax Settings
//   BoolColumn get pph21Enabled => boolean().withDefault(const Constant(true))();

//   // Receivables Settings
//   BoolColumn get enableCustomerCredit =>
//       boolean().withDefault(const Constant(true))();

//   // Late Fee Settings
//   BoolColumn get enableLateFee =>
//       boolean().withDefault(const Constant(false))();
//   RealColumn get lateFeePercentage => real().withDefault(const Constant(0))();
//   TextColumn get lateFeeType => text().withDefault(const Constant('daily'))();

//   // Minimum DP Settings
//   BoolColumn get requireMinimumDp =>
//       boolean().withDefault(const Constant(false))();
//   RealColumn get minimumDpPercentage => real().nullable()();
//   RealColumn get minimumDpAmount => real().nullable()();
//   TextColumn get minimumDpType =>
//       text().withDefault(const Constant('percentage'))();

//   // Default Due Date
//   IntColumn get defaultCreditDays => integer().withDefault(const Constant(7))();

//   DateTimeColumn get createdAt => dateTime().nullable()();
//   DateTimeColumn get updatedAt => dateTime().nullable()();
// }

// ========== DATABASE CLASS ==========
@DriftDatabase(
  tables: [
    Products,
    ProductInventoryLocal,
    ProductInventoryBatchesLocal,
    CategoryLocal,
    ProductVariantLocal,
    ProductAttributeLocal,
    ProductBundleItemLocal,
    PaymentMethods,
    PendingRequest,
    SettingsTransaction,
    OutletsLocal,
    CashierSessionLocal,
    CashMovementsLocal,
    TransactionsLocal,
    RefundsLocal,
    RefundItemsLocal,
    TransactionItemsLocal,
    OutletTaxSettingsLocal,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async => await m.createAll(),
      onUpgrade: (m, from, to) async {
        // CARA MALAS TAPI EFEKTIF SAAT DEV:
        // Hapus semua tabel dan buat ulang dari nol
        for (final table in allTables) {
          await m.deleteTable(table.actualTableName);
        }
        await m.createAll();
      },
    );
  }

  // ========== PRODUCTS QUERIES ==========
  Future<void> upsertProducts(List<Product> list) async {
    await batch((batch) {
      // mode insertOrReplace artinya: jika ID sudah ada, dia UPDATE. Jika belum, dia INSERT.
      batch.insertAll(products, list, mode: InsertMode.insertOrReplace);
    });
  }

  Future<void> upsertCategories(List<CategoryLocalData> list) async {
    await batch((batch) {
      // mode insertOrReplace artinya: jika ID sudah ada, dia UPDATE. Jika belum, dia INSERT.
      batch.insertAll(categoryLocal, list, mode: InsertMode.insertOrReplace);
    });
  }

  Future<void> upsertAttributes(List<ProductAttributeLocalData> list) async {
    await batch((batch) {
      batch.insertAll(
        productAttributeLocal,
        list,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  Future<List<ProductWithAllRelations>> getAllProductsWithDetails() async {
    // 1. Ambil data produk dan kategorinya (Simple Join)
    final query = select(products).join([
      leftOuterJoin(
        categoryLocal,
        categoryLocal.id.equalsExp(products.categoryId),
      ),
    ]);

    final rows = await query.get();

    // 2. Map hasilnya ke dalam list model kita
    return Future.wait(
      rows.map((row) async {
        final product = row.readTable(products);
        final category = row.readTableOrNull(categoryLocal);

        // 3. Ambil data Many-to-One secara terpisah berdasarkan productId
        final variants =
            await (select(productVariantLocal)
              ..where((t) => t.productId.equals(product.id))).get();

        final bundleItems =
            await (select(productBundleItemLocal)
              ..where((t) => t.bundleProductId.equals(product.id))).get();

        // 4. Return class pembungkus Anda
        return ProductWithAllRelations(
          product: product,
          category: category,
          variants: variants,
          bundleItems: bundleItems,
          // attributes bisa diambil dengan cara serupa melalui tabel pivot
          attributes: [],
        );
      }),
    );
  }

  Future<List<Product>> getAllProducts() {
    return (select(products)..orderBy([
      (p) => OrderingTerm(expression: p.namaProduct, mode: OrderingMode.asc),
    ])).get();
  }

  Future<List<CategoryLocalData>> getAllCategories() =>
      select(categoryLocal).get();

  Future<List<ProductAttributeLocalData>> getAllAttributes() =>
      select(productAttributeLocal).get();

  Future<Product?> getProductById(int id) =>
      (select(products)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<ProductInventoryLocalData?> getInventoryForOutlet(int? outletId) {
    // Jika outletId null, kita langsung kembalikan null atau handle default outlet
    if (outletId == null) {
      return Future.value(null);
    }

    return (select(productInventoryLocal)..where(
      (inv) =>
          inv.outletId.equals(outletId) & inv.isAvailableInOutlet.equals(true),
    )).getSingleOrNull();
  }

  Future<List<ProductVariantLocalData>> getAllVariants() =>
      select(productVariantLocal).get();

  Future<void> upsertProductVariants(
    List<ProductVariantLocalData> variants,
  ) async {
    await batch((batch) {
      batch.insertAll(
        productVariantLocal,
        variants,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  // ========== PRODUCT INVENTORIES QUERIES ==========
  Future<void> upsertProductInventories(
    List<ProductInventoryLocalData> inventories,
  ) async {
    await batch((batch) {
      batch.insertAll(
        productInventoryLocal,
        inventories,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  // Future<List<ProductInventory>> getInventoriesByOutlet(int outletId) =>
  //     (select(productInventories)
  //       ..where((i) => i.outletId.equals(outletId))).get();

  // ========== PRODUCT INVENTORY BATCHES QUERIES ==========
  // 1. Tambahkan fungsi Upsert untuk Batch
  Future<void> upsertProductInventoryBatches(
    List<ProductInventoryBatchesLocalData> batches,
  ) async {
    await batch((batch) {
      batch.insertAll(
        productInventoryBatchesLocal,
        batches,
        mode: InsertMode.insertOrReplace,
      );
    });
  }

  // Tambahkan getter untuk mempermudah akses di Service
  Future<List<ProductInventoryLocalData>> getAllInventories() =>
      select(productInventoryLocal).get();
  Future<List<ProductInventoryBatchesLocalData>> getAllBatches() =>
      select(productInventoryBatchesLocal).get();

  // QUEUE OPERATIONS
  Future<List<PendingRequestData>> getPendingRequests() =>
      (select(pendingRequest)..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.asc),
      ])).get();

  Future deletePendingTransaction(int id) =>
      (delete(pendingRequest)..where((t) => t.id.equals(id))).go();

  Future<int> getNextQueueNumber() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day); // Ambil tanggal saja

    // 1. Ambil setting terakhir
    var setting = await select(settingsTransaction).getSingleOrNull();

    if (setting == null) {
      // Jika pertama kali app diinstall
      await into(settingsTransaction).insert(
        SettingsTransactionCompanion.insert(
          lastQueueNumber: Value(1),
          lastQueueDate: Value(today),
        ),
      );
      return 1;
    }

    int nextNumber;
    if (setting.lastQueueDate != null &&
        setting.lastQueueDate!.isBefore(today)) {
      // 2. Jika sudah ganti hari, reset ke 1
      nextNumber = 1;
    } else {
      // 3. Jika hari yang sama, lanjut nomor berikutnya
      nextNumber = setting.lastQueueNumber + 1;
    }

    // 4. Update database agar nomor ini tersimpan sebagai 'terakhir digunakan'
    await update(settingsTransaction).write(
      SettingsTransactionCompanion(
        lastQueueNumber: Value(nextNumber),
        lastQueueDate: Value(today),
      ),
    );

    return nextNumber;
  }

  // Di dalam class AppDatabase Anda
  Future<int> openNewSession(CashierSessionLocalCompanion session) =>
      into(cashierSessionLocal).insert(session);

  Future<CashierSessionLocalData?> getActiveSession({int? userId}) async {
    final result =
        await (select(cashierSessionLocal)..where(
          (t) =>
              t.status.equals('open') &
              t.shiftEndTime.isNull() &
              (userId != null ? t.userId.equals(userId) : const Constant(true)),
        )).getSingleOrNull();

    // ✅ Debug
    print(
      '🔎 getActiveSession(userId: $userId) → result userId: ${result?.userId}, serverId: ${result?.serverId}',
    );

    return result;
  }

  Future updateSessionData(CashierSessionLocalCompanion session) =>
      (update(cashierSessionLocal)
        ..where((t) => t.id.equals(session.id.value))).write(session);

  // Di dalam class AppDatabase
  Future updateSessionTotals(
    String localId, {
    double? sales,
    double? cashIn,
    double? cashOut,
  }) async {
    final session =
        await (select(cashierSessionLocal)
          ..where((t) => t.localId.equals(localId))).getSingle();

    print('ccc local : $localId');
    print('ccc : $cashOut');
    await (update(cashierSessionLocal)
      ..where((t) => t.localId.equals(localId))).write(
      CashierSessionLocalCompanion(
        totalSalesCash: Value((session.totalSalesCash) + (sales ?? 0)),
        totalCashIn: Value((session.totalCashIn) + (cashIn ?? 0)),
        totalCashOut: Value((session.totalCashOut) + (cashOut ?? 0)),
      ),
    );
  }

  // Tambahkan fungsi baru di AppDatabase
  Future<CashierSessionLocalData?> getLastSyncedSession() =>
      (select(cashierSessionLocal)
            ..where((t) => t.isSynced.equals(true))
            ..orderBy([
              (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
            ])
            ..limit(1))
          .getSingleOrNull();
}

late AppDatabase localDb;

void initializeDatabase() {
  localDb = AppDatabase();
}

// ========== DATABASE CONNECTION ==========
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'pos_offline.db'));
    return NativeDatabase(file);
  });
}
