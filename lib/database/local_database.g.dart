// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $ProductsTable extends db.Products
    with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _kodeProductMeta = const VerificationMeta(
    'kodeProduct',
  );
  @override
  late final GeneratedColumn<String> kodeProduct = GeneratedColumn<String>(
    'kode_product',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _namaProductMeta = const VerificationMeta(
    'namaProduct',
  );
  @override
  late final GeneratedColumn<String> namaProduct = GeneratedColumn<String>(
    'nama_product',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productTypeMeta = const VerificationMeta(
    'productType',
  );
  @override
  late final GeneratedColumn<String> productType = GeneratedColumn<String>(
    'product_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('single'),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultSellingPriceMeta =
      const VerificationMeta('defaultSellingPrice');
  @override
  late final GeneratedColumn<double> defaultSellingPrice =
      GeneratedColumn<double>(
        'default_selling_price',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _bundleServiceFeeMeta = const VerificationMeta(
    'bundleServiceFee',
  );
  @override
  late final GeneratedColumn<double> bundleServiceFee = GeneratedColumn<double>(
    'bundle_service_fee',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bundleStockOverrideMeta =
      const VerificationMeta('bundleStockOverride');
  @override
  late final GeneratedColumn<bool> bundleStockOverride = GeneratedColumn<bool>(
    'bundle_stock_override',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bundle_stock_override" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _bundleStockLimitMeta = const VerificationMeta(
    'bundleStockLimit',
  );
  @override
  late final GeneratedColumn<int> bundleStockLimit = GeneratedColumn<int>(
    'bundle_stock_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitOfMeasureMeta = const VerificationMeta(
    'unitOfMeasure',
  );
  @override
  late final GeneratedColumn<String> unitOfMeasure = GeneratedColumn<String>(
    'unit_of_measure',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pcs'),
  );
  static const VerificationMeta _itemsPerUnitMeta = const VerificationMeta(
    'itemsPerUnit',
  );
  @override
  late final GeneratedColumn<double> itemsPerUnit = GeneratedColumn<double>(
    'items_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costingMethodMeta = const VerificationMeta(
    'costingMethod',
  );
  @override
  late final GeneratedColumn<String> costingMethod = GeneratedColumn<String>(
    'costing_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('weighted_average'),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isStockTrackedMeta = const VerificationMeta(
    'isStockTracked',
  );
  @override
  late final GeneratedColumn<bool> isStockTracked = GeneratedColumn<bool>(
    'is_stock_tracked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_stock_tracked" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hasVariantsMeta = const VerificationMeta(
    'hasVariants',
  );
  @override
  late final GeneratedColumn<bool> hasVariants = GeneratedColumn<bool>(
    'has_variants',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_variants" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hasTieredPricingMeta = const VerificationMeta(
    'hasTieredPricing',
  );
  @override
  late final GeneratedColumn<bool> hasTieredPricing = GeneratedColumn<bool>(
    'has_tiered_pricing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_tiered_pricing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isTaxableMeta = const VerificationMeta(
    'isTaxable',
  );
  @override
  late final GeneratedColumn<bool> isTaxable = GeneratedColumn<bool>(
    'is_taxable',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_taxable" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    isSynced,
    kodeProduct,
    namaProduct,
    productType,
    image,
    defaultSellingPrice,
    bundleServiceFee,
    bundleStockOverride,
    bundleStockLimit,
    unitOfMeasure,
    itemsPerUnit,
    keterangan,
    costingMethod,
    categoryId,
    isActive,
    isStockTracked,
    hasVariants,
    hasTieredPricing,
    isTaxable,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('kode_product')) {
      context.handle(
        _kodeProductMeta,
        kodeProduct.isAcceptableOrUnknown(
          data['kode_product']!,
          _kodeProductMeta,
        ),
      );
    }
    if (data.containsKey('nama_product')) {
      context.handle(
        _namaProductMeta,
        namaProduct.isAcceptableOrUnknown(
          data['nama_product']!,
          _namaProductMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_namaProductMeta);
    }
    if (data.containsKey('product_type')) {
      context.handle(
        _productTypeMeta,
        productType.isAcceptableOrUnknown(
          data['product_type']!,
          _productTypeMeta,
        ),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('default_selling_price')) {
      context.handle(
        _defaultSellingPriceMeta,
        defaultSellingPrice.isAcceptableOrUnknown(
          data['default_selling_price']!,
          _defaultSellingPriceMeta,
        ),
      );
    }
    if (data.containsKey('bundle_service_fee')) {
      context.handle(
        _bundleServiceFeeMeta,
        bundleServiceFee.isAcceptableOrUnknown(
          data['bundle_service_fee']!,
          _bundleServiceFeeMeta,
        ),
      );
    }
    if (data.containsKey('bundle_stock_override')) {
      context.handle(
        _bundleStockOverrideMeta,
        bundleStockOverride.isAcceptableOrUnknown(
          data['bundle_stock_override']!,
          _bundleStockOverrideMeta,
        ),
      );
    }
    if (data.containsKey('bundle_stock_limit')) {
      context.handle(
        _bundleStockLimitMeta,
        bundleStockLimit.isAcceptableOrUnknown(
          data['bundle_stock_limit']!,
          _bundleStockLimitMeta,
        ),
      );
    }
    if (data.containsKey('unit_of_measure')) {
      context.handle(
        _unitOfMeasureMeta,
        unitOfMeasure.isAcceptableOrUnknown(
          data['unit_of_measure']!,
          _unitOfMeasureMeta,
        ),
      );
    }
    if (data.containsKey('items_per_unit')) {
      context.handle(
        _itemsPerUnitMeta,
        itemsPerUnit.isAcceptableOrUnknown(
          data['items_per_unit']!,
          _itemsPerUnitMeta,
        ),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('costing_method')) {
      context.handle(
        _costingMethodMeta,
        costingMethod.isAcceptableOrUnknown(
          data['costing_method']!,
          _costingMethodMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_stock_tracked')) {
      context.handle(
        _isStockTrackedMeta,
        isStockTracked.isAcceptableOrUnknown(
          data['is_stock_tracked']!,
          _isStockTrackedMeta,
        ),
      );
    }
    if (data.containsKey('has_variants')) {
      context.handle(
        _hasVariantsMeta,
        hasVariants.isAcceptableOrUnknown(
          data['has_variants']!,
          _hasVariantsMeta,
        ),
      );
    }
    if (data.containsKey('has_tiered_pricing')) {
      context.handle(
        _hasTieredPricingMeta,
        hasTieredPricing.isAcceptableOrUnknown(
          data['has_tiered_pricing']!,
          _hasTieredPricingMeta,
        ),
      );
    }
    if (data.containsKey('is_taxable')) {
      context.handle(
        _isTaxableMeta,
        isTaxable.isAcceptableOrUnknown(data['is_taxable']!, _isTaxableMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      isSynced:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_synced'],
          )!,
      kodeProduct: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode_product'],
      ),
      namaProduct:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}nama_product'],
          )!,
      productType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}product_type'],
          )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      defaultSellingPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_selling_price'],
      ),
      bundleServiceFee: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bundle_service_fee'],
      ),
      bundleStockOverride:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}bundle_stock_override'],
          )!,
      bundleStockLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bundle_stock_limit'],
      ),
      unitOfMeasure:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}unit_of_measure'],
          )!,
      itemsPerUnit:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}items_per_unit'],
          )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      costingMethod:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}costing_method'],
          )!,
      categoryId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}category_id'],
          )!,
      isActive:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_active'],
          )!,
      isStockTracked:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_stock_tracked'],
          )!,
      hasVariants:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}has_variants'],
          )!,
      hasTieredPricing:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}has_tiered_pricing'],
          )!,
      isTaxable:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_taxable'],
          )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final int id;
  final bool isSynced;
  final String? kodeProduct;
  final String namaProduct;
  final String productType;
  final String? image;
  final double? defaultSellingPrice;
  final double? bundleServiceFee;
  final bool bundleStockOverride;
  final int? bundleStockLimit;
  final String unitOfMeasure;
  final double itemsPerUnit;
  final String? keterangan;
  final String costingMethod;
  final int categoryId;
  final bool isActive;
  final bool isStockTracked;
  final bool hasVariants;
  final bool hasTieredPricing;
  final bool isTaxable;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const Product({
    required this.id,
    required this.isSynced,
    this.kodeProduct,
    required this.namaProduct,
    required this.productType,
    this.image,
    this.defaultSellingPrice,
    this.bundleServiceFee,
    required this.bundleStockOverride,
    this.bundleStockLimit,
    required this.unitOfMeasure,
    required this.itemsPerUnit,
    this.keterangan,
    required this.costingMethod,
    required this.categoryId,
    required this.isActive,
    required this.isStockTracked,
    required this.hasVariants,
    required this.hasTieredPricing,
    required this.isTaxable,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['is_synced'] = Variable<bool>(isSynced);
    if (!nullToAbsent || kodeProduct != null) {
      map['kode_product'] = Variable<String>(kodeProduct);
    }
    map['nama_product'] = Variable<String>(namaProduct);
    map['product_type'] = Variable<String>(productType);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || defaultSellingPrice != null) {
      map['default_selling_price'] = Variable<double>(defaultSellingPrice);
    }
    if (!nullToAbsent || bundleServiceFee != null) {
      map['bundle_service_fee'] = Variable<double>(bundleServiceFee);
    }
    map['bundle_stock_override'] = Variable<bool>(bundleStockOverride);
    if (!nullToAbsent || bundleStockLimit != null) {
      map['bundle_stock_limit'] = Variable<int>(bundleStockLimit);
    }
    map['unit_of_measure'] = Variable<String>(unitOfMeasure);
    map['items_per_unit'] = Variable<double>(itemsPerUnit);
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    map['costing_method'] = Variable<String>(costingMethod);
    map['category_id'] = Variable<int>(categoryId);
    map['is_active'] = Variable<bool>(isActive);
    map['is_stock_tracked'] = Variable<bool>(isStockTracked);
    map['has_variants'] = Variable<bool>(hasVariants);
    map['has_tiered_pricing'] = Variable<bool>(hasTieredPricing);
    map['is_taxable'] = Variable<bool>(isTaxable);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      isSynced: Value(isSynced),
      kodeProduct:
          kodeProduct == null && nullToAbsent
              ? const Value.absent()
              : Value(kodeProduct),
      namaProduct: Value(namaProduct),
      productType: Value(productType),
      image:
          image == null && nullToAbsent ? const Value.absent() : Value(image),
      defaultSellingPrice:
          defaultSellingPrice == null && nullToAbsent
              ? const Value.absent()
              : Value(defaultSellingPrice),
      bundleServiceFee:
          bundleServiceFee == null && nullToAbsent
              ? const Value.absent()
              : Value(bundleServiceFee),
      bundleStockOverride: Value(bundleStockOverride),
      bundleStockLimit:
          bundleStockLimit == null && nullToAbsent
              ? const Value.absent()
              : Value(bundleStockLimit),
      unitOfMeasure: Value(unitOfMeasure),
      itemsPerUnit: Value(itemsPerUnit),
      keterangan:
          keterangan == null && nullToAbsent
              ? const Value.absent()
              : Value(keterangan),
      costingMethod: Value(costingMethod),
      categoryId: Value(categoryId),
      isActive: Value(isActive),
      isStockTracked: Value(isStockTracked),
      hasVariants: Value(hasVariants),
      hasTieredPricing: Value(hasTieredPricing),
      isTaxable: Value(isTaxable),
      createdAt:
          createdAt == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<int>(json['id']),
      isSynced: serializer.fromJson<bool>(json['is_synced']),
      kodeProduct: serializer.fromJson<String?>(json['kode_product']),
      namaProduct: serializer.fromJson<String>(json['nama_product']),
      productType: serializer.fromJson<String>(json['product_type']),
      image: serializer.fromJson<String?>(json['image']),
      defaultSellingPrice: serializer.fromJson<double?>(
        json['default_selling_price'],
      ),
      bundleServiceFee: serializer.fromJson<double?>(
        json['bundle_service_fee'],
      ),
      bundleStockOverride: serializer.fromJson<bool>(
        json['bundle_stock_override'],
      ),
      bundleStockLimit: serializer.fromJson<int?>(json['bundle_stock_limit']),
      unitOfMeasure: serializer.fromJson<String>(json['unit_of_measure']),
      itemsPerUnit: serializer.fromJson<double>(json['items_per_unit']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      costingMethod: serializer.fromJson<String>(json['costing_method']),
      categoryId: serializer.fromJson<int>(json['category_id']),
      isActive: serializer.fromJson<bool>(json['is_active']),
      isStockTracked: serializer.fromJson<bool>(json['is_stock_tracked']),
      hasVariants: serializer.fromJson<bool>(json['has_variants']),
      hasTieredPricing: serializer.fromJson<bool>(json['has_tiered_pricing']),
      isTaxable: serializer.fromJson<bool>(json['is_taxable']),
      createdAt: serializer.fromJson<DateTime?>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'is_synced': serializer.toJson<bool>(isSynced),
      'kode_product': serializer.toJson<String?>(kodeProduct),
      'nama_product': serializer.toJson<String>(namaProduct),
      'product_type': serializer.toJson<String>(productType),
      'image': serializer.toJson<String?>(image),
      'default_selling_price': serializer.toJson<double?>(defaultSellingPrice),
      'bundle_service_fee': serializer.toJson<double?>(bundleServiceFee),
      'bundle_stock_override': serializer.toJson<bool>(bundleStockOverride),
      'bundle_stock_limit': serializer.toJson<int?>(bundleStockLimit),
      'unit_of_measure': serializer.toJson<String>(unitOfMeasure),
      'items_per_unit': serializer.toJson<double>(itemsPerUnit),
      'keterangan': serializer.toJson<String?>(keterangan),
      'costing_method': serializer.toJson<String>(costingMethod),
      'category_id': serializer.toJson<int>(categoryId),
      'is_active': serializer.toJson<bool>(isActive),
      'is_stock_tracked': serializer.toJson<bool>(isStockTracked),
      'has_variants': serializer.toJson<bool>(hasVariants),
      'has_tiered_pricing': serializer.toJson<bool>(hasTieredPricing),
      'is_taxable': serializer.toJson<bool>(isTaxable),
      'created_at': serializer.toJson<DateTime?>(createdAt),
      'updated_at': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  Product copyWith({
    int? id,
    bool? isSynced,
    Value<String?> kodeProduct = const Value.absent(),
    String? namaProduct,
    String? productType,
    Value<String?> image = const Value.absent(),
    Value<double?> defaultSellingPrice = const Value.absent(),
    Value<double?> bundleServiceFee = const Value.absent(),
    bool? bundleStockOverride,
    Value<int?> bundleStockLimit = const Value.absent(),
    String? unitOfMeasure,
    double? itemsPerUnit,
    Value<String?> keterangan = const Value.absent(),
    String? costingMethod,
    int? categoryId,
    bool? isActive,
    bool? isStockTracked,
    bool? hasVariants,
    bool? hasTieredPricing,
    bool? isTaxable,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    isSynced: isSynced ?? this.isSynced,
    kodeProduct: kodeProduct.present ? kodeProduct.value : this.kodeProduct,
    namaProduct: namaProduct ?? this.namaProduct,
    productType: productType ?? this.productType,
    image: image.present ? image.value : this.image,
    defaultSellingPrice:
        defaultSellingPrice.present
            ? defaultSellingPrice.value
            : this.defaultSellingPrice,
    bundleServiceFee:
        bundleServiceFee.present
            ? bundleServiceFee.value
            : this.bundleServiceFee,
    bundleStockOverride: bundleStockOverride ?? this.bundleStockOverride,
    bundleStockLimit:
        bundleStockLimit.present
            ? bundleStockLimit.value
            : this.bundleStockLimit,
    unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
    itemsPerUnit: itemsPerUnit ?? this.itemsPerUnit,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    costingMethod: costingMethod ?? this.costingMethod,
    categoryId: categoryId ?? this.categoryId,
    isActive: isActive ?? this.isActive,
    isStockTracked: isStockTracked ?? this.isStockTracked,
    hasVariants: hasVariants ?? this.hasVariants,
    hasTieredPricing: hasTieredPricing ?? this.hasTieredPricing,
    isTaxable: isTaxable ?? this.isTaxable,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      kodeProduct:
          data.kodeProduct.present ? data.kodeProduct.value : this.kodeProduct,
      namaProduct:
          data.namaProduct.present ? data.namaProduct.value : this.namaProduct,
      productType:
          data.productType.present ? data.productType.value : this.productType,
      image: data.image.present ? data.image.value : this.image,
      defaultSellingPrice:
          data.defaultSellingPrice.present
              ? data.defaultSellingPrice.value
              : this.defaultSellingPrice,
      bundleServiceFee:
          data.bundleServiceFee.present
              ? data.bundleServiceFee.value
              : this.bundleServiceFee,
      bundleStockOverride:
          data.bundleStockOverride.present
              ? data.bundleStockOverride.value
              : this.bundleStockOverride,
      bundleStockLimit:
          data.bundleStockLimit.present
              ? data.bundleStockLimit.value
              : this.bundleStockLimit,
      unitOfMeasure:
          data.unitOfMeasure.present
              ? data.unitOfMeasure.value
              : this.unitOfMeasure,
      itemsPerUnit:
          data.itemsPerUnit.present
              ? data.itemsPerUnit.value
              : this.itemsPerUnit,
      keterangan:
          data.keterangan.present ? data.keterangan.value : this.keterangan,
      costingMethod:
          data.costingMethod.present
              ? data.costingMethod.value
              : this.costingMethod,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isStockTracked:
          data.isStockTracked.present
              ? data.isStockTracked.value
              : this.isStockTracked,
      hasVariants:
          data.hasVariants.present ? data.hasVariants.value : this.hasVariants,
      hasTieredPricing:
          data.hasTieredPricing.present
              ? data.hasTieredPricing.value
              : this.hasTieredPricing,
      isTaxable: data.isTaxable.present ? data.isTaxable.value : this.isTaxable,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('isSynced: $isSynced, ')
          ..write('kodeProduct: $kodeProduct, ')
          ..write('namaProduct: $namaProduct, ')
          ..write('productType: $productType, ')
          ..write('image: $image, ')
          ..write('defaultSellingPrice: $defaultSellingPrice, ')
          ..write('bundleServiceFee: $bundleServiceFee, ')
          ..write('bundleStockOverride: $bundleStockOverride, ')
          ..write('bundleStockLimit: $bundleStockLimit, ')
          ..write('unitOfMeasure: $unitOfMeasure, ')
          ..write('itemsPerUnit: $itemsPerUnit, ')
          ..write('keterangan: $keterangan, ')
          ..write('costingMethod: $costingMethod, ')
          ..write('categoryId: $categoryId, ')
          ..write('isActive: $isActive, ')
          ..write('isStockTracked: $isStockTracked, ')
          ..write('hasVariants: $hasVariants, ')
          ..write('hasTieredPricing: $hasTieredPricing, ')
          ..write('isTaxable: $isTaxable, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    isSynced,
    kodeProduct,
    namaProduct,
    productType,
    image,
    defaultSellingPrice,
    bundleServiceFee,
    bundleStockOverride,
    bundleStockLimit,
    unitOfMeasure,
    itemsPerUnit,
    keterangan,
    costingMethod,
    categoryId,
    isActive,
    isStockTracked,
    hasVariants,
    hasTieredPricing,
    isTaxable,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.isSynced == this.isSynced &&
          other.kodeProduct == this.kodeProduct &&
          other.namaProduct == this.namaProduct &&
          other.productType == this.productType &&
          other.image == this.image &&
          other.defaultSellingPrice == this.defaultSellingPrice &&
          other.bundleServiceFee == this.bundleServiceFee &&
          other.bundleStockOverride == this.bundleStockOverride &&
          other.bundleStockLimit == this.bundleStockLimit &&
          other.unitOfMeasure == this.unitOfMeasure &&
          other.itemsPerUnit == this.itemsPerUnit &&
          other.keterangan == this.keterangan &&
          other.costingMethod == this.costingMethod &&
          other.categoryId == this.categoryId &&
          other.isActive == this.isActive &&
          other.isStockTracked == this.isStockTracked &&
          other.hasVariants == this.hasVariants &&
          other.hasTieredPricing == this.hasTieredPricing &&
          other.isTaxable == this.isTaxable &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<int> id;
  final Value<bool> isSynced;
  final Value<String?> kodeProduct;
  final Value<String> namaProduct;
  final Value<String> productType;
  final Value<String?> image;
  final Value<double?> defaultSellingPrice;
  final Value<double?> bundleServiceFee;
  final Value<bool> bundleStockOverride;
  final Value<int?> bundleStockLimit;
  final Value<String> unitOfMeasure;
  final Value<double> itemsPerUnit;
  final Value<String?> keterangan;
  final Value<String> costingMethod;
  final Value<int> categoryId;
  final Value<bool> isActive;
  final Value<bool> isStockTracked;
  final Value<bool> hasVariants;
  final Value<bool> hasTieredPricing;
  final Value<bool> isTaxable;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.kodeProduct = const Value.absent(),
    this.namaProduct = const Value.absent(),
    this.productType = const Value.absent(),
    this.image = const Value.absent(),
    this.defaultSellingPrice = const Value.absent(),
    this.bundleServiceFee = const Value.absent(),
    this.bundleStockOverride = const Value.absent(),
    this.bundleStockLimit = const Value.absent(),
    this.unitOfMeasure = const Value.absent(),
    this.itemsPerUnit = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.costingMethod = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isStockTracked = const Value.absent(),
    this.hasVariants = const Value.absent(),
    this.hasTieredPricing = const Value.absent(),
    this.isTaxable = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.kodeProduct = const Value.absent(),
    required String namaProduct,
    this.productType = const Value.absent(),
    this.image = const Value.absent(),
    this.defaultSellingPrice = const Value.absent(),
    this.bundleServiceFee = const Value.absent(),
    this.bundleStockOverride = const Value.absent(),
    this.bundleStockLimit = const Value.absent(),
    this.unitOfMeasure = const Value.absent(),
    this.itemsPerUnit = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.costingMethod = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isStockTracked = const Value.absent(),
    this.hasVariants = const Value.absent(),
    this.hasTieredPricing = const Value.absent(),
    this.isTaxable = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : namaProduct = Value(namaProduct);
  static Insertable<Product> custom({
    Expression<int>? id,
    Expression<bool>? isSynced,
    Expression<String>? kodeProduct,
    Expression<String>? namaProduct,
    Expression<String>? productType,
    Expression<String>? image,
    Expression<double>? defaultSellingPrice,
    Expression<double>? bundleServiceFee,
    Expression<bool>? bundleStockOverride,
    Expression<int>? bundleStockLimit,
    Expression<String>? unitOfMeasure,
    Expression<double>? itemsPerUnit,
    Expression<String>? keterangan,
    Expression<String>? costingMethod,
    Expression<int>? categoryId,
    Expression<bool>? isActive,
    Expression<bool>? isStockTracked,
    Expression<bool>? hasVariants,
    Expression<bool>? hasTieredPricing,
    Expression<bool>? isTaxable,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isSynced != null) 'is_synced': isSynced,
      if (kodeProduct != null) 'kode_product': kodeProduct,
      if (namaProduct != null) 'nama_product': namaProduct,
      if (productType != null) 'product_type': productType,
      if (image != null) 'image': image,
      if (defaultSellingPrice != null)
        'default_selling_price': defaultSellingPrice,
      if (bundleServiceFee != null) 'bundle_service_fee': bundleServiceFee,
      if (bundleStockOverride != null)
        'bundle_stock_override': bundleStockOverride,
      if (bundleStockLimit != null) 'bundle_stock_limit': bundleStockLimit,
      if (unitOfMeasure != null) 'unit_of_measure': unitOfMeasure,
      if (itemsPerUnit != null) 'items_per_unit': itemsPerUnit,
      if (keterangan != null) 'keterangan': keterangan,
      if (costingMethod != null) 'costing_method': costingMethod,
      if (categoryId != null) 'category_id': categoryId,
      if (isActive != null) 'is_active': isActive,
      if (isStockTracked != null) 'is_stock_tracked': isStockTracked,
      if (hasVariants != null) 'has_variants': hasVariants,
      if (hasTieredPricing != null) 'has_tiered_pricing': hasTieredPricing,
      if (isTaxable != null) 'is_taxable': isTaxable,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProductsCompanion copyWith({
    Value<int>? id,
    Value<bool>? isSynced,
    Value<String?>? kodeProduct,
    Value<String>? namaProduct,
    Value<String>? productType,
    Value<String?>? image,
    Value<double?>? defaultSellingPrice,
    Value<double?>? bundleServiceFee,
    Value<bool>? bundleStockOverride,
    Value<int?>? bundleStockLimit,
    Value<String>? unitOfMeasure,
    Value<double>? itemsPerUnit,
    Value<String?>? keterangan,
    Value<String>? costingMethod,
    Value<int>? categoryId,
    Value<bool>? isActive,
    Value<bool>? isStockTracked,
    Value<bool>? hasVariants,
    Value<bool>? hasTieredPricing,
    Value<bool>? isTaxable,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      isSynced: isSynced ?? this.isSynced,
      kodeProduct: kodeProduct ?? this.kodeProduct,
      namaProduct: namaProduct ?? this.namaProduct,
      productType: productType ?? this.productType,
      image: image ?? this.image,
      defaultSellingPrice: defaultSellingPrice ?? this.defaultSellingPrice,
      bundleServiceFee: bundleServiceFee ?? this.bundleServiceFee,
      bundleStockOverride: bundleStockOverride ?? this.bundleStockOverride,
      bundleStockLimit: bundleStockLimit ?? this.bundleStockLimit,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      itemsPerUnit: itemsPerUnit ?? this.itemsPerUnit,
      keterangan: keterangan ?? this.keterangan,
      costingMethod: costingMethod ?? this.costingMethod,
      categoryId: categoryId ?? this.categoryId,
      isActive: isActive ?? this.isActive,
      isStockTracked: isStockTracked ?? this.isStockTracked,
      hasVariants: hasVariants ?? this.hasVariants,
      hasTieredPricing: hasTieredPricing ?? this.hasTieredPricing,
      isTaxable: isTaxable ?? this.isTaxable,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (kodeProduct.present) {
      map['kode_product'] = Variable<String>(kodeProduct.value);
    }
    if (namaProduct.present) {
      map['nama_product'] = Variable<String>(namaProduct.value);
    }
    if (productType.present) {
      map['product_type'] = Variable<String>(productType.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (defaultSellingPrice.present) {
      map['default_selling_price'] = Variable<double>(
        defaultSellingPrice.value,
      );
    }
    if (bundleServiceFee.present) {
      map['bundle_service_fee'] = Variable<double>(bundleServiceFee.value);
    }
    if (bundleStockOverride.present) {
      map['bundle_stock_override'] = Variable<bool>(bundleStockOverride.value);
    }
    if (bundleStockLimit.present) {
      map['bundle_stock_limit'] = Variable<int>(bundleStockLimit.value);
    }
    if (unitOfMeasure.present) {
      map['unit_of_measure'] = Variable<String>(unitOfMeasure.value);
    }
    if (itemsPerUnit.present) {
      map['items_per_unit'] = Variable<double>(itemsPerUnit.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (costingMethod.present) {
      map['costing_method'] = Variable<String>(costingMethod.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isStockTracked.present) {
      map['is_stock_tracked'] = Variable<bool>(isStockTracked.value);
    }
    if (hasVariants.present) {
      map['has_variants'] = Variable<bool>(hasVariants.value);
    }
    if (hasTieredPricing.present) {
      map['has_tiered_pricing'] = Variable<bool>(hasTieredPricing.value);
    }
    if (isTaxable.present) {
      map['is_taxable'] = Variable<bool>(isTaxable.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('isSynced: $isSynced, ')
          ..write('kodeProduct: $kodeProduct, ')
          ..write('namaProduct: $namaProduct, ')
          ..write('productType: $productType, ')
          ..write('image: $image, ')
          ..write('defaultSellingPrice: $defaultSellingPrice, ')
          ..write('bundleServiceFee: $bundleServiceFee, ')
          ..write('bundleStockOverride: $bundleStockOverride, ')
          ..write('bundleStockLimit: $bundleStockLimit, ')
          ..write('unitOfMeasure: $unitOfMeasure, ')
          ..write('itemsPerUnit: $itemsPerUnit, ')
          ..write('keterangan: $keterangan, ')
          ..write('costingMethod: $costingMethod, ')
          ..write('categoryId: $categoryId, ')
          ..write('isActive: $isActive, ')
          ..write('isStockTracked: $isStockTracked, ')
          ..write('hasVariants: $hasVariants, ')
          ..write('hasTieredPricing: $hasTieredPricing, ')
          ..write('isTaxable: $isTaxable, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductInventoryLocalTable extends db.ProductInventoryLocal
    with TableInfo<$ProductInventoryLocalTable, ProductInventoryLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductInventoryLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productVariantIdMeta = const VerificationMeta(
    'productVariantId',
  );
  @override
  late final GeneratedColumn<int> productVariantId = GeneratedColumn<int>(
    'product_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentStockMeta = const VerificationMeta(
    'currentStock',
  );
  @override
  late final GeneratedColumn<int> currentStock = GeneratedColumn<int>(
    'current_stock',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minStockAlertMeta = const VerificationMeta(
    'minStockAlert',
  );
  @override
  late final GeneratedColumn<int> minStockAlert = GeneratedColumn<int>(
    'min_stock_alert',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _reservedForBundleMeta = const VerificationMeta(
    'reservedForBundle',
  );
  @override
  late final GeneratedColumn<double> reservedForBundle =
      GeneratedColumn<double>(
        'reserved_for_bundle',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _sellingPriceMeta = const VerificationMeta(
    'sellingPrice',
  );
  @override
  late final GeneratedColumn<double> sellingPrice = GeneratedColumn<double>(
    'selling_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<double> costPrice = GeneratedColumn<double>(
    'cost_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _itemsPerUnitMeta = const VerificationMeta(
    'itemsPerUnit',
  );
  @override
  late final GeneratedColumn<double> itemsPerUnit = GeneratedColumn<double>(
    'items_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _isAvailableInOutletMeta =
      const VerificationMeta('isAvailableInOutlet');
  @override
  late final GeneratedColumn<bool> isAvailableInOutlet = GeneratedColumn<bool>(
    'is_available_in_outlet',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_available_in_outlet" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    productVariantId,
    outletId,
    currentStock,
    minStockAlert,
    reservedForBundle,
    sellingPrice,
    costPrice,
    itemsPerUnit,
    isAvailableInOutlet,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_inventory_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductInventoryLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_variant_id')) {
      context.handle(
        _productVariantIdMeta,
        productVariantId.isAcceptableOrUnknown(
          data['product_variant_id']!,
          _productVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('current_stock')) {
      context.handle(
        _currentStockMeta,
        currentStock.isAcceptableOrUnknown(
          data['current_stock']!,
          _currentStockMeta,
        ),
      );
    }
    if (data.containsKey('min_stock_alert')) {
      context.handle(
        _minStockAlertMeta,
        minStockAlert.isAcceptableOrUnknown(
          data['min_stock_alert']!,
          _minStockAlertMeta,
        ),
      );
    }
    if (data.containsKey('reserved_for_bundle')) {
      context.handle(
        _reservedForBundleMeta,
        reservedForBundle.isAcceptableOrUnknown(
          data['reserved_for_bundle']!,
          _reservedForBundleMeta,
        ),
      );
    }
    if (data.containsKey('selling_price')) {
      context.handle(
        _sellingPriceMeta,
        sellingPrice.isAcceptableOrUnknown(
          data['selling_price']!,
          _sellingPriceMeta,
        ),
      );
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    }
    if (data.containsKey('items_per_unit')) {
      context.handle(
        _itemsPerUnitMeta,
        itemsPerUnit.isAcceptableOrUnknown(
          data['items_per_unit']!,
          _itemsPerUnitMeta,
        ),
      );
    }
    if (data.containsKey('is_available_in_outlet')) {
      context.handle(
        _isAvailableInOutletMeta,
        isAvailableInOutlet.isAcceptableOrUnknown(
          data['is_available_in_outlet']!,
          _isAvailableInOutletMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductInventoryLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductInventoryLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      productVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_variant_id'],
      ),
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      currentStock:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}current_stock'],
          )!,
      minStockAlert:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}min_stock_alert'],
          )!,
      reservedForBundle:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}reserved_for_bundle'],
          )!,
      sellingPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}selling_price'],
          )!,
      costPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}cost_price'],
          )!,
      itemsPerUnit:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}items_per_unit'],
          )!,
      isAvailableInOutlet:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_available_in_outlet'],
          )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProductInventoryLocalTable createAlias(String alias) {
    return $ProductInventoryLocalTable(attachedDatabase, alias);
  }
}

class ProductInventoryLocalData extends DataClass
    implements Insertable<ProductInventoryLocalData> {
  final int id;
  final int? productId;
  final int? productVariantId;
  final int outletId;
  final int currentStock;
  final int minStockAlert;
  final double reservedForBundle;
  final double sellingPrice;
  final double costPrice;
  final double itemsPerUnit;
  final bool isAvailableInOutlet;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const ProductInventoryLocalData({
    required this.id,
    this.productId,
    this.productVariantId,
    required this.outletId,
    required this.currentStock,
    required this.minStockAlert,
    required this.reservedForBundle,
    required this.sellingPrice,
    required this.costPrice,
    required this.itemsPerUnit,
    required this.isAvailableInOutlet,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    if (!nullToAbsent || productVariantId != null) {
      map['product_variant_id'] = Variable<int>(productVariantId);
    }
    map['outlet_id'] = Variable<int>(outletId);
    map['current_stock'] = Variable<int>(currentStock);
    map['min_stock_alert'] = Variable<int>(minStockAlert);
    map['reserved_for_bundle'] = Variable<double>(reservedForBundle);
    map['selling_price'] = Variable<double>(sellingPrice);
    map['cost_price'] = Variable<double>(costPrice);
    map['items_per_unit'] = Variable<double>(itemsPerUnit);
    map['is_available_in_outlet'] = Variable<bool>(isAvailableInOutlet);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProductInventoryLocalCompanion toCompanion(bool nullToAbsent) {
    return ProductInventoryLocalCompanion(
      id: Value(id),
      productId:
          productId == null && nullToAbsent
              ? const Value.absent()
              : Value(productId),
      productVariantId:
          productVariantId == null && nullToAbsent
              ? const Value.absent()
              : Value(productVariantId),
      outletId: Value(outletId),
      currentStock: Value(currentStock),
      minStockAlert: Value(minStockAlert),
      reservedForBundle: Value(reservedForBundle),
      sellingPrice: Value(sellingPrice),
      costPrice: Value(costPrice),
      itemsPerUnit: Value(itemsPerUnit),
      isAvailableInOutlet: Value(isAvailableInOutlet),
      createdAt:
          createdAt == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory ProductInventoryLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductInventoryLocalData(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int?>(json['product_id']),
      productVariantId: serializer.fromJson<int?>(json['product_variant_id']),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      currentStock: serializer.fromJson<int>(json['current_stock']),
      minStockAlert: serializer.fromJson<int>(json['min_stock_alert']),
      reservedForBundle: serializer.fromJson<double>(
        json['reserved_for_bundle'],
      ),
      sellingPrice: serializer.fromJson<double>(json['selling_price']),
      costPrice: serializer.fromJson<double>(json['cost_price']),
      itemsPerUnit: serializer.fromJson<double>(json['items_per_unit']),
      isAvailableInOutlet: serializer.fromJson<bool>(
        json['is_available_in_outlet'],
      ),
      createdAt: serializer.fromJson<DateTime?>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'product_id': serializer.toJson<int?>(productId),
      'product_variant_id': serializer.toJson<int?>(productVariantId),
      'outlet_id': serializer.toJson<int>(outletId),
      'current_stock': serializer.toJson<int>(currentStock),
      'min_stock_alert': serializer.toJson<int>(minStockAlert),
      'reserved_for_bundle': serializer.toJson<double>(reservedForBundle),
      'selling_price': serializer.toJson<double>(sellingPrice),
      'cost_price': serializer.toJson<double>(costPrice),
      'items_per_unit': serializer.toJson<double>(itemsPerUnit),
      'is_available_in_outlet': serializer.toJson<bool>(isAvailableInOutlet),
      'created_at': serializer.toJson<DateTime?>(createdAt),
      'updated_at': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProductInventoryLocalData copyWith({
    int? id,
    Value<int?> productId = const Value.absent(),
    Value<int?> productVariantId = const Value.absent(),
    int? outletId,
    int? currentStock,
    int? minStockAlert,
    double? reservedForBundle,
    double? sellingPrice,
    double? costPrice,
    double? itemsPerUnit,
    bool? isAvailableInOutlet,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProductInventoryLocalData(
    id: id ?? this.id,
    productId: productId.present ? productId.value : this.productId,
    productVariantId:
        productVariantId.present
            ? productVariantId.value
            : this.productVariantId,
    outletId: outletId ?? this.outletId,
    currentStock: currentStock ?? this.currentStock,
    minStockAlert: minStockAlert ?? this.minStockAlert,
    reservedForBundle: reservedForBundle ?? this.reservedForBundle,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    costPrice: costPrice ?? this.costPrice,
    itemsPerUnit: itemsPerUnit ?? this.itemsPerUnit,
    isAvailableInOutlet: isAvailableInOutlet ?? this.isAvailableInOutlet,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProductInventoryLocalData copyWithCompanion(
    ProductInventoryLocalCompanion data,
  ) {
    return ProductInventoryLocalData(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      productVariantId:
          data.productVariantId.present
              ? data.productVariantId.value
              : this.productVariantId,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      currentStock:
          data.currentStock.present
              ? data.currentStock.value
              : this.currentStock,
      minStockAlert:
          data.minStockAlert.present
              ? data.minStockAlert.value
              : this.minStockAlert,
      reservedForBundle:
          data.reservedForBundle.present
              ? data.reservedForBundle.value
              : this.reservedForBundle,
      sellingPrice:
          data.sellingPrice.present
              ? data.sellingPrice.value
              : this.sellingPrice,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      itemsPerUnit:
          data.itemsPerUnit.present
              ? data.itemsPerUnit.value
              : this.itemsPerUnit,
      isAvailableInOutlet:
          data.isAvailableInOutlet.present
              ? data.isAvailableInOutlet.value
              : this.isAvailableInOutlet,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductInventoryLocalData(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('outletId: $outletId, ')
          ..write('currentStock: $currentStock, ')
          ..write('minStockAlert: $minStockAlert, ')
          ..write('reservedForBundle: $reservedForBundle, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('itemsPerUnit: $itemsPerUnit, ')
          ..write('isAvailableInOutlet: $isAvailableInOutlet, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    productVariantId,
    outletId,
    currentStock,
    minStockAlert,
    reservedForBundle,
    sellingPrice,
    costPrice,
    itemsPerUnit,
    isAvailableInOutlet,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductInventoryLocalData &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.productVariantId == this.productVariantId &&
          other.outletId == this.outletId &&
          other.currentStock == this.currentStock &&
          other.minStockAlert == this.minStockAlert &&
          other.reservedForBundle == this.reservedForBundle &&
          other.sellingPrice == this.sellingPrice &&
          other.costPrice == this.costPrice &&
          other.itemsPerUnit == this.itemsPerUnit &&
          other.isAvailableInOutlet == this.isAvailableInOutlet &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductInventoryLocalCompanion
    extends UpdateCompanion<ProductInventoryLocalData> {
  final Value<int> id;
  final Value<int?> productId;
  final Value<int?> productVariantId;
  final Value<int> outletId;
  final Value<int> currentStock;
  final Value<int> minStockAlert;
  final Value<double> reservedForBundle;
  final Value<double> sellingPrice;
  final Value<double> costPrice;
  final Value<double> itemsPerUnit;
  final Value<bool> isAvailableInOutlet;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const ProductInventoryLocalCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    this.outletId = const Value.absent(),
    this.currentStock = const Value.absent(),
    this.minStockAlert = const Value.absent(),
    this.reservedForBundle = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.itemsPerUnit = const Value.absent(),
    this.isAvailableInOutlet = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProductInventoryLocalCompanion.insert({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    required int outletId,
    this.currentStock = const Value.absent(),
    this.minStockAlert = const Value.absent(),
    this.reservedForBundle = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.itemsPerUnit = const Value.absent(),
    this.isAvailableInOutlet = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : outletId = Value(outletId);
  static Insertable<ProductInventoryLocalData> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<int>? productVariantId,
    Expression<int>? outletId,
    Expression<int>? currentStock,
    Expression<int>? minStockAlert,
    Expression<double>? reservedForBundle,
    Expression<double>? sellingPrice,
    Expression<double>? costPrice,
    Expression<double>? itemsPerUnit,
    Expression<bool>? isAvailableInOutlet,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (productVariantId != null) 'product_variant_id': productVariantId,
      if (outletId != null) 'outlet_id': outletId,
      if (currentStock != null) 'current_stock': currentStock,
      if (minStockAlert != null) 'min_stock_alert': minStockAlert,
      if (reservedForBundle != null) 'reserved_for_bundle': reservedForBundle,
      if (sellingPrice != null) 'selling_price': sellingPrice,
      if (costPrice != null) 'cost_price': costPrice,
      if (itemsPerUnit != null) 'items_per_unit': itemsPerUnit,
      if (isAvailableInOutlet != null)
        'is_available_in_outlet': isAvailableInOutlet,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProductInventoryLocalCompanion copyWith({
    Value<int>? id,
    Value<int?>? productId,
    Value<int?>? productVariantId,
    Value<int>? outletId,
    Value<int>? currentStock,
    Value<int>? minStockAlert,
    Value<double>? reservedForBundle,
    Value<double>? sellingPrice,
    Value<double>? costPrice,
    Value<double>? itemsPerUnit,
    Value<bool>? isAvailableInOutlet,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProductInventoryLocalCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      outletId: outletId ?? this.outletId,
      currentStock: currentStock ?? this.currentStock,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      reservedForBundle: reservedForBundle ?? this.reservedForBundle,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      itemsPerUnit: itemsPerUnit ?? this.itemsPerUnit,
      isAvailableInOutlet: isAvailableInOutlet ?? this.isAvailableInOutlet,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (productVariantId.present) {
      map['product_variant_id'] = Variable<int>(productVariantId.value);
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (currentStock.present) {
      map['current_stock'] = Variable<int>(currentStock.value);
    }
    if (minStockAlert.present) {
      map['min_stock_alert'] = Variable<int>(minStockAlert.value);
    }
    if (reservedForBundle.present) {
      map['reserved_for_bundle'] = Variable<double>(reservedForBundle.value);
    }
    if (sellingPrice.present) {
      map['selling_price'] = Variable<double>(sellingPrice.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<double>(costPrice.value);
    }
    if (itemsPerUnit.present) {
      map['items_per_unit'] = Variable<double>(itemsPerUnit.value);
    }
    if (isAvailableInOutlet.present) {
      map['is_available_in_outlet'] = Variable<bool>(isAvailableInOutlet.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductInventoryLocalCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('outletId: $outletId, ')
          ..write('currentStock: $currentStock, ')
          ..write('minStockAlert: $minStockAlert, ')
          ..write('reservedForBundle: $reservedForBundle, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('itemsPerUnit: $itemsPerUnit, ')
          ..write('isAvailableInOutlet: $isAvailableInOutlet, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductInventoryBatchesLocalTable extends db.ProductInventoryBatchesLocal
    with
        TableInfo<
          $ProductInventoryBatchesLocalTable,
          ProductInventoryBatchesLocalData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductInventoryBatchesLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productVariantIdMeta = const VerificationMeta(
    'productVariantId',
  );
  @override
  late final GeneratedColumn<int> productVariantId = GeneratedColumn<int>(
    'product_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryDatetimeMeta = const VerificationMeta(
    'entryDatetime',
  );
  @override
  late final GeneratedColumn<DateTime> entryDatetime =
      GeneratedColumn<DateTime>(
        'entry_datetime',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sellingPriceMeta = const VerificationMeta(
    'sellingPrice',
  );
  @override
  late final GeneratedColumn<double> sellingPrice = GeneratedColumn<double>(
    'selling_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantityInMeta = const VerificationMeta(
    'quantityIn',
  );
  @override
  late final GeneratedColumn<double> quantityIn = GeneratedColumn<double>(
    'quantity_in',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _quantityRemainingMeta = const VerificationMeta(
    'quantityRemaining',
  );
  @override
  late final GeneratedColumn<double> quantityRemaining =
      GeneratedColumn<double>(
        'quantity_remaining',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _unitCostMeta = const VerificationMeta(
    'unitCost',
  );
  @override
  late final GeneratedColumn<double> unitCost = GeneratedColumn<double>(
    'unit_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    productVariantId,
    outletId,
    entryDatetime,
    sourceType,
    sourceId,
    sellingPrice,
    quantityIn,
    quantityRemaining,
    unitCost,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_inventory_batches_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductInventoryBatchesLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_variant_id')) {
      context.handle(
        _productVariantIdMeta,
        productVariantId.isAcceptableOrUnknown(
          data['product_variant_id']!,
          _productVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('entry_datetime')) {
      context.handle(
        _entryDatetimeMeta,
        entryDatetime.isAcceptableOrUnknown(
          data['entry_datetime']!,
          _entryDatetimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entryDatetimeMeta);
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceTypeMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('selling_price')) {
      context.handle(
        _sellingPriceMeta,
        sellingPrice.isAcceptableOrUnknown(
          data['selling_price']!,
          _sellingPriceMeta,
        ),
      );
    }
    if (data.containsKey('quantity_in')) {
      context.handle(
        _quantityInMeta,
        quantityIn.isAcceptableOrUnknown(data['quantity_in']!, _quantityInMeta),
      );
    }
    if (data.containsKey('quantity_remaining')) {
      context.handle(
        _quantityRemainingMeta,
        quantityRemaining.isAcceptableOrUnknown(
          data['quantity_remaining']!,
          _quantityRemainingMeta,
        ),
      );
    }
    if (data.containsKey('unit_cost')) {
      context.handle(
        _unitCostMeta,
        unitCost.isAcceptableOrUnknown(data['unit_cost']!, _unitCostMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductInventoryBatchesLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductInventoryBatchesLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      productVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_variant_id'],
      ),
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      entryDatetime:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}entry_datetime'],
          )!,
      sourceType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}source_type'],
          )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      sellingPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}selling_price'],
          )!,
      quantityIn:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantity_in'],
          )!,
      quantityRemaining:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantity_remaining'],
          )!,
      unitCost:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}unit_cost'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProductInventoryBatchesLocalTable createAlias(String alias) {
    return $ProductInventoryBatchesLocalTable(attachedDatabase, alias);
  }
}

class ProductInventoryBatchesLocalData extends DataClass
    implements Insertable<ProductInventoryBatchesLocalData> {
  final int id;
  final int? productId;
  final int? productVariantId;
  final int outletId;
  final DateTime entryDatetime;
  final String sourceType;
  final int? sourceId;
  final double sellingPrice;
  final double quantityIn;
  final double quantityRemaining;
  final double unitCost;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const ProductInventoryBatchesLocalData({
    required this.id,
    this.productId,
    this.productVariantId,
    required this.outletId,
    required this.entryDatetime,
    required this.sourceType,
    this.sourceId,
    required this.sellingPrice,
    required this.quantityIn,
    required this.quantityRemaining,
    required this.unitCost,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    if (!nullToAbsent || productVariantId != null) {
      map['product_variant_id'] = Variable<int>(productVariantId);
    }
    map['outlet_id'] = Variable<int>(outletId);
    map['entry_datetime'] = Variable<DateTime>(entryDatetime);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    map['selling_price'] = Variable<double>(sellingPrice);
    map['quantity_in'] = Variable<double>(quantityIn);
    map['quantity_remaining'] = Variable<double>(quantityRemaining);
    map['unit_cost'] = Variable<double>(unitCost);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProductInventoryBatchesLocalCompanion toCompanion(bool nullToAbsent) {
    return ProductInventoryBatchesLocalCompanion(
      id: Value(id),
      productId:
          productId == null && nullToAbsent
              ? const Value.absent()
              : Value(productId),
      productVariantId:
          productVariantId == null && nullToAbsent
              ? const Value.absent()
              : Value(productVariantId),
      outletId: Value(outletId),
      entryDatetime: Value(entryDatetime),
      sourceType: Value(sourceType),
      sourceId:
          sourceId == null && nullToAbsent
              ? const Value.absent()
              : Value(sourceId),
      sellingPrice: Value(sellingPrice),
      quantityIn: Value(quantityIn),
      quantityRemaining: Value(quantityRemaining),
      unitCost: Value(unitCost),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt:
          createdAt == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory ProductInventoryBatchesLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductInventoryBatchesLocalData(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int?>(json['product_id']),
      productVariantId: serializer.fromJson<int?>(json['product_variant_id']),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      entryDatetime: serializer.fromJson<DateTime>(json['entry_datetime']),
      sourceType: serializer.fromJson<String>(json['source_type']),
      sourceId: serializer.fromJson<int?>(json['source_id']),
      sellingPrice: serializer.fromJson<double>(json['selling_price']),
      quantityIn: serializer.fromJson<double>(json['quantity_in']),
      quantityRemaining: serializer.fromJson<double>(
        json['quantity_remaining'],
      ),
      unitCost: serializer.fromJson<double>(json['unit_cost']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime?>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'product_id': serializer.toJson<int?>(productId),
      'product_variant_id': serializer.toJson<int?>(productVariantId),
      'outlet_id': serializer.toJson<int>(outletId),
      'entry_datetime': serializer.toJson<DateTime>(entryDatetime),
      'source_type': serializer.toJson<String>(sourceType),
      'source_id': serializer.toJson<int?>(sourceId),
      'selling_price': serializer.toJson<double>(sellingPrice),
      'quantity_in': serializer.toJson<double>(quantityIn),
      'quantity_remaining': serializer.toJson<double>(quantityRemaining),
      'unit_cost': serializer.toJson<double>(unitCost),
      'notes': serializer.toJson<String?>(notes),
      'created_at': serializer.toJson<DateTime?>(createdAt),
      'updated_at': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProductInventoryBatchesLocalData copyWith({
    int? id,
    Value<int?> productId = const Value.absent(),
    Value<int?> productVariantId = const Value.absent(),
    int? outletId,
    DateTime? entryDatetime,
    String? sourceType,
    Value<int?> sourceId = const Value.absent(),
    double? sellingPrice,
    double? quantityIn,
    double? quantityRemaining,
    double? unitCost,
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProductInventoryBatchesLocalData(
    id: id ?? this.id,
    productId: productId.present ? productId.value : this.productId,
    productVariantId:
        productVariantId.present
            ? productVariantId.value
            : this.productVariantId,
    outletId: outletId ?? this.outletId,
    entryDatetime: entryDatetime ?? this.entryDatetime,
    sourceType: sourceType ?? this.sourceType,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    quantityIn: quantityIn ?? this.quantityIn,
    quantityRemaining: quantityRemaining ?? this.quantityRemaining,
    unitCost: unitCost ?? this.unitCost,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProductInventoryBatchesLocalData copyWithCompanion(
    ProductInventoryBatchesLocalCompanion data,
  ) {
    return ProductInventoryBatchesLocalData(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      productVariantId:
          data.productVariantId.present
              ? data.productVariantId.value
              : this.productVariantId,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      entryDatetime:
          data.entryDatetime.present
              ? data.entryDatetime.value
              : this.entryDatetime,
      sourceType:
          data.sourceType.present ? data.sourceType.value : this.sourceType,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sellingPrice:
          data.sellingPrice.present
              ? data.sellingPrice.value
              : this.sellingPrice,
      quantityIn:
          data.quantityIn.present ? data.quantityIn.value : this.quantityIn,
      quantityRemaining:
          data.quantityRemaining.present
              ? data.quantityRemaining.value
              : this.quantityRemaining,
      unitCost: data.unitCost.present ? data.unitCost.value : this.unitCost,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductInventoryBatchesLocalData(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('outletId: $outletId, ')
          ..write('entryDatetime: $entryDatetime, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('quantityIn: $quantityIn, ')
          ..write('quantityRemaining: $quantityRemaining, ')
          ..write('unitCost: $unitCost, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    productVariantId,
    outletId,
    entryDatetime,
    sourceType,
    sourceId,
    sellingPrice,
    quantityIn,
    quantityRemaining,
    unitCost,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductInventoryBatchesLocalData &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.productVariantId == this.productVariantId &&
          other.outletId == this.outletId &&
          other.entryDatetime == this.entryDatetime &&
          other.sourceType == this.sourceType &&
          other.sourceId == this.sourceId &&
          other.sellingPrice == this.sellingPrice &&
          other.quantityIn == this.quantityIn &&
          other.quantityRemaining == this.quantityRemaining &&
          other.unitCost == this.unitCost &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductInventoryBatchesLocalCompanion
    extends UpdateCompanion<ProductInventoryBatchesLocalData> {
  final Value<int> id;
  final Value<int?> productId;
  final Value<int?> productVariantId;
  final Value<int> outletId;
  final Value<DateTime> entryDatetime;
  final Value<String> sourceType;
  final Value<int?> sourceId;
  final Value<double> sellingPrice;
  final Value<double> quantityIn;
  final Value<double> quantityRemaining;
  final Value<double> unitCost;
  final Value<String?> notes;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const ProductInventoryBatchesLocalCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    this.outletId = const Value.absent(),
    this.entryDatetime = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.quantityIn = const Value.absent(),
    this.quantityRemaining = const Value.absent(),
    this.unitCost = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProductInventoryBatchesLocalCompanion.insert({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    required int outletId,
    required DateTime entryDatetime,
    required String sourceType,
    this.sourceId = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.quantityIn = const Value.absent(),
    this.quantityRemaining = const Value.absent(),
    this.unitCost = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : outletId = Value(outletId),
       entryDatetime = Value(entryDatetime),
       sourceType = Value(sourceType);
  static Insertable<ProductInventoryBatchesLocalData> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<int>? productVariantId,
    Expression<int>? outletId,
    Expression<DateTime>? entryDatetime,
    Expression<String>? sourceType,
    Expression<int>? sourceId,
    Expression<double>? sellingPrice,
    Expression<double>? quantityIn,
    Expression<double>? quantityRemaining,
    Expression<double>? unitCost,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (productVariantId != null) 'product_variant_id': productVariantId,
      if (outletId != null) 'outlet_id': outletId,
      if (entryDatetime != null) 'entry_datetime': entryDatetime,
      if (sourceType != null) 'source_type': sourceType,
      if (sourceId != null) 'source_id': sourceId,
      if (sellingPrice != null) 'selling_price': sellingPrice,
      if (quantityIn != null) 'quantity_in': quantityIn,
      if (quantityRemaining != null) 'quantity_remaining': quantityRemaining,
      if (unitCost != null) 'unit_cost': unitCost,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProductInventoryBatchesLocalCompanion copyWith({
    Value<int>? id,
    Value<int?>? productId,
    Value<int?>? productVariantId,
    Value<int>? outletId,
    Value<DateTime>? entryDatetime,
    Value<String>? sourceType,
    Value<int?>? sourceId,
    Value<double>? sellingPrice,
    Value<double>? quantityIn,
    Value<double>? quantityRemaining,
    Value<double>? unitCost,
    Value<String?>? notes,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProductInventoryBatchesLocalCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      outletId: outletId ?? this.outletId,
      entryDatetime: entryDatetime ?? this.entryDatetime,
      sourceType: sourceType ?? this.sourceType,
      sourceId: sourceId ?? this.sourceId,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantityIn: quantityIn ?? this.quantityIn,
      quantityRemaining: quantityRemaining ?? this.quantityRemaining,
      unitCost: unitCost ?? this.unitCost,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (productVariantId.present) {
      map['product_variant_id'] = Variable<int>(productVariantId.value);
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (entryDatetime.present) {
      map['entry_datetime'] = Variable<DateTime>(entryDatetime.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (sellingPrice.present) {
      map['selling_price'] = Variable<double>(sellingPrice.value);
    }
    if (quantityIn.present) {
      map['quantity_in'] = Variable<double>(quantityIn.value);
    }
    if (quantityRemaining.present) {
      map['quantity_remaining'] = Variable<double>(quantityRemaining.value);
    }
    if (unitCost.present) {
      map['unit_cost'] = Variable<double>(unitCost.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductInventoryBatchesLocalCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('outletId: $outletId, ')
          ..write('entryDatetime: $entryDatetime, ')
          ..write('sourceType: $sourceType, ')
          ..write('sourceId: $sourceId, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('quantityIn: $quantityIn, ')
          ..write('quantityRemaining: $quantityRemaining, ')
          ..write('unitCost: $unitCost, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $CategoryLocalTable extends db.CategoryLocal
    with TableInfo<$CategoryLocalTable, CategoryLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameCategoryMeta = const VerificationMeta(
    'nameCategory',
  );
  @override
  late final GeneratedColumn<String> nameCategory = GeneratedColumn<String>(
    'name_category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxSettingIdMeta = const VerificationMeta(
    'taxSettingId',
  );
  @override
  late final GeneratedColumn<int> taxSettingId = GeneratedColumn<int>(
    'tax_setting_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nameCategory, taxSettingId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name_category')) {
      context.handle(
        _nameCategoryMeta,
        nameCategory.isAcceptableOrUnknown(
          data['name_category']!,
          _nameCategoryMeta,
        ),
      );
    }
    if (data.containsKey('tax_setting_id')) {
      context.handle(
        _taxSettingIdMeta,
        taxSettingId.isAcceptableOrUnknown(
          data['tax_setting_id']!,
          _taxSettingIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      nameCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_category'],
      ),
      taxSettingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_setting_id'],
      ),
    );
  }

  @override
  $CategoryLocalTable createAlias(String alias) {
    return $CategoryLocalTable(attachedDatabase, alias);
  }
}

class CategoryLocalData extends DataClass
    implements Insertable<CategoryLocalData> {
  final int id;
  final String? nameCategory;
  final int? taxSettingId;
  const CategoryLocalData({
    required this.id,
    this.nameCategory,
    this.taxSettingId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || nameCategory != null) {
      map['name_category'] = Variable<String>(nameCategory);
    }
    if (!nullToAbsent || taxSettingId != null) {
      map['tax_setting_id'] = Variable<int>(taxSettingId);
    }
    return map;
  }

  CategoryLocalCompanion toCompanion(bool nullToAbsent) {
    return CategoryLocalCompanion(
      id: Value(id),
      nameCategory:
          nameCategory == null && nullToAbsent
              ? const Value.absent()
              : Value(nameCategory),
      taxSettingId:
          taxSettingId == null && nullToAbsent
              ? const Value.absent()
              : Value(taxSettingId),
    );
  }

  factory CategoryLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryLocalData(
      id: serializer.fromJson<int>(json['id']),
      nameCategory: serializer.fromJson<String?>(json['name_category']),
      taxSettingId: serializer.fromJson<int?>(json['tax_setting_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name_category': serializer.toJson<String?>(nameCategory),
      'tax_setting_id': serializer.toJson<int?>(taxSettingId),
    };
  }

  CategoryLocalData copyWith({
    int? id,
    Value<String?> nameCategory = const Value.absent(),
    Value<int?> taxSettingId = const Value.absent(),
  }) => CategoryLocalData(
    id: id ?? this.id,
    nameCategory: nameCategory.present ? nameCategory.value : this.nameCategory,
    taxSettingId: taxSettingId.present ? taxSettingId.value : this.taxSettingId,
  );
  CategoryLocalData copyWithCompanion(CategoryLocalCompanion data) {
    return CategoryLocalData(
      id: data.id.present ? data.id.value : this.id,
      nameCategory:
          data.nameCategory.present
              ? data.nameCategory.value
              : this.nameCategory,
      taxSettingId:
          data.taxSettingId.present
              ? data.taxSettingId.value
              : this.taxSettingId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryLocalData(')
          ..write('id: $id, ')
          ..write('nameCategory: $nameCategory, ')
          ..write('taxSettingId: $taxSettingId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nameCategory, taxSettingId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryLocalData &&
          other.id == this.id &&
          other.nameCategory == this.nameCategory &&
          other.taxSettingId == this.taxSettingId);
}

class CategoryLocalCompanion extends UpdateCompanion<CategoryLocalData> {
  final Value<int> id;
  final Value<String?> nameCategory;
  final Value<int?> taxSettingId;
  const CategoryLocalCompanion({
    this.id = const Value.absent(),
    this.nameCategory = const Value.absent(),
    this.taxSettingId = const Value.absent(),
  });
  CategoryLocalCompanion.insert({
    this.id = const Value.absent(),
    this.nameCategory = const Value.absent(),
    this.taxSettingId = const Value.absent(),
  });
  static Insertable<CategoryLocalData> custom({
    Expression<int>? id,
    Expression<String>? nameCategory,
    Expression<int>? taxSettingId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nameCategory != null) 'name_category': nameCategory,
      if (taxSettingId != null) 'tax_setting_id': taxSettingId,
    });
  }

  CategoryLocalCompanion copyWith({
    Value<int>? id,
    Value<String?>? nameCategory,
    Value<int?>? taxSettingId,
  }) {
    return CategoryLocalCompanion(
      id: id ?? this.id,
      nameCategory: nameCategory ?? this.nameCategory,
      taxSettingId: taxSettingId ?? this.taxSettingId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nameCategory.present) {
      map['name_category'] = Variable<String>(nameCategory.value);
    }
    if (taxSettingId.present) {
      map['tax_setting_id'] = Variable<int>(taxSettingId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryLocalCompanion(')
          ..write('id: $id, ')
          ..write('nameCategory: $nameCategory, ')
          ..write('taxSettingId: $taxSettingId')
          ..write(')'))
        .toString();
  }
}

class $ProductVariantLocalTable extends db.ProductVariantLocal
    with TableInfo<$ProductVariantLocalTable, ProductVariantLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductVariantLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _variantNameMeta = const VerificationMeta(
    'variantName',
  );
  @override
  late final GeneratedColumn<String> variantName = GeneratedColumn<String>(
    'variant_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minStockAlertMeta = const VerificationMeta(
    'minStockAlert',
  );
  @override
  late final GeneratedColumn<double> minStockAlert = GeneratedColumn<double>(
    'min_stock_alert',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hasTieredPricingMeta = const VerificationMeta(
    'hasTieredPricing',
  );
  @override
  late final GeneratedColumn<bool> hasTieredPricing = GeneratedColumn<bool>(
    'has_tiered_pricing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_tiered_pricing" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    sku,
    variantName,
    minStockAlert,
    image,
    isActive,
    hasTieredPricing,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_variant_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductVariantLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    } else if (isInserting) {
      context.missing(_skuMeta);
    }
    if (data.containsKey('variant_name')) {
      context.handle(
        _variantNameMeta,
        variantName.isAcceptableOrUnknown(
          data['variant_name']!,
          _variantNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variantNameMeta);
    }
    if (data.containsKey('min_stock_alert')) {
      context.handle(
        _minStockAlertMeta,
        minStockAlert.isAcceptableOrUnknown(
          data['min_stock_alert']!,
          _minStockAlertMeta,
        ),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('has_tiered_pricing')) {
      context.handle(
        _hasTieredPricingMeta,
        hasTieredPricing.isAcceptableOrUnknown(
          data['has_tiered_pricing']!,
          _hasTieredPricingMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductVariantLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductVariantLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      productId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}product_id'],
          )!,
      sku:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}sku'],
          )!,
      variantName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}variant_name'],
          )!,
      minStockAlert: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_stock_alert'],
      ),
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      isActive:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_active'],
          )!,
      hasTieredPricing:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}has_tiered_pricing'],
          )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProductVariantLocalTable createAlias(String alias) {
    return $ProductVariantLocalTable(attachedDatabase, alias);
  }
}

class ProductVariantLocalData extends DataClass
    implements Insertable<ProductVariantLocalData> {
  final int id;
  final int productId;
  final String sku;
  final String variantName;
  final double? minStockAlert;
  final String? image;
  final bool isActive;
  final bool hasTieredPricing;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const ProductVariantLocalData({
    required this.id,
    required this.productId,
    required this.sku,
    required this.variantName,
    this.minStockAlert,
    this.image,
    required this.isActive,
    required this.hasTieredPricing,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<int>(productId);
    map['sku'] = Variable<String>(sku);
    map['variant_name'] = Variable<String>(variantName);
    if (!nullToAbsent || minStockAlert != null) {
      map['min_stock_alert'] = Variable<double>(minStockAlert);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['has_tiered_pricing'] = Variable<bool>(hasTieredPricing);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProductVariantLocalCompanion toCompanion(bool nullToAbsent) {
    return ProductVariantLocalCompanion(
      id: Value(id),
      productId: Value(productId),
      sku: Value(sku),
      variantName: Value(variantName),
      minStockAlert:
          minStockAlert == null && nullToAbsent
              ? const Value.absent()
              : Value(minStockAlert),
      image:
          image == null && nullToAbsent ? const Value.absent() : Value(image),
      isActive: Value(isActive),
      hasTieredPricing: Value(hasTieredPricing),
      createdAt:
          createdAt == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory ProductVariantLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductVariantLocalData(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<int>(json['product_id']),
      sku: serializer.fromJson<String>(json['sku']),
      variantName: serializer.fromJson<String>(json['variant_name']),
      minStockAlert: serializer.fromJson<double?>(json['min_stock_alert']),
      image: serializer.fromJson<String?>(json['image']),
      isActive: serializer.fromJson<bool>(json['is_active']),
      hasTieredPricing: serializer.fromJson<bool>(json['has_tiered_pricing']),
      createdAt: serializer.fromJson<DateTime?>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'product_id': serializer.toJson<int>(productId),
      'sku': serializer.toJson<String>(sku),
      'variant_name': serializer.toJson<String>(variantName),
      'min_stock_alert': serializer.toJson<double?>(minStockAlert),
      'image': serializer.toJson<String?>(image),
      'is_active': serializer.toJson<bool>(isActive),
      'has_tiered_pricing': serializer.toJson<bool>(hasTieredPricing),
      'created_at': serializer.toJson<DateTime?>(createdAt),
      'updated_at': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProductVariantLocalData copyWith({
    int? id,
    int? productId,
    String? sku,
    String? variantName,
    Value<double?> minStockAlert = const Value.absent(),
    Value<String?> image = const Value.absent(),
    bool? isActive,
    bool? hasTieredPricing,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProductVariantLocalData(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    sku: sku ?? this.sku,
    variantName: variantName ?? this.variantName,
    minStockAlert:
        minStockAlert.present ? minStockAlert.value : this.minStockAlert,
    image: image.present ? image.value : this.image,
    isActive: isActive ?? this.isActive,
    hasTieredPricing: hasTieredPricing ?? this.hasTieredPricing,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProductVariantLocalData copyWithCompanion(ProductVariantLocalCompanion data) {
    return ProductVariantLocalData(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      sku: data.sku.present ? data.sku.value : this.sku,
      variantName:
          data.variantName.present ? data.variantName.value : this.variantName,
      minStockAlert:
          data.minStockAlert.present
              ? data.minStockAlert.value
              : this.minStockAlert,
      image: data.image.present ? data.image.value : this.image,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      hasTieredPricing:
          data.hasTieredPricing.present
              ? data.hasTieredPricing.value
              : this.hasTieredPricing,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantLocalData(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('sku: $sku, ')
          ..write('variantName: $variantName, ')
          ..write('minStockAlert: $minStockAlert, ')
          ..write('image: $image, ')
          ..write('isActive: $isActive, ')
          ..write('hasTieredPricing: $hasTieredPricing, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    sku,
    variantName,
    minStockAlert,
    image,
    isActive,
    hasTieredPricing,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductVariantLocalData &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.sku == this.sku &&
          other.variantName == this.variantName &&
          other.minStockAlert == this.minStockAlert &&
          other.image == this.image &&
          other.isActive == this.isActive &&
          other.hasTieredPricing == this.hasTieredPricing &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductVariantLocalCompanion
    extends UpdateCompanion<ProductVariantLocalData> {
  final Value<int> id;
  final Value<int> productId;
  final Value<String> sku;
  final Value<String> variantName;
  final Value<double?> minStockAlert;
  final Value<String?> image;
  final Value<bool> isActive;
  final Value<bool> hasTieredPricing;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const ProductVariantLocalCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.sku = const Value.absent(),
    this.variantName = const Value.absent(),
    this.minStockAlert = const Value.absent(),
    this.image = const Value.absent(),
    this.isActive = const Value.absent(),
    this.hasTieredPricing = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProductVariantLocalCompanion.insert({
    this.id = const Value.absent(),
    required int productId,
    required String sku,
    required String variantName,
    this.minStockAlert = const Value.absent(),
    this.image = const Value.absent(),
    this.isActive = const Value.absent(),
    this.hasTieredPricing = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : productId = Value(productId),
       sku = Value(sku),
       variantName = Value(variantName);
  static Insertable<ProductVariantLocalData> custom({
    Expression<int>? id,
    Expression<int>? productId,
    Expression<String>? sku,
    Expression<String>? variantName,
    Expression<double>? minStockAlert,
    Expression<String>? image,
    Expression<bool>? isActive,
    Expression<bool>? hasTieredPricing,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (sku != null) 'sku': sku,
      if (variantName != null) 'variant_name': variantName,
      if (minStockAlert != null) 'min_stock_alert': minStockAlert,
      if (image != null) 'image': image,
      if (isActive != null) 'is_active': isActive,
      if (hasTieredPricing != null) 'has_tiered_pricing': hasTieredPricing,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProductVariantLocalCompanion copyWith({
    Value<int>? id,
    Value<int>? productId,
    Value<String>? sku,
    Value<String>? variantName,
    Value<double?>? minStockAlert,
    Value<String?>? image,
    Value<bool>? isActive,
    Value<bool>? hasTieredPricing,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProductVariantLocalCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      sku: sku ?? this.sku,
      variantName: variantName ?? this.variantName,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      image: image ?? this.image,
      isActive: isActive ?? this.isActive,
      hasTieredPricing: hasTieredPricing ?? this.hasTieredPricing,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (variantName.present) {
      map['variant_name'] = Variable<String>(variantName.value);
    }
    if (minStockAlert.present) {
      map['min_stock_alert'] = Variable<double>(minStockAlert.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (hasTieredPricing.present) {
      map['has_tiered_pricing'] = Variable<bool>(hasTieredPricing.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductVariantLocalCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('sku: $sku, ')
          ..write('variantName: $variantName, ')
          ..write('minStockAlert: $minStockAlert, ')
          ..write('image: $image, ')
          ..write('isActive: $isActive, ')
          ..write('hasTieredPricing: $hasTieredPricing, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductAttributeLocalTable extends db.ProductAttributeLocal
    with TableInfo<$ProductAttributeLocalTable, ProductAttributeLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductAttributeLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _valuesJsonMeta = const VerificationMeta(
    'valuesJson',
  );
  @override
  late final GeneratedColumn<String> valuesJson = GeneratedColumn<String>(
    'values_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    displayName,
    sortOrder,
    isActive,
    valuesJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_attribute_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductAttributeLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('values_json')) {
      context.handle(
        _valuesJsonMeta,
        valuesJson.isAcceptableOrUnknown(data['values_json']!, _valuesJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductAttributeLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductAttributeLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      displayName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}display_name'],
          )!,
      sortOrder:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sort_order'],
          )!,
      isActive:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_active'],
          )!,
      valuesJson:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}values_json'],
          )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $ProductAttributeLocalTable createAlias(String alias) {
    return $ProductAttributeLocalTable(attachedDatabase, alias);
  }
}

class ProductAttributeLocalData extends DataClass
    implements Insertable<ProductAttributeLocalData> {
  final int id;
  final String name;
  final String displayName;
  final int sortOrder;
  final bool isActive;
  final String valuesJson;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const ProductAttributeLocalData({
    required this.id,
    required this.name,
    required this.displayName,
    required this.sortOrder,
    required this.isActive,
    required this.valuesJson,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['display_name'] = Variable<String>(displayName);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_active'] = Variable<bool>(isActive);
    map['values_json'] = Variable<String>(valuesJson);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  ProductAttributeLocalCompanion toCompanion(bool nullToAbsent) {
    return ProductAttributeLocalCompanion(
      id: Value(id),
      name: Value(name),
      displayName: Value(displayName),
      sortOrder: Value(sortOrder),
      isActive: Value(isActive),
      valuesJson: Value(valuesJson),
      createdAt:
          createdAt == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory ProductAttributeLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductAttributeLocalData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      displayName: serializer.fromJson<String>(json['display_name']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      isActive: serializer.fromJson<bool>(json['is_active']),
      valuesJson: serializer.fromJson<String>(json['values_json']),
      createdAt: serializer.fromJson<DateTime?>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'display_name': serializer.toJson<String>(displayName),
      'sort_order': serializer.toJson<int>(sortOrder),
      'is_active': serializer.toJson<bool>(isActive),
      'values_json': serializer.toJson<String>(valuesJson),
      'created_at': serializer.toJson<DateTime?>(createdAt),
      'updated_at': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  ProductAttributeLocalData copyWith({
    int? id,
    String? name,
    String? displayName,
    int? sortOrder,
    bool? isActive,
    String? valuesJson,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => ProductAttributeLocalData(
    id: id ?? this.id,
    name: name ?? this.name,
    displayName: displayName ?? this.displayName,
    sortOrder: sortOrder ?? this.sortOrder,
    isActive: isActive ?? this.isActive,
    valuesJson: valuesJson ?? this.valuesJson,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  ProductAttributeLocalData copyWithCompanion(
    ProductAttributeLocalCompanion data,
  ) {
    return ProductAttributeLocalData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      displayName:
          data.displayName.present ? data.displayName.value : this.displayName,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      valuesJson:
          data.valuesJson.present ? data.valuesJson.value : this.valuesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductAttributeLocalData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayName: $displayName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    displayName,
    sortOrder,
    isActive,
    valuesJson,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductAttributeLocalData &&
          other.id == this.id &&
          other.name == this.name &&
          other.displayName == this.displayName &&
          other.sortOrder == this.sortOrder &&
          other.isActive == this.isActive &&
          other.valuesJson == this.valuesJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ProductAttributeLocalCompanion
    extends UpdateCompanion<ProductAttributeLocalData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> displayName;
  final Value<int> sortOrder;
  final Value<bool> isActive;
  final Value<String> valuesJson;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const ProductAttributeLocalCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.displayName = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.valuesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProductAttributeLocalCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String displayName,
    this.sortOrder = const Value.absent(),
    this.isActive = const Value.absent(),
    this.valuesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : name = Value(name),
       displayName = Value(displayName);
  static Insertable<ProductAttributeLocalData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? displayName,
    Expression<int>? sortOrder,
    Expression<bool>? isActive,
    Expression<String>? valuesJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (displayName != null) 'display_name': displayName,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isActive != null) 'is_active': isActive,
      if (valuesJson != null) 'values_json': valuesJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProductAttributeLocalCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? displayName,
    Value<int>? sortOrder,
    Value<bool>? isActive,
    Value<String>? valuesJson,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return ProductAttributeLocalCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      valuesJson: valuesJson ?? this.valuesJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (valuesJson.present) {
      map['values_json'] = Variable<String>(valuesJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductAttributeLocalCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('displayName: $displayName, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isActive: $isActive, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ProductBundleItemLocalTable extends db.ProductBundleItemLocal
    with TableInfo<$ProductBundleItemLocalTable, ProductBundleItemLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductBundleItemLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _bundleProductIdMeta = const VerificationMeta(
    'bundleProductId',
  );
  @override
  late final GeneratedColumn<int> bundleProductId = GeneratedColumn<int>(
    'bundle_product_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemProductIdMeta = const VerificationMeta(
    'itemProductId',
  );
  @override
  late final GeneratedColumn<int> itemProductId = GeneratedColumn<int>(
    'item_product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _itemVariantIdMeta = const VerificationMeta(
    'itemVariantId',
  );
  @override
  late final GeneratedColumn<int> itemVariantId = GeneratedColumn<int>(
    'item_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_variant_local (id)',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    bundleProductId,
    itemProductId,
    itemVariantId,
    quantity,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_bundle_item_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductBundleItemLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bundle_product_id')) {
      context.handle(
        _bundleProductIdMeta,
        bundleProductId.isAcceptableOrUnknown(
          data['bundle_product_id']!,
          _bundleProductIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bundleProductIdMeta);
    }
    if (data.containsKey('item_product_id')) {
      context.handle(
        _itemProductIdMeta,
        itemProductId.isAcceptableOrUnknown(
          data['item_product_id']!,
          _itemProductIdMeta,
        ),
      );
    }
    if (data.containsKey('item_variant_id')) {
      context.handle(
        _itemVariantIdMeta,
        itemVariantId.isAcceptableOrUnknown(
          data['item_variant_id']!,
          _itemVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductBundleItemLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductBundleItemLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      bundleProductId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}bundle_product_id'],
          )!,
      itemProductId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_product_id'],
      ),
      itemVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_variant_id'],
      ),
      quantity:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantity'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $ProductBundleItemLocalTable createAlias(String alias) {
    return $ProductBundleItemLocalTable(attachedDatabase, alias);
  }
}

class ProductBundleItemLocalData extends DataClass
    implements Insertable<ProductBundleItemLocalData> {
  final int id;
  final int bundleProductId;
  final int? itemProductId;
  final int? itemVariantId;
  final double quantity;
  final String? notes;
  const ProductBundleItemLocalData({
    required this.id,
    required this.bundleProductId,
    this.itemProductId,
    this.itemVariantId,
    required this.quantity,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bundle_product_id'] = Variable<int>(bundleProductId);
    if (!nullToAbsent || itemProductId != null) {
      map['item_product_id'] = Variable<int>(itemProductId);
    }
    if (!nullToAbsent || itemVariantId != null) {
      map['item_variant_id'] = Variable<int>(itemVariantId);
    }
    map['quantity'] = Variable<double>(quantity);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  ProductBundleItemLocalCompanion toCompanion(bool nullToAbsent) {
    return ProductBundleItemLocalCompanion(
      id: Value(id),
      bundleProductId: Value(bundleProductId),
      itemProductId:
          itemProductId == null && nullToAbsent
              ? const Value.absent()
              : Value(itemProductId),
      itemVariantId:
          itemVariantId == null && nullToAbsent
              ? const Value.absent()
              : Value(itemVariantId),
      quantity: Value(quantity),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory ProductBundleItemLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductBundleItemLocalData(
      id: serializer.fromJson<int>(json['id']),
      bundleProductId: serializer.fromJson<int>(json['bundle_product_id']),
      itemProductId: serializer.fromJson<int?>(json['item_product_id']),
      itemVariantId: serializer.fromJson<int?>(json['item_variant_id']),
      quantity: serializer.fromJson<double>(json['quantity']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bundle_product_id': serializer.toJson<int>(bundleProductId),
      'item_product_id': serializer.toJson<int?>(itemProductId),
      'item_variant_id': serializer.toJson<int?>(itemVariantId),
      'quantity': serializer.toJson<double>(quantity),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  ProductBundleItemLocalData copyWith({
    int? id,
    int? bundleProductId,
    Value<int?> itemProductId = const Value.absent(),
    Value<int?> itemVariantId = const Value.absent(),
    double? quantity,
    Value<String?> notes = const Value.absent(),
  }) => ProductBundleItemLocalData(
    id: id ?? this.id,
    bundleProductId: bundleProductId ?? this.bundleProductId,
    itemProductId:
        itemProductId.present ? itemProductId.value : this.itemProductId,
    itemVariantId:
        itemVariantId.present ? itemVariantId.value : this.itemVariantId,
    quantity: quantity ?? this.quantity,
    notes: notes.present ? notes.value : this.notes,
  );
  ProductBundleItemLocalData copyWithCompanion(
    ProductBundleItemLocalCompanion data,
  ) {
    return ProductBundleItemLocalData(
      id: data.id.present ? data.id.value : this.id,
      bundleProductId:
          data.bundleProductId.present
              ? data.bundleProductId.value
              : this.bundleProductId,
      itemProductId:
          data.itemProductId.present
              ? data.itemProductId.value
              : this.itemProductId,
      itemVariantId:
          data.itemVariantId.present
              ? data.itemVariantId.value
              : this.itemVariantId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductBundleItemLocalData(')
          ..write('id: $id, ')
          ..write('bundleProductId: $bundleProductId, ')
          ..write('itemProductId: $itemProductId, ')
          ..write('itemVariantId: $itemVariantId, ')
          ..write('quantity: $quantity, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    bundleProductId,
    itemProductId,
    itemVariantId,
    quantity,
    notes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductBundleItemLocalData &&
          other.id == this.id &&
          other.bundleProductId == this.bundleProductId &&
          other.itemProductId == this.itemProductId &&
          other.itemVariantId == this.itemVariantId &&
          other.quantity == this.quantity &&
          other.notes == this.notes);
}

class ProductBundleItemLocalCompanion
    extends UpdateCompanion<ProductBundleItemLocalData> {
  final Value<int> id;
  final Value<int> bundleProductId;
  final Value<int?> itemProductId;
  final Value<int?> itemVariantId;
  final Value<double> quantity;
  final Value<String?> notes;
  const ProductBundleItemLocalCompanion({
    this.id = const Value.absent(),
    this.bundleProductId = const Value.absent(),
    this.itemProductId = const Value.absent(),
    this.itemVariantId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.notes = const Value.absent(),
  });
  ProductBundleItemLocalCompanion.insert({
    this.id = const Value.absent(),
    required int bundleProductId,
    this.itemProductId = const Value.absent(),
    this.itemVariantId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.notes = const Value.absent(),
  }) : bundleProductId = Value(bundleProductId);
  static Insertable<ProductBundleItemLocalData> custom({
    Expression<int>? id,
    Expression<int>? bundleProductId,
    Expression<int>? itemProductId,
    Expression<int>? itemVariantId,
    Expression<double>? quantity,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bundleProductId != null) 'bundle_product_id': bundleProductId,
      if (itemProductId != null) 'item_product_id': itemProductId,
      if (itemVariantId != null) 'item_variant_id': itemVariantId,
      if (quantity != null) 'quantity': quantity,
      if (notes != null) 'notes': notes,
    });
  }

  ProductBundleItemLocalCompanion copyWith({
    Value<int>? id,
    Value<int>? bundleProductId,
    Value<int?>? itemProductId,
    Value<int?>? itemVariantId,
    Value<double>? quantity,
    Value<String?>? notes,
  }) {
    return ProductBundleItemLocalCompanion(
      id: id ?? this.id,
      bundleProductId: bundleProductId ?? this.bundleProductId,
      itemProductId: itemProductId ?? this.itemProductId,
      itemVariantId: itemVariantId ?? this.itemVariantId,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bundleProductId.present) {
      map['bundle_product_id'] = Variable<int>(bundleProductId.value);
    }
    if (itemProductId.present) {
      map['item_product_id'] = Variable<int>(itemProductId.value);
    }
    if (itemVariantId.present) {
      map['item_variant_id'] = Variable<int>(itemVariantId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductBundleItemLocalCompanion(')
          ..write('id: $id, ')
          ..write('bundleProductId: $bundleProductId, ')
          ..write('itemProductId: $itemProductId, ')
          ..write('itemVariantId: $itemVariantId, ')
          ..write('quantity: $quantity, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $PaymentMethodsTable extends db.PaymentMethods
    with TableInfo<$PaymentMethodsTable, PaymentMethod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentMethodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qr_imageMeta = const VerificationMeta(
    'qr_image',
  );
  @override
  late final GeneratedColumn<String> qr_image = GeneratedColumn<String>(
    'qr_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bank_nameMeta = const VerificationMeta(
    'bank_name',
  );
  @override
  late final GeneratedColumn<String> bank_name = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _account_numberMeta = const VerificationMeta(
    'account_number',
  );
  @override
  late final GeneratedColumn<String> account_number = GeneratedColumn<String>(
    'account_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _account_nameMeta = const VerificationMeta(
    'account_name',
  );
  @override
  late final GeneratedColumn<String> account_name = GeneratedColumn<String>(
    'account_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _is_activeMeta = const VerificationMeta(
    'is_active',
  );
  @override
  late final GeneratedColumn<bool> is_active = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _sort_orderMeta = const VerificationMeta(
    'sort_order',
  );
  @override
  late final GeneratedColumn<int> sort_order = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _created_atMeta = const VerificationMeta(
    'created_at',
  );
  @override
  late final GeneratedColumn<DateTime> created_at = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updated_atMeta = const VerificationMeta(
    'updated_at',
  );
  @override
  late final GeneratedColumn<DateTime> updated_at = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    name,
    qr_image,
    bank_name,
    account_number,
    account_name,
    is_active,
    sort_order,
    created_at,
    updated_at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_methods';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentMethod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('qr_image')) {
      context.handle(
        _qr_imageMeta,
        qr_image.isAcceptableOrUnknown(data['qr_image']!, _qr_imageMeta),
      );
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bank_nameMeta,
        bank_name.isAcceptableOrUnknown(data['bank_name']!, _bank_nameMeta),
      );
    }
    if (data.containsKey('account_number')) {
      context.handle(
        _account_numberMeta,
        account_number.isAcceptableOrUnknown(
          data['account_number']!,
          _account_numberMeta,
        ),
      );
    }
    if (data.containsKey('account_name')) {
      context.handle(
        _account_nameMeta,
        account_name.isAcceptableOrUnknown(
          data['account_name']!,
          _account_nameMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _is_activeMeta,
        is_active.isAcceptableOrUnknown(data['is_active']!, _is_activeMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sort_orderMeta,
        sort_order.isAcceptableOrUnknown(data['sort_order']!, _sort_orderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _created_atMeta,
        created_at.isAcceptableOrUnknown(data['created_at']!, _created_atMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updated_atMeta,
        updated_at.isAcceptableOrUnknown(data['updated_at']!, _updated_atMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentMethod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentMethod(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      type:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}type'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      qr_image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}qr_image'],
      ),
      bank_name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      ),
      account_number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_number'],
      ),
      account_name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_name'],
      ),
      is_active:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_active'],
          )!,
      sort_order:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}sort_order'],
          )!,
      created_at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updated_at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $PaymentMethodsTable createAlias(String alias) {
    return $PaymentMethodsTable(attachedDatabase, alias);
  }
}

class PaymentMethod extends DataClass implements Insertable<PaymentMethod> {
  final int id;
  final String type;
  final String name;
  final String? qr_image;
  final String? bank_name;
  final String? account_number;
  final String? account_name;
  final bool is_active;
  final int sort_order;
  final DateTime? created_at;
  final DateTime? updated_at;
  const PaymentMethod({
    required this.id,
    required this.type,
    required this.name,
    this.qr_image,
    this.bank_name,
    this.account_number,
    this.account_name,
    required this.is_active,
    required this.sort_order,
    this.created_at,
    this.updated_at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || qr_image != null) {
      map['qr_image'] = Variable<String>(qr_image);
    }
    if (!nullToAbsent || bank_name != null) {
      map['bank_name'] = Variable<String>(bank_name);
    }
    if (!nullToAbsent || account_number != null) {
      map['account_number'] = Variable<String>(account_number);
    }
    if (!nullToAbsent || account_name != null) {
      map['account_name'] = Variable<String>(account_name);
    }
    map['is_active'] = Variable<bool>(is_active);
    map['sort_order'] = Variable<int>(sort_order);
    if (!nullToAbsent || created_at != null) {
      map['created_at'] = Variable<DateTime>(created_at);
    }
    if (!nullToAbsent || updated_at != null) {
      map['updated_at'] = Variable<DateTime>(updated_at);
    }
    return map;
  }

  PaymentMethodsCompanion toCompanion(bool nullToAbsent) {
    return PaymentMethodsCompanion(
      id: Value(id),
      type: Value(type),
      name: Value(name),
      qr_image:
          qr_image == null && nullToAbsent
              ? const Value.absent()
              : Value(qr_image),
      bank_name:
          bank_name == null && nullToAbsent
              ? const Value.absent()
              : Value(bank_name),
      account_number:
          account_number == null && nullToAbsent
              ? const Value.absent()
              : Value(account_number),
      account_name:
          account_name == null && nullToAbsent
              ? const Value.absent()
              : Value(account_name),
      is_active: Value(is_active),
      sort_order: Value(sort_order),
      created_at:
          created_at == null && nullToAbsent
              ? const Value.absent()
              : Value(created_at),
      updated_at:
          updated_at == null && nullToAbsent
              ? const Value.absent()
              : Value(updated_at),
    );
  }

  factory PaymentMethod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentMethod(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      qr_image: serializer.fromJson<String?>(json['qr_image']),
      bank_name: serializer.fromJson<String?>(json['bank_name']),
      account_number: serializer.fromJson<String?>(json['account_number']),
      account_name: serializer.fromJson<String?>(json['account_name']),
      is_active: serializer.fromJson<bool>(json['is_active']),
      sort_order: serializer.fromJson<int>(json['sort_order']),
      created_at: serializer.fromJson<DateTime?>(json['created_at']),
      updated_at: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'qr_image': serializer.toJson<String?>(qr_image),
      'bank_name': serializer.toJson<String?>(bank_name),
      'account_number': serializer.toJson<String?>(account_number),
      'account_name': serializer.toJson<String?>(account_name),
      'is_active': serializer.toJson<bool>(is_active),
      'sort_order': serializer.toJson<int>(sort_order),
      'created_at': serializer.toJson<DateTime?>(created_at),
      'updated_at': serializer.toJson<DateTime?>(updated_at),
    };
  }

  PaymentMethod copyWith({
    int? id,
    String? type,
    String? name,
    Value<String?> qr_image = const Value.absent(),
    Value<String?> bank_name = const Value.absent(),
    Value<String?> account_number = const Value.absent(),
    Value<String?> account_name = const Value.absent(),
    bool? is_active,
    int? sort_order,
    Value<DateTime?> created_at = const Value.absent(),
    Value<DateTime?> updated_at = const Value.absent(),
  }) => PaymentMethod(
    id: id ?? this.id,
    type: type ?? this.type,
    name: name ?? this.name,
    qr_image: qr_image.present ? qr_image.value : this.qr_image,
    bank_name: bank_name.present ? bank_name.value : this.bank_name,
    account_number:
        account_number.present ? account_number.value : this.account_number,
    account_name: account_name.present ? account_name.value : this.account_name,
    is_active: is_active ?? this.is_active,
    sort_order: sort_order ?? this.sort_order,
    created_at: created_at.present ? created_at.value : this.created_at,
    updated_at: updated_at.present ? updated_at.value : this.updated_at,
  );
  PaymentMethod copyWithCompanion(PaymentMethodsCompanion data) {
    return PaymentMethod(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      qr_image: data.qr_image.present ? data.qr_image.value : this.qr_image,
      bank_name: data.bank_name.present ? data.bank_name.value : this.bank_name,
      account_number:
          data.account_number.present
              ? data.account_number.value
              : this.account_number,
      account_name:
          data.account_name.present
              ? data.account_name.value
              : this.account_name,
      is_active: data.is_active.present ? data.is_active.value : this.is_active,
      sort_order:
          data.sort_order.present ? data.sort_order.value : this.sort_order,
      created_at:
          data.created_at.present ? data.created_at.value : this.created_at,
      updated_at:
          data.updated_at.present ? data.updated_at.value : this.updated_at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentMethod(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('qr_image: $qr_image, ')
          ..write('bank_name: $bank_name, ')
          ..write('account_number: $account_number, ')
          ..write('account_name: $account_name, ')
          ..write('is_active: $is_active, ')
          ..write('sort_order: $sort_order, ')
          ..write('created_at: $created_at, ')
          ..write('updated_at: $updated_at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    name,
    qr_image,
    bank_name,
    account_number,
    account_name,
    is_active,
    sort_order,
    created_at,
    updated_at,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentMethod &&
          other.id == this.id &&
          other.type == this.type &&
          other.name == this.name &&
          other.qr_image == this.qr_image &&
          other.bank_name == this.bank_name &&
          other.account_number == this.account_number &&
          other.account_name == this.account_name &&
          other.is_active == this.is_active &&
          other.sort_order == this.sort_order &&
          other.created_at == this.created_at &&
          other.updated_at == this.updated_at);
}

class PaymentMethodsCompanion extends UpdateCompanion<PaymentMethod> {
  final Value<int> id;
  final Value<String> type;
  final Value<String> name;
  final Value<String?> qr_image;
  final Value<String?> bank_name;
  final Value<String?> account_number;
  final Value<String?> account_name;
  final Value<bool> is_active;
  final Value<int> sort_order;
  final Value<DateTime?> created_at;
  final Value<DateTime?> updated_at;
  const PaymentMethodsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.qr_image = const Value.absent(),
    this.bank_name = const Value.absent(),
    this.account_number = const Value.absent(),
    this.account_name = const Value.absent(),
    this.is_active = const Value.absent(),
    this.sort_order = const Value.absent(),
    this.created_at = const Value.absent(),
    this.updated_at = const Value.absent(),
  });
  PaymentMethodsCompanion.insert({
    this.id = const Value.absent(),
    required String type,
    required String name,
    this.qr_image = const Value.absent(),
    this.bank_name = const Value.absent(),
    this.account_number = const Value.absent(),
    this.account_name = const Value.absent(),
    this.is_active = const Value.absent(),
    this.sort_order = const Value.absent(),
    this.created_at = const Value.absent(),
    this.updated_at = const Value.absent(),
  }) : type = Value(type),
       name = Value(name);
  static Insertable<PaymentMethod> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? name,
    Expression<String>? qr_image,
    Expression<String>? bank_name,
    Expression<String>? account_number,
    Expression<String>? account_name,
    Expression<bool>? is_active,
    Expression<int>? sort_order,
    Expression<DateTime>? created_at,
    Expression<DateTime>? updated_at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (qr_image != null) 'qr_image': qr_image,
      if (bank_name != null) 'bank_name': bank_name,
      if (account_number != null) 'account_number': account_number,
      if (account_name != null) 'account_name': account_name,
      if (is_active != null) 'is_active': is_active,
      if (sort_order != null) 'sort_order': sort_order,
      if (created_at != null) 'created_at': created_at,
      if (updated_at != null) 'updated_at': updated_at,
    });
  }

  PaymentMethodsCompanion copyWith({
    Value<int>? id,
    Value<String>? type,
    Value<String>? name,
    Value<String?>? qr_image,
    Value<String?>? bank_name,
    Value<String?>? account_number,
    Value<String?>? account_name,
    Value<bool>? is_active,
    Value<int>? sort_order,
    Value<DateTime?>? created_at,
    Value<DateTime?>? updated_at,
  }) {
    return PaymentMethodsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      qr_image: qr_image ?? this.qr_image,
      bank_name: bank_name ?? this.bank_name,
      account_number: account_number ?? this.account_number,
      account_name: account_name ?? this.account_name,
      is_active: is_active ?? this.is_active,
      sort_order: sort_order ?? this.sort_order,
      created_at: created_at ?? this.created_at,
      updated_at: updated_at ?? this.updated_at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (qr_image.present) {
      map['qr_image'] = Variable<String>(qr_image.value);
    }
    if (bank_name.present) {
      map['bank_name'] = Variable<String>(bank_name.value);
    }
    if (account_number.present) {
      map['account_number'] = Variable<String>(account_number.value);
    }
    if (account_name.present) {
      map['account_name'] = Variable<String>(account_name.value);
    }
    if (is_active.present) {
      map['is_active'] = Variable<bool>(is_active.value);
    }
    if (sort_order.present) {
      map['sort_order'] = Variable<int>(sort_order.value);
    }
    if (created_at.present) {
      map['created_at'] = Variable<DateTime>(created_at.value);
    }
    if (updated_at.present) {
      map['updated_at'] = Variable<DateTime>(updated_at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentMethodsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('qr_image: $qr_image, ')
          ..write('bank_name: $bank_name, ')
          ..write('account_number: $account_number, ')
          ..write('account_name: $account_name, ')
          ..write('is_active: $is_active, ')
          ..write('sort_order: $sort_order, ')
          ..write('created_at: $created_at, ')
          ..write('updated_at: $updated_at')
          ..write(')'))
        .toString();
  }
}

class $PendingRequestTable extends db.PendingRequest
    with TableInfo<$PendingRequestTable, PendingRequestData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingRequestTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, url, body, category, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_request';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingRequestData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingRequestData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingRequestData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      url:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}url'],
          )!,
      body:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}body'],
          )!,
      category:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}category'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $PendingRequestTable createAlias(String alias) {
    return $PendingRequestTable(attachedDatabase, alias);
  }
}

class PendingRequestData extends DataClass
    implements Insertable<PendingRequestData> {
  final int id;
  final String url;
  final String body;
  final String category;
  final DateTime createdAt;
  const PendingRequestData({
    required this.id,
    required this.url,
    required this.body,
    required this.category,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['url'] = Variable<String>(url);
    map['body'] = Variable<String>(body);
    map['category'] = Variable<String>(category);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingRequestCompanion toCompanion(bool nullToAbsent) {
    return PendingRequestCompanion(
      id: Value(id),
      url: Value(url),
      body: Value(body),
      category: Value(category),
      createdAt: Value(createdAt),
    );
  }

  factory PendingRequestData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingRequestData(
      id: serializer.fromJson<int>(json['id']),
      url: serializer.fromJson<String>(json['url']),
      body: serializer.fromJson<String>(json['body']),
      category: serializer.fromJson<String>(json['category']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'url': serializer.toJson<String>(url),
      'body': serializer.toJson<String>(body),
      'category': serializer.toJson<String>(category),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PendingRequestData copyWith({
    int? id,
    String? url,
    String? body,
    String? category,
    DateTime? createdAt,
  }) => PendingRequestData(
    id: id ?? this.id,
    url: url ?? this.url,
    body: body ?? this.body,
    category: category ?? this.category,
    createdAt: createdAt ?? this.createdAt,
  );
  PendingRequestData copyWithCompanion(PendingRequestCompanion data) {
    return PendingRequestData(
      id: data.id.present ? data.id.value : this.id,
      url: data.url.present ? data.url.value : this.url,
      body: data.body.present ? data.body.value : this.body,
      category: data.category.present ? data.category.value : this.category,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingRequestData(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, url, body, category, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingRequestData &&
          other.id == this.id &&
          other.url == this.url &&
          other.body == this.body &&
          other.category == this.category &&
          other.createdAt == this.createdAt);
}

class PendingRequestCompanion extends UpdateCompanion<PendingRequestData> {
  final Value<int> id;
  final Value<String> url;
  final Value<String> body;
  final Value<String> category;
  final Value<DateTime> createdAt;
  const PendingRequestCompanion({
    this.id = const Value.absent(),
    this.url = const Value.absent(),
    this.body = const Value.absent(),
    this.category = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PendingRequestCompanion.insert({
    this.id = const Value.absent(),
    required String url,
    required String body,
    required String category,
    required DateTime createdAt,
  }) : url = Value(url),
       body = Value(body),
       category = Value(category),
       createdAt = Value(createdAt);
  static Insertable<PendingRequestData> custom({
    Expression<int>? id,
    Expression<String>? url,
    Expression<String>? body,
    Expression<String>? category,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (url != null) 'url': url,
      if (body != null) 'body': body,
      if (category != null) 'category': category,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PendingRequestCompanion copyWith({
    Value<int>? id,
    Value<String>? url,
    Value<String>? body,
    Value<String>? category,
    Value<DateTime>? createdAt,
  }) {
    return PendingRequestCompanion(
      id: id ?? this.id,
      url: url ?? this.url,
      body: body ?? this.body,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingRequestCompanion(')
          ..write('id: $id, ')
          ..write('url: $url, ')
          ..write('body: $body, ')
          ..write('category: $category, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTransactionTable extends db.SettingsTransaction
    with TableInfo<$SettingsTransactionTable, SettingsTransactionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTransactionTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _lastQueueNumberMeta = const VerificationMeta(
    'lastQueueNumber',
  );
  @override
  late final GeneratedColumn<int> lastQueueNumber = GeneratedColumn<int>(
    'last_queue_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastQueueDateMeta = const VerificationMeta(
    'lastQueueDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastQueueDate =
      GeneratedColumn<DateTime>(
        'last_queue_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [id, lastQueueNumber, lastQueueDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_transaction';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsTransactionData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_queue_number')) {
      context.handle(
        _lastQueueNumberMeta,
        lastQueueNumber.isAcceptableOrUnknown(
          data['last_queue_number']!,
          _lastQueueNumberMeta,
        ),
      );
    }
    if (data.containsKey('last_queue_date')) {
      context.handle(
        _lastQueueDateMeta,
        lastQueueDate.isAcceptableOrUnknown(
          data['last_queue_date']!,
          _lastQueueDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsTransactionData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsTransactionData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      lastQueueNumber:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}last_queue_number'],
          )!,
      lastQueueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_queue_date'],
      ),
    );
  }

  @override
  $SettingsTransactionTable createAlias(String alias) {
    return $SettingsTransactionTable(attachedDatabase, alias);
  }
}

class SettingsTransactionData extends DataClass
    implements Insertable<SettingsTransactionData> {
  final int id;
  final int lastQueueNumber;
  final DateTime? lastQueueDate;
  const SettingsTransactionData({
    required this.id,
    required this.lastQueueNumber,
    this.lastQueueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['last_queue_number'] = Variable<int>(lastQueueNumber);
    if (!nullToAbsent || lastQueueDate != null) {
      map['last_queue_date'] = Variable<DateTime>(lastQueueDate);
    }
    return map;
  }

  SettingsTransactionCompanion toCompanion(bool nullToAbsent) {
    return SettingsTransactionCompanion(
      id: Value(id),
      lastQueueNumber: Value(lastQueueNumber),
      lastQueueDate:
          lastQueueDate == null && nullToAbsent
              ? const Value.absent()
              : Value(lastQueueDate),
    );
  }

  factory SettingsTransactionData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsTransactionData(
      id: serializer.fromJson<int>(json['id']),
      lastQueueNumber: serializer.fromJson<int>(json['lastQueueNumber']),
      lastQueueDate: serializer.fromJson<DateTime?>(json['lastQueueDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastQueueNumber': serializer.toJson<int>(lastQueueNumber),
      'lastQueueDate': serializer.toJson<DateTime?>(lastQueueDate),
    };
  }

  SettingsTransactionData copyWith({
    int? id,
    int? lastQueueNumber,
    Value<DateTime?> lastQueueDate = const Value.absent(),
  }) => SettingsTransactionData(
    id: id ?? this.id,
    lastQueueNumber: lastQueueNumber ?? this.lastQueueNumber,
    lastQueueDate:
        lastQueueDate.present ? lastQueueDate.value : this.lastQueueDate,
  );
  SettingsTransactionData copyWithCompanion(SettingsTransactionCompanion data) {
    return SettingsTransactionData(
      id: data.id.present ? data.id.value : this.id,
      lastQueueNumber:
          data.lastQueueNumber.present
              ? data.lastQueueNumber.value
              : this.lastQueueNumber,
      lastQueueDate:
          data.lastQueueDate.present
              ? data.lastQueueDate.value
              : this.lastQueueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTransactionData(')
          ..write('id: $id, ')
          ..write('lastQueueNumber: $lastQueueNumber, ')
          ..write('lastQueueDate: $lastQueueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, lastQueueNumber, lastQueueDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsTransactionData &&
          other.id == this.id &&
          other.lastQueueNumber == this.lastQueueNumber &&
          other.lastQueueDate == this.lastQueueDate);
}

class SettingsTransactionCompanion
    extends UpdateCompanion<SettingsTransactionData> {
  final Value<int> id;
  final Value<int> lastQueueNumber;
  final Value<DateTime?> lastQueueDate;
  const SettingsTransactionCompanion({
    this.id = const Value.absent(),
    this.lastQueueNumber = const Value.absent(),
    this.lastQueueDate = const Value.absent(),
  });
  SettingsTransactionCompanion.insert({
    this.id = const Value.absent(),
    this.lastQueueNumber = const Value.absent(),
    this.lastQueueDate = const Value.absent(),
  });
  static Insertable<SettingsTransactionData> custom({
    Expression<int>? id,
    Expression<int>? lastQueueNumber,
    Expression<DateTime>? lastQueueDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastQueueNumber != null) 'last_queue_number': lastQueueNumber,
      if (lastQueueDate != null) 'last_queue_date': lastQueueDate,
    });
  }

  SettingsTransactionCompanion copyWith({
    Value<int>? id,
    Value<int>? lastQueueNumber,
    Value<DateTime?>? lastQueueDate,
  }) {
    return SettingsTransactionCompanion(
      id: id ?? this.id,
      lastQueueNumber: lastQueueNumber ?? this.lastQueueNumber,
      lastQueueDate: lastQueueDate ?? this.lastQueueDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastQueueNumber.present) {
      map['last_queue_number'] = Variable<int>(lastQueueNumber.value);
    }
    if (lastQueueDate.present) {
      map['last_queue_date'] = Variable<DateTime>(lastQueueDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsTransactionCompanion(')
          ..write('id: $id, ')
          ..write('lastQueueNumber: $lastQueueNumber, ')
          ..write('lastQueueDate: $lastQueueDate')
          ..write(')'))
        .toString();
  }
}

class $OutletsLocalTable extends db.OutletsLocal
    with TableInfo<$OutletsLocalTable, OutletsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutletsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outletCodeMeta = const VerificationMeta(
    'outletCode',
  );
  @override
  late final GeneratedColumn<String> outletCode = GeneratedColumn<String>(
    'outlet_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _locationTypeMeta = const VerificationMeta(
    'locationType',
  );
  @override
  late final GeneratedColumn<String> locationType = GeneratedColumn<String>(
    'location_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('outlet'),
  );
  static const VerificationMeta _imageMeta = const VerificationMeta('image');
  @override
  late final GeneratedColumn<String> image = GeneratedColumn<String>(
    'image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logoBytesMeta = const VerificationMeta(
    'logoBytes',
  );
  @override
  late final GeneratedColumn<Uint8List> logoBytes = GeneratedColumn<Uint8List>(
    'logo_bytes',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    outletCode,
    locationType,
    image,
    logoBytes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outlets_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutletsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('outlet_code')) {
      context.handle(
        _outletCodeMeta,
        outletCode.isAcceptableOrUnknown(data['outlet_code']!, _outletCodeMeta),
      );
    }
    if (data.containsKey('location_type')) {
      context.handle(
        _locationTypeMeta,
        locationType.isAcceptableOrUnknown(
          data['location_type']!,
          _locationTypeMeta,
        ),
      );
    }
    if (data.containsKey('image')) {
      context.handle(
        _imageMeta,
        image.isAcceptableOrUnknown(data['image']!, _imageMeta),
      );
    }
    if (data.containsKey('logo_bytes')) {
      context.handle(
        _logoBytesMeta,
        logoBytes.isAcceptableOrUnknown(data['logo_bytes']!, _logoBytesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutletsLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutletsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      name:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}name'],
          )!,
      outletCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outlet_code'],
      ),
      locationType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}location_type'],
          )!,
      image: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image'],
      ),
      logoBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}logo_bytes'],
      ),
    );
  }

  @override
  $OutletsLocalTable createAlias(String alias) {
    return $OutletsLocalTable(attachedDatabase, alias);
  }
}

class OutletsLocalData extends DataClass
    implements Insertable<OutletsLocalData> {
  final int id;
  final String name;
  final String? outletCode;
  final String locationType;
  final String? image;
  final Uint8List? logoBytes;
  const OutletsLocalData({
    required this.id,
    required this.name,
    this.outletCode,
    required this.locationType,
    this.image,
    this.logoBytes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || outletCode != null) {
      map['outlet_code'] = Variable<String>(outletCode);
    }
    map['location_type'] = Variable<String>(locationType);
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || logoBytes != null) {
      map['logo_bytes'] = Variable<Uint8List>(logoBytes);
    }
    return map;
  }

  OutletsLocalCompanion toCompanion(bool nullToAbsent) {
    return OutletsLocalCompanion(
      id: Value(id),
      name: Value(name),
      outletCode:
          outletCode == null && nullToAbsent
              ? const Value.absent()
              : Value(outletCode),
      locationType: Value(locationType),
      image:
          image == null && nullToAbsent ? const Value.absent() : Value(image),
      logoBytes:
          logoBytes == null && nullToAbsent
              ? const Value.absent()
              : Value(logoBytes),
    );
  }

  factory OutletsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutletsLocalData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['outlet_name']),
      outletCode: serializer.fromJson<String?>(json['outlet_code']),
      locationType: serializer.fromJson<String>(json['location_type']),
      image: serializer.fromJson<String?>(json['image']),
      logoBytes: serializer.fromJson<Uint8List?>(json['logoBytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'outlet_name': serializer.toJson<String>(name),
      'outlet_code': serializer.toJson<String?>(outletCode),
      'location_type': serializer.toJson<String>(locationType),
      'image': serializer.toJson<String?>(image),
      'logoBytes': serializer.toJson<Uint8List?>(logoBytes),
    };
  }

  OutletsLocalData copyWith({
    int? id,
    String? name,
    Value<String?> outletCode = const Value.absent(),
    String? locationType,
    Value<String?> image = const Value.absent(),
    Value<Uint8List?> logoBytes = const Value.absent(),
  }) => OutletsLocalData(
    id: id ?? this.id,
    name: name ?? this.name,
    outletCode: outletCode.present ? outletCode.value : this.outletCode,
    locationType: locationType ?? this.locationType,
    image: image.present ? image.value : this.image,
    logoBytes: logoBytes.present ? logoBytes.value : this.logoBytes,
  );
  OutletsLocalData copyWithCompanion(OutletsLocalCompanion data) {
    return OutletsLocalData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      outletCode:
          data.outletCode.present ? data.outletCode.value : this.outletCode,
      locationType:
          data.locationType.present
              ? data.locationType.value
              : this.locationType,
      image: data.image.present ? data.image.value : this.image,
      logoBytes: data.logoBytes.present ? data.logoBytes.value : this.logoBytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutletsLocalData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('outletCode: $outletCode, ')
          ..write('locationType: $locationType, ')
          ..write('image: $image, ')
          ..write('logoBytes: $logoBytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    outletCode,
    locationType,
    image,
    $driftBlobEquality.hash(logoBytes),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutletsLocalData &&
          other.id == this.id &&
          other.name == this.name &&
          other.outletCode == this.outletCode &&
          other.locationType == this.locationType &&
          other.image == this.image &&
          $driftBlobEquality.equals(other.logoBytes, this.logoBytes));
}

class OutletsLocalCompanion extends UpdateCompanion<OutletsLocalData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> outletCode;
  final Value<String> locationType;
  final Value<String?> image;
  final Value<Uint8List?> logoBytes;
  const OutletsLocalCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.outletCode = const Value.absent(),
    this.locationType = const Value.absent(),
    this.image = const Value.absent(),
    this.logoBytes = const Value.absent(),
  });
  OutletsLocalCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.outletCode = const Value.absent(),
    this.locationType = const Value.absent(),
    this.image = const Value.absent(),
    this.logoBytes = const Value.absent(),
  }) : name = Value(name);
  static Insertable<OutletsLocalData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? outletCode,
    Expression<String>? locationType,
    Expression<String>? image,
    Expression<Uint8List>? logoBytes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (outletCode != null) 'outlet_code': outletCode,
      if (locationType != null) 'location_type': locationType,
      if (image != null) 'image': image,
      if (logoBytes != null) 'logo_bytes': logoBytes,
    });
  }

  OutletsLocalCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? outletCode,
    Value<String>? locationType,
    Value<String?>? image,
    Value<Uint8List?>? logoBytes,
  }) {
    return OutletsLocalCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      outletCode: outletCode ?? this.outletCode,
      locationType: locationType ?? this.locationType,
      image: image ?? this.image,
      logoBytes: logoBytes ?? this.logoBytes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (outletCode.present) {
      map['outlet_code'] = Variable<String>(outletCode.value);
    }
    if (locationType.present) {
      map['location_type'] = Variable<String>(locationType.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (logoBytes.present) {
      map['logo_bytes'] = Variable<Uint8List>(logoBytes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutletsLocalCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('outletCode: $outletCode, ')
          ..write('locationType: $locationType, ')
          ..write('image: $image, ')
          ..write('logoBytes: $logoBytes')
          ..write(')'))
        .toString();
  }
}

class $CashierSessionLocalTable extends db.CashierSessionLocal
    with TableInfo<$CashierSessionLocalTable, CashierSessionLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashierSessionLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shiftStartTimeMeta = const VerificationMeta(
    'shiftStartTime',
  );
  @override
  late final GeneratedColumn<DateTime> shiftStartTime =
      GeneratedColumn<DateTime>(
        'shift_start_time',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _shiftEndTimeMeta = const VerificationMeta(
    'shiftEndTime',
  );
  @override
  late final GeneratedColumn<DateTime> shiftEndTime = GeneratedColumn<DateTime>(
    'shift_end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startingCashAmountMeta =
      const VerificationMeta('startingCashAmount');
  @override
  late final GeneratedColumn<double> startingCashAmount =
      GeneratedColumn<double>(
        'starting_cash_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _endingCashAmountMeta = const VerificationMeta(
    'endingCashAmount',
  );
  @override
  late final GeneratedColumn<double> endingCashAmount = GeneratedColumn<double>(
    'ending_cash_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalSalesCashMeta = const VerificationMeta(
    'totalSalesCash',
  );
  @override
  late final GeneratedColumn<double> totalSalesCash = GeneratedColumn<double>(
    'total_sales_cash',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalRefundCashMeta = const VerificationMeta(
    'totalRefundCash',
  );
  @override
  late final GeneratedColumn<double> totalRefundCash = GeneratedColumn<double>(
    'total_refund_cash',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalSalesEWalletMeta = const VerificationMeta(
    'totalSalesEWallet',
  );
  @override
  late final GeneratedColumn<double> totalSalesEWallet =
      GeneratedColumn<double>(
        'total_sales_e_wallet',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _totalRefundEWalletMeta =
      const VerificationMeta('totalRefundEWallet');
  @override
  late final GeneratedColumn<double> totalRefundEWallet =
      GeneratedColumn<double>(
        'total_refund_e_wallet',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _totalSalesBankTransferMeta =
      const VerificationMeta('totalSalesBankTransfer');
  @override
  late final GeneratedColumn<double> totalSalesBankTransfer =
      GeneratedColumn<double>(
        'total_sales_bank_transfer',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _totalRefundBankTransferMeta =
      const VerificationMeta('totalRefundBankTransfer');
  @override
  late final GeneratedColumn<double> totalRefundBankTransfer =
      GeneratedColumn<double>(
        'total_refund_bank_transfer',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _totalSalesQrisMeta = const VerificationMeta(
    'totalSalesQris',
  );
  @override
  late final GeneratedColumn<double> totalSalesQris = GeneratedColumn<double>(
    'total_sales_qris',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalRefundQrisMeta = const VerificationMeta(
    'totalRefundQris',
  );
  @override
  late final GeneratedColumn<double> totalRefundQris = GeneratedColumn<double>(
    'total_refund_qris',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalCashInMeta = const VerificationMeta(
    'totalCashIn',
  );
  @override
  late final GeneratedColumn<double> totalCashIn = GeneratedColumn<double>(
    'total_cash_in',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _totalCashOutMeta = const VerificationMeta(
    'totalCashOut',
  );
  @override
  late final GeneratedColumn<double> totalCashOut = GeneratedColumn<double>(
    'total_cash_out',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashDifferenceMeta = const VerificationMeta(
    'cashDifference',
  );
  @override
  late final GeneratedColumn<double> cashDifference = GeneratedColumn<double>(
    'cash_difference',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    localId,
    userId,
    outletId,
    shiftStartTime,
    shiftEndTime,
    startingCashAmount,
    endingCashAmount,
    totalSalesCash,
    totalRefundCash,
    totalSalesEWallet,
    totalRefundEWallet,
    totalSalesBankTransfer,
    totalRefundBankTransfer,
    totalSalesQris,
    totalRefundQris,
    totalCashIn,
    totalCashOut,
    notes,
    cashDifference,
    deviceName,
    status,
    createdAt,
    updatedAt,
    isSynced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cashier_session_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashierSessionLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('shift_start_time')) {
      context.handle(
        _shiftStartTimeMeta,
        shiftStartTime.isAcceptableOrUnknown(
          data['shift_start_time']!,
          _shiftStartTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shiftStartTimeMeta);
    }
    if (data.containsKey('shift_end_time')) {
      context.handle(
        _shiftEndTimeMeta,
        shiftEndTime.isAcceptableOrUnknown(
          data['shift_end_time']!,
          _shiftEndTimeMeta,
        ),
      );
    }
    if (data.containsKey('starting_cash_amount')) {
      context.handle(
        _startingCashAmountMeta,
        startingCashAmount.isAcceptableOrUnknown(
          data['starting_cash_amount']!,
          _startingCashAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startingCashAmountMeta);
    }
    if (data.containsKey('ending_cash_amount')) {
      context.handle(
        _endingCashAmountMeta,
        endingCashAmount.isAcceptableOrUnknown(
          data['ending_cash_amount']!,
          _endingCashAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_sales_cash')) {
      context.handle(
        _totalSalesCashMeta,
        totalSalesCash.isAcceptableOrUnknown(
          data['total_sales_cash']!,
          _totalSalesCashMeta,
        ),
      );
    }
    if (data.containsKey('total_refund_cash')) {
      context.handle(
        _totalRefundCashMeta,
        totalRefundCash.isAcceptableOrUnknown(
          data['total_refund_cash']!,
          _totalRefundCashMeta,
        ),
      );
    }
    if (data.containsKey('total_sales_e_wallet')) {
      context.handle(
        _totalSalesEWalletMeta,
        totalSalesEWallet.isAcceptableOrUnknown(
          data['total_sales_e_wallet']!,
          _totalSalesEWalletMeta,
        ),
      );
    }
    if (data.containsKey('total_refund_e_wallet')) {
      context.handle(
        _totalRefundEWalletMeta,
        totalRefundEWallet.isAcceptableOrUnknown(
          data['total_refund_e_wallet']!,
          _totalRefundEWalletMeta,
        ),
      );
    }
    if (data.containsKey('total_sales_bank_transfer')) {
      context.handle(
        _totalSalesBankTransferMeta,
        totalSalesBankTransfer.isAcceptableOrUnknown(
          data['total_sales_bank_transfer']!,
          _totalSalesBankTransferMeta,
        ),
      );
    }
    if (data.containsKey('total_refund_bank_transfer')) {
      context.handle(
        _totalRefundBankTransferMeta,
        totalRefundBankTransfer.isAcceptableOrUnknown(
          data['total_refund_bank_transfer']!,
          _totalRefundBankTransferMeta,
        ),
      );
    }
    if (data.containsKey('total_sales_qris')) {
      context.handle(
        _totalSalesQrisMeta,
        totalSalesQris.isAcceptableOrUnknown(
          data['total_sales_qris']!,
          _totalSalesQrisMeta,
        ),
      );
    }
    if (data.containsKey('total_refund_qris')) {
      context.handle(
        _totalRefundQrisMeta,
        totalRefundQris.isAcceptableOrUnknown(
          data['total_refund_qris']!,
          _totalRefundQrisMeta,
        ),
      );
    }
    if (data.containsKey('total_cash_in')) {
      context.handle(
        _totalCashInMeta,
        totalCashIn.isAcceptableOrUnknown(
          data['total_cash_in']!,
          _totalCashInMeta,
        ),
      );
    }
    if (data.containsKey('total_cash_out')) {
      context.handle(
        _totalCashOutMeta,
        totalCashOut.isAcceptableOrUnknown(
          data['total_cash_out']!,
          _totalCashOutMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('cash_difference')) {
      context.handle(
        _cashDifferenceMeta,
        cashDifference.isAcceptableOrUnknown(
          data['cash_difference']!,
          _cashDifferenceMeta,
        ),
      );
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashierSessionLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashierSessionLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_id'],
      ),
      userId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}user_id'],
          )!,
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      shiftStartTime:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}shift_start_time'],
          )!,
      shiftEndTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}shift_end_time'],
      ),
      startingCashAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}starting_cash_amount'],
          )!,
      endingCashAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ending_cash_amount'],
      ),
      totalSalesCash:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_sales_cash'],
          )!,
      totalRefundCash:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_refund_cash'],
          )!,
      totalSalesEWallet:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_sales_e_wallet'],
          )!,
      totalRefundEWallet:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_refund_e_wallet'],
          )!,
      totalSalesBankTransfer:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_sales_bank_transfer'],
          )!,
      totalRefundBankTransfer:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_refund_bank_transfer'],
          )!,
      totalSalesQris:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_sales_qris'],
          )!,
      totalRefundQris:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_refund_qris'],
          )!,
      totalCashIn:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_cash_in'],
          )!,
      totalCashOut:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_cash_out'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      cashDifference: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cash_difference'],
      ),
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      ),
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}updated_at'],
          )!,
      isSynced:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_synced'],
          )!,
    );
  }

  @override
  $CashierSessionLocalTable createAlias(String alias) {
    return $CashierSessionLocalTable(attachedDatabase, alias);
  }
}

class CashierSessionLocalData extends DataClass
    implements Insertable<CashierSessionLocalData> {
  final int id;
  final int? serverId;
  final String? localId;
  final int userId;
  final int outletId;
  final DateTime shiftStartTime;
  final DateTime? shiftEndTime;
  final double startingCashAmount;
  final double? endingCashAmount;
  final double totalSalesCash;
  final double totalRefundCash;
  final double totalSalesEWallet;
  final double totalRefundEWallet;
  final double totalSalesBankTransfer;
  final double totalRefundBankTransfer;
  final double totalSalesQris;
  final double totalRefundQris;
  final double totalCashIn;
  final double totalCashOut;
  final String? notes;
  final double? cashDifference;
  final String? deviceName;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;
  const CashierSessionLocalData({
    required this.id,
    this.serverId,
    this.localId,
    required this.userId,
    required this.outletId,
    required this.shiftStartTime,
    this.shiftEndTime,
    required this.startingCashAmount,
    this.endingCashAmount,
    required this.totalSalesCash,
    required this.totalRefundCash,
    required this.totalSalesEWallet,
    required this.totalRefundEWallet,
    required this.totalSalesBankTransfer,
    required this.totalRefundBankTransfer,
    required this.totalSalesQris,
    required this.totalRefundQris,
    required this.totalCashIn,
    required this.totalCashOut,
    this.notes,
    this.cashDifference,
    this.deviceName,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.isSynced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    if (!nullToAbsent || localId != null) {
      map['local_id'] = Variable<String>(localId);
    }
    map['user_id'] = Variable<int>(userId);
    map['outlet_id'] = Variable<int>(outletId);
    map['shift_start_time'] = Variable<DateTime>(shiftStartTime);
    if (!nullToAbsent || shiftEndTime != null) {
      map['shift_end_time'] = Variable<DateTime>(shiftEndTime);
    }
    map['starting_cash_amount'] = Variable<double>(startingCashAmount);
    if (!nullToAbsent || endingCashAmount != null) {
      map['ending_cash_amount'] = Variable<double>(endingCashAmount);
    }
    map['total_sales_cash'] = Variable<double>(totalSalesCash);
    map['total_refund_cash'] = Variable<double>(totalRefundCash);
    map['total_sales_e_wallet'] = Variable<double>(totalSalesEWallet);
    map['total_refund_e_wallet'] = Variable<double>(totalRefundEWallet);
    map['total_sales_bank_transfer'] = Variable<double>(totalSalesBankTransfer);
    map['total_refund_bank_transfer'] = Variable<double>(
      totalRefundBankTransfer,
    );
    map['total_sales_qris'] = Variable<double>(totalSalesQris);
    map['total_refund_qris'] = Variable<double>(totalRefundQris);
    map['total_cash_in'] = Variable<double>(totalCashIn);
    map['total_cash_out'] = Variable<double>(totalCashOut);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || cashDifference != null) {
      map['cash_difference'] = Variable<double>(cashDifference);
    }
    if (!nullToAbsent || deviceName != null) {
      map['device_name'] = Variable<String>(deviceName);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_synced'] = Variable<bool>(isSynced);
    return map;
  }

  CashierSessionLocalCompanion toCompanion(bool nullToAbsent) {
    return CashierSessionLocalCompanion(
      id: Value(id),
      serverId:
          serverId == null && nullToAbsent
              ? const Value.absent()
              : Value(serverId),
      localId:
          localId == null && nullToAbsent
              ? const Value.absent()
              : Value(localId),
      userId: Value(userId),
      outletId: Value(outletId),
      shiftStartTime: Value(shiftStartTime),
      shiftEndTime:
          shiftEndTime == null && nullToAbsent
              ? const Value.absent()
              : Value(shiftEndTime),
      startingCashAmount: Value(startingCashAmount),
      endingCashAmount:
          endingCashAmount == null && nullToAbsent
              ? const Value.absent()
              : Value(endingCashAmount),
      totalSalesCash: Value(totalSalesCash),
      totalRefundCash: Value(totalRefundCash),
      totalSalesEWallet: Value(totalSalesEWallet),
      totalRefundEWallet: Value(totalRefundEWallet),
      totalSalesBankTransfer: Value(totalSalesBankTransfer),
      totalRefundBankTransfer: Value(totalRefundBankTransfer),
      totalSalesQris: Value(totalSalesQris),
      totalRefundQris: Value(totalRefundQris),
      totalCashIn: Value(totalCashIn),
      totalCashOut: Value(totalCashOut),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      cashDifference:
          cashDifference == null && nullToAbsent
              ? const Value.absent()
              : Value(cashDifference),
      deviceName:
          deviceName == null && nullToAbsent
              ? const Value.absent()
              : Value(deviceName),
      status: Value(status),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isSynced: Value(isSynced),
    );
  }

  factory CashierSessionLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashierSessionLocalData(
      id: serializer.fromJson<int>(json['id']),
      serverId: serializer.fromJson<int?>(json['server_id']),
      localId: serializer.fromJson<String?>(json['local_id']),
      userId: serializer.fromJson<int>(json['user_id']),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      shiftStartTime: serializer.fromJson<DateTime>(json['shift_start_time']),
      shiftEndTime: serializer.fromJson<DateTime?>(json['shift_end_time']),
      startingCashAmount: serializer.fromJson<double>(
        json['starting_cash_amount'],
      ),
      endingCashAmount: serializer.fromJson<double?>(
        json['ending_cash_amount'],
      ),
      totalSalesCash: serializer.fromJson<double>(json['total_sales_cash']),
      totalRefundCash: serializer.fromJson<double>(json['total_refund_cash']),
      totalSalesEWallet: serializer.fromJson<double>(
        json['total_sales_e_wallet'],
      ),
      totalRefundEWallet: serializer.fromJson<double>(
        json['total_refund_e_wallet'],
      ),
      totalSalesBankTransfer: serializer.fromJson<double>(
        json['total_sales_bank_transfer'],
      ),
      totalRefundBankTransfer: serializer.fromJson<double>(
        json['total_refund_bank_transfer'],
      ),
      totalSalesQris: serializer.fromJson<double>(json['total_sales_qris']),
      totalRefundQris: serializer.fromJson<double>(json['total_refund_qris']),
      totalCashIn: serializer.fromJson<double>(json['total_cash_in']),
      totalCashOut: serializer.fromJson<double>(json['total_cash_out']),
      notes: serializer.fromJson<String?>(json['notes']),
      cashDifference: serializer.fromJson<double?>(json['cash_difference']),
      deviceName: serializer.fromJson<String?>(json['device_name']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
      isSynced: serializer.fromJson<bool>(json['isSynced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'server_id': serializer.toJson<int?>(serverId),
      'local_id': serializer.toJson<String?>(localId),
      'user_id': serializer.toJson<int>(userId),
      'outlet_id': serializer.toJson<int>(outletId),
      'shift_start_time': serializer.toJson<DateTime>(shiftStartTime),
      'shift_end_time': serializer.toJson<DateTime?>(shiftEndTime),
      'starting_cash_amount': serializer.toJson<double>(startingCashAmount),
      'ending_cash_amount': serializer.toJson<double?>(endingCashAmount),
      'total_sales_cash': serializer.toJson<double>(totalSalesCash),
      'total_refund_cash': serializer.toJson<double>(totalRefundCash),
      'total_sales_e_wallet': serializer.toJson<double>(totalSalesEWallet),
      'total_refund_e_wallet': serializer.toJson<double>(totalRefundEWallet),
      'total_sales_bank_transfer': serializer.toJson<double>(
        totalSalesBankTransfer,
      ),
      'total_refund_bank_transfer': serializer.toJson<double>(
        totalRefundBankTransfer,
      ),
      'total_sales_qris': serializer.toJson<double>(totalSalesQris),
      'total_refund_qris': serializer.toJson<double>(totalRefundQris),
      'total_cash_in': serializer.toJson<double>(totalCashIn),
      'total_cash_out': serializer.toJson<double>(totalCashOut),
      'notes': serializer.toJson<String?>(notes),
      'cash_difference': serializer.toJson<double?>(cashDifference),
      'device_name': serializer.toJson<String?>(deviceName),
      'status': serializer.toJson<String>(status),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
      'isSynced': serializer.toJson<bool>(isSynced),
    };
  }

  CashierSessionLocalData copyWith({
    int? id,
    Value<int?> serverId = const Value.absent(),
    Value<String?> localId = const Value.absent(),
    int? userId,
    int? outletId,
    DateTime? shiftStartTime,
    Value<DateTime?> shiftEndTime = const Value.absent(),
    double? startingCashAmount,
    Value<double?> endingCashAmount = const Value.absent(),
    double? totalSalesCash,
    double? totalRefundCash,
    double? totalSalesEWallet,
    double? totalRefundEWallet,
    double? totalSalesBankTransfer,
    double? totalRefundBankTransfer,
    double? totalSalesQris,
    double? totalRefundQris,
    double? totalCashIn,
    double? totalCashOut,
    Value<String?> notes = const Value.absent(),
    Value<double?> cashDifference = const Value.absent(),
    Value<String?> deviceName = const Value.absent(),
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) => CashierSessionLocalData(
    id: id ?? this.id,
    serverId: serverId.present ? serverId.value : this.serverId,
    localId: localId.present ? localId.value : this.localId,
    userId: userId ?? this.userId,
    outletId: outletId ?? this.outletId,
    shiftStartTime: shiftStartTime ?? this.shiftStartTime,
    shiftEndTime: shiftEndTime.present ? shiftEndTime.value : this.shiftEndTime,
    startingCashAmount: startingCashAmount ?? this.startingCashAmount,
    endingCashAmount:
        endingCashAmount.present
            ? endingCashAmount.value
            : this.endingCashAmount,
    totalSalesCash: totalSalesCash ?? this.totalSalesCash,
    totalRefundCash: totalRefundCash ?? this.totalRefundCash,
    totalSalesEWallet: totalSalesEWallet ?? this.totalSalesEWallet,
    totalRefundEWallet: totalRefundEWallet ?? this.totalRefundEWallet,
    totalSalesBankTransfer:
        totalSalesBankTransfer ?? this.totalSalesBankTransfer,
    totalRefundBankTransfer:
        totalRefundBankTransfer ?? this.totalRefundBankTransfer,
    totalSalesQris: totalSalesQris ?? this.totalSalesQris,
    totalRefundQris: totalRefundQris ?? this.totalRefundQris,
    totalCashIn: totalCashIn ?? this.totalCashIn,
    totalCashOut: totalCashOut ?? this.totalCashOut,
    notes: notes.present ? notes.value : this.notes,
    cashDifference:
        cashDifference.present ? cashDifference.value : this.cashDifference,
    deviceName: deviceName.present ? deviceName.value : this.deviceName,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isSynced: isSynced ?? this.isSynced,
  );
  CashierSessionLocalData copyWithCompanion(CashierSessionLocalCompanion data) {
    return CashierSessionLocalData(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      localId: data.localId.present ? data.localId.value : this.localId,
      userId: data.userId.present ? data.userId.value : this.userId,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      shiftStartTime:
          data.shiftStartTime.present
              ? data.shiftStartTime.value
              : this.shiftStartTime,
      shiftEndTime:
          data.shiftEndTime.present
              ? data.shiftEndTime.value
              : this.shiftEndTime,
      startingCashAmount:
          data.startingCashAmount.present
              ? data.startingCashAmount.value
              : this.startingCashAmount,
      endingCashAmount:
          data.endingCashAmount.present
              ? data.endingCashAmount.value
              : this.endingCashAmount,
      totalSalesCash:
          data.totalSalesCash.present
              ? data.totalSalesCash.value
              : this.totalSalesCash,
      totalRefundCash:
          data.totalRefundCash.present
              ? data.totalRefundCash.value
              : this.totalRefundCash,
      totalSalesEWallet:
          data.totalSalesEWallet.present
              ? data.totalSalesEWallet.value
              : this.totalSalesEWallet,
      totalRefundEWallet:
          data.totalRefundEWallet.present
              ? data.totalRefundEWallet.value
              : this.totalRefundEWallet,
      totalSalesBankTransfer:
          data.totalSalesBankTransfer.present
              ? data.totalSalesBankTransfer.value
              : this.totalSalesBankTransfer,
      totalRefundBankTransfer:
          data.totalRefundBankTransfer.present
              ? data.totalRefundBankTransfer.value
              : this.totalRefundBankTransfer,
      totalSalesQris:
          data.totalSalesQris.present
              ? data.totalSalesQris.value
              : this.totalSalesQris,
      totalRefundQris:
          data.totalRefundQris.present
              ? data.totalRefundQris.value
              : this.totalRefundQris,
      totalCashIn:
          data.totalCashIn.present ? data.totalCashIn.value : this.totalCashIn,
      totalCashOut:
          data.totalCashOut.present
              ? data.totalCashOut.value
              : this.totalCashOut,
      notes: data.notes.present ? data.notes.value : this.notes,
      cashDifference:
          data.cashDifference.present
              ? data.cashDifference.value
              : this.cashDifference,
      deviceName:
          data.deviceName.present ? data.deviceName.value : this.deviceName,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashierSessionLocalData(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('localId: $localId, ')
          ..write('userId: $userId, ')
          ..write('outletId: $outletId, ')
          ..write('shiftStartTime: $shiftStartTime, ')
          ..write('shiftEndTime: $shiftEndTime, ')
          ..write('startingCashAmount: $startingCashAmount, ')
          ..write('endingCashAmount: $endingCashAmount, ')
          ..write('totalSalesCash: $totalSalesCash, ')
          ..write('totalRefundCash: $totalRefundCash, ')
          ..write('totalSalesEWallet: $totalSalesEWallet, ')
          ..write('totalRefundEWallet: $totalRefundEWallet, ')
          ..write('totalSalesBankTransfer: $totalSalesBankTransfer, ')
          ..write('totalRefundBankTransfer: $totalRefundBankTransfer, ')
          ..write('totalSalesQris: $totalSalesQris, ')
          ..write('totalRefundQris: $totalRefundQris, ')
          ..write('totalCashIn: $totalCashIn, ')
          ..write('totalCashOut: $totalCashOut, ')
          ..write('notes: $notes, ')
          ..write('cashDifference: $cashDifference, ')
          ..write('deviceName: $deviceName, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    serverId,
    localId,
    userId,
    outletId,
    shiftStartTime,
    shiftEndTime,
    startingCashAmount,
    endingCashAmount,
    totalSalesCash,
    totalRefundCash,
    totalSalesEWallet,
    totalRefundEWallet,
    totalSalesBankTransfer,
    totalRefundBankTransfer,
    totalSalesQris,
    totalRefundQris,
    totalCashIn,
    totalCashOut,
    notes,
    cashDifference,
    deviceName,
    status,
    createdAt,
    updatedAt,
    isSynced,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashierSessionLocalData &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.localId == this.localId &&
          other.userId == this.userId &&
          other.outletId == this.outletId &&
          other.shiftStartTime == this.shiftStartTime &&
          other.shiftEndTime == this.shiftEndTime &&
          other.startingCashAmount == this.startingCashAmount &&
          other.endingCashAmount == this.endingCashAmount &&
          other.totalSalesCash == this.totalSalesCash &&
          other.totalRefundCash == this.totalRefundCash &&
          other.totalSalesEWallet == this.totalSalesEWallet &&
          other.totalRefundEWallet == this.totalRefundEWallet &&
          other.totalSalesBankTransfer == this.totalSalesBankTransfer &&
          other.totalRefundBankTransfer == this.totalRefundBankTransfer &&
          other.totalSalesQris == this.totalSalesQris &&
          other.totalRefundQris == this.totalRefundQris &&
          other.totalCashIn == this.totalCashIn &&
          other.totalCashOut == this.totalCashOut &&
          other.notes == this.notes &&
          other.cashDifference == this.cashDifference &&
          other.deviceName == this.deviceName &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isSynced == this.isSynced);
}

class CashierSessionLocalCompanion
    extends UpdateCompanion<CashierSessionLocalData> {
  final Value<int> id;
  final Value<int?> serverId;
  final Value<String?> localId;
  final Value<int> userId;
  final Value<int> outletId;
  final Value<DateTime> shiftStartTime;
  final Value<DateTime?> shiftEndTime;
  final Value<double> startingCashAmount;
  final Value<double?> endingCashAmount;
  final Value<double> totalSalesCash;
  final Value<double> totalRefundCash;
  final Value<double> totalSalesEWallet;
  final Value<double> totalRefundEWallet;
  final Value<double> totalSalesBankTransfer;
  final Value<double> totalRefundBankTransfer;
  final Value<double> totalSalesQris;
  final Value<double> totalRefundQris;
  final Value<double> totalCashIn;
  final Value<double> totalCashOut;
  final Value<String?> notes;
  final Value<double?> cashDifference;
  final Value<String?> deviceName;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> isSynced;
  const CashierSessionLocalCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.localId = const Value.absent(),
    this.userId = const Value.absent(),
    this.outletId = const Value.absent(),
    this.shiftStartTime = const Value.absent(),
    this.shiftEndTime = const Value.absent(),
    this.startingCashAmount = const Value.absent(),
    this.endingCashAmount = const Value.absent(),
    this.totalSalesCash = const Value.absent(),
    this.totalRefundCash = const Value.absent(),
    this.totalSalesEWallet = const Value.absent(),
    this.totalRefundEWallet = const Value.absent(),
    this.totalSalesBankTransfer = const Value.absent(),
    this.totalRefundBankTransfer = const Value.absent(),
    this.totalSalesQris = const Value.absent(),
    this.totalRefundQris = const Value.absent(),
    this.totalCashIn = const Value.absent(),
    this.totalCashOut = const Value.absent(),
    this.notes = const Value.absent(),
    this.cashDifference = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
  });
  CashierSessionLocalCompanion.insert({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.localId = const Value.absent(),
    required int userId,
    required int outletId,
    required DateTime shiftStartTime,
    this.shiftEndTime = const Value.absent(),
    required double startingCashAmount,
    this.endingCashAmount = const Value.absent(),
    this.totalSalesCash = const Value.absent(),
    this.totalRefundCash = const Value.absent(),
    this.totalSalesEWallet = const Value.absent(),
    this.totalRefundEWallet = const Value.absent(),
    this.totalSalesBankTransfer = const Value.absent(),
    this.totalRefundBankTransfer = const Value.absent(),
    this.totalSalesQris = const Value.absent(),
    this.totalRefundQris = const Value.absent(),
    this.totalCashIn = const Value.absent(),
    this.totalCashOut = const Value.absent(),
    this.notes = const Value.absent(),
    this.cashDifference = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.status = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.isSynced = const Value.absent(),
  }) : userId = Value(userId),
       outletId = Value(outletId),
       shiftStartTime = Value(shiftStartTime),
       startingCashAmount = Value(startingCashAmount),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CashierSessionLocalData> custom({
    Expression<int>? id,
    Expression<int>? serverId,
    Expression<String>? localId,
    Expression<int>? userId,
    Expression<int>? outletId,
    Expression<DateTime>? shiftStartTime,
    Expression<DateTime>? shiftEndTime,
    Expression<double>? startingCashAmount,
    Expression<double>? endingCashAmount,
    Expression<double>? totalSalesCash,
    Expression<double>? totalRefundCash,
    Expression<double>? totalSalesEWallet,
    Expression<double>? totalRefundEWallet,
    Expression<double>? totalSalesBankTransfer,
    Expression<double>? totalRefundBankTransfer,
    Expression<double>? totalSalesQris,
    Expression<double>? totalRefundQris,
    Expression<double>? totalCashIn,
    Expression<double>? totalCashOut,
    Expression<String>? notes,
    Expression<double>? cashDifference,
    Expression<String>? deviceName,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isSynced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (localId != null) 'local_id': localId,
      if (userId != null) 'user_id': userId,
      if (outletId != null) 'outlet_id': outletId,
      if (shiftStartTime != null) 'shift_start_time': shiftStartTime,
      if (shiftEndTime != null) 'shift_end_time': shiftEndTime,
      if (startingCashAmount != null)
        'starting_cash_amount': startingCashAmount,
      if (endingCashAmount != null) 'ending_cash_amount': endingCashAmount,
      if (totalSalesCash != null) 'total_sales_cash': totalSalesCash,
      if (totalRefundCash != null) 'total_refund_cash': totalRefundCash,
      if (totalSalesEWallet != null) 'total_sales_e_wallet': totalSalesEWallet,
      if (totalRefundEWallet != null)
        'total_refund_e_wallet': totalRefundEWallet,
      if (totalSalesBankTransfer != null)
        'total_sales_bank_transfer': totalSalesBankTransfer,
      if (totalRefundBankTransfer != null)
        'total_refund_bank_transfer': totalRefundBankTransfer,
      if (totalSalesQris != null) 'total_sales_qris': totalSalesQris,
      if (totalRefundQris != null) 'total_refund_qris': totalRefundQris,
      if (totalCashIn != null) 'total_cash_in': totalCashIn,
      if (totalCashOut != null) 'total_cash_out': totalCashOut,
      if (notes != null) 'notes': notes,
      if (cashDifference != null) 'cash_difference': cashDifference,
      if (deviceName != null) 'device_name': deviceName,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isSynced != null) 'is_synced': isSynced,
    });
  }

  CashierSessionLocalCompanion copyWith({
    Value<int>? id,
    Value<int?>? serverId,
    Value<String?>? localId,
    Value<int>? userId,
    Value<int>? outletId,
    Value<DateTime>? shiftStartTime,
    Value<DateTime?>? shiftEndTime,
    Value<double>? startingCashAmount,
    Value<double?>? endingCashAmount,
    Value<double>? totalSalesCash,
    Value<double>? totalRefundCash,
    Value<double>? totalSalesEWallet,
    Value<double>? totalRefundEWallet,
    Value<double>? totalSalesBankTransfer,
    Value<double>? totalRefundBankTransfer,
    Value<double>? totalSalesQris,
    Value<double>? totalRefundQris,
    Value<double>? totalCashIn,
    Value<double>? totalCashOut,
    Value<String?>? notes,
    Value<double?>? cashDifference,
    Value<String?>? deviceName,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? isSynced,
  }) {
    return CashierSessionLocalCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      localId: localId ?? this.localId,
      userId: userId ?? this.userId,
      outletId: outletId ?? this.outletId,
      shiftStartTime: shiftStartTime ?? this.shiftStartTime,
      shiftEndTime: shiftEndTime ?? this.shiftEndTime,
      startingCashAmount: startingCashAmount ?? this.startingCashAmount,
      endingCashAmount: endingCashAmount ?? this.endingCashAmount,
      totalSalesCash: totalSalesCash ?? this.totalSalesCash,
      totalRefundCash: totalRefundCash ?? this.totalRefundCash,
      totalSalesEWallet: totalSalesEWallet ?? this.totalSalesEWallet,
      totalRefundEWallet: totalRefundEWallet ?? this.totalRefundEWallet,
      totalSalesBankTransfer:
          totalSalesBankTransfer ?? this.totalSalesBankTransfer,
      totalRefundBankTransfer:
          totalRefundBankTransfer ?? this.totalRefundBankTransfer,
      totalSalesQris: totalSalesQris ?? this.totalSalesQris,
      totalRefundQris: totalRefundQris ?? this.totalRefundQris,
      totalCashIn: totalCashIn ?? this.totalCashIn,
      totalCashOut: totalCashOut ?? this.totalCashOut,
      notes: notes ?? this.notes,
      cashDifference: cashDifference ?? this.cashDifference,
      deviceName: deviceName ?? this.deviceName,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (shiftStartTime.present) {
      map['shift_start_time'] = Variable<DateTime>(shiftStartTime.value);
    }
    if (shiftEndTime.present) {
      map['shift_end_time'] = Variable<DateTime>(shiftEndTime.value);
    }
    if (startingCashAmount.present) {
      map['starting_cash_amount'] = Variable<double>(startingCashAmount.value);
    }
    if (endingCashAmount.present) {
      map['ending_cash_amount'] = Variable<double>(endingCashAmount.value);
    }
    if (totalSalesCash.present) {
      map['total_sales_cash'] = Variable<double>(totalSalesCash.value);
    }
    if (totalRefundCash.present) {
      map['total_refund_cash'] = Variable<double>(totalRefundCash.value);
    }
    if (totalSalesEWallet.present) {
      map['total_sales_e_wallet'] = Variable<double>(totalSalesEWallet.value);
    }
    if (totalRefundEWallet.present) {
      map['total_refund_e_wallet'] = Variable<double>(totalRefundEWallet.value);
    }
    if (totalSalesBankTransfer.present) {
      map['total_sales_bank_transfer'] = Variable<double>(
        totalSalesBankTransfer.value,
      );
    }
    if (totalRefundBankTransfer.present) {
      map['total_refund_bank_transfer'] = Variable<double>(
        totalRefundBankTransfer.value,
      );
    }
    if (totalSalesQris.present) {
      map['total_sales_qris'] = Variable<double>(totalSalesQris.value);
    }
    if (totalRefundQris.present) {
      map['total_refund_qris'] = Variable<double>(totalRefundQris.value);
    }
    if (totalCashIn.present) {
      map['total_cash_in'] = Variable<double>(totalCashIn.value);
    }
    if (totalCashOut.present) {
      map['total_cash_out'] = Variable<double>(totalCashOut.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (cashDifference.present) {
      map['cash_difference'] = Variable<double>(cashDifference.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashierSessionLocalCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('localId: $localId, ')
          ..write('userId: $userId, ')
          ..write('outletId: $outletId, ')
          ..write('shiftStartTime: $shiftStartTime, ')
          ..write('shiftEndTime: $shiftEndTime, ')
          ..write('startingCashAmount: $startingCashAmount, ')
          ..write('endingCashAmount: $endingCashAmount, ')
          ..write('totalSalesCash: $totalSalesCash, ')
          ..write('totalRefundCash: $totalRefundCash, ')
          ..write('totalSalesEWallet: $totalSalesEWallet, ')
          ..write('totalRefundEWallet: $totalRefundEWallet, ')
          ..write('totalSalesBankTransfer: $totalSalesBankTransfer, ')
          ..write('totalRefundBankTransfer: $totalRefundBankTransfer, ')
          ..write('totalSalesQris: $totalSalesQris, ')
          ..write('totalRefundQris: $totalRefundQris, ')
          ..write('totalCashIn: $totalCashIn, ')
          ..write('totalCashOut: $totalCashOut, ')
          ..write('notes: $notes, ')
          ..write('cashDifference: $cashDifference, ')
          ..write('deviceName: $deviceName, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isSynced: $isSynced')
          ..write(')'))
        .toString();
  }
}

class $CashMovementsLocalTable extends db.CashMovementsLocal
    with TableInfo<$CashMovementsLocalTable, CashMovementsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashMovementsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashierSessionIdMeta = const VerificationMeta(
    'cashierSessionId',
  );
  @override
  late final GeneratedColumn<int> cashierSessionId = GeneratedColumn<int>(
    'cashier_session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashierSessionLocalIdMeta =
      const VerificationMeta('cashierSessionLocalId');
  @override
  late final GeneratedColumn<String> cashierSessionLocalId =
      GeneratedColumn<String>(
        'cashier_session_local_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receiptImageMeta = const VerificationMeta(
    'receiptImage',
  );
  @override
  late final GeneratedColumn<String> receiptImage = GeneratedColumn<String>(
    'receipt_image',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localImagePathMeta = const VerificationMeta(
    'localImagePath',
  );
  @override
  late final GeneratedColumn<String> localImagePath = GeneratedColumn<String>(
    'local_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    localId,
    cashierSessionId,
    cashierSessionLocalId,
    outletId,
    userId,
    category,
    type,
    amount,
    description,
    receiptImage,
    localImagePath,
    isSynced,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_movements_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashMovementsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('cashier_session_id')) {
      context.handle(
        _cashierSessionIdMeta,
        cashierSessionId.isAcceptableOrUnknown(
          data['cashier_session_id']!,
          _cashierSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('cashier_session_local_id')) {
      context.handle(
        _cashierSessionLocalIdMeta,
        cashierSessionLocalId.isAcceptableOrUnknown(
          data['cashier_session_local_id']!,
          _cashierSessionLocalIdMeta,
        ),
      );
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('receipt_image')) {
      context.handle(
        _receiptImageMeta,
        receiptImage.isAcceptableOrUnknown(
          data['receipt_image']!,
          _receiptImageMeta,
        ),
      );
    }
    if (data.containsKey('local_image_path')) {
      context.handle(
        _localImagePathMeta,
        localImagePath.isAcceptableOrUnknown(
          data['local_image_path']!,
          _localImagePathMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashMovementsLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashMovementsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      localId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}local_id'],
          )!,
      cashierSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cashier_session_id'],
      ),
      cashierSessionLocalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_session_local_id'],
      ),
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      userId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}user_id'],
          )!,
      category:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}category'],
          )!,
      type:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}type'],
          )!,
      amount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}amount'],
          )!,
      description:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}description'],
          )!,
      receiptImage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_image'],
      ),
      localImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_image_path'],
      ),
      isSynced:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_synced'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $CashMovementsLocalTable createAlias(String alias) {
    return $CashMovementsLocalTable(attachedDatabase, alias);
  }
}

class CashMovementsLocalData extends DataClass
    implements Insertable<CashMovementsLocalData> {
  final int id;
  final int? serverId;
  final String localId;
  final int? cashierSessionId;
  final String? cashierSessionLocalId;
  final int outletId;
  final int userId;
  final String category;
  final String type;
  final double amount;
  final String description;
  final String? receiptImage;
  final String? localImagePath;
  final bool isSynced;
  final DateTime createdAt;
  const CashMovementsLocalData({
    required this.id,
    this.serverId,
    required this.localId,
    this.cashierSessionId,
    this.cashierSessionLocalId,
    required this.outletId,
    required this.userId,
    required this.category,
    required this.type,
    required this.amount,
    required this.description,
    this.receiptImage,
    this.localImagePath,
    required this.isSynced,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['local_id'] = Variable<String>(localId);
    if (!nullToAbsent || cashierSessionId != null) {
      map['cashier_session_id'] = Variable<int>(cashierSessionId);
    }
    if (!nullToAbsent || cashierSessionLocalId != null) {
      map['cashier_session_local_id'] = Variable<String>(cashierSessionLocalId);
    }
    map['outlet_id'] = Variable<int>(outletId);
    map['user_id'] = Variable<int>(userId);
    map['category'] = Variable<String>(category);
    map['type'] = Variable<String>(type);
    map['amount'] = Variable<double>(amount);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || receiptImage != null) {
      map['receipt_image'] = Variable<String>(receiptImage);
    }
    if (!nullToAbsent || localImagePath != null) {
      map['local_image_path'] = Variable<String>(localImagePath);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CashMovementsLocalCompanion toCompanion(bool nullToAbsent) {
    return CashMovementsLocalCompanion(
      id: Value(id),
      serverId:
          serverId == null && nullToAbsent
              ? const Value.absent()
              : Value(serverId),
      localId: Value(localId),
      cashierSessionId:
          cashierSessionId == null && nullToAbsent
              ? const Value.absent()
              : Value(cashierSessionId),
      cashierSessionLocalId:
          cashierSessionLocalId == null && nullToAbsent
              ? const Value.absent()
              : Value(cashierSessionLocalId),
      outletId: Value(outletId),
      userId: Value(userId),
      category: Value(category),
      type: Value(type),
      amount: Value(amount),
      description: Value(description),
      receiptImage:
          receiptImage == null && nullToAbsent
              ? const Value.absent()
              : Value(receiptImage),
      localImagePath:
          localImagePath == null && nullToAbsent
              ? const Value.absent()
              : Value(localImagePath),
      isSynced: Value(isSynced),
      createdAt: Value(createdAt),
    );
  }

  factory CashMovementsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashMovementsLocalData(
      id: serializer.fromJson<int>(json['id']),
      serverId: serializer.fromJson<int?>(json['server_id']),
      localId: serializer.fromJson<String>(json['local_id']),
      cashierSessionId: serializer.fromJson<int?>(json['cashier_session_id']),
      cashierSessionLocalId: serializer.fromJson<String?>(
        json['cashier_session_local_id'],
      ),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      userId: serializer.fromJson<int>(json['user_id']),
      category: serializer.fromJson<String>(json['category']),
      type: serializer.fromJson<String>(json['type']),
      amount: serializer.fromJson<double>(json['amount']),
      description: serializer.fromJson<String>(json['description']),
      receiptImage: serializer.fromJson<String?>(json['receipt_image']),
      localImagePath: serializer.fromJson<String?>(json['local_image_path']),
      isSynced: serializer.fromJson<bool>(json['is_synced']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'server_id': serializer.toJson<int?>(serverId),
      'local_id': serializer.toJson<String>(localId),
      'cashier_session_id': serializer.toJson<int?>(cashierSessionId),
      'cashier_session_local_id': serializer.toJson<String?>(
        cashierSessionLocalId,
      ),
      'outlet_id': serializer.toJson<int>(outletId),
      'user_id': serializer.toJson<int>(userId),
      'category': serializer.toJson<String>(category),
      'type': serializer.toJson<String>(type),
      'amount': serializer.toJson<double>(amount),
      'description': serializer.toJson<String>(description),
      'receipt_image': serializer.toJson<String?>(receiptImage),
      'local_image_path': serializer.toJson<String?>(localImagePath),
      'is_synced': serializer.toJson<bool>(isSynced),
      'created_at': serializer.toJson<DateTime>(createdAt),
    };
  }

  CashMovementsLocalData copyWith({
    int? id,
    Value<int?> serverId = const Value.absent(),
    String? localId,
    Value<int?> cashierSessionId = const Value.absent(),
    Value<String?> cashierSessionLocalId = const Value.absent(),
    int? outletId,
    int? userId,
    String? category,
    String? type,
    double? amount,
    String? description,
    Value<String?> receiptImage = const Value.absent(),
    Value<String?> localImagePath = const Value.absent(),
    bool? isSynced,
    DateTime? createdAt,
  }) => CashMovementsLocalData(
    id: id ?? this.id,
    serverId: serverId.present ? serverId.value : this.serverId,
    localId: localId ?? this.localId,
    cashierSessionId:
        cashierSessionId.present
            ? cashierSessionId.value
            : this.cashierSessionId,
    cashierSessionLocalId:
        cashierSessionLocalId.present
            ? cashierSessionLocalId.value
            : this.cashierSessionLocalId,
    outletId: outletId ?? this.outletId,
    userId: userId ?? this.userId,
    category: category ?? this.category,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    receiptImage: receiptImage.present ? receiptImage.value : this.receiptImage,
    localImagePath:
        localImagePath.present ? localImagePath.value : this.localImagePath,
    isSynced: isSynced ?? this.isSynced,
    createdAt: createdAt ?? this.createdAt,
  );
  CashMovementsLocalData copyWithCompanion(CashMovementsLocalCompanion data) {
    return CashMovementsLocalData(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      localId: data.localId.present ? data.localId.value : this.localId,
      cashierSessionId:
          data.cashierSessionId.present
              ? data.cashierSessionId.value
              : this.cashierSessionId,
      cashierSessionLocalId:
          data.cashierSessionLocalId.present
              ? data.cashierSessionLocalId.value
              : this.cashierSessionLocalId,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      userId: data.userId.present ? data.userId.value : this.userId,
      category: data.category.present ? data.category.value : this.category,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      description:
          data.description.present ? data.description.value : this.description,
      receiptImage:
          data.receiptImage.present
              ? data.receiptImage.value
              : this.receiptImage,
      localImagePath:
          data.localImagePath.present
              ? data.localImagePath.value
              : this.localImagePath,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsLocalData(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('localId: $localId, ')
          ..write('cashierSessionId: $cashierSessionId, ')
          ..write('cashierSessionLocalId: $cashierSessionLocalId, ')
          ..write('outletId: $outletId, ')
          ..write('userId: $userId, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('receiptImage: $receiptImage, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('isSynced: $isSynced, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverId,
    localId,
    cashierSessionId,
    cashierSessionLocalId,
    outletId,
    userId,
    category,
    type,
    amount,
    description,
    receiptImage,
    localImagePath,
    isSynced,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashMovementsLocalData &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.localId == this.localId &&
          other.cashierSessionId == this.cashierSessionId &&
          other.cashierSessionLocalId == this.cashierSessionLocalId &&
          other.outletId == this.outletId &&
          other.userId == this.userId &&
          other.category == this.category &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.description == this.description &&
          other.receiptImage == this.receiptImage &&
          other.localImagePath == this.localImagePath &&
          other.isSynced == this.isSynced &&
          other.createdAt == this.createdAt);
}

class CashMovementsLocalCompanion
    extends UpdateCompanion<CashMovementsLocalData> {
  final Value<int> id;
  final Value<int?> serverId;
  final Value<String> localId;
  final Value<int?> cashierSessionId;
  final Value<String?> cashierSessionLocalId;
  final Value<int> outletId;
  final Value<int> userId;
  final Value<String> category;
  final Value<String> type;
  final Value<double> amount;
  final Value<String> description;
  final Value<String?> receiptImage;
  final Value<String?> localImagePath;
  final Value<bool> isSynced;
  final Value<DateTime> createdAt;
  const CashMovementsLocalCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.localId = const Value.absent(),
    this.cashierSessionId = const Value.absent(),
    this.cashierSessionLocalId = const Value.absent(),
    this.outletId = const Value.absent(),
    this.userId = const Value.absent(),
    this.category = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
    this.receiptImage = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CashMovementsLocalCompanion.insert({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    required String localId,
    this.cashierSessionId = const Value.absent(),
    this.cashierSessionLocalId = const Value.absent(),
    required int outletId,
    required int userId,
    this.category = const Value.absent(),
    required String type,
    required double amount,
    required String description,
    this.receiptImage = const Value.absent(),
    this.localImagePath = const Value.absent(),
    this.isSynced = const Value.absent(),
    required DateTime createdAt,
  }) : localId = Value(localId),
       outletId = Value(outletId),
       userId = Value(userId),
       type = Value(type),
       amount = Value(amount),
       description = Value(description),
       createdAt = Value(createdAt);
  static Insertable<CashMovementsLocalData> custom({
    Expression<int>? id,
    Expression<int>? serverId,
    Expression<String>? localId,
    Expression<int>? cashierSessionId,
    Expression<String>? cashierSessionLocalId,
    Expression<int>? outletId,
    Expression<int>? userId,
    Expression<String>? category,
    Expression<String>? type,
    Expression<double>? amount,
    Expression<String>? description,
    Expression<String>? receiptImage,
    Expression<String>? localImagePath,
    Expression<bool>? isSynced,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (localId != null) 'local_id': localId,
      if (cashierSessionId != null) 'cashier_session_id': cashierSessionId,
      if (cashierSessionLocalId != null)
        'cashier_session_local_id': cashierSessionLocalId,
      if (outletId != null) 'outlet_id': outletId,
      if (userId != null) 'user_id': userId,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
      if (receiptImage != null) 'receipt_image': receiptImage,
      if (localImagePath != null) 'local_image_path': localImagePath,
      if (isSynced != null) 'is_synced': isSynced,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CashMovementsLocalCompanion copyWith({
    Value<int>? id,
    Value<int?>? serverId,
    Value<String>? localId,
    Value<int?>? cashierSessionId,
    Value<String?>? cashierSessionLocalId,
    Value<int>? outletId,
    Value<int>? userId,
    Value<String>? category,
    Value<String>? type,
    Value<double>? amount,
    Value<String>? description,
    Value<String?>? receiptImage,
    Value<String?>? localImagePath,
    Value<bool>? isSynced,
    Value<DateTime>? createdAt,
  }) {
    return CashMovementsLocalCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      localId: localId ?? this.localId,
      cashierSessionId: cashierSessionId ?? this.cashierSessionId,
      cashierSessionLocalId:
          cashierSessionLocalId ?? this.cashierSessionLocalId,
      outletId: outletId ?? this.outletId,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      receiptImage: receiptImage ?? this.receiptImage,
      localImagePath: localImagePath ?? this.localImagePath,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (cashierSessionId.present) {
      map['cashier_session_id'] = Variable<int>(cashierSessionId.value);
    }
    if (cashierSessionLocalId.present) {
      map['cashier_session_local_id'] = Variable<String>(
        cashierSessionLocalId.value,
      );
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (receiptImage.present) {
      map['receipt_image'] = Variable<String>(receiptImage.value);
    }
    if (localImagePath.present) {
      map['local_image_path'] = Variable<String>(localImagePath.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashMovementsLocalCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('localId: $localId, ')
          ..write('cashierSessionId: $cashierSessionId, ')
          ..write('cashierSessionLocalId: $cashierSessionLocalId, ')
          ..write('outletId: $outletId, ')
          ..write('userId: $userId, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('receiptImage: $receiptImage, ')
          ..write('localImagePath: $localImagePath, ')
          ..write('isSynced: $isSynced, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionsLocalTable extends db.TransactionsLocal
    with TableInfo<$TransactionsLocalTable, TransactionsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _transactionCodeMeta = const VerificationMeta(
    'transactionCode',
  );
  @override
  late final GeneratedColumn<String> transactionCode = GeneratedColumn<String>(
    'transaction_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashierSessionIdMeta = const VerificationMeta(
    'cashierSessionId',
  );
  @override
  late final GeneratedColumn<int> cashierSessionId = GeneratedColumn<int>(
    'cashier_session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashierSessionLocalIdMeta =
      const VerificationMeta('cashierSessionLocalId');
  @override
  late final GeneratedColumn<String> cashierSessionLocalId =
      GeneratedColumn<String>(
        'cashier_session_local_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tableNumberMeta = const VerificationMeta(
    'tableNumber',
  );
  @override
  late final GeneratedColumn<String> tableNumber = GeneratedColumn<String>(
    'table_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedByUserIdMeta = const VerificationMeta(
    'openedByUserId',
  );
  @override
  late final GeneratedColumn<int> openedByUserId = GeneratedColumn<int>(
    'opened_by_user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderTypeMeta = const VerificationMeta(
    'orderType',
  );
  @override
  late final GeneratedColumn<String> orderType = GeneratedColumn<String>(
    'order_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _taxAmountMeta = const VerificationMeta(
    'taxAmount',
  );
  @override
  late final GeneratedColumn<double> taxAmount = GeneratedColumn<double>(
    'tax_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _serviceChargeAmountMeta =
      const VerificationMeta('serviceChargeAmount');
  @override
  late final GeneratedColumn<double> serviceChargeAmount =
      GeneratedColumn<double>(
        'service_charge_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalCostMeta = const VerificationMeta(
    'totalCost',
  );
  @override
  late final GeneratedColumn<double> totalCost = GeneratedColumn<double>(
    'total_cost',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _grossProfitMeta = const VerificationMeta(
    'grossProfit',
  );
  @override
  late final GeneratedColumn<double> grossProfit = GeneratedColumn<double>(
    'gross_profit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _paymentMethodMeta = const VerificationMeta(
    'paymentMethod',
  );
  @override
  late final GeneratedColumn<String> paymentMethod = GeneratedColumn<String>(
    'payment_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ewalletTypeMeta = const VerificationMeta(
    'ewalletType',
  );
  @override
  late final GeneratedColumn<String> ewalletType = GeneratedColumn<String>(
    'ewallet_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountPaidMeta = const VerificationMeta(
    'amountPaid',
  );
  @override
  late final GeneratedColumn<double> amountPaid = GeneratedColumn<double>(
    'amount_paid',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeAmountMeta = const VerificationMeta(
    'changeAmount',
  );
  @override
  late final GeneratedColumn<double> changeAmount = GeneratedColumn<double>(
    'change_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('completed'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemsJsonMeta = const VerificationMeta(
    'itemsJson',
  );
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
    'items_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionCode,
    userId,
    outletId,
    cashierSessionId,
    cashierSessionLocalId,
    customerName,
    tableNumber,
    openedByUserId,
    openedAt,
    orderType,
    subtotal,
    discount,
    taxAmount,
    serviceChargeAmount,
    totalAmount,
    totalCost,
    grossProfit,
    paymentMethod,
    bank,
    ewalletType,
    amountPaid,
    changeAmount,
    status,
    notes,
    itemsJson,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_code')) {
      context.handle(
        _transactionCodeMeta,
        transactionCode.isAcceptableOrUnknown(
          data['transaction_code']!,
          _transactionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionCodeMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('cashier_session_id')) {
      context.handle(
        _cashierSessionIdMeta,
        cashierSessionId.isAcceptableOrUnknown(
          data['cashier_session_id']!,
          _cashierSessionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cashierSessionIdMeta);
    }
    if (data.containsKey('cashier_session_local_id')) {
      context.handle(
        _cashierSessionLocalIdMeta,
        cashierSessionLocalId.isAcceptableOrUnknown(
          data['cashier_session_local_id']!,
          _cashierSessionLocalIdMeta,
        ),
      );
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('table_number')) {
      context.handle(
        _tableNumberMeta,
        tableNumber.isAcceptableOrUnknown(
          data['table_number']!,
          _tableNumberMeta,
        ),
      );
    }
    if (data.containsKey('opened_by_user_id')) {
      context.handle(
        _openedByUserIdMeta,
        openedByUserId.isAcceptableOrUnknown(
          data['opened_by_user_id']!,
          _openedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    if (data.containsKey('order_type')) {
      context.handle(
        _orderTypeMeta,
        orderType.isAcceptableOrUnknown(data['order_type']!, _orderTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_orderTypeMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
      );
    }
    if (data.containsKey('tax_amount')) {
      context.handle(
        _taxAmountMeta,
        taxAmount.isAcceptableOrUnknown(data['tax_amount']!, _taxAmountMeta),
      );
    }
    if (data.containsKey('service_charge_amount')) {
      context.handle(
        _serviceChargeAmountMeta,
        serviceChargeAmount.isAcceptableOrUnknown(
          data['service_charge_amount']!,
          _serviceChargeAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('total_cost')) {
      context.handle(
        _totalCostMeta,
        totalCost.isAcceptableOrUnknown(data['total_cost']!, _totalCostMeta),
      );
    }
    if (data.containsKey('gross_profit')) {
      context.handle(
        _grossProfitMeta,
        grossProfit.isAcceptableOrUnknown(
          data['gross_profit']!,
          _grossProfitMeta,
        ),
      );
    }
    if (data.containsKey('payment_method')) {
      context.handle(
        _paymentMethodMeta,
        paymentMethod.isAcceptableOrUnknown(
          data['payment_method']!,
          _paymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paymentMethodMeta);
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('ewallet_type')) {
      context.handle(
        _ewalletTypeMeta,
        ewalletType.isAcceptableOrUnknown(
          data['ewallet_type']!,
          _ewalletTypeMeta,
        ),
      );
    }
    if (data.containsKey('amount_paid')) {
      context.handle(
        _amountPaidMeta,
        amountPaid.isAcceptableOrUnknown(data['amount_paid']!, _amountPaidMeta),
      );
    } else if (isInserting) {
      context.missing(_amountPaidMeta);
    }
    if (data.containsKey('change_amount')) {
      context.handle(
        _changeAmountMeta,
        changeAmount.isAcceptableOrUnknown(
          data['change_amount']!,
          _changeAmountMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('items_json')) {
      context.handle(
        _itemsJsonMeta,
        itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_itemsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionsLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      transactionCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}transaction_code'],
          )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      ),
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      cashierSessionId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}cashier_session_id'],
          )!,
      cashierSessionLocalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_session_local_id'],
      ),
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      ),
      tableNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table_number'],
      ),
      openedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opened_by_user_id'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      ),
      orderType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}order_type'],
          )!,
      subtotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}subtotal'],
          )!,
      discount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}discount'],
          )!,
      taxAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}tax_amount'],
          )!,
      serviceChargeAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}service_charge_amount'],
          )!,
      totalAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_amount'],
          )!,
      totalCost:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_cost'],
          )!,
      grossProfit:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}gross_profit'],
          )!,
      paymentMethod:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}payment_method'],
          )!,
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      ewalletType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ewallet_type'],
      ),
      amountPaid:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}amount_paid'],
          )!,
      changeAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}change_amount'],
          )!,
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      itemsJson:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}items_json'],
          )!,
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $TransactionsLocalTable createAlias(String alias) {
    return $TransactionsLocalTable(attachedDatabase, alias);
  }
}

class TransactionsLocalData extends DataClass
    implements Insertable<TransactionsLocalData> {
  final int id;
  final String transactionCode;
  final int? userId;
  final int outletId;
  final int cashierSessionId;
  final String? cashierSessionLocalId;
  final String? customerName;
  final String? tableNumber;
  final int? openedByUserId;
  final DateTime? openedAt;
  final String orderType;
  final double subtotal;
  final double discount;
  final double taxAmount;
  final double serviceChargeAmount;
  final double totalAmount;
  final double totalCost;
  final double grossProfit;
  final String paymentMethod;
  final String? bank;
  final String? ewalletType;
  final double amountPaid;
  final double changeAmount;
  final String status;
  final String? notes;
  final String itemsJson;
  final DateTime createdAt;
  final DateTime updatedAt;
  const TransactionsLocalData({
    required this.id,
    required this.transactionCode,
    this.userId,
    required this.outletId,
    required this.cashierSessionId,
    this.cashierSessionLocalId,
    this.customerName,
    this.tableNumber,
    this.openedByUserId,
    this.openedAt,
    required this.orderType,
    required this.subtotal,
    required this.discount,
    required this.taxAmount,
    required this.serviceChargeAmount,
    required this.totalAmount,
    required this.totalCost,
    required this.grossProfit,
    required this.paymentMethod,
    this.bank,
    this.ewalletType,
    required this.amountPaid,
    required this.changeAmount,
    required this.status,
    this.notes,
    required this.itemsJson,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_code'] = Variable<String>(transactionCode);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<int>(userId);
    }
    map['outlet_id'] = Variable<int>(outletId);
    map['cashier_session_id'] = Variable<int>(cashierSessionId);
    if (!nullToAbsent || cashierSessionLocalId != null) {
      map['cashier_session_local_id'] = Variable<String>(cashierSessionLocalId);
    }
    if (!nullToAbsent || customerName != null) {
      map['customer_name'] = Variable<String>(customerName);
    }
    if (!nullToAbsent || tableNumber != null) {
      map['table_number'] = Variable<String>(tableNumber);
    }
    if (!nullToAbsent || openedByUserId != null) {
      map['opened_by_user_id'] = Variable<int>(openedByUserId);
    }
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<DateTime>(openedAt);
    }
    map['order_type'] = Variable<String>(orderType);
    map['subtotal'] = Variable<double>(subtotal);
    map['discount'] = Variable<double>(discount);
    map['tax_amount'] = Variable<double>(taxAmount);
    map['service_charge_amount'] = Variable<double>(serviceChargeAmount);
    map['total_amount'] = Variable<double>(totalAmount);
    map['total_cost'] = Variable<double>(totalCost);
    map['gross_profit'] = Variable<double>(grossProfit);
    map['payment_method'] = Variable<String>(paymentMethod);
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    if (!nullToAbsent || ewalletType != null) {
      map['ewallet_type'] = Variable<String>(ewalletType);
    }
    map['amount_paid'] = Variable<double>(amountPaid);
    map['change_amount'] = Variable<double>(changeAmount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['items_json'] = Variable<String>(itemsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TransactionsLocalCompanion toCompanion(bool nullToAbsent) {
    return TransactionsLocalCompanion(
      id: Value(id),
      transactionCode: Value(transactionCode),
      userId:
          userId == null && nullToAbsent ? const Value.absent() : Value(userId),
      outletId: Value(outletId),
      cashierSessionId: Value(cashierSessionId),
      cashierSessionLocalId:
          cashierSessionLocalId == null && nullToAbsent
              ? const Value.absent()
              : Value(cashierSessionLocalId),
      customerName:
          customerName == null && nullToAbsent
              ? const Value.absent()
              : Value(customerName),
      tableNumber:
          tableNumber == null && nullToAbsent
              ? const Value.absent()
              : Value(tableNumber),
      openedByUserId:
          openedByUserId == null && nullToAbsent
              ? const Value.absent()
              : Value(openedByUserId),
      openedAt:
          openedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(openedAt),
      orderType: Value(orderType),
      subtotal: Value(subtotal),
      discount: Value(discount),
      taxAmount: Value(taxAmount),
      serviceChargeAmount: Value(serviceChargeAmount),
      totalAmount: Value(totalAmount),
      totalCost: Value(totalCost),
      grossProfit: Value(grossProfit),
      paymentMethod: Value(paymentMethod),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      ewalletType:
          ewalletType == null && nullToAbsent
              ? const Value.absent()
              : Value(ewalletType),
      amountPaid: Value(amountPaid),
      changeAmount: Value(changeAmount),
      status: Value(status),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      itemsJson: Value(itemsJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory TransactionsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionsLocalData(
      id: serializer.fromJson<int>(json['id']),
      transactionCode: serializer.fromJson<String>(json['transaction_code']),
      userId: serializer.fromJson<int?>(json['user_id']),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      cashierSessionId: serializer.fromJson<int>(json['cashier_session_id']),
      cashierSessionLocalId: serializer.fromJson<String?>(
        json['cashier_session_local_id'],
      ),
      customerName: serializer.fromJson<String?>(json['customer_name']),
      tableNumber: serializer.fromJson<String?>(json['table_number']),
      openedByUserId: serializer.fromJson<int?>(json['opened_by_user_id']),
      openedAt: serializer.fromJson<DateTime?>(json['opened_at']),
      orderType: serializer.fromJson<String>(json['order_type']),
      subtotal: serializer.fromJson<double>(json['subtotal']),
      discount: serializer.fromJson<double>(json['discount']),
      taxAmount: serializer.fromJson<double>(json['tax_amount']),
      serviceChargeAmount: serializer.fromJson<double>(
        json['service_charge_amount'],
      ),
      totalAmount: serializer.fromJson<double>(json['total_amount']),
      totalCost: serializer.fromJson<double>(json['total_cost']),
      grossProfit: serializer.fromJson<double>(json['gross_profit']),
      paymentMethod: serializer.fromJson<String>(json['payment_method']),
      bank: serializer.fromJson<String?>(json['bank']),
      ewalletType: serializer.fromJson<String?>(json['ewallet_type']),
      amountPaid: serializer.fromJson<double>(json['amount_paid']),
      changeAmount: serializer.fromJson<double>(json['change_amount']),
      status: serializer.fromJson<String>(json['status']),
      notes: serializer.fromJson<String?>(json['notes']),
      itemsJson: serializer.fromJson<String>(json['items_json']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transaction_code': serializer.toJson<String>(transactionCode),
      'user_id': serializer.toJson<int?>(userId),
      'outlet_id': serializer.toJson<int>(outletId),
      'cashier_session_id': serializer.toJson<int>(cashierSessionId),
      'cashier_session_local_id': serializer.toJson<String?>(
        cashierSessionLocalId,
      ),
      'customer_name': serializer.toJson<String?>(customerName),
      'table_number': serializer.toJson<String?>(tableNumber),
      'opened_by_user_id': serializer.toJson<int?>(openedByUserId),
      'opened_at': serializer.toJson<DateTime?>(openedAt),
      'order_type': serializer.toJson<String>(orderType),
      'subtotal': serializer.toJson<double>(subtotal),
      'discount': serializer.toJson<double>(discount),
      'tax_amount': serializer.toJson<double>(taxAmount),
      'service_charge_amount': serializer.toJson<double>(serviceChargeAmount),
      'total_amount': serializer.toJson<double>(totalAmount),
      'total_cost': serializer.toJson<double>(totalCost),
      'gross_profit': serializer.toJson<double>(grossProfit),
      'payment_method': serializer.toJson<String>(paymentMethod),
      'bank': serializer.toJson<String?>(bank),
      'ewallet_type': serializer.toJson<String?>(ewalletType),
      'amount_paid': serializer.toJson<double>(amountPaid),
      'change_amount': serializer.toJson<double>(changeAmount),
      'status': serializer.toJson<String>(status),
      'notes': serializer.toJson<String?>(notes),
      'items_json': serializer.toJson<String>(itemsJson),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  TransactionsLocalData copyWith({
    int? id,
    String? transactionCode,
    Value<int?> userId = const Value.absent(),
    int? outletId,
    int? cashierSessionId,
    Value<String?> cashierSessionLocalId = const Value.absent(),
    Value<String?> customerName = const Value.absent(),
    Value<String?> tableNumber = const Value.absent(),
    Value<int?> openedByUserId = const Value.absent(),
    Value<DateTime?> openedAt = const Value.absent(),
    String? orderType,
    double? subtotal,
    double? discount,
    double? taxAmount,
    double? serviceChargeAmount,
    double? totalAmount,
    double? totalCost,
    double? grossProfit,
    String? paymentMethod,
    Value<String?> bank = const Value.absent(),
    Value<String?> ewalletType = const Value.absent(),
    double? amountPaid,
    double? changeAmount,
    String? status,
    Value<String?> notes = const Value.absent(),
    String? itemsJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => TransactionsLocalData(
    id: id ?? this.id,
    transactionCode: transactionCode ?? this.transactionCode,
    userId: userId.present ? userId.value : this.userId,
    outletId: outletId ?? this.outletId,
    cashierSessionId: cashierSessionId ?? this.cashierSessionId,
    cashierSessionLocalId:
        cashierSessionLocalId.present
            ? cashierSessionLocalId.value
            : this.cashierSessionLocalId,
    customerName: customerName.present ? customerName.value : this.customerName,
    tableNumber: tableNumber.present ? tableNumber.value : this.tableNumber,
    openedByUserId:
        openedByUserId.present ? openedByUserId.value : this.openedByUserId,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
    orderType: orderType ?? this.orderType,
    subtotal: subtotal ?? this.subtotal,
    discount: discount ?? this.discount,
    taxAmount: taxAmount ?? this.taxAmount,
    serviceChargeAmount: serviceChargeAmount ?? this.serviceChargeAmount,
    totalAmount: totalAmount ?? this.totalAmount,
    totalCost: totalCost ?? this.totalCost,
    grossProfit: grossProfit ?? this.grossProfit,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    bank: bank.present ? bank.value : this.bank,
    ewalletType: ewalletType.present ? ewalletType.value : this.ewalletType,
    amountPaid: amountPaid ?? this.amountPaid,
    changeAmount: changeAmount ?? this.changeAmount,
    status: status ?? this.status,
    notes: notes.present ? notes.value : this.notes,
    itemsJson: itemsJson ?? this.itemsJson,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  TransactionsLocalData copyWithCompanion(TransactionsLocalCompanion data) {
    return TransactionsLocalData(
      id: data.id.present ? data.id.value : this.id,
      transactionCode:
          data.transactionCode.present
              ? data.transactionCode.value
              : this.transactionCode,
      userId: data.userId.present ? data.userId.value : this.userId,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      cashierSessionId:
          data.cashierSessionId.present
              ? data.cashierSessionId.value
              : this.cashierSessionId,
      cashierSessionLocalId:
          data.cashierSessionLocalId.present
              ? data.cashierSessionLocalId.value
              : this.cashierSessionLocalId,
      customerName:
          data.customerName.present
              ? data.customerName.value
              : this.customerName,
      tableNumber:
          data.tableNumber.present ? data.tableNumber.value : this.tableNumber,
      openedByUserId:
          data.openedByUserId.present
              ? data.openedByUserId.value
              : this.openedByUserId,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      orderType: data.orderType.present ? data.orderType.value : this.orderType,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      discount: data.discount.present ? data.discount.value : this.discount,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      serviceChargeAmount:
          data.serviceChargeAmount.present
              ? data.serviceChargeAmount.value
              : this.serviceChargeAmount,
      totalAmount:
          data.totalAmount.present ? data.totalAmount.value : this.totalAmount,
      totalCost: data.totalCost.present ? data.totalCost.value : this.totalCost,
      grossProfit:
          data.grossProfit.present ? data.grossProfit.value : this.grossProfit,
      paymentMethod:
          data.paymentMethod.present
              ? data.paymentMethod.value
              : this.paymentMethod,
      bank: data.bank.present ? data.bank.value : this.bank,
      ewalletType:
          data.ewalletType.present ? data.ewalletType.value : this.ewalletType,
      amountPaid:
          data.amountPaid.present ? data.amountPaid.value : this.amountPaid,
      changeAmount:
          data.changeAmount.present
              ? data.changeAmount.value
              : this.changeAmount,
      status: data.status.present ? data.status.value : this.status,
      notes: data.notes.present ? data.notes.value : this.notes,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsLocalData(')
          ..write('id: $id, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('userId: $userId, ')
          ..write('outletId: $outletId, ')
          ..write('cashierSessionId: $cashierSessionId, ')
          ..write('cashierSessionLocalId: $cashierSessionLocalId, ')
          ..write('customerName: $customerName, ')
          ..write('tableNumber: $tableNumber, ')
          ..write('openedByUserId: $openedByUserId, ')
          ..write('openedAt: $openedAt, ')
          ..write('orderType: $orderType, ')
          ..write('subtotal: $subtotal, ')
          ..write('discount: $discount, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('serviceChargeAmount: $serviceChargeAmount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('totalCost: $totalCost, ')
          ..write('grossProfit: $grossProfit, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('bank: $bank, ')
          ..write('ewalletType: $ewalletType, ')
          ..write('amountPaid: $amountPaid, ')
          ..write('changeAmount: $changeAmount, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    transactionCode,
    userId,
    outletId,
    cashierSessionId,
    cashierSessionLocalId,
    customerName,
    tableNumber,
    openedByUserId,
    openedAt,
    orderType,
    subtotal,
    discount,
    taxAmount,
    serviceChargeAmount,
    totalAmount,
    totalCost,
    grossProfit,
    paymentMethod,
    bank,
    ewalletType,
    amountPaid,
    changeAmount,
    status,
    notes,
    itemsJson,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionsLocalData &&
          other.id == this.id &&
          other.transactionCode == this.transactionCode &&
          other.userId == this.userId &&
          other.outletId == this.outletId &&
          other.cashierSessionId == this.cashierSessionId &&
          other.cashierSessionLocalId == this.cashierSessionLocalId &&
          other.customerName == this.customerName &&
          other.tableNumber == this.tableNumber &&
          other.openedByUserId == this.openedByUserId &&
          other.openedAt == this.openedAt &&
          other.orderType == this.orderType &&
          other.subtotal == this.subtotal &&
          other.discount == this.discount &&
          other.taxAmount == this.taxAmount &&
          other.serviceChargeAmount == this.serviceChargeAmount &&
          other.totalAmount == this.totalAmount &&
          other.totalCost == this.totalCost &&
          other.grossProfit == this.grossProfit &&
          other.paymentMethod == this.paymentMethod &&
          other.bank == this.bank &&
          other.ewalletType == this.ewalletType &&
          other.amountPaid == this.amountPaid &&
          other.changeAmount == this.changeAmount &&
          other.status == this.status &&
          other.notes == this.notes &&
          other.itemsJson == this.itemsJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class TransactionsLocalCompanion
    extends UpdateCompanion<TransactionsLocalData> {
  final Value<int> id;
  final Value<String> transactionCode;
  final Value<int?> userId;
  final Value<int> outletId;
  final Value<int> cashierSessionId;
  final Value<String?> cashierSessionLocalId;
  final Value<String?> customerName;
  final Value<String?> tableNumber;
  final Value<int?> openedByUserId;
  final Value<DateTime?> openedAt;
  final Value<String> orderType;
  final Value<double> subtotal;
  final Value<double> discount;
  final Value<double> taxAmount;
  final Value<double> serviceChargeAmount;
  final Value<double> totalAmount;
  final Value<double> totalCost;
  final Value<double> grossProfit;
  final Value<String> paymentMethod;
  final Value<String?> bank;
  final Value<String?> ewalletType;
  final Value<double> amountPaid;
  final Value<double> changeAmount;
  final Value<String> status;
  final Value<String?> notes;
  final Value<String> itemsJson;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const TransactionsLocalCompanion({
    this.id = const Value.absent(),
    this.transactionCode = const Value.absent(),
    this.userId = const Value.absent(),
    this.outletId = const Value.absent(),
    this.cashierSessionId = const Value.absent(),
    this.cashierSessionLocalId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.tableNumber = const Value.absent(),
    this.openedByUserId = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.orderType = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.discount = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.serviceChargeAmount = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.totalCost = const Value.absent(),
    this.grossProfit = const Value.absent(),
    this.paymentMethod = const Value.absent(),
    this.bank = const Value.absent(),
    this.ewalletType = const Value.absent(),
    this.amountPaid = const Value.absent(),
    this.changeAmount = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    this.itemsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TransactionsLocalCompanion.insert({
    this.id = const Value.absent(),
    required String transactionCode,
    this.userId = const Value.absent(),
    required int outletId,
    required int cashierSessionId,
    this.cashierSessionLocalId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.tableNumber = const Value.absent(),
    this.openedByUserId = const Value.absent(),
    this.openedAt = const Value.absent(),
    required String orderType,
    this.subtotal = const Value.absent(),
    this.discount = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.serviceChargeAmount = const Value.absent(),
    required double totalAmount,
    this.totalCost = const Value.absent(),
    this.grossProfit = const Value.absent(),
    required String paymentMethod,
    this.bank = const Value.absent(),
    this.ewalletType = const Value.absent(),
    required double amountPaid,
    this.changeAmount = const Value.absent(),
    this.status = const Value.absent(),
    this.notes = const Value.absent(),
    required String itemsJson,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : transactionCode = Value(transactionCode),
       outletId = Value(outletId),
       cashierSessionId = Value(cashierSessionId),
       orderType = Value(orderType),
       totalAmount = Value(totalAmount),
       paymentMethod = Value(paymentMethod),
       amountPaid = Value(amountPaid),
       itemsJson = Value(itemsJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<TransactionsLocalData> custom({
    Expression<int>? id,
    Expression<String>? transactionCode,
    Expression<int>? userId,
    Expression<int>? outletId,
    Expression<int>? cashierSessionId,
    Expression<String>? cashierSessionLocalId,
    Expression<String>? customerName,
    Expression<String>? tableNumber,
    Expression<int>? openedByUserId,
    Expression<DateTime>? openedAt,
    Expression<String>? orderType,
    Expression<double>? subtotal,
    Expression<double>? discount,
    Expression<double>? taxAmount,
    Expression<double>? serviceChargeAmount,
    Expression<double>? totalAmount,
    Expression<double>? totalCost,
    Expression<double>? grossProfit,
    Expression<String>? paymentMethod,
    Expression<String>? bank,
    Expression<String>? ewalletType,
    Expression<double>? amountPaid,
    Expression<double>? changeAmount,
    Expression<String>? status,
    Expression<String>? notes,
    Expression<String>? itemsJson,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionCode != null) 'transaction_code': transactionCode,
      if (userId != null) 'user_id': userId,
      if (outletId != null) 'outlet_id': outletId,
      if (cashierSessionId != null) 'cashier_session_id': cashierSessionId,
      if (cashierSessionLocalId != null)
        'cashier_session_local_id': cashierSessionLocalId,
      if (customerName != null) 'customer_name': customerName,
      if (tableNumber != null) 'table_number': tableNumber,
      if (openedByUserId != null) 'opened_by_user_id': openedByUserId,
      if (openedAt != null) 'opened_at': openedAt,
      if (orderType != null) 'order_type': orderType,
      if (subtotal != null) 'subtotal': subtotal,
      if (discount != null) 'discount': discount,
      if (taxAmount != null) 'tax_amount': taxAmount,
      if (serviceChargeAmount != null)
        'service_charge_amount': serviceChargeAmount,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (totalCost != null) 'total_cost': totalCost,
      if (grossProfit != null) 'gross_profit': grossProfit,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      if (bank != null) 'bank': bank,
      if (ewalletType != null) 'ewallet_type': ewalletType,
      if (amountPaid != null) 'amount_paid': amountPaid,
      if (changeAmount != null) 'change_amount': changeAmount,
      if (status != null) 'status': status,
      if (notes != null) 'notes': notes,
      if (itemsJson != null) 'items_json': itemsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TransactionsLocalCompanion copyWith({
    Value<int>? id,
    Value<String>? transactionCode,
    Value<int?>? userId,
    Value<int>? outletId,
    Value<int>? cashierSessionId,
    Value<String?>? cashierSessionLocalId,
    Value<String?>? customerName,
    Value<String?>? tableNumber,
    Value<int?>? openedByUserId,
    Value<DateTime?>? openedAt,
    Value<String>? orderType,
    Value<double>? subtotal,
    Value<double>? discount,
    Value<double>? taxAmount,
    Value<double>? serviceChargeAmount,
    Value<double>? totalAmount,
    Value<double>? totalCost,
    Value<double>? grossProfit,
    Value<String>? paymentMethod,
    Value<String?>? bank,
    Value<String?>? ewalletType,
    Value<double>? amountPaid,
    Value<double>? changeAmount,
    Value<String>? status,
    Value<String?>? notes,
    Value<String>? itemsJson,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return TransactionsLocalCompanion(
      id: id ?? this.id,
      transactionCode: transactionCode ?? this.transactionCode,
      userId: userId ?? this.userId,
      outletId: outletId ?? this.outletId,
      cashierSessionId: cashierSessionId ?? this.cashierSessionId,
      cashierSessionLocalId:
          cashierSessionLocalId ?? this.cashierSessionLocalId,
      customerName: customerName ?? this.customerName,
      tableNumber: tableNumber ?? this.tableNumber,
      openedByUserId: openedByUserId ?? this.openedByUserId,
      openedAt: openedAt ?? this.openedAt,
      orderType: orderType ?? this.orderType,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceChargeAmount: serviceChargeAmount ?? this.serviceChargeAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      totalCost: totalCost ?? this.totalCost,
      grossProfit: grossProfit ?? this.grossProfit,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      bank: bank ?? this.bank,
      ewalletType: ewalletType ?? this.ewalletType,
      amountPaid: amountPaid ?? this.amountPaid,
      changeAmount: changeAmount ?? this.changeAmount,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      itemsJson: itemsJson ?? this.itemsJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionCode.present) {
      map['transaction_code'] = Variable<String>(transactionCode.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (cashierSessionId.present) {
      map['cashier_session_id'] = Variable<int>(cashierSessionId.value);
    }
    if (cashierSessionLocalId.present) {
      map['cashier_session_local_id'] = Variable<String>(
        cashierSessionLocalId.value,
      );
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (tableNumber.present) {
      map['table_number'] = Variable<String>(tableNumber.value);
    }
    if (openedByUserId.present) {
      map['opened_by_user_id'] = Variable<int>(openedByUserId.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (orderType.present) {
      map['order_type'] = Variable<String>(orderType.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (taxAmount.present) {
      map['tax_amount'] = Variable<double>(taxAmount.value);
    }
    if (serviceChargeAmount.present) {
      map['service_charge_amount'] = Variable<double>(
        serviceChargeAmount.value,
      );
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (totalCost.present) {
      map['total_cost'] = Variable<double>(totalCost.value);
    }
    if (grossProfit.present) {
      map['gross_profit'] = Variable<double>(grossProfit.value);
    }
    if (paymentMethod.present) {
      map['payment_method'] = Variable<String>(paymentMethod.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (ewalletType.present) {
      map['ewallet_type'] = Variable<String>(ewalletType.value);
    }
    if (amountPaid.present) {
      map['amount_paid'] = Variable<double>(amountPaid.value);
    }
    if (changeAmount.present) {
      map['change_amount'] = Variable<double>(changeAmount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsLocalCompanion(')
          ..write('id: $id, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('userId: $userId, ')
          ..write('outletId: $outletId, ')
          ..write('cashierSessionId: $cashierSessionId, ')
          ..write('cashierSessionLocalId: $cashierSessionLocalId, ')
          ..write('customerName: $customerName, ')
          ..write('tableNumber: $tableNumber, ')
          ..write('openedByUserId: $openedByUserId, ')
          ..write('openedAt: $openedAt, ')
          ..write('orderType: $orderType, ')
          ..write('subtotal: $subtotal, ')
          ..write('discount: $discount, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('serviceChargeAmount: $serviceChargeAmount, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('totalCost: $totalCost, ')
          ..write('grossProfit: $grossProfit, ')
          ..write('paymentMethod: $paymentMethod, ')
          ..write('bank: $bank, ')
          ..write('ewalletType: $ewalletType, ')
          ..write('amountPaid: $amountPaid, ')
          ..write('changeAmount: $changeAmount, ')
          ..write('status: $status, ')
          ..write('notes: $notes, ')
          ..write('itemsJson: $itemsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RefundsLocalTable extends db.RefundsLocal
    with TableInfo<$RefundsLocalTable, RefundsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefundsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refundCodeMeta = const VerificationMeta(
    'refundCode',
  );
  @override
  late final GeneratedColumn<String> refundCode = GeneratedColumn<String>(
    'refund_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _transactionCodeMeta = const VerificationMeta(
    'transactionCode',
  );
  @override
  late final GeneratedColumn<String> transactionCode = GeneratedColumn<String>(
    'transaction_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta(
    'transactionId',
  );
  @override
  late final GeneratedColumn<int> transactionId = GeneratedColumn<int>(
    'transaction_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cashierSessionIdMeta = const VerificationMeta(
    'cashierSessionId',
  );
  @override
  late final GeneratedColumn<int> cashierSessionId = GeneratedColumn<int>(
    'cashier_session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cashierSessionLocalIdMeta =
      const VerificationMeta('cashierSessionLocalId');
  @override
  late final GeneratedColumn<String> cashierSessionLocalId =
      GeneratedColumn<String>(
        'cashier_session_local_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _requestedByUserIdMeta = const VerificationMeta(
    'requestedByUserId',
  );
  @override
  late final GeneratedColumn<int> requestedByUserId = GeneratedColumn<int>(
    'requested_by_user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _approvedByUserIdMeta = const VerificationMeta(
    'approvedByUserId',
  );
  @override
  late final GeneratedColumn<int> approvedByUserId = GeneratedColumn<int>(
    'approved_by_user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refundTypeMeta = const VerificationMeta(
    'refundType',
  );
  @override
  late final GeneratedColumn<String> refundType = GeneratedColumn<String>(
    'refund_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalRefundMeta = const VerificationMeta(
    'subtotalRefund',
  );
  @override
  late final GeneratedColumn<double> subtotalRefund = GeneratedColumn<double>(
    'subtotal_refund',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _taxRefundMeta = const VerificationMeta(
    'taxRefund',
  );
  @override
  late final GeneratedColumn<double> taxRefund = GeneratedColumn<double>(
    'tax_refund',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _serviceChargeRefundMeta =
      const VerificationMeta('serviceChargeRefund');
  @override
  late final GeneratedColumn<double> serviceChargeRefund =
      GeneratedColumn<double>(
        'service_charge_refund',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _totalRefundAmountMeta = const VerificationMeta(
    'totalRefundAmount',
  );
  @override
  late final GeneratedColumn<double> totalRefundAmount =
      GeneratedColumn<double>(
        'total_refund_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _originalPaymentMethodMeta =
      const VerificationMeta('originalPaymentMethod');
  @override
  late final GeneratedColumn<String> originalPaymentMethod =
      GeneratedColumn<String>(
        'original_payment_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _refundPaymentMethodMeta =
      const VerificationMeta('refundPaymentMethod');
  @override
  late final GeneratedColumn<String> refundPaymentMethod =
      GeneratedColumn<String>(
        'refund_payment_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('cash'),
      );
  static const VerificationMeta _restockInventoryMeta = const VerificationMeta(
    'restockInventory',
  );
  @override
  late final GeneratedColumn<bool> restockInventory = GeneratedColumn<bool>(
    'restock_inventory',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("restock_inventory" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _rejectionReasonMeta = const VerificationMeta(
    'rejectionReason',
  );
  @override
  late final GeneratedColumn<String> rejectionReason = GeneratedColumn<String>(
    'rejection_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _approvedAtMeta = const VerificationMeta(
    'approvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> approvedAt = GeneratedColumn<DateTime>(
    'approved_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSyncedMeta = const VerificationMeta(
    'isSynced',
  );
  @override
  late final GeneratedColumn<bool> isSynced = GeneratedColumn<bool>(
    'is_synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    refundCode,
    transactionCode,
    transactionId,
    outletId,
    cashierSessionId,
    cashierSessionLocalId,
    requestedByUserId,
    approvedByUserId,
    refundType,
    subtotalRefund,
    taxRefund,
    serviceChargeRefund,
    totalRefundAmount,
    originalPaymentMethod,
    refundPaymentMethod,
    restockInventory,
    reason,
    status,
    rejectionReason,
    approvedAt,
    completedAt,
    isSynced,
    syncedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refunds_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<RefundsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('refund_code')) {
      context.handle(
        _refundCodeMeta,
        refundCode.isAcceptableOrUnknown(data['refund_code']!, _refundCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_refundCodeMeta);
    }
    if (data.containsKey('transaction_code')) {
      context.handle(
        _transactionCodeMeta,
        transactionCode.isAcceptableOrUnknown(
          data['transaction_code']!,
          _transactionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionCodeMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(
          data['transaction_id']!,
          _transactionIdMeta,
        ),
      );
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('cashier_session_id')) {
      context.handle(
        _cashierSessionIdMeta,
        cashierSessionId.isAcceptableOrUnknown(
          data['cashier_session_id']!,
          _cashierSessionIdMeta,
        ),
      );
    }
    if (data.containsKey('cashier_session_local_id')) {
      context.handle(
        _cashierSessionLocalIdMeta,
        cashierSessionLocalId.isAcceptableOrUnknown(
          data['cashier_session_local_id']!,
          _cashierSessionLocalIdMeta,
        ),
      );
    }
    if (data.containsKey('requested_by_user_id')) {
      context.handle(
        _requestedByUserIdMeta,
        requestedByUserId.isAcceptableOrUnknown(
          data['requested_by_user_id']!,
          _requestedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('approved_by_user_id')) {
      context.handle(
        _approvedByUserIdMeta,
        approvedByUserId.isAcceptableOrUnknown(
          data['approved_by_user_id']!,
          _approvedByUserIdMeta,
        ),
      );
    }
    if (data.containsKey('refund_type')) {
      context.handle(
        _refundTypeMeta,
        refundType.isAcceptableOrUnknown(data['refund_type']!, _refundTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_refundTypeMeta);
    }
    if (data.containsKey('subtotal_refund')) {
      context.handle(
        _subtotalRefundMeta,
        subtotalRefund.isAcceptableOrUnknown(
          data['subtotal_refund']!,
          _subtotalRefundMeta,
        ),
      );
    }
    if (data.containsKey('tax_refund')) {
      context.handle(
        _taxRefundMeta,
        taxRefund.isAcceptableOrUnknown(data['tax_refund']!, _taxRefundMeta),
      );
    }
    if (data.containsKey('service_charge_refund')) {
      context.handle(
        _serviceChargeRefundMeta,
        serviceChargeRefund.isAcceptableOrUnknown(
          data['service_charge_refund']!,
          _serviceChargeRefundMeta,
        ),
      );
    }
    if (data.containsKey('total_refund_amount')) {
      context.handle(
        _totalRefundAmountMeta,
        totalRefundAmount.isAcceptableOrUnknown(
          data['total_refund_amount']!,
          _totalRefundAmountMeta,
        ),
      );
    }
    if (data.containsKey('original_payment_method')) {
      context.handle(
        _originalPaymentMethodMeta,
        originalPaymentMethod.isAcceptableOrUnknown(
          data['original_payment_method']!,
          _originalPaymentMethodMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalPaymentMethodMeta);
    }
    if (data.containsKey('refund_payment_method')) {
      context.handle(
        _refundPaymentMethodMeta,
        refundPaymentMethod.isAcceptableOrUnknown(
          data['refund_payment_method']!,
          _refundPaymentMethodMeta,
        ),
      );
    }
    if (data.containsKey('restock_inventory')) {
      context.handle(
        _restockInventoryMeta,
        restockInventory.isAcceptableOrUnknown(
          data['restock_inventory']!,
          _restockInventoryMeta,
        ),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('rejection_reason')) {
      context.handle(
        _rejectionReasonMeta,
        rejectionReason.isAcceptableOrUnknown(
          data['rejection_reason']!,
          _rejectionReasonMeta,
        ),
      );
    }
    if (data.containsKey('approved_at')) {
      context.handle(
        _approvedAtMeta,
        approvedAt.isAcceptableOrUnknown(data['approved_at']!, _approvedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('is_synced')) {
      context.handle(
        _isSyncedMeta,
        isSynced.isAcceptableOrUnknown(data['is_synced']!, _isSyncedMeta),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RefundsLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RefundsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      refundCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}refund_code'],
          )!,
      transactionCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}transaction_code'],
          )!,
      transactionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_id'],
      ),
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      cashierSessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cashier_session_id'],
      ),
      cashierSessionLocalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cashier_session_local_id'],
      ),
      requestedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}requested_by_user_id'],
      ),
      approvedByUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}approved_by_user_id'],
      ),
      refundType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}refund_type'],
          )!,
      subtotalRefund:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}subtotal_refund'],
          )!,
      taxRefund:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}tax_refund'],
          )!,
      serviceChargeRefund:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}service_charge_refund'],
          )!,
      totalRefundAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}total_refund_amount'],
          )!,
      originalPaymentMethod:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}original_payment_method'],
          )!,
      refundPaymentMethod:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}refund_payment_method'],
          )!,
      restockInventory:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}restock_inventory'],
          )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      status:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}status'],
          )!,
      rejectionReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rejection_reason'],
      ),
      approvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}approved_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      isSynced:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_synced'],
          )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $RefundsLocalTable createAlias(String alias) {
    return $RefundsLocalTable(attachedDatabase, alias);
  }
}

class RefundsLocalData extends DataClass
    implements Insertable<RefundsLocalData> {
  final int id;
  final int? serverId;
  final String refundCode;
  final String transactionCode;
  final int? transactionId;
  final int outletId;
  final int? cashierSessionId;
  final String? cashierSessionLocalId;
  final int? requestedByUserId;
  final int? approvedByUserId;
  final String refundType;
  final double subtotalRefund;
  final double taxRefund;
  final double serviceChargeRefund;
  final double totalRefundAmount;
  final String originalPaymentMethod;
  final String refundPaymentMethod;
  final bool restockInventory;
  final String? reason;
  final String status;
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime? completedAt;
  final bool isSynced;
  final DateTime? syncedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RefundsLocalData({
    required this.id,
    this.serverId,
    required this.refundCode,
    required this.transactionCode,
    this.transactionId,
    required this.outletId,
    this.cashierSessionId,
    this.cashierSessionLocalId,
    this.requestedByUserId,
    this.approvedByUserId,
    required this.refundType,
    required this.subtotalRefund,
    required this.taxRefund,
    required this.serviceChargeRefund,
    required this.totalRefundAmount,
    required this.originalPaymentMethod,
    required this.refundPaymentMethod,
    required this.restockInventory,
    this.reason,
    required this.status,
    this.rejectionReason,
    this.approvedAt,
    this.completedAt,
    required this.isSynced,
    this.syncedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['refund_code'] = Variable<String>(refundCode);
    map['transaction_code'] = Variable<String>(transactionCode);
    if (!nullToAbsent || transactionId != null) {
      map['transaction_id'] = Variable<int>(transactionId);
    }
    map['outlet_id'] = Variable<int>(outletId);
    if (!nullToAbsent || cashierSessionId != null) {
      map['cashier_session_id'] = Variable<int>(cashierSessionId);
    }
    if (!nullToAbsent || cashierSessionLocalId != null) {
      map['cashier_session_local_id'] = Variable<String>(cashierSessionLocalId);
    }
    if (!nullToAbsent || requestedByUserId != null) {
      map['requested_by_user_id'] = Variable<int>(requestedByUserId);
    }
    if (!nullToAbsent || approvedByUserId != null) {
      map['approved_by_user_id'] = Variable<int>(approvedByUserId);
    }
    map['refund_type'] = Variable<String>(refundType);
    map['subtotal_refund'] = Variable<double>(subtotalRefund);
    map['tax_refund'] = Variable<double>(taxRefund);
    map['service_charge_refund'] = Variable<double>(serviceChargeRefund);
    map['total_refund_amount'] = Variable<double>(totalRefundAmount);
    map['original_payment_method'] = Variable<String>(originalPaymentMethod);
    map['refund_payment_method'] = Variable<String>(refundPaymentMethod);
    map['restock_inventory'] = Variable<bool>(restockInventory);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || rejectionReason != null) {
      map['rejection_reason'] = Variable<String>(rejectionReason);
    }
    if (!nullToAbsent || approvedAt != null) {
      map['approved_at'] = Variable<DateTime>(approvedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['is_synced'] = Variable<bool>(isSynced);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RefundsLocalCompanion toCompanion(bool nullToAbsent) {
    return RefundsLocalCompanion(
      id: Value(id),
      serverId:
          serverId == null && nullToAbsent
              ? const Value.absent()
              : Value(serverId),
      refundCode: Value(refundCode),
      transactionCode: Value(transactionCode),
      transactionId:
          transactionId == null && nullToAbsent
              ? const Value.absent()
              : Value(transactionId),
      outletId: Value(outletId),
      cashierSessionId:
          cashierSessionId == null && nullToAbsent
              ? const Value.absent()
              : Value(cashierSessionId),
      cashierSessionLocalId:
          cashierSessionLocalId == null && nullToAbsent
              ? const Value.absent()
              : Value(cashierSessionLocalId),
      requestedByUserId:
          requestedByUserId == null && nullToAbsent
              ? const Value.absent()
              : Value(requestedByUserId),
      approvedByUserId:
          approvedByUserId == null && nullToAbsent
              ? const Value.absent()
              : Value(approvedByUserId),
      refundType: Value(refundType),
      subtotalRefund: Value(subtotalRefund),
      taxRefund: Value(taxRefund),
      serviceChargeRefund: Value(serviceChargeRefund),
      totalRefundAmount: Value(totalRefundAmount),
      originalPaymentMethod: Value(originalPaymentMethod),
      refundPaymentMethod: Value(refundPaymentMethod),
      restockInventory: Value(restockInventory),
      reason:
          reason == null && nullToAbsent ? const Value.absent() : Value(reason),
      status: Value(status),
      rejectionReason:
          rejectionReason == null && nullToAbsent
              ? const Value.absent()
              : Value(rejectionReason),
      approvedAt:
          approvedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(approvedAt),
      completedAt:
          completedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(completedAt),
      isSynced: Value(isSynced),
      syncedAt:
          syncedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(syncedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RefundsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RefundsLocalData(
      id: serializer.fromJson<int>(json['id']),
      serverId: serializer.fromJson<int?>(json['server_id']),
      refundCode: serializer.fromJson<String>(json['refund_code']),
      transactionCode: serializer.fromJson<String>(json['transaction_code']),
      transactionId: serializer.fromJson<int?>(json['transaction_id']),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      cashierSessionId: serializer.fromJson<int?>(json['cashier_session_id']),
      cashierSessionLocalId: serializer.fromJson<String?>(
        json['cashier_session_local_id'],
      ),
      requestedByUserId: serializer.fromJson<int?>(
        json['requested_by_user_id'],
      ),
      approvedByUserId: serializer.fromJson<int?>(json['approved_by_user_id']),
      refundType: serializer.fromJson<String>(json['refund_type']),
      subtotalRefund: serializer.fromJson<double>(json['subtotal_refund']),
      taxRefund: serializer.fromJson<double>(json['tax_refund']),
      serviceChargeRefund: serializer.fromJson<double>(
        json['service_charge_refund'],
      ),
      totalRefundAmount: serializer.fromJson<double>(
        json['total_refund_amount'],
      ),
      originalPaymentMethod: serializer.fromJson<String>(
        json['original_payment_method'],
      ),
      refundPaymentMethod: serializer.fromJson<String>(
        json['refund_payment_method'],
      ),
      restockInventory: serializer.fromJson<bool>(json['restock_inventory']),
      reason: serializer.fromJson<String?>(json['reason']),
      status: serializer.fromJson<String>(json['status']),
      rejectionReason: serializer.fromJson<String?>(json['rejection_reason']),
      approvedAt: serializer.fromJson<DateTime?>(json['approved_at']),
      completedAt: serializer.fromJson<DateTime?>(json['completed_at']),
      isSynced: serializer.fromJson<bool>(json['is_synced']),
      syncedAt: serializer.fromJson<DateTime?>(json['synced_at']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'server_id': serializer.toJson<int?>(serverId),
      'refund_code': serializer.toJson<String>(refundCode),
      'transaction_code': serializer.toJson<String>(transactionCode),
      'transaction_id': serializer.toJson<int?>(transactionId),
      'outlet_id': serializer.toJson<int>(outletId),
      'cashier_session_id': serializer.toJson<int?>(cashierSessionId),
      'cashier_session_local_id': serializer.toJson<String?>(
        cashierSessionLocalId,
      ),
      'requested_by_user_id': serializer.toJson<int?>(requestedByUserId),
      'approved_by_user_id': serializer.toJson<int?>(approvedByUserId),
      'refund_type': serializer.toJson<String>(refundType),
      'subtotal_refund': serializer.toJson<double>(subtotalRefund),
      'tax_refund': serializer.toJson<double>(taxRefund),
      'service_charge_refund': serializer.toJson<double>(serviceChargeRefund),
      'total_refund_amount': serializer.toJson<double>(totalRefundAmount),
      'original_payment_method': serializer.toJson<String>(
        originalPaymentMethod,
      ),
      'refund_payment_method': serializer.toJson<String>(refundPaymentMethod),
      'restock_inventory': serializer.toJson<bool>(restockInventory),
      'reason': serializer.toJson<String?>(reason),
      'status': serializer.toJson<String>(status),
      'rejection_reason': serializer.toJson<String?>(rejectionReason),
      'approved_at': serializer.toJson<DateTime?>(approvedAt),
      'completed_at': serializer.toJson<DateTime?>(completedAt),
      'is_synced': serializer.toJson<bool>(isSynced),
      'synced_at': serializer.toJson<DateTime?>(syncedAt),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RefundsLocalData copyWith({
    int? id,
    Value<int?> serverId = const Value.absent(),
    String? refundCode,
    String? transactionCode,
    Value<int?> transactionId = const Value.absent(),
    int? outletId,
    Value<int?> cashierSessionId = const Value.absent(),
    Value<String?> cashierSessionLocalId = const Value.absent(),
    Value<int?> requestedByUserId = const Value.absent(),
    Value<int?> approvedByUserId = const Value.absent(),
    String? refundType,
    double? subtotalRefund,
    double? taxRefund,
    double? serviceChargeRefund,
    double? totalRefundAmount,
    String? originalPaymentMethod,
    String? refundPaymentMethod,
    bool? restockInventory,
    Value<String?> reason = const Value.absent(),
    String? status,
    Value<String?> rejectionReason = const Value.absent(),
    Value<DateTime?> approvedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    bool? isSynced,
    Value<DateTime?> syncedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RefundsLocalData(
    id: id ?? this.id,
    serverId: serverId.present ? serverId.value : this.serverId,
    refundCode: refundCode ?? this.refundCode,
    transactionCode: transactionCode ?? this.transactionCode,
    transactionId:
        transactionId.present ? transactionId.value : this.transactionId,
    outletId: outletId ?? this.outletId,
    cashierSessionId:
        cashierSessionId.present
            ? cashierSessionId.value
            : this.cashierSessionId,
    cashierSessionLocalId:
        cashierSessionLocalId.present
            ? cashierSessionLocalId.value
            : this.cashierSessionLocalId,
    requestedByUserId:
        requestedByUserId.present
            ? requestedByUserId.value
            : this.requestedByUserId,
    approvedByUserId:
        approvedByUserId.present
            ? approvedByUserId.value
            : this.approvedByUserId,
    refundType: refundType ?? this.refundType,
    subtotalRefund: subtotalRefund ?? this.subtotalRefund,
    taxRefund: taxRefund ?? this.taxRefund,
    serviceChargeRefund: serviceChargeRefund ?? this.serviceChargeRefund,
    totalRefundAmount: totalRefundAmount ?? this.totalRefundAmount,
    originalPaymentMethod: originalPaymentMethod ?? this.originalPaymentMethod,
    refundPaymentMethod: refundPaymentMethod ?? this.refundPaymentMethod,
    restockInventory: restockInventory ?? this.restockInventory,
    reason: reason.present ? reason.value : this.reason,
    status: status ?? this.status,
    rejectionReason:
        rejectionReason.present ? rejectionReason.value : this.rejectionReason,
    approvedAt: approvedAt.present ? approvedAt.value : this.approvedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    isSynced: isSynced ?? this.isSynced,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RefundsLocalData copyWithCompanion(RefundsLocalCompanion data) {
    return RefundsLocalData(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      refundCode:
          data.refundCode.present ? data.refundCode.value : this.refundCode,
      transactionCode:
          data.transactionCode.present
              ? data.transactionCode.value
              : this.transactionCode,
      transactionId:
          data.transactionId.present
              ? data.transactionId.value
              : this.transactionId,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      cashierSessionId:
          data.cashierSessionId.present
              ? data.cashierSessionId.value
              : this.cashierSessionId,
      cashierSessionLocalId:
          data.cashierSessionLocalId.present
              ? data.cashierSessionLocalId.value
              : this.cashierSessionLocalId,
      requestedByUserId:
          data.requestedByUserId.present
              ? data.requestedByUserId.value
              : this.requestedByUserId,
      approvedByUserId:
          data.approvedByUserId.present
              ? data.approvedByUserId.value
              : this.approvedByUserId,
      refundType:
          data.refundType.present ? data.refundType.value : this.refundType,
      subtotalRefund:
          data.subtotalRefund.present
              ? data.subtotalRefund.value
              : this.subtotalRefund,
      taxRefund: data.taxRefund.present ? data.taxRefund.value : this.taxRefund,
      serviceChargeRefund:
          data.serviceChargeRefund.present
              ? data.serviceChargeRefund.value
              : this.serviceChargeRefund,
      totalRefundAmount:
          data.totalRefundAmount.present
              ? data.totalRefundAmount.value
              : this.totalRefundAmount,
      originalPaymentMethod:
          data.originalPaymentMethod.present
              ? data.originalPaymentMethod.value
              : this.originalPaymentMethod,
      refundPaymentMethod:
          data.refundPaymentMethod.present
              ? data.refundPaymentMethod.value
              : this.refundPaymentMethod,
      restockInventory:
          data.restockInventory.present
              ? data.restockInventory.value
              : this.restockInventory,
      reason: data.reason.present ? data.reason.value : this.reason,
      status: data.status.present ? data.status.value : this.status,
      rejectionReason:
          data.rejectionReason.present
              ? data.rejectionReason.value
              : this.rejectionReason,
      approvedAt:
          data.approvedAt.present ? data.approvedAt.value : this.approvedAt,
      completedAt:
          data.completedAt.present ? data.completedAt.value : this.completedAt,
      isSynced: data.isSynced.present ? data.isSynced.value : this.isSynced,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RefundsLocalData(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('refundCode: $refundCode, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('transactionId: $transactionId, ')
          ..write('outletId: $outletId, ')
          ..write('cashierSessionId: $cashierSessionId, ')
          ..write('cashierSessionLocalId: $cashierSessionLocalId, ')
          ..write('requestedByUserId: $requestedByUserId, ')
          ..write('approvedByUserId: $approvedByUserId, ')
          ..write('refundType: $refundType, ')
          ..write('subtotalRefund: $subtotalRefund, ')
          ..write('taxRefund: $taxRefund, ')
          ..write('serviceChargeRefund: $serviceChargeRefund, ')
          ..write('totalRefundAmount: $totalRefundAmount, ')
          ..write('originalPaymentMethod: $originalPaymentMethod, ')
          ..write('refundPaymentMethod: $refundPaymentMethod, ')
          ..write('restockInventory: $restockInventory, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('rejectionReason: $rejectionReason, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    serverId,
    refundCode,
    transactionCode,
    transactionId,
    outletId,
    cashierSessionId,
    cashierSessionLocalId,
    requestedByUserId,
    approvedByUserId,
    refundType,
    subtotalRefund,
    taxRefund,
    serviceChargeRefund,
    totalRefundAmount,
    originalPaymentMethod,
    refundPaymentMethod,
    restockInventory,
    reason,
    status,
    rejectionReason,
    approvedAt,
    completedAt,
    isSynced,
    syncedAt,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RefundsLocalData &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.refundCode == this.refundCode &&
          other.transactionCode == this.transactionCode &&
          other.transactionId == this.transactionId &&
          other.outletId == this.outletId &&
          other.cashierSessionId == this.cashierSessionId &&
          other.cashierSessionLocalId == this.cashierSessionLocalId &&
          other.requestedByUserId == this.requestedByUserId &&
          other.approvedByUserId == this.approvedByUserId &&
          other.refundType == this.refundType &&
          other.subtotalRefund == this.subtotalRefund &&
          other.taxRefund == this.taxRefund &&
          other.serviceChargeRefund == this.serviceChargeRefund &&
          other.totalRefundAmount == this.totalRefundAmount &&
          other.originalPaymentMethod == this.originalPaymentMethod &&
          other.refundPaymentMethod == this.refundPaymentMethod &&
          other.restockInventory == this.restockInventory &&
          other.reason == this.reason &&
          other.status == this.status &&
          other.rejectionReason == this.rejectionReason &&
          other.approvedAt == this.approvedAt &&
          other.completedAt == this.completedAt &&
          other.isSynced == this.isSynced &&
          other.syncedAt == this.syncedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RefundsLocalCompanion extends UpdateCompanion<RefundsLocalData> {
  final Value<int> id;
  final Value<int?> serverId;
  final Value<String> refundCode;
  final Value<String> transactionCode;
  final Value<int?> transactionId;
  final Value<int> outletId;
  final Value<int?> cashierSessionId;
  final Value<String?> cashierSessionLocalId;
  final Value<int?> requestedByUserId;
  final Value<int?> approvedByUserId;
  final Value<String> refundType;
  final Value<double> subtotalRefund;
  final Value<double> taxRefund;
  final Value<double> serviceChargeRefund;
  final Value<double> totalRefundAmount;
  final Value<String> originalPaymentMethod;
  final Value<String> refundPaymentMethod;
  final Value<bool> restockInventory;
  final Value<String?> reason;
  final Value<String> status;
  final Value<String?> rejectionReason;
  final Value<DateTime?> approvedAt;
  final Value<DateTime?> completedAt;
  final Value<bool> isSynced;
  final Value<DateTime?> syncedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const RefundsLocalCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.refundCode = const Value.absent(),
    this.transactionCode = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.outletId = const Value.absent(),
    this.cashierSessionId = const Value.absent(),
    this.cashierSessionLocalId = const Value.absent(),
    this.requestedByUserId = const Value.absent(),
    this.approvedByUserId = const Value.absent(),
    this.refundType = const Value.absent(),
    this.subtotalRefund = const Value.absent(),
    this.taxRefund = const Value.absent(),
    this.serviceChargeRefund = const Value.absent(),
    this.totalRefundAmount = const Value.absent(),
    this.originalPaymentMethod = const Value.absent(),
    this.refundPaymentMethod = const Value.absent(),
    this.restockInventory = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.rejectionReason = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RefundsLocalCompanion.insert({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    required String refundCode,
    required String transactionCode,
    this.transactionId = const Value.absent(),
    required int outletId,
    this.cashierSessionId = const Value.absent(),
    this.cashierSessionLocalId = const Value.absent(),
    this.requestedByUserId = const Value.absent(),
    this.approvedByUserId = const Value.absent(),
    required String refundType,
    this.subtotalRefund = const Value.absent(),
    this.taxRefund = const Value.absent(),
    this.serviceChargeRefund = const Value.absent(),
    this.totalRefundAmount = const Value.absent(),
    required String originalPaymentMethod,
    this.refundPaymentMethod = const Value.absent(),
    this.restockInventory = const Value.absent(),
    this.reason = const Value.absent(),
    this.status = const Value.absent(),
    this.rejectionReason = const Value.absent(),
    this.approvedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.isSynced = const Value.absent(),
    this.syncedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : refundCode = Value(refundCode),
       transactionCode = Value(transactionCode),
       outletId = Value(outletId),
       refundType = Value(refundType),
       originalPaymentMethod = Value(originalPaymentMethod),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RefundsLocalData> custom({
    Expression<int>? id,
    Expression<int>? serverId,
    Expression<String>? refundCode,
    Expression<String>? transactionCode,
    Expression<int>? transactionId,
    Expression<int>? outletId,
    Expression<int>? cashierSessionId,
    Expression<String>? cashierSessionLocalId,
    Expression<int>? requestedByUserId,
    Expression<int>? approvedByUserId,
    Expression<String>? refundType,
    Expression<double>? subtotalRefund,
    Expression<double>? taxRefund,
    Expression<double>? serviceChargeRefund,
    Expression<double>? totalRefundAmount,
    Expression<String>? originalPaymentMethod,
    Expression<String>? refundPaymentMethod,
    Expression<bool>? restockInventory,
    Expression<String>? reason,
    Expression<String>? status,
    Expression<String>? rejectionReason,
    Expression<DateTime>? approvedAt,
    Expression<DateTime>? completedAt,
    Expression<bool>? isSynced,
    Expression<DateTime>? syncedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (refundCode != null) 'refund_code': refundCode,
      if (transactionCode != null) 'transaction_code': transactionCode,
      if (transactionId != null) 'transaction_id': transactionId,
      if (outletId != null) 'outlet_id': outletId,
      if (cashierSessionId != null) 'cashier_session_id': cashierSessionId,
      if (cashierSessionLocalId != null)
        'cashier_session_local_id': cashierSessionLocalId,
      if (requestedByUserId != null) 'requested_by_user_id': requestedByUserId,
      if (approvedByUserId != null) 'approved_by_user_id': approvedByUserId,
      if (refundType != null) 'refund_type': refundType,
      if (subtotalRefund != null) 'subtotal_refund': subtotalRefund,
      if (taxRefund != null) 'tax_refund': taxRefund,
      if (serviceChargeRefund != null)
        'service_charge_refund': serviceChargeRefund,
      if (totalRefundAmount != null) 'total_refund_amount': totalRefundAmount,
      if (originalPaymentMethod != null)
        'original_payment_method': originalPaymentMethod,
      if (refundPaymentMethod != null)
        'refund_payment_method': refundPaymentMethod,
      if (restockInventory != null) 'restock_inventory': restockInventory,
      if (reason != null) 'reason': reason,
      if (status != null) 'status': status,
      if (rejectionReason != null) 'rejection_reason': rejectionReason,
      if (approvedAt != null) 'approved_at': approvedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (isSynced != null) 'is_synced': isSynced,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RefundsLocalCompanion copyWith({
    Value<int>? id,
    Value<int?>? serverId,
    Value<String>? refundCode,
    Value<String>? transactionCode,
    Value<int?>? transactionId,
    Value<int>? outletId,
    Value<int?>? cashierSessionId,
    Value<String?>? cashierSessionLocalId,
    Value<int?>? requestedByUserId,
    Value<int?>? approvedByUserId,
    Value<String>? refundType,
    Value<double>? subtotalRefund,
    Value<double>? taxRefund,
    Value<double>? serviceChargeRefund,
    Value<double>? totalRefundAmount,
    Value<String>? originalPaymentMethod,
    Value<String>? refundPaymentMethod,
    Value<bool>? restockInventory,
    Value<String?>? reason,
    Value<String>? status,
    Value<String?>? rejectionReason,
    Value<DateTime?>? approvedAt,
    Value<DateTime?>? completedAt,
    Value<bool>? isSynced,
    Value<DateTime?>? syncedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return RefundsLocalCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      refundCode: refundCode ?? this.refundCode,
      transactionCode: transactionCode ?? this.transactionCode,
      transactionId: transactionId ?? this.transactionId,
      outletId: outletId ?? this.outletId,
      cashierSessionId: cashierSessionId ?? this.cashierSessionId,
      cashierSessionLocalId:
          cashierSessionLocalId ?? this.cashierSessionLocalId,
      requestedByUserId: requestedByUserId ?? this.requestedByUserId,
      approvedByUserId: approvedByUserId ?? this.approvedByUserId,
      refundType: refundType ?? this.refundType,
      subtotalRefund: subtotalRefund ?? this.subtotalRefund,
      taxRefund: taxRefund ?? this.taxRefund,
      serviceChargeRefund: serviceChargeRefund ?? this.serviceChargeRefund,
      totalRefundAmount: totalRefundAmount ?? this.totalRefundAmount,
      originalPaymentMethod:
          originalPaymentMethod ?? this.originalPaymentMethod,
      refundPaymentMethod: refundPaymentMethod ?? this.refundPaymentMethod,
      restockInventory: restockInventory ?? this.restockInventory,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      approvedAt: approvedAt ?? this.approvedAt,
      completedAt: completedAt ?? this.completedAt,
      isSynced: isSynced ?? this.isSynced,
      syncedAt: syncedAt ?? this.syncedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (refundCode.present) {
      map['refund_code'] = Variable<String>(refundCode.value);
    }
    if (transactionCode.present) {
      map['transaction_code'] = Variable<String>(transactionCode.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<int>(transactionId.value);
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (cashierSessionId.present) {
      map['cashier_session_id'] = Variable<int>(cashierSessionId.value);
    }
    if (cashierSessionLocalId.present) {
      map['cashier_session_local_id'] = Variable<String>(
        cashierSessionLocalId.value,
      );
    }
    if (requestedByUserId.present) {
      map['requested_by_user_id'] = Variable<int>(requestedByUserId.value);
    }
    if (approvedByUserId.present) {
      map['approved_by_user_id'] = Variable<int>(approvedByUserId.value);
    }
    if (refundType.present) {
      map['refund_type'] = Variable<String>(refundType.value);
    }
    if (subtotalRefund.present) {
      map['subtotal_refund'] = Variable<double>(subtotalRefund.value);
    }
    if (taxRefund.present) {
      map['tax_refund'] = Variable<double>(taxRefund.value);
    }
    if (serviceChargeRefund.present) {
      map['service_charge_refund'] = Variable<double>(
        serviceChargeRefund.value,
      );
    }
    if (totalRefundAmount.present) {
      map['total_refund_amount'] = Variable<double>(totalRefundAmount.value);
    }
    if (originalPaymentMethod.present) {
      map['original_payment_method'] = Variable<String>(
        originalPaymentMethod.value,
      );
    }
    if (refundPaymentMethod.present) {
      map['refund_payment_method'] = Variable<String>(
        refundPaymentMethod.value,
      );
    }
    if (restockInventory.present) {
      map['restock_inventory'] = Variable<bool>(restockInventory.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rejectionReason.present) {
      map['rejection_reason'] = Variable<String>(rejectionReason.value);
    }
    if (approvedAt.present) {
      map['approved_at'] = Variable<DateTime>(approvedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (isSynced.present) {
      map['is_synced'] = Variable<bool>(isSynced.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefundsLocalCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('refundCode: $refundCode, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('transactionId: $transactionId, ')
          ..write('outletId: $outletId, ')
          ..write('cashierSessionId: $cashierSessionId, ')
          ..write('cashierSessionLocalId: $cashierSessionLocalId, ')
          ..write('requestedByUserId: $requestedByUserId, ')
          ..write('approvedByUserId: $approvedByUserId, ')
          ..write('refundType: $refundType, ')
          ..write('subtotalRefund: $subtotalRefund, ')
          ..write('taxRefund: $taxRefund, ')
          ..write('serviceChargeRefund: $serviceChargeRefund, ')
          ..write('totalRefundAmount: $totalRefundAmount, ')
          ..write('originalPaymentMethod: $originalPaymentMethod, ')
          ..write('refundPaymentMethod: $refundPaymentMethod, ')
          ..write('restockInventory: $restockInventory, ')
          ..write('reason: $reason, ')
          ..write('status: $status, ')
          ..write('rejectionReason: $rejectionReason, ')
          ..write('approvedAt: $approvedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('isSynced: $isSynced, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $RefundItemsLocalTable extends db.RefundItemsLocal
    with TableInfo<$RefundItemsLocalTable, RefundItemsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RefundItemsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _serverIdMeta = const VerificationMeta(
    'serverId',
  );
  @override
  late final GeneratedColumn<int> serverId = GeneratedColumn<int>(
    'server_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refundLocalIdMeta = const VerificationMeta(
    'refundLocalId',
  );
  @override
  late final GeneratedColumn<int> refundLocalId = GeneratedColumn<int>(
    'refund_local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refundIdMeta = const VerificationMeta(
    'refundId',
  );
  @override
  late final GeneratedColumn<int> refundId = GeneratedColumn<int>(
    'refund_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transactionCodeMeta = const VerificationMeta(
    'transactionCode',
  );
  @override
  late final GeneratedColumn<String> transactionCode = GeneratedColumn<String>(
    'transaction_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionItemIdMeta = const VerificationMeta(
    'transactionItemId',
  );
  @override
  late final GeneratedColumn<int> transactionItemId = GeneratedColumn<int>(
    'transaction_item_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productVariantIdMeta = const VerificationMeta(
    'productVariantId',
  );
  @override
  late final GeneratedColumn<int> productVariantId = GeneratedColumn<int>(
    'product_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantNameMeta = const VerificationMeta(
    'variantName',
  );
  @override
  late final GeneratedColumn<String> variantName = GeneratedColumn<String>(
    'variant_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refundQuantityMeta = const VerificationMeta(
    'refundQuantity',
  );
  @override
  late final GeneratedColumn<double> refundQuantity = GeneratedColumn<double>(
    'refund_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalQuantityMeta = const VerificationMeta(
    'originalQuantity',
  );
  @override
  late final GeneratedColumn<double> originalQuantity = GeneratedColumn<double>(
    'original_quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePerUnitMeta = const VerificationMeta(
    'pricePerUnit',
  );
  @override
  late final GeneratedColumn<double> pricePerUnit = GeneratedColumn<double>(
    'price_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPricePerUnitMeta = const VerificationMeta(
    'costPricePerUnit',
  );
  @override
  late final GeneratedColumn<double> costPricePerUnit = GeneratedColumn<double>(
    'cost_price_per_unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _batchReturnedMeta = const VerificationMeta(
    'batchReturned',
  );
  @override
  late final GeneratedColumn<String> batchReturned = GeneratedColumn<String>(
    'batch_returned',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    serverId,
    refundLocalId,
    refundId,
    transactionCode,
    transactionItemId,
    productId,
    productVariantId,
    productName,
    variantName,
    refundQuantity,
    originalQuantity,
    pricePerUnit,
    costPricePerUnit,
    subtotal,
    batchReturned,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'refund_items_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<RefundItemsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('server_id')) {
      context.handle(
        _serverIdMeta,
        serverId.isAcceptableOrUnknown(data['server_id']!, _serverIdMeta),
      );
    }
    if (data.containsKey('refund_local_id')) {
      context.handle(
        _refundLocalIdMeta,
        refundLocalId.isAcceptableOrUnknown(
          data['refund_local_id']!,
          _refundLocalIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refundLocalIdMeta);
    }
    if (data.containsKey('refund_id')) {
      context.handle(
        _refundIdMeta,
        refundId.isAcceptableOrUnknown(data['refund_id']!, _refundIdMeta),
      );
    }
    if (data.containsKey('transaction_code')) {
      context.handle(
        _transactionCodeMeta,
        transactionCode.isAcceptableOrUnknown(
          data['transaction_code']!,
          _transactionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionCodeMeta);
    }
    if (data.containsKey('transaction_item_id')) {
      context.handle(
        _transactionItemIdMeta,
        transactionItemId.isAcceptableOrUnknown(
          data['transaction_item_id']!,
          _transactionItemIdMeta,
        ),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_variant_id')) {
      context.handle(
        _productVariantIdMeta,
        productVariantId.isAcceptableOrUnknown(
          data['product_variant_id']!,
          _productVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('variant_name')) {
      context.handle(
        _variantNameMeta,
        variantName.isAcceptableOrUnknown(
          data['variant_name']!,
          _variantNameMeta,
        ),
      );
    }
    if (data.containsKey('refund_quantity')) {
      context.handle(
        _refundQuantityMeta,
        refundQuantity.isAcceptableOrUnknown(
          data['refund_quantity']!,
          _refundQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_refundQuantityMeta);
    }
    if (data.containsKey('original_quantity')) {
      context.handle(
        _originalQuantityMeta,
        originalQuantity.isAcceptableOrUnknown(
          data['original_quantity']!,
          _originalQuantityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalQuantityMeta);
    }
    if (data.containsKey('price_per_unit')) {
      context.handle(
        _pricePerUnitMeta,
        pricePerUnit.isAcceptableOrUnknown(
          data['price_per_unit']!,
          _pricePerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pricePerUnitMeta);
    }
    if (data.containsKey('cost_price_per_unit')) {
      context.handle(
        _costPricePerUnitMeta,
        costPricePerUnit.isAcceptableOrUnknown(
          data['cost_price_per_unit']!,
          _costPricePerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_costPricePerUnitMeta);
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('batch_returned')) {
      context.handle(
        _batchReturnedMeta,
        batchReturned.isAcceptableOrUnknown(
          data['batch_returned']!,
          _batchReturnedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RefundItemsLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RefundItemsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      serverId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_id'],
      ),
      refundLocalId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}refund_local_id'],
          )!,
      refundId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}refund_id'],
      ),
      transactionCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}transaction_code'],
          )!,
      transactionItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}transaction_item_id'],
      ),
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      productVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_variant_id'],
      ),
      productName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}product_name'],
          )!,
      variantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_name'],
      ),
      refundQuantity:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}refund_quantity'],
          )!,
      originalQuantity:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}original_quantity'],
          )!,
      pricePerUnit:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}price_per_unit'],
          )!,
      costPricePerUnit:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}cost_price_per_unit'],
          )!,
      subtotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}subtotal'],
          )!,
      batchReturned: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_returned'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
      updatedAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}updated_at'],
          )!,
    );
  }

  @override
  $RefundItemsLocalTable createAlias(String alias) {
    return $RefundItemsLocalTable(attachedDatabase, alias);
  }
}

class RefundItemsLocalData extends DataClass
    implements Insertable<RefundItemsLocalData> {
  final int id;
  final int? serverId;
  final int refundLocalId;
  final int? refundId;
  final String transactionCode;
  final int? transactionItemId;
  final int? productId;
  final int? productVariantId;
  final String productName;
  final String? variantName;
  final double refundQuantity;
  final double originalQuantity;
  final double pricePerUnit;
  final double costPricePerUnit;
  final double subtotal;
  final String? batchReturned;
  final DateTime createdAt;
  final DateTime updatedAt;
  const RefundItemsLocalData({
    required this.id,
    this.serverId,
    required this.refundLocalId,
    this.refundId,
    required this.transactionCode,
    this.transactionItemId,
    this.productId,
    this.productVariantId,
    required this.productName,
    this.variantName,
    required this.refundQuantity,
    required this.originalQuantity,
    required this.pricePerUnit,
    required this.costPricePerUnit,
    required this.subtotal,
    this.batchReturned,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || serverId != null) {
      map['server_id'] = Variable<int>(serverId);
    }
    map['refund_local_id'] = Variable<int>(refundLocalId);
    if (!nullToAbsent || refundId != null) {
      map['refund_id'] = Variable<int>(refundId);
    }
    map['transaction_code'] = Variable<String>(transactionCode);
    if (!nullToAbsent || transactionItemId != null) {
      map['transaction_item_id'] = Variable<int>(transactionItemId);
    }
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    if (!nullToAbsent || productVariantId != null) {
      map['product_variant_id'] = Variable<int>(productVariantId);
    }
    map['product_name'] = Variable<String>(productName);
    if (!nullToAbsent || variantName != null) {
      map['variant_name'] = Variable<String>(variantName);
    }
    map['refund_quantity'] = Variable<double>(refundQuantity);
    map['original_quantity'] = Variable<double>(originalQuantity);
    map['price_per_unit'] = Variable<double>(pricePerUnit);
    map['cost_price_per_unit'] = Variable<double>(costPricePerUnit);
    map['subtotal'] = Variable<double>(subtotal);
    if (!nullToAbsent || batchReturned != null) {
      map['batch_returned'] = Variable<String>(batchReturned);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RefundItemsLocalCompanion toCompanion(bool nullToAbsent) {
    return RefundItemsLocalCompanion(
      id: Value(id),
      serverId:
          serverId == null && nullToAbsent
              ? const Value.absent()
              : Value(serverId),
      refundLocalId: Value(refundLocalId),
      refundId:
          refundId == null && nullToAbsent
              ? const Value.absent()
              : Value(refundId),
      transactionCode: Value(transactionCode),
      transactionItemId:
          transactionItemId == null && nullToAbsent
              ? const Value.absent()
              : Value(transactionItemId),
      productId:
          productId == null && nullToAbsent
              ? const Value.absent()
              : Value(productId),
      productVariantId:
          productVariantId == null && nullToAbsent
              ? const Value.absent()
              : Value(productVariantId),
      productName: Value(productName),
      variantName:
          variantName == null && nullToAbsent
              ? const Value.absent()
              : Value(variantName),
      refundQuantity: Value(refundQuantity),
      originalQuantity: Value(originalQuantity),
      pricePerUnit: Value(pricePerUnit),
      costPricePerUnit: Value(costPricePerUnit),
      subtotal: Value(subtotal),
      batchReturned:
          batchReturned == null && nullToAbsent
              ? const Value.absent()
              : Value(batchReturned),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RefundItemsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RefundItemsLocalData(
      id: serializer.fromJson<int>(json['id']),
      serverId: serializer.fromJson<int?>(json['server_id']),
      refundLocalId: serializer.fromJson<int>(json['refund_local_id']),
      refundId: serializer.fromJson<int?>(json['refund_id']),
      transactionCode: serializer.fromJson<String>(json['transaction_code']),
      transactionItemId: serializer.fromJson<int?>(json['transaction_item_id']),
      productId: serializer.fromJson<int?>(json['product_id']),
      productVariantId: serializer.fromJson<int?>(json['product_variant_id']),
      productName: serializer.fromJson<String>(json['product_name']),
      variantName: serializer.fromJson<String?>(json['variant_name']),
      refundQuantity: serializer.fromJson<double>(json['refund_quantity']),
      originalQuantity: serializer.fromJson<double>(json['original_quantity']),
      pricePerUnit: serializer.fromJson<double>(json['price_per_unit']),
      costPricePerUnit: serializer.fromJson<double>(
        json['cost_price_per_unit'],
      ),
      subtotal: serializer.fromJson<double>(json['subtotal']),
      batchReturned: serializer.fromJson<String?>(json['batch_returned']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'server_id': serializer.toJson<int?>(serverId),
      'refund_local_id': serializer.toJson<int>(refundLocalId),
      'refund_id': serializer.toJson<int?>(refundId),
      'transaction_code': serializer.toJson<String>(transactionCode),
      'transaction_item_id': serializer.toJson<int?>(transactionItemId),
      'product_id': serializer.toJson<int?>(productId),
      'product_variant_id': serializer.toJson<int?>(productVariantId),
      'product_name': serializer.toJson<String>(productName),
      'variant_name': serializer.toJson<String?>(variantName),
      'refund_quantity': serializer.toJson<double>(refundQuantity),
      'original_quantity': serializer.toJson<double>(originalQuantity),
      'price_per_unit': serializer.toJson<double>(pricePerUnit),
      'cost_price_per_unit': serializer.toJson<double>(costPricePerUnit),
      'subtotal': serializer.toJson<double>(subtotal),
      'batch_returned': serializer.toJson<String?>(batchReturned),
      'created_at': serializer.toJson<DateTime>(createdAt),
      'updated_at': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RefundItemsLocalData copyWith({
    int? id,
    Value<int?> serverId = const Value.absent(),
    int? refundLocalId,
    Value<int?> refundId = const Value.absent(),
    String? transactionCode,
    Value<int?> transactionItemId = const Value.absent(),
    Value<int?> productId = const Value.absent(),
    Value<int?> productVariantId = const Value.absent(),
    String? productName,
    Value<String?> variantName = const Value.absent(),
    double? refundQuantity,
    double? originalQuantity,
    double? pricePerUnit,
    double? costPricePerUnit,
    double? subtotal,
    Value<String?> batchReturned = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => RefundItemsLocalData(
    id: id ?? this.id,
    serverId: serverId.present ? serverId.value : this.serverId,
    refundLocalId: refundLocalId ?? this.refundLocalId,
    refundId: refundId.present ? refundId.value : this.refundId,
    transactionCode: transactionCode ?? this.transactionCode,
    transactionItemId:
        transactionItemId.present
            ? transactionItemId.value
            : this.transactionItemId,
    productId: productId.present ? productId.value : this.productId,
    productVariantId:
        productVariantId.present
            ? productVariantId.value
            : this.productVariantId,
    productName: productName ?? this.productName,
    variantName: variantName.present ? variantName.value : this.variantName,
    refundQuantity: refundQuantity ?? this.refundQuantity,
    originalQuantity: originalQuantity ?? this.originalQuantity,
    pricePerUnit: pricePerUnit ?? this.pricePerUnit,
    costPricePerUnit: costPricePerUnit ?? this.costPricePerUnit,
    subtotal: subtotal ?? this.subtotal,
    batchReturned:
        batchReturned.present ? batchReturned.value : this.batchReturned,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RefundItemsLocalData copyWithCompanion(RefundItemsLocalCompanion data) {
    return RefundItemsLocalData(
      id: data.id.present ? data.id.value : this.id,
      serverId: data.serverId.present ? data.serverId.value : this.serverId,
      refundLocalId:
          data.refundLocalId.present
              ? data.refundLocalId.value
              : this.refundLocalId,
      refundId: data.refundId.present ? data.refundId.value : this.refundId,
      transactionCode:
          data.transactionCode.present
              ? data.transactionCode.value
              : this.transactionCode,
      transactionItemId:
          data.transactionItemId.present
              ? data.transactionItemId.value
              : this.transactionItemId,
      productId: data.productId.present ? data.productId.value : this.productId,
      productVariantId:
          data.productVariantId.present
              ? data.productVariantId.value
              : this.productVariantId,
      productName:
          data.productName.present ? data.productName.value : this.productName,
      variantName:
          data.variantName.present ? data.variantName.value : this.variantName,
      refundQuantity:
          data.refundQuantity.present
              ? data.refundQuantity.value
              : this.refundQuantity,
      originalQuantity:
          data.originalQuantity.present
              ? data.originalQuantity.value
              : this.originalQuantity,
      pricePerUnit:
          data.pricePerUnit.present
              ? data.pricePerUnit.value
              : this.pricePerUnit,
      costPricePerUnit:
          data.costPricePerUnit.present
              ? data.costPricePerUnit.value
              : this.costPricePerUnit,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      batchReturned:
          data.batchReturned.present
              ? data.batchReturned.value
              : this.batchReturned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RefundItemsLocalData(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('refundLocalId: $refundLocalId, ')
          ..write('refundId: $refundId, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('transactionItemId: $transactionItemId, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('productName: $productName, ')
          ..write('variantName: $variantName, ')
          ..write('refundQuantity: $refundQuantity, ')
          ..write('originalQuantity: $originalQuantity, ')
          ..write('pricePerUnit: $pricePerUnit, ')
          ..write('costPricePerUnit: $costPricePerUnit, ')
          ..write('subtotal: $subtotal, ')
          ..write('batchReturned: $batchReturned, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    serverId,
    refundLocalId,
    refundId,
    transactionCode,
    transactionItemId,
    productId,
    productVariantId,
    productName,
    variantName,
    refundQuantity,
    originalQuantity,
    pricePerUnit,
    costPricePerUnit,
    subtotal,
    batchReturned,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RefundItemsLocalData &&
          other.id == this.id &&
          other.serverId == this.serverId &&
          other.refundLocalId == this.refundLocalId &&
          other.refundId == this.refundId &&
          other.transactionCode == this.transactionCode &&
          other.transactionItemId == this.transactionItemId &&
          other.productId == this.productId &&
          other.productVariantId == this.productVariantId &&
          other.productName == this.productName &&
          other.variantName == this.variantName &&
          other.refundQuantity == this.refundQuantity &&
          other.originalQuantity == this.originalQuantity &&
          other.pricePerUnit == this.pricePerUnit &&
          other.costPricePerUnit == this.costPricePerUnit &&
          other.subtotal == this.subtotal &&
          other.batchReturned == this.batchReturned &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RefundItemsLocalCompanion extends UpdateCompanion<RefundItemsLocalData> {
  final Value<int> id;
  final Value<int?> serverId;
  final Value<int> refundLocalId;
  final Value<int?> refundId;
  final Value<String> transactionCode;
  final Value<int?> transactionItemId;
  final Value<int?> productId;
  final Value<int?> productVariantId;
  final Value<String> productName;
  final Value<String?> variantName;
  final Value<double> refundQuantity;
  final Value<double> originalQuantity;
  final Value<double> pricePerUnit;
  final Value<double> costPricePerUnit;
  final Value<double> subtotal;
  final Value<String?> batchReturned;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const RefundItemsLocalCompanion({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    this.refundLocalId = const Value.absent(),
    this.refundId = const Value.absent(),
    this.transactionCode = const Value.absent(),
    this.transactionItemId = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    this.productName = const Value.absent(),
    this.variantName = const Value.absent(),
    this.refundQuantity = const Value.absent(),
    this.originalQuantity = const Value.absent(),
    this.pricePerUnit = const Value.absent(),
    this.costPricePerUnit = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.batchReturned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RefundItemsLocalCompanion.insert({
    this.id = const Value.absent(),
    this.serverId = const Value.absent(),
    required int refundLocalId,
    this.refundId = const Value.absent(),
    required String transactionCode,
    this.transactionItemId = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    required String productName,
    this.variantName = const Value.absent(),
    required double refundQuantity,
    required double originalQuantity,
    required double pricePerUnit,
    required double costPricePerUnit,
    required double subtotal,
    this.batchReturned = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : refundLocalId = Value(refundLocalId),
       transactionCode = Value(transactionCode),
       productName = Value(productName),
       refundQuantity = Value(refundQuantity),
       originalQuantity = Value(originalQuantity),
       pricePerUnit = Value(pricePerUnit),
       costPricePerUnit = Value(costPricePerUnit),
       subtotal = Value(subtotal),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RefundItemsLocalData> custom({
    Expression<int>? id,
    Expression<int>? serverId,
    Expression<int>? refundLocalId,
    Expression<int>? refundId,
    Expression<String>? transactionCode,
    Expression<int>? transactionItemId,
    Expression<int>? productId,
    Expression<int>? productVariantId,
    Expression<String>? productName,
    Expression<String>? variantName,
    Expression<double>? refundQuantity,
    Expression<double>? originalQuantity,
    Expression<double>? pricePerUnit,
    Expression<double>? costPricePerUnit,
    Expression<double>? subtotal,
    Expression<String>? batchReturned,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (serverId != null) 'server_id': serverId,
      if (refundLocalId != null) 'refund_local_id': refundLocalId,
      if (refundId != null) 'refund_id': refundId,
      if (transactionCode != null) 'transaction_code': transactionCode,
      if (transactionItemId != null) 'transaction_item_id': transactionItemId,
      if (productId != null) 'product_id': productId,
      if (productVariantId != null) 'product_variant_id': productVariantId,
      if (productName != null) 'product_name': productName,
      if (variantName != null) 'variant_name': variantName,
      if (refundQuantity != null) 'refund_quantity': refundQuantity,
      if (originalQuantity != null) 'original_quantity': originalQuantity,
      if (pricePerUnit != null) 'price_per_unit': pricePerUnit,
      if (costPricePerUnit != null) 'cost_price_per_unit': costPricePerUnit,
      if (subtotal != null) 'subtotal': subtotal,
      if (batchReturned != null) 'batch_returned': batchReturned,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RefundItemsLocalCompanion copyWith({
    Value<int>? id,
    Value<int?>? serverId,
    Value<int>? refundLocalId,
    Value<int?>? refundId,
    Value<String>? transactionCode,
    Value<int?>? transactionItemId,
    Value<int?>? productId,
    Value<int?>? productVariantId,
    Value<String>? productName,
    Value<String?>? variantName,
    Value<double>? refundQuantity,
    Value<double>? originalQuantity,
    Value<double>? pricePerUnit,
    Value<double>? costPricePerUnit,
    Value<double>? subtotal,
    Value<String?>? batchReturned,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return RefundItemsLocalCompanion(
      id: id ?? this.id,
      serverId: serverId ?? this.serverId,
      refundLocalId: refundLocalId ?? this.refundLocalId,
      refundId: refundId ?? this.refundId,
      transactionCode: transactionCode ?? this.transactionCode,
      transactionItemId: transactionItemId ?? this.transactionItemId,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      productName: productName ?? this.productName,
      variantName: variantName ?? this.variantName,
      refundQuantity: refundQuantity ?? this.refundQuantity,
      originalQuantity: originalQuantity ?? this.originalQuantity,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      costPricePerUnit: costPricePerUnit ?? this.costPricePerUnit,
      subtotal: subtotal ?? this.subtotal,
      batchReturned: batchReturned ?? this.batchReturned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (serverId.present) {
      map['server_id'] = Variable<int>(serverId.value);
    }
    if (refundLocalId.present) {
      map['refund_local_id'] = Variable<int>(refundLocalId.value);
    }
    if (refundId.present) {
      map['refund_id'] = Variable<int>(refundId.value);
    }
    if (transactionCode.present) {
      map['transaction_code'] = Variable<String>(transactionCode.value);
    }
    if (transactionItemId.present) {
      map['transaction_item_id'] = Variable<int>(transactionItemId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (productVariantId.present) {
      map['product_variant_id'] = Variable<int>(productVariantId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (variantName.present) {
      map['variant_name'] = Variable<String>(variantName.value);
    }
    if (refundQuantity.present) {
      map['refund_quantity'] = Variable<double>(refundQuantity.value);
    }
    if (originalQuantity.present) {
      map['original_quantity'] = Variable<double>(originalQuantity.value);
    }
    if (pricePerUnit.present) {
      map['price_per_unit'] = Variable<double>(pricePerUnit.value);
    }
    if (costPricePerUnit.present) {
      map['cost_price_per_unit'] = Variable<double>(costPricePerUnit.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (batchReturned.present) {
      map['batch_returned'] = Variable<String>(batchReturned.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RefundItemsLocalCompanion(')
          ..write('id: $id, ')
          ..write('serverId: $serverId, ')
          ..write('refundLocalId: $refundLocalId, ')
          ..write('refundId: $refundId, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('transactionItemId: $transactionItemId, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('productName: $productName, ')
          ..write('variantName: $variantName, ')
          ..write('refundQuantity: $refundQuantity, ')
          ..write('originalQuantity: $originalQuantity, ')
          ..write('pricePerUnit: $pricePerUnit, ')
          ..write('costPricePerUnit: $costPricePerUnit, ')
          ..write('subtotal: $subtotal, ')
          ..write('batchReturned: $batchReturned, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionItemsLocalTable extends db.TransactionItemsLocal
    with TableInfo<$TransactionItemsLocalTable, TransactionItemsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionItemsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _transactionCodeMeta = const VerificationMeta(
    'transactionCode',
  );
  @override
  late final GeneratedColumn<String> transactionCode = GeneratedColumn<String>(
    'transaction_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productVariantIdMeta = const VerificationMeta(
    'productVariantId',
  );
  @override
  late final GeneratedColumn<int> productVariantId = GeneratedColumn<int>(
    'product_variant_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _variantNameMeta = const VerificationMeta(
    'variantName',
  );
  @override
  late final GeneratedColumn<String> variantName = GeneratedColumn<String>(
    'variant_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _basePriceMeta = const VerificationMeta(
    'basePrice',
  );
  @override
  late final GeneratedColumn<double> basePrice = GeneratedColumn<double>(
    'base_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sellingPriceMeta = const VerificationMeta(
    'sellingPrice',
  );
  @override
  late final GeneratedColumn<double> sellingPrice = GeneratedColumn<double>(
    'selling_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costPriceMeta = const VerificationMeta(
    'costPrice',
  );
  @override
  late final GeneratedColumn<double> costPrice = GeneratedColumn<double>(
    'cost_price',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxAmountMeta = const VerificationMeta(
    'taxAmount',
  );
  @override
  late final GeneratedColumn<double> taxAmount = GeneratedColumn<double>(
    'tax_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _serviceChargeAmountMeta =
      const VerificationMeta('serviceChargeAmount');
  @override
  late final GeneratedColumn<double> serviceChargeAmount =
      GeneratedColumn<double>(
        'service_charge_amount',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<double> subtotal = GeneratedColumn<double>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    transactionCode,
    productId,
    productVariantId,
    productName,
    variantName,
    basePrice,
    sellingPrice,
    costPrice,
    quantity,
    taxAmount,
    serviceChargeAmount,
    subtotal,
    totalAmount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_items_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionItemsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('transaction_code')) {
      context.handle(
        _transactionCodeMeta,
        transactionCode.isAcceptableOrUnknown(
          data['transaction_code']!,
          _transactionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transactionCodeMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('product_variant_id')) {
      context.handle(
        _productVariantIdMeta,
        productVariantId.isAcceptableOrUnknown(
          data['product_variant_id']!,
          _productVariantIdMeta,
        ),
      );
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('variant_name')) {
      context.handle(
        _variantNameMeta,
        variantName.isAcceptableOrUnknown(
          data['variant_name']!,
          _variantNameMeta,
        ),
      );
    }
    if (data.containsKey('base_price')) {
      context.handle(
        _basePriceMeta,
        basePrice.isAcceptableOrUnknown(data['base_price']!, _basePriceMeta),
      );
    } else if (isInserting) {
      context.missing(_basePriceMeta);
    }
    if (data.containsKey('selling_price')) {
      context.handle(
        _sellingPriceMeta,
        sellingPrice.isAcceptableOrUnknown(
          data['selling_price']!,
          _sellingPriceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sellingPriceMeta);
    }
    if (data.containsKey('cost_price')) {
      context.handle(
        _costPriceMeta,
        costPrice.isAcceptableOrUnknown(data['cost_price']!, _costPriceMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('tax_amount')) {
      context.handle(
        _taxAmountMeta,
        taxAmount.isAcceptableOrUnknown(data['tax_amount']!, _taxAmountMeta),
      );
    }
    if (data.containsKey('service_charge_amount')) {
      context.handle(
        _serviceChargeAmountMeta,
        serviceChargeAmount.isAcceptableOrUnknown(
          data['service_charge_amount']!,
          _serviceChargeAmountMeta,
        ),
      );
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionItemsLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionItemsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      transactionCode:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}transaction_code'],
          )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_id'],
      ),
      productVariantId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}product_variant_id'],
      ),
      productName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}product_name'],
          )!,
      variantName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variant_name'],
      ),
      basePrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}base_price'],
          )!,
      sellingPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}selling_price'],
          )!,
      costPrice:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}cost_price'],
          )!,
      quantity:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}quantity'],
          )!,
      taxAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}tax_amount'],
          )!,
      serviceChargeAmount:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}service_charge_amount'],
          )!,
      subtotal:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}subtotal'],
          )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      ),
      createdAt:
          attachedDatabase.typeMapping.read(
            DriftSqlType.dateTime,
            data['${effectivePrefix}created_at'],
          )!,
    );
  }

  @override
  $TransactionItemsLocalTable createAlias(String alias) {
    return $TransactionItemsLocalTable(attachedDatabase, alias);
  }
}

class TransactionItemsLocalData extends DataClass
    implements Insertable<TransactionItemsLocalData> {
  final int id;
  final String transactionCode;
  final int? productId;
  final int? productVariantId;
  final String productName;
  final String? variantName;
  final double basePrice;
  final double sellingPrice;
  final double costPrice;
  final double quantity;
  final double taxAmount;
  final double serviceChargeAmount;
  final double subtotal;
  final double? totalAmount;
  final DateTime createdAt;
  const TransactionItemsLocalData({
    required this.id,
    required this.transactionCode,
    this.productId,
    this.productVariantId,
    required this.productName,
    this.variantName,
    required this.basePrice,
    required this.sellingPrice,
    required this.costPrice,
    required this.quantity,
    required this.taxAmount,
    required this.serviceChargeAmount,
    required this.subtotal,
    this.totalAmount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['transaction_code'] = Variable<String>(transactionCode);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<int>(productId);
    }
    if (!nullToAbsent || productVariantId != null) {
      map['product_variant_id'] = Variable<int>(productVariantId);
    }
    map['product_name'] = Variable<String>(productName);
    if (!nullToAbsent || variantName != null) {
      map['variant_name'] = Variable<String>(variantName);
    }
    map['base_price'] = Variable<double>(basePrice);
    map['selling_price'] = Variable<double>(sellingPrice);
    map['cost_price'] = Variable<double>(costPrice);
    map['quantity'] = Variable<double>(quantity);
    map['tax_amount'] = Variable<double>(taxAmount);
    map['service_charge_amount'] = Variable<double>(serviceChargeAmount);
    map['subtotal'] = Variable<double>(subtotal);
    if (!nullToAbsent || totalAmount != null) {
      map['total_amount'] = Variable<double>(totalAmount);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionItemsLocalCompanion toCompanion(bool nullToAbsent) {
    return TransactionItemsLocalCompanion(
      id: Value(id),
      transactionCode: Value(transactionCode),
      productId:
          productId == null && nullToAbsent
              ? const Value.absent()
              : Value(productId),
      productVariantId:
          productVariantId == null && nullToAbsent
              ? const Value.absent()
              : Value(productVariantId),
      productName: Value(productName),
      variantName:
          variantName == null && nullToAbsent
              ? const Value.absent()
              : Value(variantName),
      basePrice: Value(basePrice),
      sellingPrice: Value(sellingPrice),
      costPrice: Value(costPrice),
      quantity: Value(quantity),
      taxAmount: Value(taxAmount),
      serviceChargeAmount: Value(serviceChargeAmount),
      subtotal: Value(subtotal),
      totalAmount:
          totalAmount == null && nullToAbsent
              ? const Value.absent()
              : Value(totalAmount),
      createdAt: Value(createdAt),
    );
  }

  factory TransactionItemsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionItemsLocalData(
      id: serializer.fromJson<int>(json['id']),
      transactionCode: serializer.fromJson<String>(json['transaction_code']),
      productId: serializer.fromJson<int?>(json['product_id']),
      productVariantId: serializer.fromJson<int?>(json['product_variant_id']),
      productName: serializer.fromJson<String>(json['product_name']),
      variantName: serializer.fromJson<String?>(json['variant_name']),
      basePrice: serializer.fromJson<double>(json['base_price']),
      sellingPrice: serializer.fromJson<double>(json['selling_price']),
      costPrice: serializer.fromJson<double>(json['cost_price']),
      quantity: serializer.fromJson<double>(json['quantity']),
      taxAmount: serializer.fromJson<double>(json['tax_amount']),
      serviceChargeAmount: serializer.fromJson<double>(
        json['service_charge_amount'],
      ),
      subtotal: serializer.fromJson<double>(json['subtotal']),
      totalAmount: serializer.fromJson<double?>(json['total_amount']),
      createdAt: serializer.fromJson<DateTime>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'transaction_code': serializer.toJson<String>(transactionCode),
      'product_id': serializer.toJson<int?>(productId),
      'product_variant_id': serializer.toJson<int?>(productVariantId),
      'product_name': serializer.toJson<String>(productName),
      'variant_name': serializer.toJson<String?>(variantName),
      'base_price': serializer.toJson<double>(basePrice),
      'selling_price': serializer.toJson<double>(sellingPrice),
      'cost_price': serializer.toJson<double>(costPrice),
      'quantity': serializer.toJson<double>(quantity),
      'tax_amount': serializer.toJson<double>(taxAmount),
      'service_charge_amount': serializer.toJson<double>(serviceChargeAmount),
      'subtotal': serializer.toJson<double>(subtotal),
      'total_amount': serializer.toJson<double?>(totalAmount),
      'created_at': serializer.toJson<DateTime>(createdAt),
    };
  }

  TransactionItemsLocalData copyWith({
    int? id,
    String? transactionCode,
    Value<int?> productId = const Value.absent(),
    Value<int?> productVariantId = const Value.absent(),
    String? productName,
    Value<String?> variantName = const Value.absent(),
    double? basePrice,
    double? sellingPrice,
    double? costPrice,
    double? quantity,
    double? taxAmount,
    double? serviceChargeAmount,
    double? subtotal,
    Value<double?> totalAmount = const Value.absent(),
    DateTime? createdAt,
  }) => TransactionItemsLocalData(
    id: id ?? this.id,
    transactionCode: transactionCode ?? this.transactionCode,
    productId: productId.present ? productId.value : this.productId,
    productVariantId:
        productVariantId.present
            ? productVariantId.value
            : this.productVariantId,
    productName: productName ?? this.productName,
    variantName: variantName.present ? variantName.value : this.variantName,
    basePrice: basePrice ?? this.basePrice,
    sellingPrice: sellingPrice ?? this.sellingPrice,
    costPrice: costPrice ?? this.costPrice,
    quantity: quantity ?? this.quantity,
    taxAmount: taxAmount ?? this.taxAmount,
    serviceChargeAmount: serviceChargeAmount ?? this.serviceChargeAmount,
    subtotal: subtotal ?? this.subtotal,
    totalAmount: totalAmount.present ? totalAmount.value : this.totalAmount,
    createdAt: createdAt ?? this.createdAt,
  );
  TransactionItemsLocalData copyWithCompanion(
    TransactionItemsLocalCompanion data,
  ) {
    return TransactionItemsLocalData(
      id: data.id.present ? data.id.value : this.id,
      transactionCode:
          data.transactionCode.present
              ? data.transactionCode.value
              : this.transactionCode,
      productId: data.productId.present ? data.productId.value : this.productId,
      productVariantId:
          data.productVariantId.present
              ? data.productVariantId.value
              : this.productVariantId,
      productName:
          data.productName.present ? data.productName.value : this.productName,
      variantName:
          data.variantName.present ? data.variantName.value : this.variantName,
      basePrice: data.basePrice.present ? data.basePrice.value : this.basePrice,
      sellingPrice:
          data.sellingPrice.present
              ? data.sellingPrice.value
              : this.sellingPrice,
      costPrice: data.costPrice.present ? data.costPrice.value : this.costPrice,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      taxAmount: data.taxAmount.present ? data.taxAmount.value : this.taxAmount,
      serviceChargeAmount:
          data.serviceChargeAmount.present
              ? data.serviceChargeAmount.value
              : this.serviceChargeAmount,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      totalAmount:
          data.totalAmount.present ? data.totalAmount.value : this.totalAmount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionItemsLocalData(')
          ..write('id: $id, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('productName: $productName, ')
          ..write('variantName: $variantName, ')
          ..write('basePrice: $basePrice, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('quantity: $quantity, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('serviceChargeAmount: $serviceChargeAmount, ')
          ..write('subtotal: $subtotal, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    transactionCode,
    productId,
    productVariantId,
    productName,
    variantName,
    basePrice,
    sellingPrice,
    costPrice,
    quantity,
    taxAmount,
    serviceChargeAmount,
    subtotal,
    totalAmount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionItemsLocalData &&
          other.id == this.id &&
          other.transactionCode == this.transactionCode &&
          other.productId == this.productId &&
          other.productVariantId == this.productVariantId &&
          other.productName == this.productName &&
          other.variantName == this.variantName &&
          other.basePrice == this.basePrice &&
          other.sellingPrice == this.sellingPrice &&
          other.costPrice == this.costPrice &&
          other.quantity == this.quantity &&
          other.taxAmount == this.taxAmount &&
          other.serviceChargeAmount == this.serviceChargeAmount &&
          other.subtotal == this.subtotal &&
          other.totalAmount == this.totalAmount &&
          other.createdAt == this.createdAt);
}

class TransactionItemsLocalCompanion
    extends UpdateCompanion<TransactionItemsLocalData> {
  final Value<int> id;
  final Value<String> transactionCode;
  final Value<int?> productId;
  final Value<int?> productVariantId;
  final Value<String> productName;
  final Value<String?> variantName;
  final Value<double> basePrice;
  final Value<double> sellingPrice;
  final Value<double> costPrice;
  final Value<double> quantity;
  final Value<double> taxAmount;
  final Value<double> serviceChargeAmount;
  final Value<double> subtotal;
  final Value<double?> totalAmount;
  final Value<DateTime> createdAt;
  const TransactionItemsLocalCompanion({
    this.id = const Value.absent(),
    this.transactionCode = const Value.absent(),
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    this.productName = const Value.absent(),
    this.variantName = const Value.absent(),
    this.basePrice = const Value.absent(),
    this.sellingPrice = const Value.absent(),
    this.costPrice = const Value.absent(),
    this.quantity = const Value.absent(),
    this.taxAmount = const Value.absent(),
    this.serviceChargeAmount = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TransactionItemsLocalCompanion.insert({
    this.id = const Value.absent(),
    required String transactionCode,
    this.productId = const Value.absent(),
    this.productVariantId = const Value.absent(),
    required String productName,
    this.variantName = const Value.absent(),
    required double basePrice,
    required double sellingPrice,
    this.costPrice = const Value.absent(),
    required double quantity,
    this.taxAmount = const Value.absent(),
    this.serviceChargeAmount = const Value.absent(),
    required double subtotal,
    this.totalAmount = const Value.absent(),
    required DateTime createdAt,
  }) : transactionCode = Value(transactionCode),
       productName = Value(productName),
       basePrice = Value(basePrice),
       sellingPrice = Value(sellingPrice),
       quantity = Value(quantity),
       subtotal = Value(subtotal),
       createdAt = Value(createdAt);
  static Insertable<TransactionItemsLocalData> custom({
    Expression<int>? id,
    Expression<String>? transactionCode,
    Expression<int>? productId,
    Expression<int>? productVariantId,
    Expression<String>? productName,
    Expression<String>? variantName,
    Expression<double>? basePrice,
    Expression<double>? sellingPrice,
    Expression<double>? costPrice,
    Expression<double>? quantity,
    Expression<double>? taxAmount,
    Expression<double>? serviceChargeAmount,
    Expression<double>? subtotal,
    Expression<double>? totalAmount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (transactionCode != null) 'transaction_code': transactionCode,
      if (productId != null) 'product_id': productId,
      if (productVariantId != null) 'product_variant_id': productVariantId,
      if (productName != null) 'product_name': productName,
      if (variantName != null) 'variant_name': variantName,
      if (basePrice != null) 'base_price': basePrice,
      if (sellingPrice != null) 'selling_price': sellingPrice,
      if (costPrice != null) 'cost_price': costPrice,
      if (quantity != null) 'quantity': quantity,
      if (taxAmount != null) 'tax_amount': taxAmount,
      if (serviceChargeAmount != null)
        'service_charge_amount': serviceChargeAmount,
      if (subtotal != null) 'subtotal': subtotal,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TransactionItemsLocalCompanion copyWith({
    Value<int>? id,
    Value<String>? transactionCode,
    Value<int?>? productId,
    Value<int?>? productVariantId,
    Value<String>? productName,
    Value<String?>? variantName,
    Value<double>? basePrice,
    Value<double>? sellingPrice,
    Value<double>? costPrice,
    Value<double>? quantity,
    Value<double>? taxAmount,
    Value<double>? serviceChargeAmount,
    Value<double>? subtotal,
    Value<double?>? totalAmount,
    Value<DateTime>? createdAt,
  }) {
    return TransactionItemsLocalCompanion(
      id: id ?? this.id,
      transactionCode: transactionCode ?? this.transactionCode,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      productName: productName ?? this.productName,
      variantName: variantName ?? this.variantName,
      basePrice: basePrice ?? this.basePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      costPrice: costPrice ?? this.costPrice,
      quantity: quantity ?? this.quantity,
      taxAmount: taxAmount ?? this.taxAmount,
      serviceChargeAmount: serviceChargeAmount ?? this.serviceChargeAmount,
      subtotal: subtotal ?? this.subtotal,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (transactionCode.present) {
      map['transaction_code'] = Variable<String>(transactionCode.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (productVariantId.present) {
      map['product_variant_id'] = Variable<int>(productVariantId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (variantName.present) {
      map['variant_name'] = Variable<String>(variantName.value);
    }
    if (basePrice.present) {
      map['base_price'] = Variable<double>(basePrice.value);
    }
    if (sellingPrice.present) {
      map['selling_price'] = Variable<double>(sellingPrice.value);
    }
    if (costPrice.present) {
      map['cost_price'] = Variable<double>(costPrice.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (taxAmount.present) {
      map['tax_amount'] = Variable<double>(taxAmount.value);
    }
    if (serviceChargeAmount.present) {
      map['service_charge_amount'] = Variable<double>(
        serviceChargeAmount.value,
      );
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<double>(subtotal.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionItemsLocalCompanion(')
          ..write('id: $id, ')
          ..write('transactionCode: $transactionCode, ')
          ..write('productId: $productId, ')
          ..write('productVariantId: $productVariantId, ')
          ..write('productName: $productName, ')
          ..write('variantName: $variantName, ')
          ..write('basePrice: $basePrice, ')
          ..write('sellingPrice: $sellingPrice, ')
          ..write('costPrice: $costPrice, ')
          ..write('quantity: $quantity, ')
          ..write('taxAmount: $taxAmount, ')
          ..write('serviceChargeAmount: $serviceChargeAmount, ')
          ..write('subtotal: $subtotal, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $OutletTaxSettingsLocalTable extends db.OutletTaxSettingsLocal
    with TableInfo<$OutletTaxSettingsLocalTable, OutletTaxSettingsLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutletTaxSettingsLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _outletIdMeta = const VerificationMeta(
    'outletId',
  );
  @override
  late final GeneratedColumn<int> outletId = GeneratedColumn<int>(
    'outlet_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxNameMeta = const VerificationMeta(
    'taxName',
  );
  @override
  late final GeneratedColumn<String> taxName = GeneratedColumn<String>(
    'tax_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PPN'),
  );
  static const VerificationMeta _taxPercentageMeta = const VerificationMeta(
    'taxPercentage',
  );
  @override
  late final GeneratedColumn<double> taxPercentage = GeneratedColumn<double>(
    'tax_percentage',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _taxTypeMeta = const VerificationMeta(
    'taxType',
  );
  @override
  late final GeneratedColumn<String> taxType = GeneratedColumn<String>(
    'tax_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('exclusive'),
  );
  static const VerificationMeta _serviceChargePercentageMeta =
      const VerificationMeta('serviceChargePercentage');
  @override
  late final GeneratedColumn<double> serviceChargePercentage =
      GeneratedColumn<double>(
        'service_charge_percentage',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
      );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    outletId,
    taxName,
    taxPercentage,
    taxType,
    serviceChargePercentage,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outlet_tax_settings_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutletTaxSettingsLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('outlet_id')) {
      context.handle(
        _outletIdMeta,
        outletId.isAcceptableOrUnknown(data['outlet_id']!, _outletIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outletIdMeta);
    }
    if (data.containsKey('tax_name')) {
      context.handle(
        _taxNameMeta,
        taxName.isAcceptableOrUnknown(data['tax_name']!, _taxNameMeta),
      );
    }
    if (data.containsKey('tax_percentage')) {
      context.handle(
        _taxPercentageMeta,
        taxPercentage.isAcceptableOrUnknown(
          data['tax_percentage']!,
          _taxPercentageMeta,
        ),
      );
    }
    if (data.containsKey('tax_type')) {
      context.handle(
        _taxTypeMeta,
        taxType.isAcceptableOrUnknown(data['tax_type']!, _taxTypeMeta),
      );
    }
    if (data.containsKey('service_charge_percentage')) {
      context.handle(
        _serviceChargePercentageMeta,
        serviceChargePercentage.isAcceptableOrUnknown(
          data['service_charge_percentage']!,
          _serviceChargePercentageMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutletTaxSettingsLocalData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutletTaxSettingsLocalData(
      id:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}id'],
          )!,
      outletId:
          attachedDatabase.typeMapping.read(
            DriftSqlType.int,
            data['${effectivePrefix}outlet_id'],
          )!,
      taxName:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tax_name'],
          )!,
      taxPercentage:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}tax_percentage'],
          )!,
      taxType:
          attachedDatabase.typeMapping.read(
            DriftSqlType.string,
            data['${effectivePrefix}tax_type'],
          )!,
      serviceChargePercentage:
          attachedDatabase.typeMapping.read(
            DriftSqlType.double,
            data['${effectivePrefix}service_charge_percentage'],
          )!,
      isActive:
          attachedDatabase.typeMapping.read(
            DriftSqlType.bool,
            data['${effectivePrefix}is_active'],
          )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $OutletTaxSettingsLocalTable createAlias(String alias) {
    return $OutletTaxSettingsLocalTable(attachedDatabase, alias);
  }
}

class OutletTaxSettingsLocalData extends DataClass
    implements Insertable<OutletTaxSettingsLocalData> {
  final int id;
  final int outletId;
  final String taxName;
  final double taxPercentage;
  final String taxType;
  final double serviceChargePercentage;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  const OutletTaxSettingsLocalData({
    required this.id,
    required this.outletId,
    required this.taxName,
    required this.taxPercentage,
    required this.taxType,
    required this.serviceChargePercentage,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['outlet_id'] = Variable<int>(outletId);
    map['tax_name'] = Variable<String>(taxName);
    map['tax_percentage'] = Variable<double>(taxPercentage);
    map['tax_type'] = Variable<String>(taxType);
    map['service_charge_percentage'] = Variable<double>(
      serviceChargePercentage,
    );
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  OutletTaxSettingsLocalCompanion toCompanion(bool nullToAbsent) {
    return OutletTaxSettingsLocalCompanion(
      id: Value(id),
      outletId: Value(outletId),
      taxName: Value(taxName),
      taxPercentage: Value(taxPercentage),
      taxType: Value(taxType),
      serviceChargePercentage: Value(serviceChargePercentage),
      isActive: Value(isActive),
      createdAt:
          createdAt == null && nullToAbsent
              ? const Value.absent()
              : Value(createdAt),
      updatedAt:
          updatedAt == null && nullToAbsent
              ? const Value.absent()
              : Value(updatedAt),
    );
  }

  factory OutletTaxSettingsLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutletTaxSettingsLocalData(
      id: serializer.fromJson<int>(json['id']),
      outletId: serializer.fromJson<int>(json['outlet_id']),
      taxName: serializer.fromJson<String>(json['tax_name']),
      taxPercentage: serializer.fromJson<double>(json['tax_percentage']),
      taxType: serializer.fromJson<String>(json['tax_type']),
      serviceChargePercentage: serializer.fromJson<double>(
        json['service_charge_percentage'],
      ),
      isActive: serializer.fromJson<bool>(json['is_active']),
      createdAt: serializer.fromJson<DateTime?>(json['created_at']),
      updatedAt: serializer.fromJson<DateTime?>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'outlet_id': serializer.toJson<int>(outletId),
      'tax_name': serializer.toJson<String>(taxName),
      'tax_percentage': serializer.toJson<double>(taxPercentage),
      'tax_type': serializer.toJson<String>(taxType),
      'service_charge_percentage': serializer.toJson<double>(
        serviceChargePercentage,
      ),
      'is_active': serializer.toJson<bool>(isActive),
      'created_at': serializer.toJson<DateTime?>(createdAt),
      'updated_at': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  OutletTaxSettingsLocalData copyWith({
    int? id,
    int? outletId,
    String? taxName,
    double? taxPercentage,
    String? taxType,
    double? serviceChargePercentage,
    bool? isActive,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => OutletTaxSettingsLocalData(
    id: id ?? this.id,
    outletId: outletId ?? this.outletId,
    taxName: taxName ?? this.taxName,
    taxPercentage: taxPercentage ?? this.taxPercentage,
    taxType: taxType ?? this.taxType,
    serviceChargePercentage:
        serviceChargePercentage ?? this.serviceChargePercentage,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  OutletTaxSettingsLocalData copyWithCompanion(
    OutletTaxSettingsLocalCompanion data,
  ) {
    return OutletTaxSettingsLocalData(
      id: data.id.present ? data.id.value : this.id,
      outletId: data.outletId.present ? data.outletId.value : this.outletId,
      taxName: data.taxName.present ? data.taxName.value : this.taxName,
      taxPercentage:
          data.taxPercentage.present
              ? data.taxPercentage.value
              : this.taxPercentage,
      taxType: data.taxType.present ? data.taxType.value : this.taxType,
      serviceChargePercentage:
          data.serviceChargePercentage.present
              ? data.serviceChargePercentage.value
              : this.serviceChargePercentage,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutletTaxSettingsLocalData(')
          ..write('id: $id, ')
          ..write('outletId: $outletId, ')
          ..write('taxName: $taxName, ')
          ..write('taxPercentage: $taxPercentage, ')
          ..write('taxType: $taxType, ')
          ..write('serviceChargePercentage: $serviceChargePercentage, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    outletId,
    taxName,
    taxPercentage,
    taxType,
    serviceChargePercentage,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutletTaxSettingsLocalData &&
          other.id == this.id &&
          other.outletId == this.outletId &&
          other.taxName == this.taxName &&
          other.taxPercentage == this.taxPercentage &&
          other.taxType == this.taxType &&
          other.serviceChargePercentage == this.serviceChargePercentage &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OutletTaxSettingsLocalCompanion
    extends UpdateCompanion<OutletTaxSettingsLocalData> {
  final Value<int> id;
  final Value<int> outletId;
  final Value<String> taxName;
  final Value<double> taxPercentage;
  final Value<String> taxType;
  final Value<double> serviceChargePercentage;
  final Value<bool> isActive;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  const OutletTaxSettingsLocalCompanion({
    this.id = const Value.absent(),
    this.outletId = const Value.absent(),
    this.taxName = const Value.absent(),
    this.taxPercentage = const Value.absent(),
    this.taxType = const Value.absent(),
    this.serviceChargePercentage = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  OutletTaxSettingsLocalCompanion.insert({
    this.id = const Value.absent(),
    required int outletId,
    this.taxName = const Value.absent(),
    this.taxPercentage = const Value.absent(),
    this.taxType = const Value.absent(),
    this.serviceChargePercentage = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : outletId = Value(outletId);
  static Insertable<OutletTaxSettingsLocalData> custom({
    Expression<int>? id,
    Expression<int>? outletId,
    Expression<String>? taxName,
    Expression<double>? taxPercentage,
    Expression<String>? taxType,
    Expression<double>? serviceChargePercentage,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outletId != null) 'outlet_id': outletId,
      if (taxName != null) 'tax_name': taxName,
      if (taxPercentage != null) 'tax_percentage': taxPercentage,
      if (taxType != null) 'tax_type': taxType,
      if (serviceChargePercentage != null)
        'service_charge_percentage': serviceChargePercentage,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  OutletTaxSettingsLocalCompanion copyWith({
    Value<int>? id,
    Value<int>? outletId,
    Value<String>? taxName,
    Value<double>? taxPercentage,
    Value<String>? taxType,
    Value<double>? serviceChargePercentage,
    Value<bool>? isActive,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
  }) {
    return OutletTaxSettingsLocalCompanion(
      id: id ?? this.id,
      outletId: outletId ?? this.outletId,
      taxName: taxName ?? this.taxName,
      taxPercentage: taxPercentage ?? this.taxPercentage,
      taxType: taxType ?? this.taxType,
      serviceChargePercentage:
          serviceChargePercentage ?? this.serviceChargePercentage,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (outletId.present) {
      map['outlet_id'] = Variable<int>(outletId.value);
    }
    if (taxName.present) {
      map['tax_name'] = Variable<String>(taxName.value);
    }
    if (taxPercentage.present) {
      map['tax_percentage'] = Variable<double>(taxPercentage.value);
    }
    if (taxType.present) {
      map['tax_type'] = Variable<String>(taxType.value);
    }
    if (serviceChargePercentage.present) {
      map['service_charge_percentage'] = Variable<double>(
        serviceChargePercentage.value,
      );
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutletTaxSettingsLocalCompanion(')
          ..write('id: $id, ')
          ..write('outletId: $outletId, ')
          ..write('taxName: $taxName, ')
          ..write('taxPercentage: $taxPercentage, ')
          ..write('taxType: $taxType, ')
          ..write('serviceChargePercentage: $serviceChargePercentage, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductInventoryLocalTable productInventoryLocal =
      $ProductInventoryLocalTable(this);
  late final $ProductInventoryBatchesLocalTable productInventoryBatchesLocal =
      $ProductInventoryBatchesLocalTable(this);
  late final $CategoryLocalTable categoryLocal = $CategoryLocalTable(this);
  late final $ProductVariantLocalTable productVariantLocal =
      $ProductVariantLocalTable(this);
  late final $ProductAttributeLocalTable productAttributeLocal =
      $ProductAttributeLocalTable(this);
  late final $ProductBundleItemLocalTable productBundleItemLocal =
      $ProductBundleItemLocalTable(this);
  late final $PaymentMethodsTable paymentMethods = $PaymentMethodsTable(this);
  late final $PendingRequestTable pendingRequest = $PendingRequestTable(this);
  late final $SettingsTransactionTable settingsTransaction =
      $SettingsTransactionTable(this);
  late final $OutletsLocalTable outletsLocal = $OutletsLocalTable(this);
  late final $CashierSessionLocalTable cashierSessionLocal =
      $CashierSessionLocalTable(this);
  late final $CashMovementsLocalTable cashMovementsLocal =
      $CashMovementsLocalTable(this);
  late final $TransactionsLocalTable transactionsLocal =
      $TransactionsLocalTable(this);
  late final $RefundsLocalTable refundsLocal = $RefundsLocalTable(this);
  late final $RefundItemsLocalTable refundItemsLocal = $RefundItemsLocalTable(
    this,
  );
  late final $TransactionItemsLocalTable transactionItemsLocal =
      $TransactionItemsLocalTable(this);
  late final $OutletTaxSettingsLocalTable outletTaxSettingsLocal =
      $OutletTaxSettingsLocalTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    products,
    productInventoryLocal,
    productInventoryBatchesLocal,
    categoryLocal,
    productVariantLocal,
    productAttributeLocal,
    productBundleItemLocal,
    paymentMethods,
    pendingRequest,
    settingsTransaction,
    outletsLocal,
    cashierSessionLocal,
    cashMovementsLocal,
    transactionsLocal,
    refundsLocal,
    refundItemsLocal,
    transactionItemsLocal,
    outletTaxSettingsLocal,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_variant_local', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('product_bundle_item_local', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      Value<int> id,
      Value<bool> isSynced,
      Value<String?> kodeProduct,
      required String namaProduct,
      Value<String> productType,
      Value<String?> image,
      Value<double?> defaultSellingPrice,
      Value<double?> bundleServiceFee,
      Value<bool> bundleStockOverride,
      Value<int?> bundleStockLimit,
      Value<String> unitOfMeasure,
      Value<double> itemsPerUnit,
      Value<String?> keterangan,
      Value<String> costingMethod,
      Value<int> categoryId,
      Value<bool> isActive,
      Value<bool> isStockTracked,
      Value<bool> hasVariants,
      Value<bool> hasTieredPricing,
      Value<bool> isTaxable,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<int> id,
      Value<bool> isSynced,
      Value<String?> kodeProduct,
      Value<String> namaProduct,
      Value<String> productType,
      Value<String?> image,
      Value<double?> defaultSellingPrice,
      Value<double?> bundleServiceFee,
      Value<bool> bundleStockOverride,
      Value<int?> bundleStockLimit,
      Value<String> unitOfMeasure,
      Value<double> itemsPerUnit,
      Value<String?> keterangan,
      Value<String> costingMethod,
      Value<int> categoryId,
      Value<bool> isActive,
      Value<bool> isStockTracked,
      Value<bool> hasVariants,
      Value<bool> hasTieredPricing,
      Value<bool> isTaxable,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDatabase, $ProductsTable, Product> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $ProductVariantLocalTable,
    List<ProductVariantLocalData>
  >
  _productVariantLocalRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productVariantLocal,
        aliasName: $_aliasNameGenerator(
          db.products.id,
          db.productVariantLocal.productId,
        ),
      );

  $$ProductVariantLocalTableProcessedTableManager get productVariantLocalRefs {
    final manager = $$ProductVariantLocalTableTableManager(
      $_db,
      $_db.productVariantLocal,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productVariantLocalRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductBundleItemLocalTable,
    List<ProductBundleItemLocalData>
  >
  _bundleProductRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productBundleItemLocal,
    aliasName: $_aliasNameGenerator(
      db.products.id,
      db.productBundleItemLocal.bundleProductId,
    ),
  );

  $$ProductBundleItemLocalTableProcessedTableManager get bundleProductRefs {
    final manager = $$ProductBundleItemLocalTableTableManager(
      $_db,
      $_db.productBundleItemLocal,
    ).filter((f) => f.bundleProductId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bundleProductRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ProductBundleItemLocalTable,
    List<ProductBundleItemLocalData>
  >
  _itemProductRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productBundleItemLocal,
    aliasName: $_aliasNameGenerator(
      db.products.id,
      db.productBundleItemLocal.itemProductId,
    ),
  );

  $$ProductBundleItemLocalTableProcessedTableManager get itemProductRefs {
    final manager = $$ProductBundleItemLocalTableTableManager(
      $_db,
      $_db.productBundleItemLocal,
    ).filter((f) => f.itemProductId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_itemProductRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kodeProduct => $composableBuilder(
    column: $table.kodeProduct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get namaProduct => $composableBuilder(
    column: $table.namaProduct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productType => $composableBuilder(
    column: $table.productType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultSellingPrice => $composableBuilder(
    column: $table.defaultSellingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bundleServiceFee => $composableBuilder(
    column: $table.bundleServiceFee,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bundleStockOverride => $composableBuilder(
    column: $table.bundleStockOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bundleStockLimit => $composableBuilder(
    column: $table.bundleStockLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitOfMeasure => $composableBuilder(
    column: $table.unitOfMeasure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get itemsPerUnit => $composableBuilder(
    column: $table.itemsPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get costingMethod => $composableBuilder(
    column: $table.costingMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStockTracked => $composableBuilder(
    column: $table.isStockTracked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasVariants => $composableBuilder(
    column: $table.hasVariants,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasTieredPricing => $composableBuilder(
    column: $table.hasTieredPricing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTaxable => $composableBuilder(
    column: $table.isTaxable,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productVariantLocalRefs(
    Expression<bool> Function($$ProductVariantLocalTableFilterComposer f) f,
  ) {
    final $$ProductVariantLocalTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productVariantLocal,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantLocalTableFilterComposer(
            $db: $db,
            $table: $db.productVariantLocal,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bundleProductRefs(
    Expression<bool> Function($$ProductBundleItemLocalTableFilterComposer f) f,
  ) {
    final $$ProductBundleItemLocalTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productBundleItemLocal,
          getReferencedColumn: (t) => t.bundleProductId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductBundleItemLocalTableFilterComposer(
                $db: $db,
                $table: $db.productBundleItemLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> itemProductRefs(
    Expression<bool> Function($$ProductBundleItemLocalTableFilterComposer f) f,
  ) {
    final $$ProductBundleItemLocalTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productBundleItemLocal,
          getReferencedColumn: (t) => t.itemProductId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductBundleItemLocalTableFilterComposer(
                $db: $db,
                $table: $db.productBundleItemLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kodeProduct => $composableBuilder(
    column: $table.kodeProduct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get namaProduct => $composableBuilder(
    column: $table.namaProduct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productType => $composableBuilder(
    column: $table.productType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultSellingPrice => $composableBuilder(
    column: $table.defaultSellingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bundleServiceFee => $composableBuilder(
    column: $table.bundleServiceFee,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bundleStockOverride => $composableBuilder(
    column: $table.bundleStockOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bundleStockLimit => $composableBuilder(
    column: $table.bundleStockLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitOfMeasure => $composableBuilder(
    column: $table.unitOfMeasure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get itemsPerUnit => $composableBuilder(
    column: $table.itemsPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get costingMethod => $composableBuilder(
    column: $table.costingMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStockTracked => $composableBuilder(
    column: $table.isStockTracked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasVariants => $composableBuilder(
    column: $table.hasVariants,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasTieredPricing => $composableBuilder(
    column: $table.hasTieredPricing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTaxable => $composableBuilder(
    column: $table.isTaxable,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<String> get kodeProduct => $composableBuilder(
    column: $table.kodeProduct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get namaProduct => $composableBuilder(
    column: $table.namaProduct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productType => $composableBuilder(
    column: $table.productType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<double> get defaultSellingPrice => $composableBuilder(
    column: $table.defaultSellingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get bundleServiceFee => $composableBuilder(
    column: $table.bundleServiceFee,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get bundleStockOverride => $composableBuilder(
    column: $table.bundleStockOverride,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bundleStockLimit => $composableBuilder(
    column: $table.bundleStockLimit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitOfMeasure => $composableBuilder(
    column: $table.unitOfMeasure,
    builder: (column) => column,
  );

  GeneratedColumn<double> get itemsPerUnit => $composableBuilder(
    column: $table.itemsPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get keterangan => $composableBuilder(
    column: $table.keterangan,
    builder: (column) => column,
  );

  GeneratedColumn<String> get costingMethod => $composableBuilder(
    column: $table.costingMethod,
    builder: (column) => column,
  );

  GeneratedColumn<int> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isStockTracked => $composableBuilder(
    column: $table.isStockTracked,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasVariants => $composableBuilder(
    column: $table.hasVariants,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasTieredPricing => $composableBuilder(
    column: $table.hasTieredPricing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTaxable =>
      $composableBuilder(column: $table.isTaxable, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> productVariantLocalRefs<T extends Object>(
    Expression<T> Function($$ProductVariantLocalTableAnnotationComposer a) f,
  ) {
    final $$ProductVariantLocalTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productVariantLocal,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductVariantLocalTableAnnotationComposer(
                $db: $db,
                $table: $db.productVariantLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> bundleProductRefs<T extends Object>(
    Expression<T> Function($$ProductBundleItemLocalTableAnnotationComposer a) f,
  ) {
    final $$ProductBundleItemLocalTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productBundleItemLocal,
          getReferencedColumn: (t) => t.bundleProductId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductBundleItemLocalTableAnnotationComposer(
                $db: $db,
                $table: $db.productBundleItemLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> itemProductRefs<T extends Object>(
    Expression<T> Function($$ProductBundleItemLocalTableAnnotationComposer a) f,
  ) {
    final $$ProductBundleItemLocalTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productBundleItemLocal,
          getReferencedColumn: (t) => t.itemProductId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductBundleItemLocalTableAnnotationComposer(
                $db: $db,
                $table: $db.productBundleItemLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, $$ProductsTableReferences),
          Product,
          PrefetchHooks Function({
            bool productVariantLocalRefs,
            bool bundleProductRefs,
            bool itemProductRefs,
          })
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String?> kodeProduct = const Value.absent(),
                Value<String> namaProduct = const Value.absent(),
                Value<String> productType = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<double?> defaultSellingPrice = const Value.absent(),
                Value<double?> bundleServiceFee = const Value.absent(),
                Value<bool> bundleStockOverride = const Value.absent(),
                Value<int?> bundleStockLimit = const Value.absent(),
                Value<String> unitOfMeasure = const Value.absent(),
                Value<double> itemsPerUnit = const Value.absent(),
                Value<String?> keterangan = const Value.absent(),
                Value<String> costingMethod = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isStockTracked = const Value.absent(),
                Value<bool> hasVariants = const Value.absent(),
                Value<bool> hasTieredPricing = const Value.absent(),
                Value<bool> isTaxable = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                isSynced: isSynced,
                kodeProduct: kodeProduct,
                namaProduct: namaProduct,
                productType: productType,
                image: image,
                defaultSellingPrice: defaultSellingPrice,
                bundleServiceFee: bundleServiceFee,
                bundleStockOverride: bundleStockOverride,
                bundleStockLimit: bundleStockLimit,
                unitOfMeasure: unitOfMeasure,
                itemsPerUnit: itemsPerUnit,
                keterangan: keterangan,
                costingMethod: costingMethod,
                categoryId: categoryId,
                isActive: isActive,
                isStockTracked: isStockTracked,
                hasVariants: hasVariants,
                hasTieredPricing: hasTieredPricing,
                isTaxable: isTaxable,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<String?> kodeProduct = const Value.absent(),
                required String namaProduct,
                Value<String> productType = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<double?> defaultSellingPrice = const Value.absent(),
                Value<double?> bundleServiceFee = const Value.absent(),
                Value<bool> bundleStockOverride = const Value.absent(),
                Value<int?> bundleStockLimit = const Value.absent(),
                Value<String> unitOfMeasure = const Value.absent(),
                Value<double> itemsPerUnit = const Value.absent(),
                Value<String?> keterangan = const Value.absent(),
                Value<String> costingMethod = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isStockTracked = const Value.absent(),
                Value<bool> hasVariants = const Value.absent(),
                Value<bool> hasTieredPricing = const Value.absent(),
                Value<bool> isTaxable = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                isSynced: isSynced,
                kodeProduct: kodeProduct,
                namaProduct: namaProduct,
                productType: productType,
                image: image,
                defaultSellingPrice: defaultSellingPrice,
                bundleServiceFee: bundleServiceFee,
                bundleStockOverride: bundleStockOverride,
                bundleStockLimit: bundleStockLimit,
                unitOfMeasure: unitOfMeasure,
                itemsPerUnit: itemsPerUnit,
                keterangan: keterangan,
                costingMethod: costingMethod,
                categoryId: categoryId,
                isActive: isActive,
                isStockTracked: isStockTracked,
                hasVariants: hasVariants,
                hasTieredPricing: hasTieredPricing,
                isTaxable: isTaxable,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ProductsTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            productVariantLocalRefs = false,
            bundleProductRefs = false,
            itemProductRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (productVariantLocalRefs) db.productVariantLocal,
                if (bundleProductRefs) db.productBundleItemLocal,
                if (itemProductRefs) db.productBundleItemLocal,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productVariantLocalRefs)
                    await $_getPrefetchedData<
                      Product,
                      $ProductsTable,
                      ProductVariantLocalData
                    >(
                      currentTable: table,
                      referencedTable: $$ProductsTableReferences
                          ._productVariantLocalRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productVariantLocalRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.productId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (bundleProductRefs)
                    await $_getPrefetchedData<
                      Product,
                      $ProductsTable,
                      ProductBundleItemLocalData
                    >(
                      currentTable: table,
                      referencedTable: $$ProductsTableReferences
                          ._bundleProductRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).bundleProductRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.bundleProductId == item.id,
                          ),
                      typedResults: items,
                    ),
                  if (itemProductRefs)
                    await $_getPrefetchedData<
                      Product,
                      $ProductsTable,
                      ProductBundleItemLocalData
                    >(
                      currentTable: table,
                      referencedTable: $$ProductsTableReferences
                          ._itemProductRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).itemProductRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.itemProductId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, $$ProductsTableReferences),
      Product,
      PrefetchHooks Function({
        bool productVariantLocalRefs,
        bool bundleProductRefs,
        bool itemProductRefs,
      })
    >;
typedef $$ProductInventoryLocalTableCreateCompanionBuilder =
    ProductInventoryLocalCompanion Function({
      Value<int> id,
      Value<int?> productId,
      Value<int?> productVariantId,
      required int outletId,
      Value<int> currentStock,
      Value<int> minStockAlert,
      Value<double> reservedForBundle,
      Value<double> sellingPrice,
      Value<double> costPrice,
      Value<double> itemsPerUnit,
      Value<bool> isAvailableInOutlet,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProductInventoryLocalTableUpdateCompanionBuilder =
    ProductInventoryLocalCompanion Function({
      Value<int> id,
      Value<int?> productId,
      Value<int?> productVariantId,
      Value<int> outletId,
      Value<int> currentStock,
      Value<int> minStockAlert,
      Value<double> reservedForBundle,
      Value<double> sellingPrice,
      Value<double> costPrice,
      Value<double> itemsPerUnit,
      Value<bool> isAvailableInOutlet,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });

class $$ProductInventoryLocalTableFilterComposer
    extends Composer<_$AppDatabase, $ProductInventoryLocalTable> {
  $$ProductInventoryLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentStock => $composableBuilder(
    column: $table.currentStock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minStockAlert => $composableBuilder(
    column: $table.minStockAlert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get reservedForBundle => $composableBuilder(
    column: $table.reservedForBundle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get itemsPerUnit => $composableBuilder(
    column: $table.itemsPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAvailableInOutlet => $composableBuilder(
    column: $table.isAvailableInOutlet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductInventoryLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductInventoryLocalTable> {
  $$ProductInventoryLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentStock => $composableBuilder(
    column: $table.currentStock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minStockAlert => $composableBuilder(
    column: $table.minStockAlert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get reservedForBundle => $composableBuilder(
    column: $table.reservedForBundle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get itemsPerUnit => $composableBuilder(
    column: $table.itemsPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAvailableInOutlet => $composableBuilder(
    column: $table.isAvailableInOutlet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductInventoryLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductInventoryLocalTable> {
  $$ProductInventoryLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<int> get currentStock => $composableBuilder(
    column: $table.currentStock,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minStockAlert => $composableBuilder(
    column: $table.minStockAlert,
    builder: (column) => column,
  );

  GeneratedColumn<double> get reservedForBundle => $composableBuilder(
    column: $table.reservedForBundle,
    builder: (column) => column,
  );

  GeneratedColumn<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<double> get itemsPerUnit => $composableBuilder(
    column: $table.itemsPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAvailableInOutlet => $composableBuilder(
    column: $table.isAvailableInOutlet,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductInventoryLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductInventoryLocalTable,
          ProductInventoryLocalData,
          $$ProductInventoryLocalTableFilterComposer,
          $$ProductInventoryLocalTableOrderingComposer,
          $$ProductInventoryLocalTableAnnotationComposer,
          $$ProductInventoryLocalTableCreateCompanionBuilder,
          $$ProductInventoryLocalTableUpdateCompanionBuilder,
          (
            ProductInventoryLocalData,
            BaseReferences<
              _$AppDatabase,
              $ProductInventoryLocalTable,
              ProductInventoryLocalData
            >,
          ),
          ProductInventoryLocalData,
          PrefetchHooks Function()
        > {
  $$ProductInventoryLocalTableTableManager(
    _$AppDatabase db,
    $ProductInventoryLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProductInventoryLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$ProductInventoryLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$ProductInventoryLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<int> currentStock = const Value.absent(),
                Value<int> minStockAlert = const Value.absent(),
                Value<double> reservedForBundle = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> itemsPerUnit = const Value.absent(),
                Value<bool> isAvailableInOutlet = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductInventoryLocalCompanion(
                id: id,
                productId: productId,
                productVariantId: productVariantId,
                outletId: outletId,
                currentStock: currentStock,
                minStockAlert: minStockAlert,
                reservedForBundle: reservedForBundle,
                sellingPrice: sellingPrice,
                costPrice: costPrice,
                itemsPerUnit: itemsPerUnit,
                isAvailableInOutlet: isAvailableInOutlet,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                required int outletId,
                Value<int> currentStock = const Value.absent(),
                Value<int> minStockAlert = const Value.absent(),
                Value<double> reservedForBundle = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> itemsPerUnit = const Value.absent(),
                Value<bool> isAvailableInOutlet = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductInventoryLocalCompanion.insert(
                id: id,
                productId: productId,
                productVariantId: productVariantId,
                outletId: outletId,
                currentStock: currentStock,
                minStockAlert: minStockAlert,
                reservedForBundle: reservedForBundle,
                sellingPrice: sellingPrice,
                costPrice: costPrice,
                itemsPerUnit: itemsPerUnit,
                isAvailableInOutlet: isAvailableInOutlet,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductInventoryLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductInventoryLocalTable,
      ProductInventoryLocalData,
      $$ProductInventoryLocalTableFilterComposer,
      $$ProductInventoryLocalTableOrderingComposer,
      $$ProductInventoryLocalTableAnnotationComposer,
      $$ProductInventoryLocalTableCreateCompanionBuilder,
      $$ProductInventoryLocalTableUpdateCompanionBuilder,
      (
        ProductInventoryLocalData,
        BaseReferences<
          _$AppDatabase,
          $ProductInventoryLocalTable,
          ProductInventoryLocalData
        >,
      ),
      ProductInventoryLocalData,
      PrefetchHooks Function()
    >;
typedef $$ProductInventoryBatchesLocalTableCreateCompanionBuilder =
    ProductInventoryBatchesLocalCompanion Function({
      Value<int> id,
      Value<int?> productId,
      Value<int?> productVariantId,
      required int outletId,
      required DateTime entryDatetime,
      required String sourceType,
      Value<int?> sourceId,
      Value<double> sellingPrice,
      Value<double> quantityIn,
      Value<double> quantityRemaining,
      Value<double> unitCost,
      Value<String?> notes,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProductInventoryBatchesLocalTableUpdateCompanionBuilder =
    ProductInventoryBatchesLocalCompanion Function({
      Value<int> id,
      Value<int?> productId,
      Value<int?> productVariantId,
      Value<int> outletId,
      Value<DateTime> entryDatetime,
      Value<String> sourceType,
      Value<int?> sourceId,
      Value<double> sellingPrice,
      Value<double> quantityIn,
      Value<double> quantityRemaining,
      Value<double> unitCost,
      Value<String?> notes,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });

class $$ProductInventoryBatchesLocalTableFilterComposer
    extends Composer<_$AppDatabase, $ProductInventoryBatchesLocalTable> {
  $$ProductInventoryBatchesLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get entryDatetime => $composableBuilder(
    column: $table.entryDatetime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityIn => $composableBuilder(
    column: $table.quantityIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantityRemaining => $composableBuilder(
    column: $table.quantityRemaining,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitCost => $composableBuilder(
    column: $table.unitCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductInventoryBatchesLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductInventoryBatchesLocalTable> {
  $$ProductInventoryBatchesLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get entryDatetime => $composableBuilder(
    column: $table.entryDatetime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityIn => $composableBuilder(
    column: $table.quantityIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantityRemaining => $composableBuilder(
    column: $table.quantityRemaining,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitCost => $composableBuilder(
    column: $table.unitCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductInventoryBatchesLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductInventoryBatchesLocalTable> {
  $$ProductInventoryBatchesLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<DateTime> get entryDatetime => $composableBuilder(
    column: $table.entryDatetime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityIn => $composableBuilder(
    column: $table.quantityIn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantityRemaining => $composableBuilder(
    column: $table.quantityRemaining,
    builder: (column) => column,
  );

  GeneratedColumn<double> get unitCost =>
      $composableBuilder(column: $table.unitCost, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductInventoryBatchesLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductInventoryBatchesLocalTable,
          ProductInventoryBatchesLocalData,
          $$ProductInventoryBatchesLocalTableFilterComposer,
          $$ProductInventoryBatchesLocalTableOrderingComposer,
          $$ProductInventoryBatchesLocalTableAnnotationComposer,
          $$ProductInventoryBatchesLocalTableCreateCompanionBuilder,
          $$ProductInventoryBatchesLocalTableUpdateCompanionBuilder,
          (
            ProductInventoryBatchesLocalData,
            BaseReferences<
              _$AppDatabase,
              $ProductInventoryBatchesLocalTable,
              ProductInventoryBatchesLocalData
            >,
          ),
          ProductInventoryBatchesLocalData,
          PrefetchHooks Function()
        > {
  $$ProductInventoryBatchesLocalTableTableManager(
    _$AppDatabase db,
    $ProductInventoryBatchesLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProductInventoryBatchesLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$ProductInventoryBatchesLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$ProductInventoryBatchesLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<DateTime> entryDatetime = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> quantityIn = const Value.absent(),
                Value<double> quantityRemaining = const Value.absent(),
                Value<double> unitCost = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductInventoryBatchesLocalCompanion(
                id: id,
                productId: productId,
                productVariantId: productVariantId,
                outletId: outletId,
                entryDatetime: entryDatetime,
                sourceType: sourceType,
                sourceId: sourceId,
                sellingPrice: sellingPrice,
                quantityIn: quantityIn,
                quantityRemaining: quantityRemaining,
                unitCost: unitCost,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                required int outletId,
                required DateTime entryDatetime,
                required String sourceType,
                Value<int?> sourceId = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> quantityIn = const Value.absent(),
                Value<double> quantityRemaining = const Value.absent(),
                Value<double> unitCost = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductInventoryBatchesLocalCompanion.insert(
                id: id,
                productId: productId,
                productVariantId: productVariantId,
                outletId: outletId,
                entryDatetime: entryDatetime,
                sourceType: sourceType,
                sourceId: sourceId,
                sellingPrice: sellingPrice,
                quantityIn: quantityIn,
                quantityRemaining: quantityRemaining,
                unitCost: unitCost,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductInventoryBatchesLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductInventoryBatchesLocalTable,
      ProductInventoryBatchesLocalData,
      $$ProductInventoryBatchesLocalTableFilterComposer,
      $$ProductInventoryBatchesLocalTableOrderingComposer,
      $$ProductInventoryBatchesLocalTableAnnotationComposer,
      $$ProductInventoryBatchesLocalTableCreateCompanionBuilder,
      $$ProductInventoryBatchesLocalTableUpdateCompanionBuilder,
      (
        ProductInventoryBatchesLocalData,
        BaseReferences<
          _$AppDatabase,
          $ProductInventoryBatchesLocalTable,
          ProductInventoryBatchesLocalData
        >,
      ),
      ProductInventoryBatchesLocalData,
      PrefetchHooks Function()
    >;
typedef $$CategoryLocalTableCreateCompanionBuilder =
    CategoryLocalCompanion Function({
      Value<int> id,
      Value<String?> nameCategory,
      Value<int?> taxSettingId,
    });
typedef $$CategoryLocalTableUpdateCompanionBuilder =
    CategoryLocalCompanion Function({
      Value<int> id,
      Value<String?> nameCategory,
      Value<int?> taxSettingId,
    });

class $$CategoryLocalTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryLocalTable> {
  $$CategoryLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameCategory => $composableBuilder(
    column: $table.nameCategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxSettingId => $composableBuilder(
    column: $table.taxSettingId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryLocalTable> {
  $$CategoryLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameCategory => $composableBuilder(
    column: $table.nameCategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxSettingId => $composableBuilder(
    column: $table.taxSettingId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryLocalTable> {
  $$CategoryLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nameCategory => $composableBuilder(
    column: $table.nameCategory,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxSettingId => $composableBuilder(
    column: $table.taxSettingId,
    builder: (column) => column,
  );
}

class $$CategoryLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryLocalTable,
          CategoryLocalData,
          $$CategoryLocalTableFilterComposer,
          $$CategoryLocalTableOrderingComposer,
          $$CategoryLocalTableAnnotationComposer,
          $$CategoryLocalTableCreateCompanionBuilder,
          $$CategoryLocalTableUpdateCompanionBuilder,
          (
            CategoryLocalData,
            BaseReferences<
              _$AppDatabase,
              $CategoryLocalTable,
              CategoryLocalData
            >,
          ),
          CategoryLocalData,
          PrefetchHooks Function()
        > {
  $$CategoryLocalTableTableManager(_$AppDatabase db, $CategoryLocalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CategoryLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$CategoryLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$CategoryLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> nameCategory = const Value.absent(),
                Value<int?> taxSettingId = const Value.absent(),
              }) => CategoryLocalCompanion(
                id: id,
                nameCategory: nameCategory,
                taxSettingId: taxSettingId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> nameCategory = const Value.absent(),
                Value<int?> taxSettingId = const Value.absent(),
              }) => CategoryLocalCompanion.insert(
                id: id,
                nameCategory: nameCategory,
                taxSettingId: taxSettingId,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryLocalTable,
      CategoryLocalData,
      $$CategoryLocalTableFilterComposer,
      $$CategoryLocalTableOrderingComposer,
      $$CategoryLocalTableAnnotationComposer,
      $$CategoryLocalTableCreateCompanionBuilder,
      $$CategoryLocalTableUpdateCompanionBuilder,
      (
        CategoryLocalData,
        BaseReferences<_$AppDatabase, $CategoryLocalTable, CategoryLocalData>,
      ),
      CategoryLocalData,
      PrefetchHooks Function()
    >;
typedef $$ProductVariantLocalTableCreateCompanionBuilder =
    ProductVariantLocalCompanion Function({
      Value<int> id,
      required int productId,
      required String sku,
      required String variantName,
      Value<double?> minStockAlert,
      Value<String?> image,
      Value<bool> isActive,
      Value<bool> hasTieredPricing,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProductVariantLocalTableUpdateCompanionBuilder =
    ProductVariantLocalCompanion Function({
      Value<int> id,
      Value<int> productId,
      Value<String> sku,
      Value<String> variantName,
      Value<double?> minStockAlert,
      Value<String?> image,
      Value<bool> isActive,
      Value<bool> hasTieredPricing,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });

final class $$ProductVariantLocalTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductVariantLocalTable,
          ProductVariantLocalData
        > {
  $$ProductVariantLocalTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias(
        $_aliasNameGenerator(db.productVariantLocal.productId, db.products.id),
      );

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<int>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ProductBundleItemLocalTable,
    List<ProductBundleItemLocalData>
  >
  _productBundleItemLocalRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productBundleItemLocal,
        aliasName: $_aliasNameGenerator(
          db.productVariantLocal.id,
          db.productBundleItemLocal.itemVariantId,
        ),
      );

  $$ProductBundleItemLocalTableProcessedTableManager
  get productBundleItemLocalRefs {
    final manager = $$ProductBundleItemLocalTableTableManager(
      $_db,
      $_db.productBundleItemLocal,
    ).filter((f) => f.itemVariantId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _productBundleItemLocalRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductVariantLocalTableFilterComposer
    extends Composer<_$AppDatabase, $ProductVariantLocalTable> {
  $$ProductVariantLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minStockAlert => $composableBuilder(
    column: $table.minStockAlert,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasTieredPricing => $composableBuilder(
    column: $table.hasTieredPricing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> productBundleItemLocalRefs(
    Expression<bool> Function($$ProductBundleItemLocalTableFilterComposer f) f,
  ) {
    final $$ProductBundleItemLocalTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productBundleItemLocal,
          getReferencedColumn: (t) => t.itemVariantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductBundleItemLocalTableFilterComposer(
                $db: $db,
                $table: $db.productBundleItemLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductVariantLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductVariantLocalTable> {
  $$ProductVariantLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minStockAlert => $composableBuilder(
    column: $table.minStockAlert,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasTieredPricing => $composableBuilder(
    column: $table.hasTieredPricing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductVariantLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductVariantLocalTable> {
  $$ProductVariantLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minStockAlert => $composableBuilder(
    column: $table.minStockAlert,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get hasTieredPricing => $composableBuilder(
    column: $table.hasTieredPricing,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> productBundleItemLocalRefs<T extends Object>(
    Expression<T> Function($$ProductBundleItemLocalTableAnnotationComposer a) f,
  ) {
    final $$ProductBundleItemLocalTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.productBundleItemLocal,
          getReferencedColumn: (t) => t.itemVariantId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductBundleItemLocalTableAnnotationComposer(
                $db: $db,
                $table: $db.productBundleItemLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProductVariantLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductVariantLocalTable,
          ProductVariantLocalData,
          $$ProductVariantLocalTableFilterComposer,
          $$ProductVariantLocalTableOrderingComposer,
          $$ProductVariantLocalTableAnnotationComposer,
          $$ProductVariantLocalTableCreateCompanionBuilder,
          $$ProductVariantLocalTableUpdateCompanionBuilder,
          (ProductVariantLocalData, $$ProductVariantLocalTableReferences),
          ProductVariantLocalData,
          PrefetchHooks Function({
            bool productId,
            bool productBundleItemLocalRefs,
          })
        > {
  $$ProductVariantLocalTableTableManager(
    _$AppDatabase db,
    $ProductVariantLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProductVariantLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$ProductVariantLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$ProductVariantLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> productId = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<String> variantName = const Value.absent(),
                Value<double?> minStockAlert = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> hasTieredPricing = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductVariantLocalCompanion(
                id: id,
                productId: productId,
                sku: sku,
                variantName: variantName,
                minStockAlert: minStockAlert,
                image: image,
                isActive: isActive,
                hasTieredPricing: hasTieredPricing,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int productId,
                required String sku,
                required String variantName,
                Value<double?> minStockAlert = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> hasTieredPricing = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductVariantLocalCompanion.insert(
                id: id,
                productId: productId,
                sku: sku,
                variantName: variantName,
                minStockAlert: minStockAlert,
                image: image,
                isActive: isActive,
                hasTieredPricing: hasTieredPricing,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ProductVariantLocalTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            productId = false,
            productBundleItemLocalRefs = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (productBundleItemLocalRefs) db.productBundleItemLocal,
              ],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (productId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable:
                                $$ProductVariantLocalTableReferences
                                    ._productIdTable(db),
                            referencedColumn:
                                $$ProductVariantLocalTableReferences
                                    ._productIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productBundleItemLocalRefs)
                    await $_getPrefetchedData<
                      ProductVariantLocalData,
                      $ProductVariantLocalTable,
                      ProductBundleItemLocalData
                    >(
                      currentTable: table,
                      referencedTable: $$ProductVariantLocalTableReferences
                          ._productBundleItemLocalRefsTable(db),
                      managerFromTypedResult:
                          (p0) =>
                              $$ProductVariantLocalTableReferences(
                                db,
                                table,
                                p0,
                              ).productBundleItemLocalRefs,
                      referencedItemsForCurrentItem:
                          (item, referencedItems) => referencedItems.where(
                            (e) => e.itemVariantId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProductVariantLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductVariantLocalTable,
      ProductVariantLocalData,
      $$ProductVariantLocalTableFilterComposer,
      $$ProductVariantLocalTableOrderingComposer,
      $$ProductVariantLocalTableAnnotationComposer,
      $$ProductVariantLocalTableCreateCompanionBuilder,
      $$ProductVariantLocalTableUpdateCompanionBuilder,
      (ProductVariantLocalData, $$ProductVariantLocalTableReferences),
      ProductVariantLocalData,
      PrefetchHooks Function({bool productId, bool productBundleItemLocalRefs})
    >;
typedef $$ProductAttributeLocalTableCreateCompanionBuilder =
    ProductAttributeLocalCompanion Function({
      Value<int> id,
      required String name,
      required String displayName,
      Value<int> sortOrder,
      Value<bool> isActive,
      Value<String> valuesJson,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$ProductAttributeLocalTableUpdateCompanionBuilder =
    ProductAttributeLocalCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> displayName,
      Value<int> sortOrder,
      Value<bool> isActive,
      Value<String> valuesJson,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });

class $$ProductAttributeLocalTableFilterComposer
    extends Composer<_$AppDatabase, $ProductAttributeLocalTable> {
  $$ProductAttributeLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProductAttributeLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductAttributeLocalTable> {
  $$ProductAttributeLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductAttributeLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductAttributeLocalTable> {
  $$ProductAttributeLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProductAttributeLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductAttributeLocalTable,
          ProductAttributeLocalData,
          $$ProductAttributeLocalTableFilterComposer,
          $$ProductAttributeLocalTableOrderingComposer,
          $$ProductAttributeLocalTableAnnotationComposer,
          $$ProductAttributeLocalTableCreateCompanionBuilder,
          $$ProductAttributeLocalTableUpdateCompanionBuilder,
          (
            ProductAttributeLocalData,
            BaseReferences<
              _$AppDatabase,
              $ProductAttributeLocalTable,
              ProductAttributeLocalData
            >,
          ),
          ProductAttributeLocalData,
          PrefetchHooks Function()
        > {
  $$ProductAttributeLocalTableTableManager(
    _$AppDatabase db,
    $ProductAttributeLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProductAttributeLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$ProductAttributeLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$ProductAttributeLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> valuesJson = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductAttributeLocalCompanion(
                id: id,
                name: name,
                displayName: displayName,
                sortOrder: sortOrder,
                isActive: isActive,
                valuesJson: valuesJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String displayName,
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> valuesJson = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => ProductAttributeLocalCompanion.insert(
                id: id,
                name: name,
                displayName: displayName,
                sortOrder: sortOrder,
                isActive: isActive,
                valuesJson: valuesJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProductAttributeLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductAttributeLocalTable,
      ProductAttributeLocalData,
      $$ProductAttributeLocalTableFilterComposer,
      $$ProductAttributeLocalTableOrderingComposer,
      $$ProductAttributeLocalTableAnnotationComposer,
      $$ProductAttributeLocalTableCreateCompanionBuilder,
      $$ProductAttributeLocalTableUpdateCompanionBuilder,
      (
        ProductAttributeLocalData,
        BaseReferences<
          _$AppDatabase,
          $ProductAttributeLocalTable,
          ProductAttributeLocalData
        >,
      ),
      ProductAttributeLocalData,
      PrefetchHooks Function()
    >;
typedef $$ProductBundleItemLocalTableCreateCompanionBuilder =
    ProductBundleItemLocalCompanion Function({
      Value<int> id,
      required int bundleProductId,
      Value<int?> itemProductId,
      Value<int?> itemVariantId,
      Value<double> quantity,
      Value<String?> notes,
    });
typedef $$ProductBundleItemLocalTableUpdateCompanionBuilder =
    ProductBundleItemLocalCompanion Function({
      Value<int> id,
      Value<int> bundleProductId,
      Value<int?> itemProductId,
      Value<int?> itemVariantId,
      Value<double> quantity,
      Value<String?> notes,
    });

final class $$ProductBundleItemLocalTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProductBundleItemLocalTable,
          ProductBundleItemLocalData
        > {
  $$ProductBundleItemLocalTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _bundleProductIdTable(_$AppDatabase db) =>
      db.products.createAlias(
        $_aliasNameGenerator(
          db.productBundleItemLocal.bundleProductId,
          db.products.id,
        ),
      );

  $$ProductsTableProcessedTableManager get bundleProductId {
    final $_column = $_itemColumn<int>('bundle_product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bundleProductIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductsTable _itemProductIdTable(_$AppDatabase db) =>
      db.products.createAlias(
        $_aliasNameGenerator(
          db.productBundleItemLocal.itemProductId,
          db.products.id,
        ),
      );

  $$ProductsTableProcessedTableManager? get itemProductId {
    final $_column = $_itemColumn<int>('item_product_id');
    if ($_column == null) return null;
    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemProductIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductVariantLocalTable _itemVariantIdTable(_$AppDatabase db) =>
      db.productVariantLocal.createAlias(
        $_aliasNameGenerator(
          db.productBundleItemLocal.itemVariantId,
          db.productVariantLocal.id,
        ),
      );

  $$ProductVariantLocalTableProcessedTableManager? get itemVariantId {
    final $_column = $_itemColumn<int>('item_variant_id');
    if ($_column == null) return null;
    final manager = $$ProductVariantLocalTableTableManager(
      $_db,
      $_db.productVariantLocal,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_itemVariantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductBundleItemLocalTableFilterComposer
    extends Composer<_$AppDatabase, $ProductBundleItemLocalTable> {
  $$ProductBundleItemLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get bundleProductId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bundleProductId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableFilterComposer get itemProductId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemProductId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantLocalTableFilterComposer get itemVariantId {
    final $$ProductVariantLocalTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemVariantId,
      referencedTable: $db.productVariantLocal,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductVariantLocalTableFilterComposer(
            $db: $db,
            $table: $db.productVariantLocal,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductBundleItemLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductBundleItemLocalTable> {
  $$ProductBundleItemLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get bundleProductId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bundleProductId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableOrderingComposer get itemProductId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemProductId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantLocalTableOrderingComposer get itemVariantId {
    final $$ProductVariantLocalTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.itemVariantId,
          referencedTable: $db.productVariantLocal,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductVariantLocalTableOrderingComposer(
                $db: $db,
                $table: $db.productVariantLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ProductBundleItemLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductBundleItemLocalTable> {
  $$ProductBundleItemLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$ProductsTableAnnotationComposer get bundleProductId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bundleProductId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductsTableAnnotationComposer get itemProductId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.itemProductId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductVariantLocalTableAnnotationComposer get itemVariantId {
    final $$ProductVariantLocalTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.itemVariantId,
          referencedTable: $db.productVariantLocal,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ProductVariantLocalTableAnnotationComposer(
                $db: $db,
                $table: $db.productVariantLocal,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ProductBundleItemLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductBundleItemLocalTable,
          ProductBundleItemLocalData,
          $$ProductBundleItemLocalTableFilterComposer,
          $$ProductBundleItemLocalTableOrderingComposer,
          $$ProductBundleItemLocalTableAnnotationComposer,
          $$ProductBundleItemLocalTableCreateCompanionBuilder,
          $$ProductBundleItemLocalTableUpdateCompanionBuilder,
          (ProductBundleItemLocalData, $$ProductBundleItemLocalTableReferences),
          ProductBundleItemLocalData,
          PrefetchHooks Function({
            bool bundleProductId,
            bool itemProductId,
            bool itemVariantId,
          })
        > {
  $$ProductBundleItemLocalTableTableManager(
    _$AppDatabase db,
    $ProductBundleItemLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$ProductBundleItemLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$ProductBundleItemLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$ProductBundleItemLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> bundleProductId = const Value.absent(),
                Value<int?> itemProductId = const Value.absent(),
                Value<int?> itemVariantId = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => ProductBundleItemLocalCompanion(
                id: id,
                bundleProductId: bundleProductId,
                itemProductId: itemProductId,
                itemVariantId: itemVariantId,
                quantity: quantity,
                notes: notes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int bundleProductId,
                Value<int?> itemProductId = const Value.absent(),
                Value<int?> itemVariantId = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String?> notes = const Value.absent(),
              }) => ProductBundleItemLocalCompanion.insert(
                id: id,
                bundleProductId: bundleProductId,
                itemProductId: itemProductId,
                itemVariantId: itemVariantId,
                quantity: quantity,
                notes: notes,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          $$ProductBundleItemLocalTableReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: ({
            bundleProductId = false,
            itemProductId = false,
            itemVariantId = false,
          }) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                T extends TableManagerState<
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic,
                  dynamic
                >
              >(state) {
                if (bundleProductId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.bundleProductId,
                            referencedTable:
                                $$ProductBundleItemLocalTableReferences
                                    ._bundleProductIdTable(db),
                            referencedColumn:
                                $$ProductBundleItemLocalTableReferences
                                    ._bundleProductIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (itemProductId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.itemProductId,
                            referencedTable:
                                $$ProductBundleItemLocalTableReferences
                                    ._itemProductIdTable(db),
                            referencedColumn:
                                $$ProductBundleItemLocalTableReferences
                                    ._itemProductIdTable(db)
                                    .id,
                          )
                          as T;
                }
                if (itemVariantId) {
                  state =
                      state.withJoin(
                            currentTable: table,
                            currentColumn: table.itemVariantId,
                            referencedTable:
                                $$ProductBundleItemLocalTableReferences
                                    ._itemVariantIdTable(db),
                            referencedColumn:
                                $$ProductBundleItemLocalTableReferences
                                    ._itemVariantIdTable(db)
                                    .id,
                          )
                          as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProductBundleItemLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductBundleItemLocalTable,
      ProductBundleItemLocalData,
      $$ProductBundleItemLocalTableFilterComposer,
      $$ProductBundleItemLocalTableOrderingComposer,
      $$ProductBundleItemLocalTableAnnotationComposer,
      $$ProductBundleItemLocalTableCreateCompanionBuilder,
      $$ProductBundleItemLocalTableUpdateCompanionBuilder,
      (ProductBundleItemLocalData, $$ProductBundleItemLocalTableReferences),
      ProductBundleItemLocalData,
      PrefetchHooks Function({
        bool bundleProductId,
        bool itemProductId,
        bool itemVariantId,
      })
    >;
typedef $$PaymentMethodsTableCreateCompanionBuilder =
    PaymentMethodsCompanion Function({
      Value<int> id,
      required String type,
      required String name,
      Value<String?> qr_image,
      Value<String?> bank_name,
      Value<String?> account_number,
      Value<String?> account_name,
      Value<bool> is_active,
      Value<int> sort_order,
      Value<DateTime?> created_at,
      Value<DateTime?> updated_at,
    });
typedef $$PaymentMethodsTableUpdateCompanionBuilder =
    PaymentMethodsCompanion Function({
      Value<int> id,
      Value<String> type,
      Value<String> name,
      Value<String?> qr_image,
      Value<String?> bank_name,
      Value<String?> account_number,
      Value<String?> account_name,
      Value<bool> is_active,
      Value<int> sort_order,
      Value<DateTime?> created_at,
      Value<DateTime?> updated_at,
    });

class $$PaymentMethodsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentMethodsTable> {
  $$PaymentMethodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qr_image => $composableBuilder(
    column: $table.qr_image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank_name => $composableBuilder(
    column: $table.bank_name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account_number => $composableBuilder(
    column: $table.account_number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get account_name => $composableBuilder(
    column: $table.account_name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get is_active => $composableBuilder(
    column: $table.is_active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort_order => $composableBuilder(
    column: $table.sort_order,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get created_at => $composableBuilder(
    column: $table.created_at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updated_at => $composableBuilder(
    column: $table.updated_at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaymentMethodsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentMethodsTable> {
  $$PaymentMethodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qr_image => $composableBuilder(
    column: $table.qr_image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank_name => $composableBuilder(
    column: $table.bank_name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account_number => $composableBuilder(
    column: $table.account_number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get account_name => $composableBuilder(
    column: $table.account_name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get is_active => $composableBuilder(
    column: $table.is_active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort_order => $composableBuilder(
    column: $table.sort_order,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get created_at => $composableBuilder(
    column: $table.created_at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updated_at => $composableBuilder(
    column: $table.updated_at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentMethodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentMethodsTable> {
  $$PaymentMethodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get qr_image =>
      $composableBuilder(column: $table.qr_image, builder: (column) => column);

  GeneratedColumn<String> get bank_name =>
      $composableBuilder(column: $table.bank_name, builder: (column) => column);

  GeneratedColumn<String> get account_number => $composableBuilder(
    column: $table.account_number,
    builder: (column) => column,
  );

  GeneratedColumn<String> get account_name => $composableBuilder(
    column: $table.account_name,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get is_active =>
      $composableBuilder(column: $table.is_active, builder: (column) => column);

  GeneratedColumn<int> get sort_order => $composableBuilder(
    column: $table.sort_order,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get created_at => $composableBuilder(
    column: $table.created_at,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updated_at => $composableBuilder(
    column: $table.updated_at,
    builder: (column) => column,
  );
}

class $$PaymentMethodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentMethodsTable,
          PaymentMethod,
          $$PaymentMethodsTableFilterComposer,
          $$PaymentMethodsTableOrderingComposer,
          $$PaymentMethodsTableAnnotationComposer,
          $$PaymentMethodsTableCreateCompanionBuilder,
          $$PaymentMethodsTableUpdateCompanionBuilder,
          (
            PaymentMethod,
            BaseReferences<_$AppDatabase, $PaymentMethodsTable, PaymentMethod>,
          ),
          PaymentMethod,
          PrefetchHooks Function()
        > {
  $$PaymentMethodsTableTableManager(
    _$AppDatabase db,
    $PaymentMethodsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PaymentMethodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$PaymentMethodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PaymentMethodsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> qr_image = const Value.absent(),
                Value<String?> bank_name = const Value.absent(),
                Value<String?> account_number = const Value.absent(),
                Value<String?> account_name = const Value.absent(),
                Value<bool> is_active = const Value.absent(),
                Value<int> sort_order = const Value.absent(),
                Value<DateTime?> created_at = const Value.absent(),
                Value<DateTime?> updated_at = const Value.absent(),
              }) => PaymentMethodsCompanion(
                id: id,
                type: type,
                name: name,
                qr_image: qr_image,
                bank_name: bank_name,
                account_number: account_number,
                account_name: account_name,
                is_active: is_active,
                sort_order: sort_order,
                created_at: created_at,
                updated_at: updated_at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String type,
                required String name,
                Value<String?> qr_image = const Value.absent(),
                Value<String?> bank_name = const Value.absent(),
                Value<String?> account_number = const Value.absent(),
                Value<String?> account_name = const Value.absent(),
                Value<bool> is_active = const Value.absent(),
                Value<int> sort_order = const Value.absent(),
                Value<DateTime?> created_at = const Value.absent(),
                Value<DateTime?> updated_at = const Value.absent(),
              }) => PaymentMethodsCompanion.insert(
                id: id,
                type: type,
                name: name,
                qr_image: qr_image,
                bank_name: bank_name,
                account_number: account_number,
                account_name: account_name,
                is_active: is_active,
                sort_order: sort_order,
                created_at: created_at,
                updated_at: updated_at,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaymentMethodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentMethodsTable,
      PaymentMethod,
      $$PaymentMethodsTableFilterComposer,
      $$PaymentMethodsTableOrderingComposer,
      $$PaymentMethodsTableAnnotationComposer,
      $$PaymentMethodsTableCreateCompanionBuilder,
      $$PaymentMethodsTableUpdateCompanionBuilder,
      (
        PaymentMethod,
        BaseReferences<_$AppDatabase, $PaymentMethodsTable, PaymentMethod>,
      ),
      PaymentMethod,
      PrefetchHooks Function()
    >;
typedef $$PendingRequestTableCreateCompanionBuilder =
    PendingRequestCompanion Function({
      Value<int> id,
      required String url,
      required String body,
      required String category,
      required DateTime createdAt,
    });
typedef $$PendingRequestTableUpdateCompanionBuilder =
    PendingRequestCompanion Function({
      Value<int> id,
      Value<String> url,
      Value<String> body,
      Value<String> category,
      Value<DateTime> createdAt,
    });

class $$PendingRequestTableFilterComposer
    extends Composer<_$AppDatabase, $PendingRequestTable> {
  $$PendingRequestTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingRequestTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingRequestTable> {
  $$PendingRequestTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingRequestTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingRequestTable> {
  $$PendingRequestTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingRequestTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingRequestTable,
          PendingRequestData,
          $$PendingRequestTableFilterComposer,
          $$PendingRequestTableOrderingComposer,
          $$PendingRequestTableAnnotationComposer,
          $$PendingRequestTableCreateCompanionBuilder,
          $$PendingRequestTableUpdateCompanionBuilder,
          (
            PendingRequestData,
            BaseReferences<
              _$AppDatabase,
              $PendingRequestTable,
              PendingRequestData
            >,
          ),
          PendingRequestData,
          PrefetchHooks Function()
        > {
  $$PendingRequestTableTableManager(
    _$AppDatabase db,
    $PendingRequestTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$PendingRequestTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () =>
                  $$PendingRequestTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () => $$PendingRequestTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => PendingRequestCompanion(
                id: id,
                url: url,
                body: body,
                category: category,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String url,
                required String body,
                required String category,
                required DateTime createdAt,
              }) => PendingRequestCompanion.insert(
                id: id,
                url: url,
                body: body,
                category: category,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingRequestTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingRequestTable,
      PendingRequestData,
      $$PendingRequestTableFilterComposer,
      $$PendingRequestTableOrderingComposer,
      $$PendingRequestTableAnnotationComposer,
      $$PendingRequestTableCreateCompanionBuilder,
      $$PendingRequestTableUpdateCompanionBuilder,
      (
        PendingRequestData,
        BaseReferences<_$AppDatabase, $PendingRequestTable, PendingRequestData>,
      ),
      PendingRequestData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTransactionTableCreateCompanionBuilder =
    SettingsTransactionCompanion Function({
      Value<int> id,
      Value<int> lastQueueNumber,
      Value<DateTime?> lastQueueDate,
    });
typedef $$SettingsTransactionTableUpdateCompanionBuilder =
    SettingsTransactionCompanion Function({
      Value<int> id,
      Value<int> lastQueueNumber,
      Value<DateTime?> lastQueueDate,
    });

class $$SettingsTransactionTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTransactionTable> {
  $$SettingsTransactionTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastQueueNumber => $composableBuilder(
    column: $table.lastQueueNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastQueueDate => $composableBuilder(
    column: $table.lastQueueDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTransactionTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTransactionTable> {
  $$SettingsTransactionTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastQueueNumber => $composableBuilder(
    column: $table.lastQueueNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastQueueDate => $composableBuilder(
    column: $table.lastQueueDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTransactionTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTransactionTable> {
  $$SettingsTransactionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastQueueNumber => $composableBuilder(
    column: $table.lastQueueNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastQueueDate => $composableBuilder(
    column: $table.lastQueueDate,
    builder: (column) => column,
  );
}

class $$SettingsTransactionTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTransactionTable,
          SettingsTransactionData,
          $$SettingsTransactionTableFilterComposer,
          $$SettingsTransactionTableOrderingComposer,
          $$SettingsTransactionTableAnnotationComposer,
          $$SettingsTransactionTableCreateCompanionBuilder,
          $$SettingsTransactionTableUpdateCompanionBuilder,
          (
            SettingsTransactionData,
            BaseReferences<
              _$AppDatabase,
              $SettingsTransactionTable,
              SettingsTransactionData
            >,
          ),
          SettingsTransactionData,
          PrefetchHooks Function()
        > {
  $$SettingsTransactionTableTableManager(
    _$AppDatabase db,
    $SettingsTransactionTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$SettingsTransactionTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$SettingsTransactionTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$SettingsTransactionTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastQueueNumber = const Value.absent(),
                Value<DateTime?> lastQueueDate = const Value.absent(),
              }) => SettingsTransactionCompanion(
                id: id,
                lastQueueNumber: lastQueueNumber,
                lastQueueDate: lastQueueDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lastQueueNumber = const Value.absent(),
                Value<DateTime?> lastQueueDate = const Value.absent(),
              }) => SettingsTransactionCompanion.insert(
                id: id,
                lastQueueNumber: lastQueueNumber,
                lastQueueDate: lastQueueDate,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTransactionTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTransactionTable,
      SettingsTransactionData,
      $$SettingsTransactionTableFilterComposer,
      $$SettingsTransactionTableOrderingComposer,
      $$SettingsTransactionTableAnnotationComposer,
      $$SettingsTransactionTableCreateCompanionBuilder,
      $$SettingsTransactionTableUpdateCompanionBuilder,
      (
        SettingsTransactionData,
        BaseReferences<
          _$AppDatabase,
          $SettingsTransactionTable,
          SettingsTransactionData
        >,
      ),
      SettingsTransactionData,
      PrefetchHooks Function()
    >;
typedef $$OutletsLocalTableCreateCompanionBuilder =
    OutletsLocalCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> outletCode,
      Value<String> locationType,
      Value<String?> image,
      Value<Uint8List?> logoBytes,
    });
typedef $$OutletsLocalTableUpdateCompanionBuilder =
    OutletsLocalCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> outletCode,
      Value<String> locationType,
      Value<String?> image,
      Value<Uint8List?> logoBytes,
    });

class $$OutletsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $OutletsLocalTable> {
  $$OutletsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outletCode => $composableBuilder(
    column: $table.outletCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get logoBytes => $composableBuilder(
    column: $table.logoBytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutletsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $OutletsLocalTable> {
  $$OutletsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outletCode => $composableBuilder(
    column: $table.outletCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get image => $composableBuilder(
    column: $table.image,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get logoBytes => $composableBuilder(
    column: $table.logoBytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutletsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutletsLocalTable> {
  $$OutletsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get outletCode => $composableBuilder(
    column: $table.outletCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationType => $composableBuilder(
    column: $table.locationType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get image =>
      $composableBuilder(column: $table.image, builder: (column) => column);

  GeneratedColumn<Uint8List> get logoBytes =>
      $composableBuilder(column: $table.logoBytes, builder: (column) => column);
}

class $$OutletsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutletsLocalTable,
          OutletsLocalData,
          $$OutletsLocalTableFilterComposer,
          $$OutletsLocalTableOrderingComposer,
          $$OutletsLocalTableAnnotationComposer,
          $$OutletsLocalTableCreateCompanionBuilder,
          $$OutletsLocalTableUpdateCompanionBuilder,
          (
            OutletsLocalData,
            BaseReferences<_$AppDatabase, $OutletsLocalTable, OutletsLocalData>,
          ),
          OutletsLocalData,
          PrefetchHooks Function()
        > {
  $$OutletsLocalTableTableManager(_$AppDatabase db, $OutletsLocalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$OutletsLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$OutletsLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$OutletsLocalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> outletCode = const Value.absent(),
                Value<String> locationType = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<Uint8List?> logoBytes = const Value.absent(),
              }) => OutletsLocalCompanion(
                id: id,
                name: name,
                outletCode: outletCode,
                locationType: locationType,
                image: image,
                logoBytes: logoBytes,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> outletCode = const Value.absent(),
                Value<String> locationType = const Value.absent(),
                Value<String?> image = const Value.absent(),
                Value<Uint8List?> logoBytes = const Value.absent(),
              }) => OutletsLocalCompanion.insert(
                id: id,
                name: name,
                outletCode: outletCode,
                locationType: locationType,
                image: image,
                logoBytes: logoBytes,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutletsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutletsLocalTable,
      OutletsLocalData,
      $$OutletsLocalTableFilterComposer,
      $$OutletsLocalTableOrderingComposer,
      $$OutletsLocalTableAnnotationComposer,
      $$OutletsLocalTableCreateCompanionBuilder,
      $$OutletsLocalTableUpdateCompanionBuilder,
      (
        OutletsLocalData,
        BaseReferences<_$AppDatabase, $OutletsLocalTable, OutletsLocalData>,
      ),
      OutletsLocalData,
      PrefetchHooks Function()
    >;
typedef $$CashierSessionLocalTableCreateCompanionBuilder =
    CashierSessionLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      Value<String?> localId,
      required int userId,
      required int outletId,
      required DateTime shiftStartTime,
      Value<DateTime?> shiftEndTime,
      required double startingCashAmount,
      Value<double?> endingCashAmount,
      Value<double> totalSalesCash,
      Value<double> totalRefundCash,
      Value<double> totalSalesEWallet,
      Value<double> totalRefundEWallet,
      Value<double> totalSalesBankTransfer,
      Value<double> totalRefundBankTransfer,
      Value<double> totalSalesQris,
      Value<double> totalRefundQris,
      Value<double> totalCashIn,
      Value<double> totalCashOut,
      Value<String?> notes,
      Value<double?> cashDifference,
      Value<String?> deviceName,
      Value<String> status,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<bool> isSynced,
    });
typedef $$CashierSessionLocalTableUpdateCompanionBuilder =
    CashierSessionLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      Value<String?> localId,
      Value<int> userId,
      Value<int> outletId,
      Value<DateTime> shiftStartTime,
      Value<DateTime?> shiftEndTime,
      Value<double> startingCashAmount,
      Value<double?> endingCashAmount,
      Value<double> totalSalesCash,
      Value<double> totalRefundCash,
      Value<double> totalSalesEWallet,
      Value<double> totalRefundEWallet,
      Value<double> totalSalesBankTransfer,
      Value<double> totalRefundBankTransfer,
      Value<double> totalSalesQris,
      Value<double> totalRefundQris,
      Value<double> totalCashIn,
      Value<double> totalCashOut,
      Value<String?> notes,
      Value<double?> cashDifference,
      Value<String?> deviceName,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> isSynced,
    });

class $$CashierSessionLocalTableFilterComposer
    extends Composer<_$AppDatabase, $CashierSessionLocalTable> {
  $$CashierSessionLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get shiftStartTime => $composableBuilder(
    column: $table.shiftStartTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get shiftEndTime => $composableBuilder(
    column: $table.shiftEndTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get startingCashAmount => $composableBuilder(
    column: $table.startingCashAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get endingCashAmount => $composableBuilder(
    column: $table.endingCashAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalSalesCash => $composableBuilder(
    column: $table.totalSalesCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRefundCash => $composableBuilder(
    column: $table.totalRefundCash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalSalesEWallet => $composableBuilder(
    column: $table.totalSalesEWallet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRefundEWallet => $composableBuilder(
    column: $table.totalRefundEWallet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalSalesBankTransfer => $composableBuilder(
    column: $table.totalSalesBankTransfer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRefundBankTransfer => $composableBuilder(
    column: $table.totalRefundBankTransfer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalSalesQris => $composableBuilder(
    column: $table.totalSalesQris,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRefundQris => $composableBuilder(
    column: $table.totalRefundQris,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCashIn => $composableBuilder(
    column: $table.totalCashIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCashOut => $composableBuilder(
    column: $table.totalCashOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cashDifference => $composableBuilder(
    column: $table.cashDifference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashierSessionLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $CashierSessionLocalTable> {
  $$CashierSessionLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get shiftStartTime => $composableBuilder(
    column: $table.shiftStartTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get shiftEndTime => $composableBuilder(
    column: $table.shiftEndTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get startingCashAmount => $composableBuilder(
    column: $table.startingCashAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get endingCashAmount => $composableBuilder(
    column: $table.endingCashAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalSalesCash => $composableBuilder(
    column: $table.totalSalesCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRefundCash => $composableBuilder(
    column: $table.totalRefundCash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalSalesEWallet => $composableBuilder(
    column: $table.totalSalesEWallet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRefundEWallet => $composableBuilder(
    column: $table.totalRefundEWallet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalSalesBankTransfer => $composableBuilder(
    column: $table.totalSalesBankTransfer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRefundBankTransfer => $composableBuilder(
    column: $table.totalRefundBankTransfer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalSalesQris => $composableBuilder(
    column: $table.totalSalesQris,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRefundQris => $composableBuilder(
    column: $table.totalRefundQris,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCashIn => $composableBuilder(
    column: $table.totalCashIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCashOut => $composableBuilder(
    column: $table.totalCashOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cashDifference => $composableBuilder(
    column: $table.cashDifference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashierSessionLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashierSessionLocalTable> {
  $$CashierSessionLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<DateTime> get shiftStartTime => $composableBuilder(
    column: $table.shiftStartTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get shiftEndTime => $composableBuilder(
    column: $table.shiftEndTime,
    builder: (column) => column,
  );

  GeneratedColumn<double> get startingCashAmount => $composableBuilder(
    column: $table.startingCashAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get endingCashAmount => $composableBuilder(
    column: $table.endingCashAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalSalesCash => $composableBuilder(
    column: $table.totalSalesCash,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalRefundCash => $composableBuilder(
    column: $table.totalRefundCash,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalSalesEWallet => $composableBuilder(
    column: $table.totalSalesEWallet,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalRefundEWallet => $composableBuilder(
    column: $table.totalRefundEWallet,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalSalesBankTransfer => $composableBuilder(
    column: $table.totalSalesBankTransfer,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalRefundBankTransfer => $composableBuilder(
    column: $table.totalRefundBankTransfer,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalSalesQris => $composableBuilder(
    column: $table.totalSalesQris,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalRefundQris => $composableBuilder(
    column: $table.totalRefundQris,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalCashIn => $composableBuilder(
    column: $table.totalCashIn,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalCashOut => $composableBuilder(
    column: $table.totalCashOut,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get cashDifference => $composableBuilder(
    column: $table.cashDifference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);
}

class $$CashierSessionLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashierSessionLocalTable,
          CashierSessionLocalData,
          $$CashierSessionLocalTableFilterComposer,
          $$CashierSessionLocalTableOrderingComposer,
          $$CashierSessionLocalTableAnnotationComposer,
          $$CashierSessionLocalTableCreateCompanionBuilder,
          $$CashierSessionLocalTableUpdateCompanionBuilder,
          (
            CashierSessionLocalData,
            BaseReferences<
              _$AppDatabase,
              $CashierSessionLocalTable,
              CashierSessionLocalData
            >,
          ),
          CashierSessionLocalData,
          PrefetchHooks Function()
        > {
  $$CashierSessionLocalTableTableManager(
    _$AppDatabase db,
    $CashierSessionLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CashierSessionLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$CashierSessionLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$CashierSessionLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String?> localId = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<DateTime> shiftStartTime = const Value.absent(),
                Value<DateTime?> shiftEndTime = const Value.absent(),
                Value<double> startingCashAmount = const Value.absent(),
                Value<double?> endingCashAmount = const Value.absent(),
                Value<double> totalSalesCash = const Value.absent(),
                Value<double> totalRefundCash = const Value.absent(),
                Value<double> totalSalesEWallet = const Value.absent(),
                Value<double> totalRefundEWallet = const Value.absent(),
                Value<double> totalSalesBankTransfer = const Value.absent(),
                Value<double> totalRefundBankTransfer = const Value.absent(),
                Value<double> totalSalesQris = const Value.absent(),
                Value<double> totalRefundQris = const Value.absent(),
                Value<double> totalCashIn = const Value.absent(),
                Value<double> totalCashOut = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> cashDifference = const Value.absent(),
                Value<String?> deviceName = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
              }) => CashierSessionLocalCompanion(
                id: id,
                serverId: serverId,
                localId: localId,
                userId: userId,
                outletId: outletId,
                shiftStartTime: shiftStartTime,
                shiftEndTime: shiftEndTime,
                startingCashAmount: startingCashAmount,
                endingCashAmount: endingCashAmount,
                totalSalesCash: totalSalesCash,
                totalRefundCash: totalRefundCash,
                totalSalesEWallet: totalSalesEWallet,
                totalRefundEWallet: totalRefundEWallet,
                totalSalesBankTransfer: totalSalesBankTransfer,
                totalRefundBankTransfer: totalRefundBankTransfer,
                totalSalesQris: totalSalesQris,
                totalRefundQris: totalRefundQris,
                totalCashIn: totalCashIn,
                totalCashOut: totalCashOut,
                notes: notes,
                cashDifference: cashDifference,
                deviceName: deviceName,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isSynced: isSynced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String?> localId = const Value.absent(),
                required int userId,
                required int outletId,
                required DateTime shiftStartTime,
                Value<DateTime?> shiftEndTime = const Value.absent(),
                required double startingCashAmount,
                Value<double?> endingCashAmount = const Value.absent(),
                Value<double> totalSalesCash = const Value.absent(),
                Value<double> totalRefundCash = const Value.absent(),
                Value<double> totalSalesEWallet = const Value.absent(),
                Value<double> totalRefundEWallet = const Value.absent(),
                Value<double> totalSalesBankTransfer = const Value.absent(),
                Value<double> totalRefundBankTransfer = const Value.absent(),
                Value<double> totalSalesQris = const Value.absent(),
                Value<double> totalRefundQris = const Value.absent(),
                Value<double> totalCashIn = const Value.absent(),
                Value<double> totalCashOut = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double?> cashDifference = const Value.absent(),
                Value<String?> deviceName = const Value.absent(),
                Value<String> status = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> isSynced = const Value.absent(),
              }) => CashierSessionLocalCompanion.insert(
                id: id,
                serverId: serverId,
                localId: localId,
                userId: userId,
                outletId: outletId,
                shiftStartTime: shiftStartTime,
                shiftEndTime: shiftEndTime,
                startingCashAmount: startingCashAmount,
                endingCashAmount: endingCashAmount,
                totalSalesCash: totalSalesCash,
                totalRefundCash: totalRefundCash,
                totalSalesEWallet: totalSalesEWallet,
                totalRefundEWallet: totalRefundEWallet,
                totalSalesBankTransfer: totalSalesBankTransfer,
                totalRefundBankTransfer: totalRefundBankTransfer,
                totalSalesQris: totalSalesQris,
                totalRefundQris: totalRefundQris,
                totalCashIn: totalCashIn,
                totalCashOut: totalCashOut,
                notes: notes,
                cashDifference: cashDifference,
                deviceName: deviceName,
                status: status,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isSynced: isSynced,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashierSessionLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashierSessionLocalTable,
      CashierSessionLocalData,
      $$CashierSessionLocalTableFilterComposer,
      $$CashierSessionLocalTableOrderingComposer,
      $$CashierSessionLocalTableAnnotationComposer,
      $$CashierSessionLocalTableCreateCompanionBuilder,
      $$CashierSessionLocalTableUpdateCompanionBuilder,
      (
        CashierSessionLocalData,
        BaseReferences<
          _$AppDatabase,
          $CashierSessionLocalTable,
          CashierSessionLocalData
        >,
      ),
      CashierSessionLocalData,
      PrefetchHooks Function()
    >;
typedef $$CashMovementsLocalTableCreateCompanionBuilder =
    CashMovementsLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      required String localId,
      Value<int?> cashierSessionId,
      Value<String?> cashierSessionLocalId,
      required int outletId,
      required int userId,
      Value<String> category,
      required String type,
      required double amount,
      required String description,
      Value<String?> receiptImage,
      Value<String?> localImagePath,
      Value<bool> isSynced,
      required DateTime createdAt,
    });
typedef $$CashMovementsLocalTableUpdateCompanionBuilder =
    CashMovementsLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      Value<String> localId,
      Value<int?> cashierSessionId,
      Value<String?> cashierSessionLocalId,
      Value<int> outletId,
      Value<int> userId,
      Value<String> category,
      Value<String> type,
      Value<double> amount,
      Value<String> description,
      Value<String?> receiptImage,
      Value<String?> localImagePath,
      Value<bool> isSynced,
      Value<DateTime> createdAt,
    });

class $$CashMovementsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $CashMovementsLocalTable> {
  $$CashMovementsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiptImage => $composableBuilder(
    column: $table.receiptImage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CashMovementsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $CashMovementsLocalTable> {
  $$CashMovementsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiptImage => $composableBuilder(
    column: $table.receiptImage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CashMovementsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $CashMovementsLocalTable> {
  $$CashMovementsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get receiptImage => $composableBuilder(
    column: $table.receiptImage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localImagePath => $composableBuilder(
    column: $table.localImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CashMovementsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CashMovementsLocalTable,
          CashMovementsLocalData,
          $$CashMovementsLocalTableFilterComposer,
          $$CashMovementsLocalTableOrderingComposer,
          $$CashMovementsLocalTableAnnotationComposer,
          $$CashMovementsLocalTableCreateCompanionBuilder,
          $$CashMovementsLocalTableUpdateCompanionBuilder,
          (
            CashMovementsLocalData,
            BaseReferences<
              _$AppDatabase,
              $CashMovementsLocalTable,
              CashMovementsLocalData
            >,
          ),
          CashMovementsLocalData,
          PrefetchHooks Function()
        > {
  $$CashMovementsLocalTableTableManager(
    _$AppDatabase db,
    $CashMovementsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$CashMovementsLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$CashMovementsLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$CashMovementsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> localId = const Value.absent(),
                Value<int?> cashierSessionId = const Value.absent(),
                Value<String?> cashierSessionLocalId = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> receiptImage = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CashMovementsLocalCompanion(
                id: id,
                serverId: serverId,
                localId: localId,
                cashierSessionId: cashierSessionId,
                cashierSessionLocalId: cashierSessionLocalId,
                outletId: outletId,
                userId: userId,
                category: category,
                type: type,
                amount: amount,
                description: description,
                receiptImage: receiptImage,
                localImagePath: localImagePath,
                isSynced: isSynced,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required String localId,
                Value<int?> cashierSessionId = const Value.absent(),
                Value<String?> cashierSessionLocalId = const Value.absent(),
                required int outletId,
                required int userId,
                Value<String> category = const Value.absent(),
                required String type,
                required double amount,
                required String description,
                Value<String?> receiptImage = const Value.absent(),
                Value<String?> localImagePath = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                required DateTime createdAt,
              }) => CashMovementsLocalCompanion.insert(
                id: id,
                serverId: serverId,
                localId: localId,
                cashierSessionId: cashierSessionId,
                cashierSessionLocalId: cashierSessionLocalId,
                outletId: outletId,
                userId: userId,
                category: category,
                type: type,
                amount: amount,
                description: description,
                receiptImage: receiptImage,
                localImagePath: localImagePath,
                isSynced: isSynced,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CashMovementsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CashMovementsLocalTable,
      CashMovementsLocalData,
      $$CashMovementsLocalTableFilterComposer,
      $$CashMovementsLocalTableOrderingComposer,
      $$CashMovementsLocalTableAnnotationComposer,
      $$CashMovementsLocalTableCreateCompanionBuilder,
      $$CashMovementsLocalTableUpdateCompanionBuilder,
      (
        CashMovementsLocalData,
        BaseReferences<
          _$AppDatabase,
          $CashMovementsLocalTable,
          CashMovementsLocalData
        >,
      ),
      CashMovementsLocalData,
      PrefetchHooks Function()
    >;
typedef $$TransactionsLocalTableCreateCompanionBuilder =
    TransactionsLocalCompanion Function({
      Value<int> id,
      required String transactionCode,
      Value<int?> userId,
      required int outletId,
      required int cashierSessionId,
      Value<String?> cashierSessionLocalId,
      Value<String?> customerName,
      Value<String?> tableNumber,
      Value<int?> openedByUserId,
      Value<DateTime?> openedAt,
      required String orderType,
      Value<double> subtotal,
      Value<double> discount,
      Value<double> taxAmount,
      Value<double> serviceChargeAmount,
      required double totalAmount,
      Value<double> totalCost,
      Value<double> grossProfit,
      required String paymentMethod,
      Value<String?> bank,
      Value<String?> ewalletType,
      required double amountPaid,
      Value<double> changeAmount,
      Value<String> status,
      Value<String?> notes,
      required String itemsJson,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$TransactionsLocalTableUpdateCompanionBuilder =
    TransactionsLocalCompanion Function({
      Value<int> id,
      Value<String> transactionCode,
      Value<int?> userId,
      Value<int> outletId,
      Value<int> cashierSessionId,
      Value<String?> cashierSessionLocalId,
      Value<String?> customerName,
      Value<String?> tableNumber,
      Value<int?> openedByUserId,
      Value<DateTime?> openedAt,
      Value<String> orderType,
      Value<double> subtotal,
      Value<double> discount,
      Value<double> taxAmount,
      Value<double> serviceChargeAmount,
      Value<double> totalAmount,
      Value<double> totalCost,
      Value<double> grossProfit,
      Value<String> paymentMethod,
      Value<String?> bank,
      Value<String?> ewalletType,
      Value<double> amountPaid,
      Value<double> changeAmount,
      Value<String> status,
      Value<String?> notes,
      Value<String> itemsJson,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$TransactionsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsLocalTable> {
  $$TransactionsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openedByUserId => $composableBuilder(
    column: $table.openedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceChargeAmount => $composableBuilder(
    column: $table.serviceChargeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grossProfit => $composableBuilder(
    column: $table.grossProfit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ewalletType => $composableBuilder(
    column: $table.ewalletType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amountPaid => $composableBuilder(
    column: $table.amountPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemsJson => $composableBuilder(
    column: $table.itemsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsLocalTable> {
  $$TransactionsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openedByUserId => $composableBuilder(
    column: $table.openedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderType => $composableBuilder(
    column: $table.orderType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceChargeAmount => $composableBuilder(
    column: $table.serviceChargeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalCost => $composableBuilder(
    column: $table.totalCost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grossProfit => $composableBuilder(
    column: $table.grossProfit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ewalletType => $composableBuilder(
    column: $table.ewalletType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amountPaid => $composableBuilder(
    column: $table.amountPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemsJson => $composableBuilder(
    column: $table.itemsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsLocalTable> {
  $$TransactionsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tableNumber => $composableBuilder(
    column: $table.tableNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openedByUserId => $composableBuilder(
    column: $table.openedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<String> get orderType =>
      $composableBuilder(column: $table.orderType, builder: (column) => column);

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<double> get serviceChargeAmount => $composableBuilder(
    column: $table.serviceChargeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalCost =>
      $composableBuilder(column: $table.totalCost, builder: (column) => column);

  GeneratedColumn<double> get grossProfit => $composableBuilder(
    column: $table.grossProfit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentMethod => $composableBuilder(
    column: $table.paymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get ewalletType => $composableBuilder(
    column: $table.ewalletType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amountPaid => $composableBuilder(
    column: $table.amountPaid,
    builder: (column) => column,
  );

  GeneratedColumn<double> get changeAmount => $composableBuilder(
    column: $table.changeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$TransactionsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsLocalTable,
          TransactionsLocalData,
          $$TransactionsLocalTableFilterComposer,
          $$TransactionsLocalTableOrderingComposer,
          $$TransactionsLocalTableAnnotationComposer,
          $$TransactionsLocalTableCreateCompanionBuilder,
          $$TransactionsLocalTableUpdateCompanionBuilder,
          (
            TransactionsLocalData,
            BaseReferences<
              _$AppDatabase,
              $TransactionsLocalTable,
              TransactionsLocalData
            >,
          ),
          TransactionsLocalData,
          PrefetchHooks Function()
        > {
  $$TransactionsLocalTableTableManager(
    _$AppDatabase db,
    $TransactionsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$TransactionsLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$TransactionsLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$TransactionsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> transactionCode = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<int> cashierSessionId = const Value.absent(),
                Value<String?> cashierSessionLocalId = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<String?> tableNumber = const Value.absent(),
                Value<int?> openedByUserId = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<String> orderType = const Value.absent(),
                Value<double> subtotal = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> taxAmount = const Value.absent(),
                Value<double> serviceChargeAmount = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<double> totalCost = const Value.absent(),
                Value<double> grossProfit = const Value.absent(),
                Value<String> paymentMethod = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<String?> ewalletType = const Value.absent(),
                Value<double> amountPaid = const Value.absent(),
                Value<double> changeAmount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> itemsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TransactionsLocalCompanion(
                id: id,
                transactionCode: transactionCode,
                userId: userId,
                outletId: outletId,
                cashierSessionId: cashierSessionId,
                cashierSessionLocalId: cashierSessionLocalId,
                customerName: customerName,
                tableNumber: tableNumber,
                openedByUserId: openedByUserId,
                openedAt: openedAt,
                orderType: orderType,
                subtotal: subtotal,
                discount: discount,
                taxAmount: taxAmount,
                serviceChargeAmount: serviceChargeAmount,
                totalAmount: totalAmount,
                totalCost: totalCost,
                grossProfit: grossProfit,
                paymentMethod: paymentMethod,
                bank: bank,
                ewalletType: ewalletType,
                amountPaid: amountPaid,
                changeAmount: changeAmount,
                status: status,
                notes: notes,
                itemsJson: itemsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String transactionCode,
                Value<int?> userId = const Value.absent(),
                required int outletId,
                required int cashierSessionId,
                Value<String?> cashierSessionLocalId = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<String?> tableNumber = const Value.absent(),
                Value<int?> openedByUserId = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                required String orderType,
                Value<double> subtotal = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> taxAmount = const Value.absent(),
                Value<double> serviceChargeAmount = const Value.absent(),
                required double totalAmount,
                Value<double> totalCost = const Value.absent(),
                Value<double> grossProfit = const Value.absent(),
                required String paymentMethod,
                Value<String?> bank = const Value.absent(),
                Value<String?> ewalletType = const Value.absent(),
                required double amountPaid,
                Value<double> changeAmount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String itemsJson,
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => TransactionsLocalCompanion.insert(
                id: id,
                transactionCode: transactionCode,
                userId: userId,
                outletId: outletId,
                cashierSessionId: cashierSessionId,
                cashierSessionLocalId: cashierSessionLocalId,
                customerName: customerName,
                tableNumber: tableNumber,
                openedByUserId: openedByUserId,
                openedAt: openedAt,
                orderType: orderType,
                subtotal: subtotal,
                discount: discount,
                taxAmount: taxAmount,
                serviceChargeAmount: serviceChargeAmount,
                totalAmount: totalAmount,
                totalCost: totalCost,
                grossProfit: grossProfit,
                paymentMethod: paymentMethod,
                bank: bank,
                ewalletType: ewalletType,
                amountPaid: amountPaid,
                changeAmount: changeAmount,
                status: status,
                notes: notes,
                itemsJson: itemsJson,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsLocalTable,
      TransactionsLocalData,
      $$TransactionsLocalTableFilterComposer,
      $$TransactionsLocalTableOrderingComposer,
      $$TransactionsLocalTableAnnotationComposer,
      $$TransactionsLocalTableCreateCompanionBuilder,
      $$TransactionsLocalTableUpdateCompanionBuilder,
      (
        TransactionsLocalData,
        BaseReferences<
          _$AppDatabase,
          $TransactionsLocalTable,
          TransactionsLocalData
        >,
      ),
      TransactionsLocalData,
      PrefetchHooks Function()
    >;
typedef $$RefundsLocalTableCreateCompanionBuilder =
    RefundsLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      required String refundCode,
      required String transactionCode,
      Value<int?> transactionId,
      required int outletId,
      Value<int?> cashierSessionId,
      Value<String?> cashierSessionLocalId,
      Value<int?> requestedByUserId,
      Value<int?> approvedByUserId,
      required String refundType,
      Value<double> subtotalRefund,
      Value<double> taxRefund,
      Value<double> serviceChargeRefund,
      Value<double> totalRefundAmount,
      required String originalPaymentMethod,
      Value<String> refundPaymentMethod,
      Value<bool> restockInventory,
      Value<String?> reason,
      Value<String> status,
      Value<String?> rejectionReason,
      Value<DateTime?> approvedAt,
      Value<DateTime?> completedAt,
      Value<bool> isSynced,
      Value<DateTime?> syncedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$RefundsLocalTableUpdateCompanionBuilder =
    RefundsLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      Value<String> refundCode,
      Value<String> transactionCode,
      Value<int?> transactionId,
      Value<int> outletId,
      Value<int?> cashierSessionId,
      Value<String?> cashierSessionLocalId,
      Value<int?> requestedByUserId,
      Value<int?> approvedByUserId,
      Value<String> refundType,
      Value<double> subtotalRefund,
      Value<double> taxRefund,
      Value<double> serviceChargeRefund,
      Value<double> totalRefundAmount,
      Value<String> originalPaymentMethod,
      Value<String> refundPaymentMethod,
      Value<bool> restockInventory,
      Value<String?> reason,
      Value<String> status,
      Value<String?> rejectionReason,
      Value<DateTime?> approvedAt,
      Value<DateTime?> completedAt,
      Value<bool> isSynced,
      Value<DateTime?> syncedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$RefundsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $RefundsLocalTable> {
  $$RefundsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refundCode => $composableBuilder(
    column: $table.refundCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get requestedByUserId => $composableBuilder(
    column: $table.requestedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get approvedByUserId => $composableBuilder(
    column: $table.approvedByUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refundType => $composableBuilder(
    column: $table.refundType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotalRefund => $composableBuilder(
    column: $table.subtotalRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxRefund => $composableBuilder(
    column: $table.taxRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceChargeRefund => $composableBuilder(
    column: $table.serviceChargeRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRefundAmount => $composableBuilder(
    column: $table.totalRefundAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalPaymentMethod => $composableBuilder(
    column: $table.originalPaymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refundPaymentMethod => $composableBuilder(
    column: $table.refundPaymentMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restockInventory => $composableBuilder(
    column: $table.restockInventory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rejectionReason => $composableBuilder(
    column: $table.rejectionReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RefundsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $RefundsLocalTable> {
  $$RefundsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refundCode => $composableBuilder(
    column: $table.refundCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get requestedByUserId => $composableBuilder(
    column: $table.requestedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get approvedByUserId => $composableBuilder(
    column: $table.approvedByUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refundType => $composableBuilder(
    column: $table.refundType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotalRefund => $composableBuilder(
    column: $table.subtotalRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxRefund => $composableBuilder(
    column: $table.taxRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceChargeRefund => $composableBuilder(
    column: $table.serviceChargeRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRefundAmount => $composableBuilder(
    column: $table.totalRefundAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalPaymentMethod => $composableBuilder(
    column: $table.originalPaymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refundPaymentMethod => $composableBuilder(
    column: $table.refundPaymentMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restockInventory => $composableBuilder(
    column: $table.restockInventory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rejectionReason => $composableBuilder(
    column: $table.rejectionReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSynced => $composableBuilder(
    column: $table.isSynced,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RefundsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $RefundsLocalTable> {
  $$RefundsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<String> get refundCode => $composableBuilder(
    column: $table.refundCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transactionId => $composableBuilder(
    column: $table.transactionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<int> get cashierSessionId => $composableBuilder(
    column: $table.cashierSessionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cashierSessionLocalId => $composableBuilder(
    column: $table.cashierSessionLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get requestedByUserId => $composableBuilder(
    column: $table.requestedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get approvedByUserId => $composableBuilder(
    column: $table.approvedByUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refundType => $composableBuilder(
    column: $table.refundType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get subtotalRefund => $composableBuilder(
    column: $table.subtotalRefund,
    builder: (column) => column,
  );

  GeneratedColumn<double> get taxRefund =>
      $composableBuilder(column: $table.taxRefund, builder: (column) => column);

  GeneratedColumn<double> get serviceChargeRefund => $composableBuilder(
    column: $table.serviceChargeRefund,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalRefundAmount => $composableBuilder(
    column: $table.totalRefundAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalPaymentMethod => $composableBuilder(
    column: $table.originalPaymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refundPaymentMethod => $composableBuilder(
    column: $table.refundPaymentMethod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get restockInventory => $composableBuilder(
    column: $table.restockInventory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get rejectionReason => $composableBuilder(
    column: $table.rejectionReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get approvedAt => $composableBuilder(
    column: $table.approvedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isSynced =>
      $composableBuilder(column: $table.isSynced, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RefundsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RefundsLocalTable,
          RefundsLocalData,
          $$RefundsLocalTableFilterComposer,
          $$RefundsLocalTableOrderingComposer,
          $$RefundsLocalTableAnnotationComposer,
          $$RefundsLocalTableCreateCompanionBuilder,
          $$RefundsLocalTableUpdateCompanionBuilder,
          (
            RefundsLocalData,
            BaseReferences<_$AppDatabase, $RefundsLocalTable, RefundsLocalData>,
          ),
          RefundsLocalData,
          PrefetchHooks Function()
        > {
  $$RefundsLocalTableTableManager(_$AppDatabase db, $RefundsLocalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$RefundsLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RefundsLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer:
              () =>
                  $$RefundsLocalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<String> refundCode = const Value.absent(),
                Value<String> transactionCode = const Value.absent(),
                Value<int?> transactionId = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<int?> cashierSessionId = const Value.absent(),
                Value<String?> cashierSessionLocalId = const Value.absent(),
                Value<int?> requestedByUserId = const Value.absent(),
                Value<int?> approvedByUserId = const Value.absent(),
                Value<String> refundType = const Value.absent(),
                Value<double> subtotalRefund = const Value.absent(),
                Value<double> taxRefund = const Value.absent(),
                Value<double> serviceChargeRefund = const Value.absent(),
                Value<double> totalRefundAmount = const Value.absent(),
                Value<String> originalPaymentMethod = const Value.absent(),
                Value<String> refundPaymentMethod = const Value.absent(),
                Value<bool> restockInventory = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> rejectionReason = const Value.absent(),
                Value<DateTime?> approvedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RefundsLocalCompanion(
                id: id,
                serverId: serverId,
                refundCode: refundCode,
                transactionCode: transactionCode,
                transactionId: transactionId,
                outletId: outletId,
                cashierSessionId: cashierSessionId,
                cashierSessionLocalId: cashierSessionLocalId,
                requestedByUserId: requestedByUserId,
                approvedByUserId: approvedByUserId,
                refundType: refundType,
                subtotalRefund: subtotalRefund,
                taxRefund: taxRefund,
                serviceChargeRefund: serviceChargeRefund,
                totalRefundAmount: totalRefundAmount,
                originalPaymentMethod: originalPaymentMethod,
                refundPaymentMethod: refundPaymentMethod,
                restockInventory: restockInventory,
                reason: reason,
                status: status,
                rejectionReason: rejectionReason,
                approvedAt: approvedAt,
                completedAt: completedAt,
                isSynced: isSynced,
                syncedAt: syncedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required String refundCode,
                required String transactionCode,
                Value<int?> transactionId = const Value.absent(),
                required int outletId,
                Value<int?> cashierSessionId = const Value.absent(),
                Value<String?> cashierSessionLocalId = const Value.absent(),
                Value<int?> requestedByUserId = const Value.absent(),
                Value<int?> approvedByUserId = const Value.absent(),
                required String refundType,
                Value<double> subtotalRefund = const Value.absent(),
                Value<double> taxRefund = const Value.absent(),
                Value<double> serviceChargeRefund = const Value.absent(),
                Value<double> totalRefundAmount = const Value.absent(),
                required String originalPaymentMethod,
                Value<String> refundPaymentMethod = const Value.absent(),
                Value<bool> restockInventory = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> rejectionReason = const Value.absent(),
                Value<DateTime?> approvedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<bool> isSynced = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => RefundsLocalCompanion.insert(
                id: id,
                serverId: serverId,
                refundCode: refundCode,
                transactionCode: transactionCode,
                transactionId: transactionId,
                outletId: outletId,
                cashierSessionId: cashierSessionId,
                cashierSessionLocalId: cashierSessionLocalId,
                requestedByUserId: requestedByUserId,
                approvedByUserId: approvedByUserId,
                refundType: refundType,
                subtotalRefund: subtotalRefund,
                taxRefund: taxRefund,
                serviceChargeRefund: serviceChargeRefund,
                totalRefundAmount: totalRefundAmount,
                originalPaymentMethod: originalPaymentMethod,
                refundPaymentMethod: refundPaymentMethod,
                restockInventory: restockInventory,
                reason: reason,
                status: status,
                rejectionReason: rejectionReason,
                approvedAt: approvedAt,
                completedAt: completedAt,
                isSynced: isSynced,
                syncedAt: syncedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RefundsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RefundsLocalTable,
      RefundsLocalData,
      $$RefundsLocalTableFilterComposer,
      $$RefundsLocalTableOrderingComposer,
      $$RefundsLocalTableAnnotationComposer,
      $$RefundsLocalTableCreateCompanionBuilder,
      $$RefundsLocalTableUpdateCompanionBuilder,
      (
        RefundsLocalData,
        BaseReferences<_$AppDatabase, $RefundsLocalTable, RefundsLocalData>,
      ),
      RefundsLocalData,
      PrefetchHooks Function()
    >;
typedef $$RefundItemsLocalTableCreateCompanionBuilder =
    RefundItemsLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      required int refundLocalId,
      Value<int?> refundId,
      required String transactionCode,
      Value<int?> transactionItemId,
      Value<int?> productId,
      Value<int?> productVariantId,
      required String productName,
      Value<String?> variantName,
      required double refundQuantity,
      required double originalQuantity,
      required double pricePerUnit,
      required double costPricePerUnit,
      required double subtotal,
      Value<String?> batchReturned,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$RefundItemsLocalTableUpdateCompanionBuilder =
    RefundItemsLocalCompanion Function({
      Value<int> id,
      Value<int?> serverId,
      Value<int> refundLocalId,
      Value<int?> refundId,
      Value<String> transactionCode,
      Value<int?> transactionItemId,
      Value<int?> productId,
      Value<int?> productVariantId,
      Value<String> productName,
      Value<String?> variantName,
      Value<double> refundQuantity,
      Value<double> originalQuantity,
      Value<double> pricePerUnit,
      Value<double> costPricePerUnit,
      Value<double> subtotal,
      Value<String?> batchReturned,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

class $$RefundItemsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $RefundItemsLocalTable> {
  $$RefundItemsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refundLocalId => $composableBuilder(
    column: $table.refundLocalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get refundId => $composableBuilder(
    column: $table.refundId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get transactionItemId => $composableBuilder(
    column: $table.transactionItemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get refundQuantity => $composableBuilder(
    column: $table.refundQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get originalQuantity => $composableBuilder(
    column: $table.originalQuantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pricePerUnit => $composableBuilder(
    column: $table.pricePerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costPricePerUnit => $composableBuilder(
    column: $table.costPricePerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get batchReturned => $composableBuilder(
    column: $table.batchReturned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RefundItemsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $RefundItemsLocalTable> {
  $$RefundItemsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverId => $composableBuilder(
    column: $table.serverId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refundLocalId => $composableBuilder(
    column: $table.refundLocalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get refundId => $composableBuilder(
    column: $table.refundId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get transactionItemId => $composableBuilder(
    column: $table.transactionItemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get refundQuantity => $composableBuilder(
    column: $table.refundQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get originalQuantity => $composableBuilder(
    column: $table.originalQuantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pricePerUnit => $composableBuilder(
    column: $table.pricePerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costPricePerUnit => $composableBuilder(
    column: $table.costPricePerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get batchReturned => $composableBuilder(
    column: $table.batchReturned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RefundItemsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $RefundItemsLocalTable> {
  $$RefundItemsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get serverId =>
      $composableBuilder(column: $table.serverId, builder: (column) => column);

  GeneratedColumn<int> get refundLocalId => $composableBuilder(
    column: $table.refundLocalId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get refundId =>
      $composableBuilder(column: $table.refundId, builder: (column) => column);

  GeneratedColumn<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get transactionItemId => $composableBuilder(
    column: $table.transactionItemId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get refundQuantity => $composableBuilder(
    column: $table.refundQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get originalQuantity => $composableBuilder(
    column: $table.originalQuantity,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pricePerUnit => $composableBuilder(
    column: $table.pricePerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get costPricePerUnit => $composableBuilder(
    column: $table.costPricePerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<String> get batchReturned => $composableBuilder(
    column: $table.batchReturned,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RefundItemsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RefundItemsLocalTable,
          RefundItemsLocalData,
          $$RefundItemsLocalTableFilterComposer,
          $$RefundItemsLocalTableOrderingComposer,
          $$RefundItemsLocalTableAnnotationComposer,
          $$RefundItemsLocalTableCreateCompanionBuilder,
          $$RefundItemsLocalTableUpdateCompanionBuilder,
          (
            RefundItemsLocalData,
            BaseReferences<
              _$AppDatabase,
              $RefundItemsLocalTable,
              RefundItemsLocalData
            >,
          ),
          RefundItemsLocalData,
          PrefetchHooks Function()
        > {
  $$RefundItemsLocalTableTableManager(
    _$AppDatabase db,
    $RefundItemsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () =>
                  $$RefundItemsLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer:
              () => $$RefundItemsLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$RefundItemsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                Value<int> refundLocalId = const Value.absent(),
                Value<int?> refundId = const Value.absent(),
                Value<String> transactionCode = const Value.absent(),
                Value<int?> transactionItemId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String?> variantName = const Value.absent(),
                Value<double> refundQuantity = const Value.absent(),
                Value<double> originalQuantity = const Value.absent(),
                Value<double> pricePerUnit = const Value.absent(),
                Value<double> costPricePerUnit = const Value.absent(),
                Value<double> subtotal = const Value.absent(),
                Value<String?> batchReturned = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => RefundItemsLocalCompanion(
                id: id,
                serverId: serverId,
                refundLocalId: refundLocalId,
                refundId: refundId,
                transactionCode: transactionCode,
                transactionItemId: transactionItemId,
                productId: productId,
                productVariantId: productVariantId,
                productName: productName,
                variantName: variantName,
                refundQuantity: refundQuantity,
                originalQuantity: originalQuantity,
                pricePerUnit: pricePerUnit,
                costPricePerUnit: costPricePerUnit,
                subtotal: subtotal,
                batchReturned: batchReturned,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> serverId = const Value.absent(),
                required int refundLocalId,
                Value<int?> refundId = const Value.absent(),
                required String transactionCode,
                Value<int?> transactionItemId = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                required String productName,
                Value<String?> variantName = const Value.absent(),
                required double refundQuantity,
                required double originalQuantity,
                required double pricePerUnit,
                required double costPricePerUnit,
                required double subtotal,
                Value<String?> batchReturned = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => RefundItemsLocalCompanion.insert(
                id: id,
                serverId: serverId,
                refundLocalId: refundLocalId,
                refundId: refundId,
                transactionCode: transactionCode,
                transactionItemId: transactionItemId,
                productId: productId,
                productVariantId: productVariantId,
                productName: productName,
                variantName: variantName,
                refundQuantity: refundQuantity,
                originalQuantity: originalQuantity,
                pricePerUnit: pricePerUnit,
                costPricePerUnit: costPricePerUnit,
                subtotal: subtotal,
                batchReturned: batchReturned,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RefundItemsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RefundItemsLocalTable,
      RefundItemsLocalData,
      $$RefundItemsLocalTableFilterComposer,
      $$RefundItemsLocalTableOrderingComposer,
      $$RefundItemsLocalTableAnnotationComposer,
      $$RefundItemsLocalTableCreateCompanionBuilder,
      $$RefundItemsLocalTableUpdateCompanionBuilder,
      (
        RefundItemsLocalData,
        BaseReferences<
          _$AppDatabase,
          $RefundItemsLocalTable,
          RefundItemsLocalData
        >,
      ),
      RefundItemsLocalData,
      PrefetchHooks Function()
    >;
typedef $$TransactionItemsLocalTableCreateCompanionBuilder =
    TransactionItemsLocalCompanion Function({
      Value<int> id,
      required String transactionCode,
      Value<int?> productId,
      Value<int?> productVariantId,
      required String productName,
      Value<String?> variantName,
      required double basePrice,
      required double sellingPrice,
      Value<double> costPrice,
      required double quantity,
      Value<double> taxAmount,
      Value<double> serviceChargeAmount,
      required double subtotal,
      Value<double?> totalAmount,
      required DateTime createdAt,
    });
typedef $$TransactionItemsLocalTableUpdateCompanionBuilder =
    TransactionItemsLocalCompanion Function({
      Value<int> id,
      Value<String> transactionCode,
      Value<int?> productId,
      Value<int?> productVariantId,
      Value<String> productName,
      Value<String?> variantName,
      Value<double> basePrice,
      Value<double> sellingPrice,
      Value<double> costPrice,
      Value<double> quantity,
      Value<double> taxAmount,
      Value<double> serviceChargeAmount,
      Value<double> subtotal,
      Value<double?> totalAmount,
      Value<DateTime> createdAt,
    });

class $$TransactionItemsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionItemsLocalTable> {
  $$TransactionItemsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get basePrice => $composableBuilder(
    column: $table.basePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceChargeAmount => $composableBuilder(
    column: $table.serviceChargeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TransactionItemsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionItemsLocalTable> {
  $$TransactionItemsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get basePrice => $composableBuilder(
    column: $table.basePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costPrice => $composableBuilder(
    column: $table.costPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxAmount => $composableBuilder(
    column: $table.taxAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceChargeAmount => $composableBuilder(
    column: $table.serviceChargeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get subtotal => $composableBuilder(
    column: $table.subtotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TransactionItemsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionItemsLocalTable> {
  $$TransactionItemsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transactionCode => $composableBuilder(
    column: $table.transactionCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get productVariantId => $composableBuilder(
    column: $table.productVariantId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variantName => $composableBuilder(
    column: $table.variantName,
    builder: (column) => column,
  );

  GeneratedColumn<double> get basePrice =>
      $composableBuilder(column: $table.basePrice, builder: (column) => column);

  GeneratedColumn<double> get sellingPrice => $composableBuilder(
    column: $table.sellingPrice,
    builder: (column) => column,
  );

  GeneratedColumn<double> get costPrice =>
      $composableBuilder(column: $table.costPrice, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get taxAmount =>
      $composableBuilder(column: $table.taxAmount, builder: (column) => column);

  GeneratedColumn<double> get serviceChargeAmount => $composableBuilder(
    column: $table.serviceChargeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get subtotal =>
      $composableBuilder(column: $table.subtotal, builder: (column) => column);

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TransactionItemsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionItemsLocalTable,
          TransactionItemsLocalData,
          $$TransactionItemsLocalTableFilterComposer,
          $$TransactionItemsLocalTableOrderingComposer,
          $$TransactionItemsLocalTableAnnotationComposer,
          $$TransactionItemsLocalTableCreateCompanionBuilder,
          $$TransactionItemsLocalTableUpdateCompanionBuilder,
          (
            TransactionItemsLocalData,
            BaseReferences<
              _$AppDatabase,
              $TransactionItemsLocalTable,
              TransactionItemsLocalData
            >,
          ),
          TransactionItemsLocalData,
          PrefetchHooks Function()
        > {
  $$TransactionItemsLocalTableTableManager(
    _$AppDatabase db,
    $TransactionItemsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$TransactionItemsLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$TransactionItemsLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$TransactionItemsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> transactionCode = const Value.absent(),
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String?> variantName = const Value.absent(),
                Value<double> basePrice = const Value.absent(),
                Value<double> sellingPrice = const Value.absent(),
                Value<double> costPrice = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double> taxAmount = const Value.absent(),
                Value<double> serviceChargeAmount = const Value.absent(),
                Value<double> subtotal = const Value.absent(),
                Value<double?> totalAmount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TransactionItemsLocalCompanion(
                id: id,
                transactionCode: transactionCode,
                productId: productId,
                productVariantId: productVariantId,
                productName: productName,
                variantName: variantName,
                basePrice: basePrice,
                sellingPrice: sellingPrice,
                costPrice: costPrice,
                quantity: quantity,
                taxAmount: taxAmount,
                serviceChargeAmount: serviceChargeAmount,
                subtotal: subtotal,
                totalAmount: totalAmount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String transactionCode,
                Value<int?> productId = const Value.absent(),
                Value<int?> productVariantId = const Value.absent(),
                required String productName,
                Value<String?> variantName = const Value.absent(),
                required double basePrice,
                required double sellingPrice,
                Value<double> costPrice = const Value.absent(),
                required double quantity,
                Value<double> taxAmount = const Value.absent(),
                Value<double> serviceChargeAmount = const Value.absent(),
                required double subtotal,
                Value<double?> totalAmount = const Value.absent(),
                required DateTime createdAt,
              }) => TransactionItemsLocalCompanion.insert(
                id: id,
                transactionCode: transactionCode,
                productId: productId,
                productVariantId: productVariantId,
                productName: productName,
                variantName: variantName,
                basePrice: basePrice,
                sellingPrice: sellingPrice,
                costPrice: costPrice,
                quantity: quantity,
                taxAmount: taxAmount,
                serviceChargeAmount: serviceChargeAmount,
                subtotal: subtotal,
                totalAmount: totalAmount,
                createdAt: createdAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TransactionItemsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionItemsLocalTable,
      TransactionItemsLocalData,
      $$TransactionItemsLocalTableFilterComposer,
      $$TransactionItemsLocalTableOrderingComposer,
      $$TransactionItemsLocalTableAnnotationComposer,
      $$TransactionItemsLocalTableCreateCompanionBuilder,
      $$TransactionItemsLocalTableUpdateCompanionBuilder,
      (
        TransactionItemsLocalData,
        BaseReferences<
          _$AppDatabase,
          $TransactionItemsLocalTable,
          TransactionItemsLocalData
        >,
      ),
      TransactionItemsLocalData,
      PrefetchHooks Function()
    >;
typedef $$OutletTaxSettingsLocalTableCreateCompanionBuilder =
    OutletTaxSettingsLocalCompanion Function({
      Value<int> id,
      required int outletId,
      Value<String> taxName,
      Value<double> taxPercentage,
      Value<String> taxType,
      Value<double> serviceChargePercentage,
      Value<bool> isActive,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });
typedef $$OutletTaxSettingsLocalTableUpdateCompanionBuilder =
    OutletTaxSettingsLocalCompanion Function({
      Value<int> id,
      Value<int> outletId,
      Value<String> taxName,
      Value<double> taxPercentage,
      Value<String> taxType,
      Value<double> serviceChargePercentage,
      Value<bool> isActive,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
    });

class $$OutletTaxSettingsLocalTableFilterComposer
    extends Composer<_$AppDatabase, $OutletTaxSettingsLocalTable> {
  $$OutletTaxSettingsLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxName => $composableBuilder(
    column: $table.taxName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get taxPercentage => $composableBuilder(
    column: $table.taxPercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxType => $composableBuilder(
    column: $table.taxType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceChargePercentage => $composableBuilder(
    column: $table.serviceChargePercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutletTaxSettingsLocalTableOrderingComposer
    extends Composer<_$AppDatabase, $OutletTaxSettingsLocalTable> {
  $$OutletTaxSettingsLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outletId => $composableBuilder(
    column: $table.outletId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxName => $composableBuilder(
    column: $table.taxName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get taxPercentage => $composableBuilder(
    column: $table.taxPercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxType => $composableBuilder(
    column: $table.taxType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceChargePercentage => $composableBuilder(
    column: $table.serviceChargePercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutletTaxSettingsLocalTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutletTaxSettingsLocalTable> {
  $$OutletTaxSettingsLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get outletId =>
      $composableBuilder(column: $table.outletId, builder: (column) => column);

  GeneratedColumn<String> get taxName =>
      $composableBuilder(column: $table.taxName, builder: (column) => column);

  GeneratedColumn<double> get taxPercentage => $composableBuilder(
    column: $table.taxPercentage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxType =>
      $composableBuilder(column: $table.taxType, builder: (column) => column);

  GeneratedColumn<double> get serviceChargePercentage => $composableBuilder(
    column: $table.serviceChargePercentage,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OutletTaxSettingsLocalTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutletTaxSettingsLocalTable,
          OutletTaxSettingsLocalData,
          $$OutletTaxSettingsLocalTableFilterComposer,
          $$OutletTaxSettingsLocalTableOrderingComposer,
          $$OutletTaxSettingsLocalTableAnnotationComposer,
          $$OutletTaxSettingsLocalTableCreateCompanionBuilder,
          $$OutletTaxSettingsLocalTableUpdateCompanionBuilder,
          (
            OutletTaxSettingsLocalData,
            BaseReferences<
              _$AppDatabase,
              $OutletTaxSettingsLocalTable,
              OutletTaxSettingsLocalData
            >,
          ),
          OutletTaxSettingsLocalData,
          PrefetchHooks Function()
        > {
  $$OutletTaxSettingsLocalTableTableManager(
    _$AppDatabase db,
    $OutletTaxSettingsLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer:
              () => $$OutletTaxSettingsLocalTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer:
              () => $$OutletTaxSettingsLocalTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer:
              () => $$OutletTaxSettingsLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> outletId = const Value.absent(),
                Value<String> taxName = const Value.absent(),
                Value<double> taxPercentage = const Value.absent(),
                Value<String> taxType = const Value.absent(),
                Value<double> serviceChargePercentage = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => OutletTaxSettingsLocalCompanion(
                id: id,
                outletId: outletId,
                taxName: taxName,
                taxPercentage: taxPercentage,
                taxType: taxType,
                serviceChargePercentage: serviceChargePercentage,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int outletId,
                Value<String> taxName = const Value.absent(),
                Value<double> taxPercentage = const Value.absent(),
                Value<String> taxType = const Value.absent(),
                Value<double> serviceChargePercentage = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
              }) => OutletTaxSettingsLocalCompanion.insert(
                id: id,
                outletId: outletId,
                taxName: taxName,
                taxPercentage: taxPercentage,
                taxType: taxType,
                serviceChargePercentage: serviceChargePercentage,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper:
              (p0) =>
                  p0
                      .map(
                        (e) => (
                          e.readTable(table),
                          BaseReferences(db, table, e),
                        ),
                      )
                      .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutletTaxSettingsLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutletTaxSettingsLocalTable,
      OutletTaxSettingsLocalData,
      $$OutletTaxSettingsLocalTableFilterComposer,
      $$OutletTaxSettingsLocalTableOrderingComposer,
      $$OutletTaxSettingsLocalTableAnnotationComposer,
      $$OutletTaxSettingsLocalTableCreateCompanionBuilder,
      $$OutletTaxSettingsLocalTableUpdateCompanionBuilder,
      (
        OutletTaxSettingsLocalData,
        BaseReferences<
          _$AppDatabase,
          $OutletTaxSettingsLocalTable,
          OutletTaxSettingsLocalData
        >,
      ),
      OutletTaxSettingsLocalData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductInventoryLocalTableTableManager get productInventoryLocal =>
      $$ProductInventoryLocalTableTableManager(_db, _db.productInventoryLocal);
  $$ProductInventoryBatchesLocalTableTableManager
  get productInventoryBatchesLocal =>
      $$ProductInventoryBatchesLocalTableTableManager(
        _db,
        _db.productInventoryBatchesLocal,
      );
  $$CategoryLocalTableTableManager get categoryLocal =>
      $$CategoryLocalTableTableManager(_db, _db.categoryLocal);
  $$ProductVariantLocalTableTableManager get productVariantLocal =>
      $$ProductVariantLocalTableTableManager(_db, _db.productVariantLocal);
  $$ProductAttributeLocalTableTableManager get productAttributeLocal =>
      $$ProductAttributeLocalTableTableManager(_db, _db.productAttributeLocal);
  $$ProductBundleItemLocalTableTableManager get productBundleItemLocal =>
      $$ProductBundleItemLocalTableTableManager(
        _db,
        _db.productBundleItemLocal,
      );
  $$PaymentMethodsTableTableManager get paymentMethods =>
      $$PaymentMethodsTableTableManager(_db, _db.paymentMethods);
  $$PendingRequestTableTableManager get pendingRequest =>
      $$PendingRequestTableTableManager(_db, _db.pendingRequest);
  $$SettingsTransactionTableTableManager get settingsTransaction =>
      $$SettingsTransactionTableTableManager(_db, _db.settingsTransaction);
  $$OutletsLocalTableTableManager get outletsLocal =>
      $$OutletsLocalTableTableManager(_db, _db.outletsLocal);
  $$CashierSessionLocalTableTableManager get cashierSessionLocal =>
      $$CashierSessionLocalTableTableManager(_db, _db.cashierSessionLocal);
  $$CashMovementsLocalTableTableManager get cashMovementsLocal =>
      $$CashMovementsLocalTableTableManager(_db, _db.cashMovementsLocal);
  $$TransactionsLocalTableTableManager get transactionsLocal =>
      $$TransactionsLocalTableTableManager(_db, _db.transactionsLocal);
  $$RefundsLocalTableTableManager get refundsLocal =>
      $$RefundsLocalTableTableManager(_db, _db.refundsLocal);
  $$RefundItemsLocalTableTableManager get refundItemsLocal =>
      $$RefundItemsLocalTableTableManager(_db, _db.refundItemsLocal);
  $$TransactionItemsLocalTableTableManager get transactionItemsLocal =>
      $$TransactionItemsLocalTableTableManager(_db, _db.transactionItemsLocal);
  $$OutletTaxSettingsLocalTableTableManager get outletTaxSettingsLocal =>
      $$OutletTaxSettingsLocalTableTableManager(
        _db,
        _db.outletTaxSettingsLocal,
      );
}
