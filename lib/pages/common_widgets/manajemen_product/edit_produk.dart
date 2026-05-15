import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:pos/models/ImageData.dart';
import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductAttributeValue.dart';
import 'package:pos/pages/common_widgets/manajemen_product/widgets/bundle_items_form.dart';
import 'package:pos/pages/common_widgets/manajemen_product/widgets/pricing_tier_display_widget.dart';
import 'package:pos/services/category_services.dart';
import 'package:pos/services/product_attribute_services.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/formatter.dart';

class EditProduk extends StatefulWidget {
  final Product product;

  const EditProduk({Key? key, required this.product}) : super(key: key);

  @override
  State<EditProduk> createState() => _EditProdukState();
}

class _EditProdukState extends State<EditProduk> {
  final ProductServices services = ProductServices();
  final ProductAttributeServices attrServices = ProductAttributeServices();
  final _formKey = GlobalKey<FormState>();

  String? makeToMethod = "make_to_stock";
  int? outletId;

  List<Category>? categories;
  List<ProductAttribute>? attributes;
  bool _isLoading = false;

  final TextEditingController _kodeProduk = TextEditingController();
  final TextEditingController _namaProduk = TextEditingController();
  final TextEditingController _hargaProduk = TextEditingController();
  final TextEditingController _hargaPokokPembelian = TextEditingController();
  final TextEditingController _stokProduk = TextEditingController();
  final TextEditingController _minStockAlertProduk = TextEditingController();
  final TextEditingController _jmlProdukPerBundling = TextEditingController();
  final TextEditingController _bundleServiceFee = TextEditingController(
    text: "0",
  );

  ImageData? _image;
  String? _existingImageUrl;
  bool _status = true;
  String _selectedCostingMethod = 'weighted_average';
  String _selectedProductType = 'single';
  String _selectedUnitOfMeasure = 'pcs';
  Category? _selectedCategory;

  bool _hasVariants = false;
  List<int> _selectedAttributeIds = [];
  List<Map<String, dynamic>> _variants = [];

  bool _isStockTracked = true;

  bool _hasTieredPricing = false;
  List<Map<String, dynamic>> _pricingTiers = [];

  List<Map<String, dynamic>> _bundleItems = [];
  List<Product> _availableProducts = [];
  bool _bundleStockOverride = false;
  final TextEditingController _bundleStockLimit = TextEditingController();

  bool _isLoadingAttributes = false;

  final List<Map<String, dynamic>> _costing_methods = [
    {'name': 'weighted_average', 'title': 'Weighted Average (Default)'},
    {'name': 'fifo', 'title': 'FIFO (First In, First Out)'},
    {'name': 'lifo', 'title': 'LIFO (Last In, First Out)'},
  ];

  final List<String> _unit_of_measures = [
    'pcs',
    'kg',
    'gram',
    'liter',
    'ml',
    'slice',
    'pack',
    'box',
    'sheet',
    'roll',
    'set',
    'dozen',
  ];

  bool _isLoadingCategories = false;
  bool _isLoadingAvailableProducts = false;
  String? _categoryError;
  String? _attributeError;
  String? _availableProductsError;

  @override
  void initState() {
    super.initState();
    _fetchMakeToMethod();
    _loadProductData();
    _fetchCategory();
    _fetchAttributes();
    _fetchAvailableProducts();
  }

  void _fetchAvailableProducts() async {
    setState(() {
      _isLoadingAvailableProducts = true;
      _availableProductsError = null;
    });

    try {
      final outlet = await MainServices().getOutlet();
      final result = await ProductServices().fetchProducts('for-list');
      if (mounted) {
        setState(() {
          _availableProducts = result;
          outletId = outlet?.id;
          _isLoadingAvailableProducts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAvailableProducts = false;
          _availableProductsError = e.toString();
        });
      }
    }
  }

  int _calculateMaxPossibleBundles() {
    if (_bundleItems.isEmpty || _availableProducts.isEmpty)
      return 0; // ✅ ADD CHECK

    int maxBundles = 999999999;

    for (var bundleItem in _bundleItems) {
      final productId = bundleItem['product_id'];
      final variantId = bundleItem['variant_id'];
      final quantity = bundleItem['quantity'] ?? 1.0;

      if (productId == null) continue;

      // ✅ FIX: Use firstWhereOrNull instead
      final product = _availableProducts.firstWhere(
        (p) => p.id == productId,
        orElse: () {
          return Product(
            // ✅ Return valid fallback
            id: 0,
            kodeProduct: '',
            namaProduct: '',
            productType: 'single',
            unitOfMeasure: 'pcs',
            defaultSellingPrice: 0,
            inventoryBatch: [],
            costingMethod: 'weighted_average',
            isActive: true,
            isStockTracked: true,
            inventories: [],
            hasVariant: false,
            hasTieredPricing: false,
            isTaxable: true,
          );
        },
      );

      if (product.id == 0) continue; // ✅ Skip if fallback product

      int itemStock = 0;

      if (variantId != null &&
          product.variants != null &&
          product.variants!.isNotEmpty) {
        final variant = product.variants!.firstWhere(
          (v) => v.id == variantId,
          orElse: () => product.variants!.first,
        );
        itemStock = variant.inventory.currentStock.toInt();
      } else {
        // ✅ FIX: Check if outlet inventory exists
        final inventory = product.getInventoryForOutlet(outletId!);
        if (inventory == null) continue; // Skip if no inventory
        itemStock = inventory.currentStock.toInt();
      }

      int itemMaxBundles = (itemStock / quantity).floor();
      maxBundles = maxBundles < itemMaxBundles ? maxBundles : itemMaxBundles;
    }

    return maxBundles == 999999999
        ? 0
        : maxBundles; // ✅ Return 0 if no valid calculation
  }

  double _calculateBundleDefaultPrice() {
    if (_bundleItems.isEmpty || _availableProducts.isEmpty)
      return 0; // ✅ ADD CHECK

    double totalItemsPrice = 0;

    for (var bundleItem in _bundleItems) {
      final productId = bundleItem['product_id'];
      final variantId = bundleItem['variant_id'];
      final quantity = bundleItem['quantity'] ?? 1.0;

      if (productId == null) continue;

      // ✅ FIX: Use firstWhereOrNull
      final product = _availableProducts.firstWhere(
        (p) => p.id == productId,
        orElse: () {
          return Product(
            id: 0,
            kodeProduct: '',
            namaProduct: '',
            productType: 'single',
            unitOfMeasure: 'pcs',
            defaultSellingPrice: 0,
            inventoryBatch: [],
            costingMethod: 'weighted_average',
            isActive: true,
            isStockTracked: true,
            inventories: [],
            hasVariant: false,
            hasTieredPricing: false,
            isTaxable: true,
          );
        },
      );

      if (product.id == 0) continue; // ✅ Skip if fallback

      double itemPrice = 0;

      if (variantId != null &&
          product.variants != null &&
          product.variants!.isNotEmpty) {
        final variant = product.variants!.firstWhere(
          (v) => v.id == variantId,
          orElse: () => product.variants!.first,
        );
        itemPrice = variant.inventory.sellingPrice;
      } else {
        // ✅ FIX: Safe check
        final inventory = product.getInventoryForOutlet(outletId!);
        itemPrice = inventory?.sellingPrice ?? 0;
      }

      totalItemsPrice += itemPrice * quantity;
    }

    final serviceFee =
        double.tryParse(_bundleServiceFee.text.replaceAll('.', '')) ?? 0;

    return totalItemsPrice + serviceFee;
  }

  void _updateBundleDefaultPrice() {
    if (_selectedProductType == 'bundle') {
      final calculatedPrice = _calculateBundleDefaultPrice();
      setState(() {
        _hargaProduk.text = calculatedPrice.toStringAsFixed(0);
      });
    }
  }

  Widget _buildBundleSection() {
    return _buildSectionCard(
      title: "Konfigurasi Bundle",
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.withOpacity(0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bundle adalah produk paket yang berisi beberapa produk/varian. Contoh: "Paket Kopi 1 Renteng" berisi 12 pcs Kopi Sachet.',
                  style: TextStyle(fontSize: 12, color: Colors.blue[800]),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _bundleServiceFee,
          label: "Biaya Jasa Bundle (Rp)",
          hint: "0",
          keyboardType: TextInputType.number,
          isNominal: true,
        ),

        const SizedBox(height: 8),
        Text(
          '💡 Biaya jasa untuk packaging, assembly, atau handling bundle',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
            fontStyle: FontStyle.italic,
          ),
        ),

        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 20),

        if (_isLoadingAvailableProducts)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(color: Colors.cyan),
            ),
          )
        else if (_availableProductsError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildFetchErrorBanner(
              _availableProductsError!,
              _fetchAvailableProducts,
            ),
          ),

        BundleItemsForm(
          bundleItems: _bundleItems,
          availableProducts: _availableProducts,
          onChanged: (items) {
            setState(() {
              _bundleItems = items;
              _updateBundleDefaultPrice();

              if (_bundleStockOverride && _bundleStockLimit.text.isNotEmpty) {
                final maxPossible = _calculateMaxPossibleBundles();
                final currentLimit =
                    int.tryParse(_bundleStockLimit.text.replaceAll('.', '')) ??
                    0;

                if (currentLimit > maxPossible) {
                  _bundleStockLimit.text = maxPossible.toString();

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Batasan stock disesuaikan menjadi $maxPossible (maksimal dari items)',
                      ),
                      backgroundColor: Colors.orange,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              }
            });
          },
        ),

        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 20),

        Text(
          'Harga Jual Bundle',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 12),

        _buildTextField(
          controller: _hargaProduk,
          label: "Harga Jual (Rp)",
          hint: "0",
          keyboardType: TextInputType.number,
          isNominal: true,
        ),

        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '💡 Anda bisa mengubah harga ini sesuai kebutuhan. Gunakan tombol "Update Harga" di bawah untuk menghitung ulang berdasarkan items + biaya jasa.',
                  style: TextStyle(fontSize: 11, color: Colors.blue[800]),
                ),
              ),
            ],
          ),
        ),

        if (_bundleItems.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Harga Kalkulasi Otomatis',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rp ${formatter(_calculateBundleDefaultPrice())}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '(Sum items + biaya jasa)',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        _updateBundleDefaultPrice();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Harga bundle diperbarui!'),
                            backgroundColor: Colors.green,
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text(
                        'Update Harga',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _fetchMakeToMethod() async {
    String? _makeToMethod = await MainServices().getMakeToMethod();
    if (_makeToMethod != null) {
      setState(() {
        makeToMethod = _makeToMethod;
      });
    }
  }

  void _loadProductData() {
    _kodeProduk.text = widget.product.kodeProduct ?? '';
    _namaProduk.text = widget.product.namaProduct;
    _hargaProduk.text =
        widget.product.inventory?.sellingPrice.toInt().toString() ?? '';
    _hargaPokokPembelian.text =
        widget.product.inventory?.costPrice.toInt().toString() ?? '';
    _stokProduk.text =
        widget.product.inventory?.currentStock.toInt().toString() ?? '0';
    _minStockAlertProduk.text =
        widget.product.inventory?.minStockAlert.toString().replaceAll(
          '.',
          '',
        ) ??
        '';
    _jmlProdukPerBundling.text =
        widget.product.inventory?.itemsPerUnit.toInt().toString() ?? '';

    _status = true;
    _selectedCostingMethod = widget.product.costingMethod ?? 'weighted_average';
    _selectedProductType =
        widget.product.productType == 'bundle' ? 'bundle' : 'single';
    _selectedUnitOfMeasure = widget.product.unitOfMeasure;
    _isStockTracked = widget.product.isStockTracked;
    _hasVariants = widget.product.hasVariants();
    _hasTieredPricing = widget.product.hasTieredPricing;

    _existingImageUrl = widget.product.image;

    // ✅ TAMBAHKAN INI - Load attribute IDs yang digunakan produk
    if (widget.product.attributeIds != null &&
        widget.product.attributeIds!.isNotEmpty) {
      _selectedAttributeIds = List<int>.from(widget.product.attributeIds!);
    }

    // Load bundle data jika product type adalah bundle
    if (_selectedProductType == 'bundle') {
      _loadBundleData();
    }

    if (_hasVariants && widget.product.variants != null) {
      _loadVariants();
    }

    if (widget.product.hasTieredPricing == true &&
        widget.product.pricingTiers != null &&
        widget.product.pricingTiers!.isNotEmpty) {
      _hasTieredPricing = true;
      _loadPricingTiers();
    }
  }

  void _loadBundleData() {
    // Load bundle service fee
    if (widget.product.bundleServiceFee != null) {
      _bundleServiceFee.text = widget.product.bundleServiceFee.toString();
    }

    // Load bundle items
    if (widget.product.bundleItems != null &&
        widget.product.bundleItems!.isNotEmpty) {
      _bundleItems =
          widget.product.bundleItems!.map((item) {
            return {
              'id': item.id,
              'product_id': item.itemProductId,
              'variant_id': item.itemVariantId,
              'quantity': item.quantity,
              'notes': item.notes ?? '',
              'controllers': {
                'quantity': TextEditingController(
                  text: item.quantity.toString(),
                ),
                'notes': TextEditingController(text: item.notes ?? ''),
                'search': TextEditingController(),
              },
            };
          }).toList();
    }

    // Load bundle stock override settings
    // _bundleStockOverride = widget.product.bundleStockOverride ?? false;
    // if (widget.product.bundleStockLimit != null) {
    //   _bundleStockLimit.text = widget.product.bundleStockLimit.toString();
    // }
  }

  void _loadVariants() {
    if (widget.product.variants == null) return;

    for (var variant in widget.product.variants!) {
      bool variantHasTieredPricing = variant.hasTieredPricing;
      List<Map<String, dynamic>> variantTiers = [];

      if (variantHasTieredPricing &&
          variant.pricingTiers != null &&
          variant.pricingTiers!.isNotEmpty) {
        for (var tier in variant.pricingTiers!) {
          variantTiers.add({
            'id': tier.id,
            'min_quantity': TextEditingController(
              text: tier.minQuantity.toString(),
            ),
            'price': TextEditingController(text: tier.price.toString()),
          });
        }
      }

      // ✅ FIX: Pastikan attribute_values adalah Map<String, dynamic>
      Map<String, dynamic> attributeValues = {};
      variant.attributeValuesMap.forEach((key, value) {
        // Pastikan key adalah String dan value adalah int
        attributeValues[key.toString()] = value;
      });

      Map<String, dynamic> variantData = {
        'id': variant.id,
        'sku': variant.sku,
        'variant_name': variant.variantName,
        'price': variant.inventory.sellingPrice,
        'cost_price': variant.inventory.costPrice,
        'stock': variant.inventory.currentStock,
        'min_stock_alert': variant.minStockAlert,
        'existing_image_url': variant.image,
        'image_data': null,
        'attribute_values': variant.attributeValuesMap,
        'controllers': {
          'price': TextEditingController(
            text: variant.inventory.sellingPrice.toInt().toString(),
          ),
          'cost_price': TextEditingController(
            text: variant.inventory.costPrice.toInt().toString(),
          ),
          'stock': TextEditingController(
            text: variant.inventory.currentStock.toInt().toString(),
          ),
          'min_stock_alert': TextEditingController(
            text: variant.minStockAlert?.toInt().toString() ?? '',
          ),
        },
        'has_tiered_pricing': variantHasTieredPricing,
        'pricing_tiers': variantTiers,
      };
      _variants.add(variantData);
    }

    if (widget.product.attributeIds != null) {
      _selectedAttributeIds = List<int>.from(widget.product.attributeIds!);
    }
  }

  void _loadPricingTiers() {
    if (widget.product.pricingTiers == null) return;

    for (var tier in widget.product.pricingTiers!) {
      _pricingTiers.add({
        'id': tier.id,
        'min_quantity': TextEditingController(
          text: tier.minQuantity.toString(),
        ),
        'price': TextEditingController(text: tier.price.toString()),
      });
    }
  }

  void _fetchCategory() async {
    setState(() {
      _isLoadingCategories = true;
      _categoryError = null;
    });

    try {
      final result = await CategoryServices().fetchCategories();
      if (mounted) {
        setState(() {
          categories = result.toList();
          _isLoadingCategories = false;

          if (widget.product.categoryId != null) {
            try {
              _selectedCategory = categories?.firstWhere(
                (cat) => cat.id == widget.product.categoryId,
              );
            } catch (e) {
              debugPrint('Category not found: $e');
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCategories = false;
          _categoryError = e.toString();
        });
      }
    }
  }

  Future<void> _fetchAttributes() async {
    setState(() {
      _isLoadingAttributes = true;
      _attributeError = null;
    });

    try {
      final result = await attrServices.fetchAttributes();
      if (mounted) {
        setState(() {
          attributes = result;
          _isLoadingAttributes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingAttributes = false;
          _attributeError = e.toString();
        });
      }
    }
  }

  void _showAddVariantDialog() {
    // ✅ Cek error atribut dulu
    if (_attributeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Gagal memuat atribut, periksa koneksi internet'),
              ),
              GestureDetector(
                onTap: _fetchAttributes,
                child: const Text(
                  'Coba Lagi',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 4),
        ),
      );
      return; // ✅ Stop, jangan buka dialog
    }

    if (attributes == null || attributes!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada atribut tersedia'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Get attributes yang digunakan produk ini
    final usedAttributes =
        attributes!
            .where((attr) => _selectedAttributeIds.contains(attr.id))
            .toList();

    print('used attributes : $usedAttributes');
    print('widget product attribute ids : ${widget.product.attributeIds}');

    if (usedAttributes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Produk ini tidak memiliki atribut variant'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // State untuk dialog
    Map<int, List<int>> selectedValueIds = {};

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.cyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.add_circle, color: Colors.cyan),
                  ),
                  const SizedBox(width: 12),
                  const Text('Tambah Variant Baru'),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.blue.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.blue[700],
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pilih nilai untuk setiap atribut. Sistem akan mengecek duplikat.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...usedAttributes.map((attribute) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              attribute.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.blueGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...attribute.values.map((value) {
                              final isSelected =
                                  selectedValueIds[attribute.id]?.contains(
                                    value.id,
                                  ) ??
                                  false;

                              return CheckboxListTile(
                                title: Text(value.value),
                                value: isSelected,
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (bool? checked) {
                                  setDialogState(() {
                                    if (checked == true) {
                                      selectedValueIds
                                          .putIfAbsent(attribute.id, () => [])
                                          .add(value.id);
                                    } else {
                                      selectedValueIds[attribute.id]?.remove(
                                        value.id,
                                      );
                                      if (selectedValueIds[attribute.id]
                                              ?.isEmpty ??
                                          false) {
                                        selectedValueIds.remove(attribute.id);
                                      }
                                    }
                                  });
                                },
                              );
                            }),
                            const Divider(),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _addNewVariantsFromDialog(selectedValueIds);
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Variant'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _addNewVariantsFromDialog(Map<int, List<int>> selectedValueIds) {
    print('aweeeee');
    if (selectedValueIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih minimal satu nilai untuk setiap atribut'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    print('aweeeee2');
    // Validasi: pastikan semua atribut produk terpilih
    for (var attrId in _selectedAttributeIds) {
      if (!selectedValueIds.containsKey(attrId) ||
          selectedValueIds[attrId]!.isEmpty) {
        final attr = attributes!.firstWhere((a) => a.id == attrId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Pilih minimal satu nilai untuk "${attr.name}"'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    print('aweeeee3');

    // Generate combinations
    List<ProductAttribute> selectedAttrs =
        attributes!
            .where((attr) => _selectedAttributeIds.contains(attr.id))
            .toList();

    List<List<ProductAttributeValue>> listsToCombine = [];

    for (var attr in selectedAttrs) {
      List<int>? valueIdsToKeep = selectedValueIds[attr.id];

      if (valueIdsToKeep != null && valueIdsToKeep.isNotEmpty) {
        List<ProductAttributeValue> selectedValues =
            attr.values
                .where((val) => valueIdsToKeep.contains(val.id))
                .toList();

        if (selectedValues.isNotEmpty) {
          listsToCombine.add(selectedValues);
        }
      }
    }

    print('aweeeee4');
    if (listsToCombine.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada kombinasi valid yang bisa dibuat'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    List<List<ProductAttributeValue>> combinations = _generateCombinations(
      listsToCombine,
    );

    print('aweeeee5');

    int addedCount = 0;
    int duplicateCount = 0;

    for (var combination in combinations) {
      Map<int, dynamic> attributeValues = {};
      for (var value in combination) {
        attributeValues[value.attributeId] = value.id;
      }

      // Check for duplicate
      bool isDuplicate = _variants.any((existingVariant) {
        Map<int, dynamic> existingAttrValues =
            existingVariant['attribute_values'];

        if (existingAttrValues.length != attributeValues.length) {
          return false;
        }

        for (var key in attributeValues.keys) {
          if (existingAttrValues[key] != attributeValues[key]) {
            return false;
          }
        }

        return true;
      });

      if (isDuplicate) {
        duplicateCount++;
        continue;
      }

      print('aweeeee6');

      // Create new variant
      String variantName = combination.map((v) => v.value).join(' - ');
      String skuSuffix = combination
          .map((v) => v.value.toUpperCase())
          .join('-');

      print('kesiniii');
      setState(() {
        _variants.add({
          'id': null, // New variant, no ID yet
          'sku': '${widget.product.kodeProduct}-$skuSuffix',
          'variant_name': variantName,
          'price': null,
          'cost_price': null,
          'stock': 0.0,
          'min_stock_alert': null,
          'image_data': null,
          'existing_image_url': null,
          'attribute_values': attributeValues,
          'controllers': {
            'price': TextEditingController(),
            'cost_price': TextEditingController(),
            'stock': TextEditingController(text: '0'),
            'min_stock_alert': TextEditingController(),
          },
          'has_tiered_pricing': false,
          'pricing_tiers': <Map<String, dynamic>>[],
        });
      });

      addedCount++;
    }

    // Show result
    if (addedCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$addedCount variant baru ditambahkan${duplicateCount > 0 ? " ($duplicateCount duplikat diabaikan)" : ""}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else if (duplicateCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua kombinasi sudah ada (duplikat)'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  List<List<ProductAttributeValue>> _generateCombinations(
    List<List<ProductAttributeValue>> listOfValues,
  ) {
    if (listOfValues.isEmpty) return [];

    List<List<ProductAttributeValue>> result = [[]];

    for (var valueList in listOfValues) {
      List<List<ProductAttributeValue>> temp = [];
      for (var combination in result) {
        for (var value in valueList) {
          temp.add([...combination, value]);
        }
      }
      result = temp;
    }

    return result;
  }

  Future<ImageData?> _pickImageCrossPlatform() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        return ImageData(bytes: bytes, name: picked.name);
      } else {
        return ImageData(file: File(picked.path), name: picked.name);
      }
    }
    return null;
  }

  Future<void> _pickImage() async {
    final imageData = await _pickImageCrossPlatform();
    if (imageData != null) {
      setState(() {
        _image = imageData;
        _existingImageUrl = null;
      });
    }
  }

  Future<void> _pickVariantImage(Map<String, dynamic> variant) async {
    final imageData = await _pickImageCrossPlatform();
    if (imageData != null) {
      setState(() {
        variant['image_data'] = imageData;
        variant['existing_image_url'] = null;
      });
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      // Validasi Bundle
      if (_selectedProductType == 'bundle') {
        if (_bundleItems.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Bundle harus memiliki minimal 1 item'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        for (var item in _bundleItems) {
          if (item['product_id'] == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Setiap item bundle harus memilih produk'),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
        }

        if (_bundleStockOverride) {
          final maxPossible = _calculateMaxPossibleBundles();
          final requestedLimit =
              int.tryParse(_bundleStockLimit.text.replaceAll('.', '')) ?? 0;

          if (requestedLimit > maxPossible) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Batasan stock bundle ($requestedLimit) melebihi kapasitas items (maksimal: $maxPossible bundle)',
                ),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 4),
              ),
            );
            return;
          }
        }
      }

      // Validasi Stock Tracked
      if (_isStockTracked && _selectedProductType != 'bundle') {
        if (!_hasVariants && _stokProduk.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Stok awal harus diisi untuk produk dengan pelacakan stok',
              ),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }
      }

      if (_hasVariants && _variants.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Generate variasi produk terlebih dahulu'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        List<Map<String, dynamic>>? variantsData;
        if (_hasVariants && _variants.isNotEmpty) {
          variantsData =
              _variants.map((v) {
                // 🎯 AMBIL data tiered pricing dari variant
                bool variantHasTieredPricing = v['has_tiered_pricing'] ?? false;
                List<Map<String, dynamic>> variantTiers = [];

                // Prepare tiered pricing data untuk variant ini
                if (v['pricing_tiers'] != null) {
                  if (v['pricing_tiers'] is List<dynamic>) {
                    variantTiers =
                        (v['pricing_tiers'] as List<dynamic>)
                            .map((e) => e as Map<String, dynamic>)
                            .toList();
                  } else {
                    variantTiers =
                        v['pricing_tiers'] as List<Map<String, dynamic>>;
                  }
                }

                List<Map<String, dynamic>>? variantTieredPricingData;
                if (variantHasTieredPricing && variantTiers.isNotEmpty) {
                  variantTieredPricingData =
                      variantTiers.map((tier) {
                        return {
                          'id': tier['id'],
                          'min_quantity': int.parse(
                            (tier['min_quantity'] as TextEditingController).text
                                .replaceAll('.', ''),
                          ),
                          'price': double.parse(
                            (tier['price'] as TextEditingController).text
                                .replaceAll('.', ''),
                          ),
                        };
                      }).toList();

                  variantTieredPricingData.sort(
                    (a, b) => (a['min_quantity'] as int).compareTo(
                      b['min_quantity'] as int,
                    ),
                  );
                }

                return {
                  'id': v['id'],
                  'sku': v['sku'],
                  'variant_name': v['variant_name'],
                  'price':
                      (v['controllers']['price'] as TextEditingController)
                              .text
                              .isNotEmpty
                          ? double.tryParse(
                            (v['controllers']['price'] as TextEditingController)
                                .text
                                .replaceAll('.', ''),
                          )
                          : null,
                  'cost_price':
                      (v['controllers']['cost_price'] as TextEditingController)
                              .text
                              .isNotEmpty
                          ? double.tryParse(
                            (v['controllers']['cost_price']
                                    as TextEditingController)
                                .text
                                .replaceAll('.', ''),
                          )
                          : null,
                  'stock':
                      _isStockTracked
                          ? (double.tryParse(
                                (v['controllers']['stock']
                                        as TextEditingController)
                                    .text
                                    .replaceAll('.', ''),
                              ) ??
                              0)
                          : 0,
                  'min_stock_alert':
                      _isStockTracked
                          ? ((v['controllers']['min_stock_alert']
                                      as TextEditingController)
                                  .text
                                  .isNotEmpty
                              ? double.tryParse(
                                (v['controllers']['min_stock_alert']
                                        as TextEditingController)
                                    .text
                                    .replaceAll('.', ''),
                              )
                              : null)
                          : null,
                  'attribute_values': v['attribute_values'],
                  'image_data': v['image_data'],
                  'existing_image_url': v['existing_image_url'],
                  'has_tiered_pricing': variantHasTieredPricing,
                  'pricing_tiers': variantTieredPricingData,
                };
              }).toList();
        }

        List<Map<String, dynamic>>? tieredPricingData;
        if (_hasTieredPricing && _pricingTiers.isNotEmpty) {
          tieredPricingData =
              _pricingTiers.map((tier) {
                return {
                  'id': tier['id'],
                  'min_quantity': int.parse(
                    (tier['min_quantity'] as TextEditingController).text
                        .replaceAll('.', ''),
                  ),
                  'price': double.parse(
                    (tier['price'] as TextEditingController).text.replaceAll(
                      '.',
                      '',
                    ),
                  ),
                };
              }).toList();

          tieredPricingData.sort(
            (a, b) =>
                (a['min_quantity'] as int).compareTo(b['min_quantity'] as int),
          );
        }

        // Prepare Bundle Items Data
        List<Map<String, dynamic>>? bundleItemsData;
        if (_selectedProductType == 'bundle' && _bundleItems.isNotEmpty) {
          bundleItemsData =
              _bundleItems.map((item) {
                return {
                  'id': item['id'],
                  'product_id': item['product_id'],
                  'variant_id': item['variant_id'],
                  'quantity': item['quantity'] ?? 1.0,
                  'notes': item['notes'] ?? '',
                };
              }).toList();
        }

        String? makeToMethod = await MainServices().getMakeToMethod();

        final result = await services.editProduct(
          id: widget.product.id,
          kodeProduk: _kodeProduk.text,
          namaProduk: _namaProduk.text,
          category: _selectedCategory!.id,
          productType:
              _selectedProductType == 'bundle'
                  ? 'bundle'
                  : (makeToMethod == "make_to_stock"
                      ? 'single'
                      : 'is_producible'),
          unitOfMeasure: _selectedUnitOfMeasure,
          costingMethod: _selectedCostingMethod,
          hargaProduk: _hargaProduk.text,
          hargaPokokPembelian: _hargaPokokPembelian.text,
          stock: _isStockTracked ? _stokProduk.text : '0',
          minStockAlert: _isStockTracked ? _minStockAlertProduk.text : null,
          jmlProdukPerBundling: _jmlProdukPerBundling.text,
          status: _status,
          imageData: _image,
          existingImageUrl: _existingImageUrl,
          hasVariants: _hasVariants,
          isStockTracked: _isStockTracked,
          attributeIds: _hasVariants ? _selectedAttributeIds : null,
          variants: variantsData,
          hasTieredPricing: _hasTieredPricing,
          pricingTiers: tieredPricingData,
          bundleServiceFee:
              _selectedProductType == 'bundle' ? _bundleServiceFee.text : null,
          bundleItems: bundleItemsData,
          bundleStockOverride: false,
          // bundleStockOverride:
          //     _selectedProductType == 'bundle' ? _bundleStockOverride : null,
          // bundleStockLimit:
          //     _selectedProductType == 'bundle' && _bundleStockOverride
          //         ? _bundleStockLimit.text
          //         : null,
        );

        if (!mounted) return;

        if (result['success']) {
          if (mounted) {
            Navigator.pop(context, true);
          }

          await Future.delayed(const Duration(milliseconds: 200));
          flushbar(
            context,
            "Berhasil mengupdate produk",
            Color(0xFF10B981),
            Icons.check_circle,
          );
        } else {
          flushbar(
            context,
            "Gagal mengupdate produk : ${result['message']}",
            Colors.red.shade600,
            Icons.warning,
          );
        }

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Terjadi kesalahan: $e"),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }

        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _scanByCode() async {
    // Implementasi scanner
  }
  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return _buildSectionCard(
      title: "Foto Produk",
      children: [
        Center(
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color:
                        (_image?.hasImage == true || _existingImageUrl != null)
                            ? Colors.transparent
                            : Colors.cyan.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.cyan.withOpacity(0.3),
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child:
                      (_image?.hasImage == true || _existingImageUrl != null)
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (_image?.hasImage == true)
                                  if (kIsWeb && _image!.bytes != null)
                                    Image.memory(
                                      _image!.bytes!,
                                      fit: BoxFit.cover,
                                    )
                                  else if (!kIsWeb && _image!.file != null)
                                    Image.file(_image!.file!, fit: BoxFit.cover)
                                  else
                                    Container()
                                else if (_existingImageUrl != null)
                                  Image.network(
                                    _existingImageUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        color: Colors.grey.shade200,
                                        child: const Icon(
                                          Icons.broken_image,
                                          color: Colors.grey,
                                          size: 40,
                                        ),
                                      );
                                    },
                                    loadingBuilder: (
                                      context,
                                      child,
                                      loadingProgress,
                                    ) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: CircularProgressIndicator(
                                          value:
                                              loadingProgress
                                                          .expectedTotalBytes !=
                                                      null
                                                  ? loadingProgress
                                                          .cumulativeBytesLoaded /
                                                      loadingProgress
                                                          .expectedTotalBytes!
                                                  : null,
                                        ),
                                      );
                                    },
                                  ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.3),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_a_photo_rounded,
                                color: Colors.cyan,
                                size: 32,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tambah Foto',
                                style: TextStyle(
                                  color: Colors.cyan,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                ),
              ),
              if (_image?.hasImage == true || _existingImageUrl != null) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed:
                      () => setState(() {
                        _image = null;
                        _existingImageUrl = null;
                      }),
                  icon: Icon(
                    Icons.delete_outline,
                    color: Colors.red[400],
                    size: 18,
                  ),
                  label: Text(
                    'Hapus Foto',
                    style: TextStyle(color: Colors.red[400]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    bool? isNominal,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          inputFormatters:
              isNominal == true
                  ? [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                      trailingSymbol: '',
                    ),
                  ]
                  : null,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint ?? 'Masukkan $label',
            hintStyle: TextStyle(color: Colors.grey[400]),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.cyan, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade300),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade300, width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    String? hint,
    String Function(T?)? displayBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.grey.shade50,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              hint: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  hint ?? 'Pilih $label',
                  style: TextStyle(color: Colors.grey[400]),
                ),
              ),
              isExpanded: true,
              icon: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
              ),
              items: items,
              onChanged: onChanged,
              style: TextStyle(color: Colors.grey[800], fontSize: 16),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(12),
              selectedItemBuilder:
                  displayBuilder != null
                      ? (BuildContext context) {
                        return items.map((item) {
                          return Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              displayBuilder(item.value),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: TextStyle(
                                color: Colors.grey[800],
                                fontSize: 16,
                              ),
                            ),
                          );
                        }).toList();
                      }
                      : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVariantsSection() {
    return _buildSectionCard(
      title: "Variasi Produk",
      children: [
        if (_hasVariants) ...[
          const SizedBox(height: 8),
          if (_variants.isNotEmpty) ...[
            const SizedBox(height: 20),

            // ✅ TAMBAHKAN ROW UNTUK TITLE & BUTTON
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Variasi (${_variants.length})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed:
                      _isLoadingAttributes ? null : _showAddVariantDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Variant'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            ..._variants.asMap().entries.map((entry) {
              int index = entry.key;
              var variant = entry.value;
              return _buildVariantCard(index, variant);
            }),
          ],
        ],
      ],
    );
  }

  Widget _buildVariantCard(int index, Map<String, dynamic> variant) {
    ImageData? variantImage = variant['image_data'];
    String? existingImageUrl = variant['existing_image_url'];
    bool hasTieredPricing = variant['has_tiered_pricing'] ?? false;
    List<Map<String, dynamic>> variantTiers = [];
    if (variant['pricing_tiers'] != null) {
      if (variant['pricing_tiers'] is List<dynamic>) {
        variantTiers =
            (variant['pricing_tiers'] as List<dynamic>)
                .map((e) => e as Map<String, dynamic>)
                .toList();
      } else {
        variantTiers = variant['pricing_tiers'] as List<Map<String, dynamic>>;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      variant['variant_name'],
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SKU: ${variant['sku']}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              // ✅ TAMBAHKAN TOMBOL DELETE
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => _confirmDeleteVariant(variant),
                tooltip: 'Hapus Variant',
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _pickVariantImage(variant),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color:
                        (variantImage?.hasImage == true ||
                                existingImageUrl != null)
                            ? Colors.transparent
                            : Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                  ),
                  child:
                      (variantImage?.hasImage == true ||
                              existingImageUrl != null)
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child:
                                variantImage?.hasImage == true
                                    ? (kIsWeb && variantImage!.bytes != null
                                        ? Image.memory(
                                          variantImage.bytes!,
                                          fit: BoxFit.cover,
                                        )
                                        : !kIsWeb && variantImage!.file != null
                                        ? Image.file(
                                          variantImage.file!,
                                          fit: BoxFit.cover,
                                        )
                                        : const Icon(
                                          Icons.add_photo_alternate,
                                          color: Colors.cyan,
                                          size: 20,
                                        ))
                                    : existingImageUrl != null
                                    ? Image.network(
                                      existingImageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return const Icon(
                                          Icons.broken_image,
                                          color: Colors.grey,
                                          size: 20,
                                        );
                                      },
                                    )
                                    : const Icon(
                                      Icons.add_photo_alternate,
                                      color: Colors.cyan,
                                      size: 20,
                                    ),
                          )
                          : const Icon(
                            Icons.add_photo_alternate,
                            color: Colors.cyan,
                            size: 20,
                          ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: variant['controllers']['price'],
                  label: "Harga Jual",
                  hint: "0",
                  keyboardType: TextInputType.number,
                  isNominal: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildTextField(
                  controller: variant['controllers']['cost_price'],
                  label: "HPP",
                  hint: "0",
                  keyboardType: TextInputType.number,
                  isNominal: true,
                ),
              ),
            ],
          ),
          if (_isStockTracked) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: variant['controllers']['stock'],
                    label: "Stok",
                    hint: "0",
                    keyboardType: TextInputType.number,
                    isNominal: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: variant['controllers']['min_stock_alert'],
                    label: "Min Alert",
                    hint: "0",
                    keyboardType: TextInputType.number,
                    isNominal: true,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const Divider(),
          Row(
            children: [
              Icon(
                hasTieredPricing
                    ? Icons.local_offer
                    : Icons.local_offer_outlined,
                size: 18,
                color: hasTieredPricing ? Colors.purple : Colors.grey,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Harga Bertingkat untuk Varian Ini',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color:
                        hasTieredPricing
                            ? Colors.purple[800]
                            : Colors.grey[700],
                  ),
                ),
              ),
              Switch(
                value: hasTieredPricing,
                onChanged: (value) {
                  setState(() {
                    variant['has_tiered_pricing'] = value;
                    if (value && variantTiers.isEmpty) {
                      _addVariantTier(variant);
                    } else if (!value) {
                      for (var tier in variantTiers) {
                        try {
                          (tier['min_quantity'] as TextEditingController)
                              .dispose();
                          (tier['price'] as TextEditingController).dispose();
                        } catch (e) {
                          debugPrint('Error disposing tier controller: $e');
                        }
                      }
                      variant['pricing_tiers'] = <Map<String, dynamic>>[];
                    }
                  });
                },
                activeColor: Colors.purple,
                activeTrackColor: Colors.purple.shade200,
              ),
            ],
          ),
          if (hasTieredPricing) ...[
            const SizedBox(height: 12),
            if (variant['id'] != null) ...[
              PricingTierDisplayWidget(
                productId: widget.product.id,
                variantId: variant['id'],
                title: 'Harga Bertingkat Aktif',
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
            ],
            ...List.generate(variantTiers.length, (tierIndex) {
              return _buildVariantTierRow(
                variant,
                variantTiers[tierIndex],
                tierIndex,
              );
            }),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _addVariantTier(variant),
              icon: const Icon(
                Icons.add_circle_outline,
                color: Colors.purple,
                size: 18,
              ),
              label: const Text(
                'Tambah Tier',
                style: TextStyle(color: Colors.purple, fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVariantTierRow(
    Map<String, dynamic> variant,
    Map<String, dynamic> tier,
    int tierIndex,
  ) {
    TextEditingController quantityController = tier['min_quantity'];
    TextEditingController priceController = tier['price'];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tier ${tierIndex + 1}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 16, color: Colors.red),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => _removeVariantTier(variant, tierIndex),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Min Qty',
                    hintText: '12',
                    suffixText: 'pcs',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Wajib diisi';
                    if (int.tryParse(val) == null || int.parse(val) < 1) {
                      return 'Qty harus > 0';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    hintText: '5000',
                    prefixText: 'Rp ',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(),
                  ),
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                    ),
                  ],
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Wajib diisi';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addVariantTier(Map<String, dynamic> variant) {
    setState(() {
      List<Map<String, dynamic>> tiers = [];
      if (variant['pricing_tiers'] != null) {
        if (variant['pricing_tiers'] is List<dynamic>) {
          tiers =
              (variant['pricing_tiers'] as List<dynamic>)
                  .map((e) => e as Map<String, dynamic>)
                  .toList();
        } else {
          tiers = variant['pricing_tiers'] as List<Map<String, dynamic>>;
        }
      }

      tiers.add({
        'id': null,
        'min_quantity': TextEditingController(),
        'price': TextEditingController(),
      });

      variant['pricing_tiers'] = tiers;
    });
  }

  void _removeVariantTier(Map<String, dynamic> variant, int tierIndex) {
    setState(() {
      List<Map<String, dynamic>> tiers = [];
      if (variant['pricing_tiers'] != null) {
        if (variant['pricing_tiers'] is List<dynamic>) {
          tiers =
              (variant['pricing_tiers'] as List<dynamic>)
                  .map((e) => e as Map<String, dynamic>)
                  .toList();
        } else {
          tiers = variant['pricing_tiers'] as List<Map<String, dynamic>>;
        }
      }

      if (tierIndex >= 0 && tierIndex < tiers.length) {
        try {
          (tiers[tierIndex]['min_quantity'] as TextEditingController).dispose();
          (tiers[tierIndex]['price'] as TextEditingController).dispose();
        } catch (e) {
          debugPrint('Error disposing tier controller: $e');
        }
        tiers.removeAt(tierIndex);
        variant['pricing_tiers'] = tiers;
      }
    });
  }

  Widget _buildTieredPricingSection() {
    return _buildSectionCard(
      title: "Harga Bertingkat (Quantity Discount)",
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                _hasTieredPricing
                    ? Colors.purple.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  _hasTieredPricing
                      ? Colors.purple.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _hasTieredPricing
                    ? Icons.local_offer
                    : Icons.local_offer_outlined,
                color: _hasTieredPricing ? Colors.purple : Colors.grey[600],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Harga Bertingkat',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            _hasTieredPricing
                                ? Colors.purple[800]
                                : Colors.grey[600],
                      ),
                    ),
                    Text(
                      _hasTieredPricing
                          ? 'Diskon untuk pembelian dalam jumlah tertentu.'
                          : 'Aktifkan untuk memberikan harga berbeda berdasarkan kuantitas.',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            _hasTieredPricing
                                ? Colors.purple[600]
                                : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _hasTieredPricing,
                onChanged: (value) {
                  setState(() {
                    _hasTieredPricing = value;
                    if (!value) {
                      for (var tier in _pricingTiers) {
                        (tier['min_quantity'] as TextEditingController)
                            .dispose();
                        (tier['price'] as TextEditingController).dispose();
                      }
                      _pricingTiers.clear();
                    } else {
                      if (_pricingTiers.isEmpty) {
                        _addTier();
                      }
                    }
                  });
                },
                activeColor: Colors.purple,
                activeTrackColor: Colors.purple.shade200,
                inactiveThumbColor: Colors.white,
                inactiveTrackColor: Colors.grey.shade400,
              ),
            ],
          ),
        ),
        if (_hasTieredPricing) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Contoh: Harga eceran Rp 6.000, beli minimal 12 pcs dapat harga Rp 5.000/pcs',
                    style: TextStyle(fontSize: 12, color: Colors.blue[800]),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PricingTierDisplayWidget(
            productId: widget.product.id,
            variantId: null,
            title: 'Harga Bertingkat Aktif',
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 8),
          ...List.generate(_pricingTiers.length, (index) {
            var tier = _pricingTiers[index];
            return _buildTierRow(tier, index);
          }),
          TextButton.icon(
            onPressed: _addTier,
            icon: const Icon(Icons.add_circle_outline, color: Colors.purple),
            label: const Text(
              'Tambah Harga Bertingkat',
              style: TextStyle(
                color: Colors.purple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTierRow(Map<String, dynamic> tier, int index) {
    TextEditingController quantityController = tier['min_quantity'];
    TextEditingController priceController = tier['price'];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tier ${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (index > 0)
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: Colors.red),
                  onPressed: () => _removeTier(index),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Kuantitas Minimal',
                    hintText: 'Mis: 12',
                    suffixText: 'pcs',
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Wajib diisi';
                    if (int.tryParse(val) == null || int.parse(val) < 1) {
                      return 'Kuantitas harus > 0';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Tier',
                    hintText: 'Mis: 5000',
                    prefixText: 'Rp',
                  ),
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                    ),
                  ],
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Wajib diisi';
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addTier() {
    setState(() {
      _pricingTiers.add({
        'id': null,
        'min_quantity': TextEditingController(),
        'price': TextEditingController(),
      });
    });
  }

  void _removeTier(int index) {
    setState(() {
      (_pricingTiers[index]['min_quantity'] as TextEditingController).dispose();
      (_pricingTiers[index]['price'] as TextEditingController).dispose();
      _pricingTiers.removeAt(index);
    });
  }

  void _confirmDeleteVariant(Map<String, dynamic> variant) {
    // Cek jumlah variant tersisa
    if (_variants.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tidak dapat menghapus variant terakhir. Ubah ke produk single terlebih dahulu.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange[700]),
              const SizedBox(width: 8),
              const Text('Konfirmasi Hapus'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Apakah Anda yakin ingin menghapus variant "${variant['variant_name']}"?',
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: const Text(
                  '⚠️ Tindakan ini akan menghapus:\n• Semua data inventory variant\n• Semua batch inventory\n• Semua pricing tiers\n• Foto variant',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteVariant(variant);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  void _deleteVariant(Map<String, dynamic> variant) async {
    // Jika variant belum pernah disimpan (id == null), langsung hapus dari list
    if (variant['id'] == null) {
      setState(() {
        _variants.remove(variant);

        // Dispose controllers
        (variant['controllers']['price'] as TextEditingController).dispose();
        (variant['controllers']['cost_price'] as TextEditingController)
            .dispose();
        (variant['controllers']['stock'] as TextEditingController).dispose();
        (variant['controllers']['min_stock_alert'] as TextEditingController)
            .dispose();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Variant berhasil dihapus'),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    // Jika variant sudah ada di database, panggil API
    setState(() {
      _isLoading = true;
    });

    try {
      // final outletId = await MainServices().getOutlet();
      final result = await services.deleteVariant(
        widget.product.id,
        variant['id'],
      );

      if (!mounted) return;

      if (result['success']) {
        setState(() {
          _variants.remove(variant);

          // Dispose controllers
          (variant['controllers']['price'] as TextEditingController).dispose();
          (variant['controllers']['cost_price'] as TextEditingController)
              .dispose();
          (variant['controllers']['stock'] as TextEditingController).dispose();
          (variant['controllers']['min_stock_alert'] as TextEditingController)
              .dispose();

          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message']),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.cyan),
          onPressed: () => Navigator.pop(context, true),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Edit Produk',
          style: TextStyle(
            color: Colors.grey[800],
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.grey.shade200),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildImageSection(),
              _buildSectionCard(
                title: "Informasi Dasar",
                children: [
                  _buildTextField(
                    controller: _kodeProduk,
                    label: "Kode Produk",
                    hint: "Masukkan kode produk",
                    suffixIcon: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.cyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          MdiIcons.barcodeScan,
                          color: Colors.cyan,
                          size: 20,
                        ),
                      ),
                      onPressed: _scanByCode,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _namaProduk,
                    label: "Nama Produk",
                    hint: "Masukkan nama produk",
                  ),
                  const SizedBox(height: 16),
                  // Ganti bagian kategori yang lama
                  if (_isLoadingCategories)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.cyan),
                    )
                  else if (_categoryError != null)
                    _buildFetchErrorBanner(_categoryError!, _fetchCategory)
                  else if (categories != null && categories!.isNotEmpty)
                    _buildDropdown<Category>(
                      label: "Kategori",
                      value: _selectedCategory,
                      hint: "Pilih kategori produk",
                      items:
                          categories!.map<DropdownMenuItem<Category>>((cat) {
                            return DropdownMenuItem<Category>(
                              value: cat,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                child: Text(cat.name ?? ""),
                              ),
                            );
                          }).toList(),
                      onChanged: (Category? newValue) {
                        setState(() => _selectedCategory = newValue);
                      },
                    )
                  else
                    _buildFetchErrorBanner(
                      'Tidak ada kategori',
                      _fetchCategory,
                    ),
                ],
              ),
              _buildSectionCard(
                title: "Konfigurasi Produk",
                children: [
                  _buildDropdown<String>(
                    label: "Metode Perhitungan HPP",
                    value: _selectedCostingMethod,
                    hint: "Pilih metode perhitungan",
                    items:
                        _costing_methods.map<DropdownMenuItem<String>>((
                          method,
                        ) {
                          return DropdownMenuItem<String>(
                            value: method['name'],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Text(method['title']),
                            ),
                          );
                        }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedCostingMethod = newValue!;
                      });
                    },
                    displayBuilder:
                        (val) =>
                            _costing_methods.firstWhere(
                              (e) => e['name'] == val,
                            )['title'],
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown<String>(
                    label: "Tipe Produk",
                    value: _selectedProductType,
                    hint: "Pilih tipe produk",
                    items:
                        [
                          {'name': 'single', 'title': 'Produk Biasa'},
                          {'name': 'bundle', 'title': 'Produk Bundle/Paket'},
                        ].map<DropdownMenuItem<String>>((type) {
                          return DropdownMenuItem<String>(
                            value: type['name'],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Text(type['title']!),
                            ),
                          );
                        }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedProductType = newValue!;
                        if (newValue == 'bundle') {
                          _hasVariants = false;
                          _hasTieredPricing = false;
                        }
                      });
                    },
                    displayBuilder: (val) {
                      if (val == 'single') return 'Produk Biasa';
                      if (val == 'bundle') return 'Produk Bundle/Paket';
                      return 'Pilih Tipe Produk';
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildDropdown<String>(
                    label: "Satuan Produk",
                    value: _selectedUnitOfMeasure,
                    items:
                        _unit_of_measures.map<DropdownMenuItem<String>>((
                          String value,
                        ) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Text(value.toUpperCase()),
                            ),
                          );
                        }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedUnitOfMeasure = newValue!;
                      });
                    },
                  ),
                ],
              ),
              if (_selectedProductType == "bundle")
                _buildBundleSection()
              else ...[
                if (_hasVariants) _buildVariantsSection(),
                if (!_hasVariants)
                  _buildSectionCard(
                    title: "Harga & Stok",
                    children: [
                      _buildTextField(
                        controller: _hargaProduk,
                        label: "Harga Jual (Rp)",
                        hint: "0",
                        keyboardType: TextInputType.number,
                        isNominal: true,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _hargaPokokPembelian,
                        label: "Harga Pokok Pembelian (Rp)",
                        hint: "0",
                        keyboardType: TextInputType.number,
                        isNominal: true,
                      ),
                      if (_isStockTracked) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _stokProduk,
                                label: "Stok Awal",
                                hint: "0",
                                keyboardType: TextInputType.number,
                                isNominal: true,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildTextField(
                                controller: _minStockAlertProduk,
                                label: "Min Stok Alert",
                                hint: "0",
                                keyboardType: TextInputType.number,
                                isNominal: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_selectedProductType == "bundle") ...[
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _jmlProdukPerBundling,
                          label: "Jumlah Unit per Bundle",
                          hint: "0",
                          keyboardType: TextInputType.number,
                          isNominal: true,
                        ),
                      ],
                    ],
                  ),
                _hasVariants
                    ? const SizedBox.shrink()
                    : _buildTieredPricingSection(),
              ],
              _buildSectionCard(
                title: "Status Produk",
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color:
                          _status
                              ? Colors.green.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            _status
                                ? Colors.green.withOpacity(0.3)
                                : Colors.grey.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _status ? Icons.check_circle : Icons.pause_circle,
                          color: _status ? Colors.green : Colors.grey[600],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _status ? 'Produk Aktif' : 'Produk Nonaktif',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      _status
                                          ? Colors.green[800]
                                          : Colors.grey[600],
                                ),
                              ),
                              Text(
                                _status
                                    ? 'Produk dapat dijual dan ditampilkan'
                                    : 'Produk tidak dapat dijual',
                                style: TextStyle(
                                  fontSize: 12,
                                  color:
                                      _status
                                          ? Colors.green[600]
                                          : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _status,
                          onChanged: (value) => setState(() => _status = value),
                          activeColor: Colors.white,
                          activeTrackColor: Colors.green,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.grey.shade300,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                height: 52,
                margin: const EdgeInsets.only(top: 8, bottom: 20),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    shadowColor: Colors.cyan.withOpacity(0.3),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.save, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _isLoading
                            ? "Menyimpan Perubahan..."
                            : "Simpan Perubahan",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isOfflineError(String error) {
    return error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException');
  }

  Widget _buildFetchErrorBanner(String error, VoidCallback onRetry) {
    final isOffline = _isOfflineError(error);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.orange.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(
            isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
            color: Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isOffline ? 'Tidak ada koneksi internet' : 'Gagal memuat data',
              style: TextStyle(fontSize: 13, color: Colors.orange[800]),
            ),
          ),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.refresh_rounded,
                color: Colors.orange,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _kodeProduk.dispose();
    _namaProduk.dispose();
    _hargaProduk.dispose();
    _hargaPokokPembelian.dispose();
    _stokProduk.dispose();
    _minStockAlertProduk.dispose();
    _jmlProdukPerBundling.dispose();
    _bundleServiceFee.dispose();
    _bundleStockLimit.dispose();
    for (var variant in _variants) {
      (variant['controllers']['price'] as TextEditingController).dispose();
      (variant['controllers']['cost_price'] as TextEditingController).dispose();
      (variant['controllers']['stock'] as TextEditingController).dispose();
      (variant['controllers']['min_stock_alert'] as TextEditingController)
          .dispose();

      if (variant['pricing_tiers'] != null) {
        List<Map<String, dynamic>> variantTiers = [];
        if (variant['pricing_tiers'] is List<dynamic>) {
          variantTiers =
              (variant['pricing_tiers'] as List<dynamic>)
                  .map((e) => e as Map<String, dynamic>)
                  .toList();
        } else {
          variantTiers = variant['pricing_tiers'] as List<Map<String, dynamic>>;
        }

        for (var tier in variantTiers) {
          try {
            (tier['min_quantity'] as TextEditingController).dispose();
            (tier['price'] as TextEditingController).dispose();
          } catch (e) {
            debugPrint('Error disposing variant tier controller: $e');
          }
        }
      }
    }

    for (var tier in _pricingTiers) {
      (tier['min_quantity'] as TextEditingController).dispose();
      (tier['price'] as TextEditingController).dispose();
    }

    // ✅ FIX: Safe bundle items disposal
    for (var bundleItem in _bundleItems) {
      try {
        final controllers = bundleItem['controllers'] as Map<String, dynamic>?;
        if (controllers != null) {
          final quantityController = controllers['quantity'];
          final notesController = controllers['notes'];

          if (quantityController is TextEditingController) {
            quantityController.dispose();
          }
          if (notesController is TextEditingController) {
            notesController.dispose();
          }
        }
      } catch (e) {
        debugPrint('Error disposing bundle item controller: $e');
      }
    }

    super.dispose();
  }
}
