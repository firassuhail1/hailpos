import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:pos/models/ImageData.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/models/ProductAttributeValue.dart';
import 'package:pos/pages/common_widgets/manajemen_product/manage_product_attribute.dart';
import 'package:pos/pages/common_widgets/manajemen_product/widgets/bundle_items_form.dart';
import 'package:pos/services/category_services.dart';
import 'package:pos/services/product_attribute_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/formatter.dart';

class TambahProduk extends StatefulWidget {
  const TambahProduk({Key? key}) : super(key: key);

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

class _TambahProdukState extends State<TambahProduk> {
  final ProductServices services = ProductServices();
  final ProductAttributeServices attrServices = ProductAttributeServices();
  final _formKey = GlobalKey<FormState>();

  String? makeToMethod = "make_to_stock";
  int? outletId;

  List<Category>? categories;
  List<ProductAttribute>? attributes;
  bool _isLoadingAttributes = false;
  bool _isLoading = false;

  final TextEditingController _kodeProduk = TextEditingController();
  final TextEditingController _namaProduk = TextEditingController();
  final TextEditingController _hargaProduk = TextEditingController();
  final TextEditingController _hargaPokokPembelian = TextEditingController();
  final TextEditingController _stokProduk = TextEditingController(text: "0");
  final TextEditingController _minStockAlertProduk = TextEditingController();
  final TextEditingController _jmlProdukPerBundling = TextEditingController();
  final TextEditingController _bundleServiceFee = TextEditingController(
    text: "0",
  );

  ImageData? _image;
  bool _status = true;
  String _selectedCostingMethod = 'weighted_average';
  String _selectedProductType = 'single';
  String _selectedUnitOfMeasure = 'pcs';
  Category? _selectedCategory;

  bool _hasVariants = false;
  List<int> _selectedAttributeIds = [];
  List<Map<String, dynamic>> _variants = [];
  Map<int, List<int>> _selectedAttributeValueIds = {};

  bool _isStockTracked = true;

  bool _hasTieredPricing = false;
  List<Map<String, dynamic>> _pricingTiers = [];

  List<Map<String, dynamic>> _bundleItems = [];
  List<Product> _availableProducts = []; // Untuk dropdown bundle items
  bool _bundleStockOverride = false;
  final TextEditingController _bundleStockLimit = TextEditingController();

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

  @override
  void initState() {
    super.initState();
    _fetchMakeToMethod();
    _fetchCategory();
    _fetchAttributes();
    _fetchAvailableProducts();
  }

  void _fetchAvailableProducts() async {
    try {
      final outlet = await MainServices().getOutlet();
      final result = await ProductServices().fetchProducts('for-list');
      if (mounted) {
        setState(() {
          _availableProducts = result;
          outletId = outlet?.id;
        });
      }
    } catch (e) {
      debugPrint('Error fetching products: $e');
    }
  }

  int _calculateMaxPossibleBundles() {
    if (_bundleItems.isEmpty) return 0;

    int maxBundles = 999999999; // PHP_INT_MAX equivalent

    for (var bundleItem in _bundleItems) {
      final productId = bundleItem['product_id'];
      final variantId = bundleItem['variant_id'];
      final quantity = bundleItem['quantity'] ?? 1.0;

      if (productId == null) continue;

      final product = _availableProducts.firstWhere(
        (p) => p.id == productId,
        orElse:
            () =>
                _availableProducts.isNotEmpty
                    ? _availableProducts.first
                    : Product(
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
                    ),
      );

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
        itemStock =
            product.getInventoryForOutlet(outletId!)!.currentStock.toInt();
      }

      // Hitung max bundles dari item ini
      int itemMaxBundles = (itemStock / quantity).floor();
      maxBundles = maxBundles < itemMaxBundles ? maxBundles : itemMaxBundles;
    }

    return maxBundles;
  }

  // 4. TAMBAHKAN LOGIC CALCULATE DEFAULT PRICE
  double _calculateBundleDefaultPrice() {
    double totalItemsPrice = 0;

    for (var bundleItem in _bundleItems) {
      final productId = bundleItem['product_id'];
      final variantId = bundleItem['variant_id'];
      final quantity = bundleItem['quantity'] ?? 1.0;

      if (productId != null) {
        final product = _availableProducts.firstWhere(
          (p) => p.id == productId,
          orElse: () => _availableProducts.first,
        );

        double itemPrice = 0;

        if (variantId != null && product.variants != null) {
          final variant = product.variants!.firstWhere(
            (v) => v.id == variantId,
            orElse: () => product.variants!.first,
          );
          itemPrice = variant.inventory.sellingPrice;
        } else {
          itemPrice =
              product.getInventoryForOutlet(outletId!)?.sellingPrice ?? 0;
        }

        totalItemsPrice += itemPrice * quantity;
      }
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

  // 5. TAMBAHKAN WIDGET BUILD BUNDLE SECTION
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

        // Bundle Service Fee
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

        // Bundle Items Form
        BundleItemsForm(
          bundleItems: _bundleItems,
          availableProducts: _availableProducts,
          onChanged: (items) {
            setState(() {
              _bundleItems = items;
              _updateBundleDefaultPrice(); // Auto-update price

              // ✅ VALIDASI STOCK LIMIT SAAT ITEMS BERUBAH
              if (_bundleStockOverride && _bundleStockLimit.text.isNotEmpty) {
                final maxPossible = _calculateMaxPossibleBundles();
                final currentLimit =
                    int.tryParse(_bundleStockLimit.text.replaceAll('.', '')) ??
                    0;

                if (currentLimit > maxPossible) {
                  // Auto-adjust ke max possible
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

        // 🎯 TAMBAHAN: Override Harga Jual Bundle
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

        // Preview Calculated Price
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

        // // ✅ STOCK OVERRIDE SECTION
        // const SizedBox(height: 20),
        // const Divider(),
        // const SizedBox(height: 20),

        // Text(
        //   'Pengaturan Stok Bundle',
        //   style: TextStyle(
        //     fontSize: 16,
        //     fontWeight: FontWeight.w600,
        //     color: Colors.grey[800],
        //   ),
        // ),
        // const SizedBox(height: 12),

        // Container(
        //   padding: const EdgeInsets.all(16),
        //   decoration: BoxDecoration(
        //     color:
        //         _bundleStockOverride
        //             ? Colors.orange.withOpacity(0.1)
        //             : Colors.grey.withOpacity(0.05),
        //     borderRadius: BorderRadius.circular(12),
        //     border: Border.all(
        //       color:
        //           _bundleStockOverride
        //               ? Colors.orange.withOpacity(0.3)
        //               : Colors.grey.withOpacity(0.2),
        //     ),
        //   ),
        //   child: Row(
        //     children: [
        //       Icon(
        //         _bundleStockOverride ? Icons.edit : Icons.auto_awesome,
        //         color: _bundleStockOverride ? Colors.orange : Colors.grey[600],
        //       ),
        //       const SizedBox(width: 12),
        //       Expanded(
        //         child: Column(
        //           crossAxisAlignment: CrossAxisAlignment.start,
        //           children: [
        //             Text(
        //               'Batasi Stok Bundle',
        //               style: TextStyle(
        //                 fontSize: 16,
        //                 fontWeight: FontWeight.w600,
        //                 color:
        //                     _bundleStockOverride
        //                         ? Colors.orange[800]
        //                         : Colors.grey[600],
        //               ),
        //             ),
        //             Text(
        //               _bundleStockOverride
        //                   ? 'Stok bundle dibatasi manual (tidak otomatis)'
        //                   : 'Stok bundle dihitung otomatis dari item',
        //               style: TextStyle(
        //                 fontSize: 12,
        //                 color:
        //                     _bundleStockOverride
        //                         ? Colors.orange[600]
        //                         : Colors.grey[500],
        //               ),
        //             ),
        //           ],
        //         ),
        //       ),
        //       Switch(
        //         value: _bundleStockOverride,
        //         onChanged: (value) {
        //           setState(() {
        //             _bundleStockOverride = value;
        //           });
        //         },
        //         activeColor: Colors.orange,
        //         activeTrackColor: Colors.orange.shade200,
        //       ),
        //     ],
        //   ),
        // ),

        // if (_bundleStockOverride) ...[
        //   const SizedBox(height: 16),

        //   // ✅ TAMPILKAN MAX POSSIBLE BUNDLES
        //   Container(
        //     padding: const EdgeInsets.all(12),
        //     decoration: BoxDecoration(
        //       color: Colors.blue.withOpacity(0.1),
        //       borderRadius: BorderRadius.circular(8),
        //       border: Border.all(color: Colors.blue.withOpacity(0.3)),
        //     ),
        //     child: Row(
        //       children: [
        //         Icon(Icons.inventory, color: Colors.blue[700], size: 20),
        //         const SizedBox(width: 8),
        //         Expanded(
        //           child: Column(
        //             crossAxisAlignment: CrossAxisAlignment.start,
        //             children: [
        //               Text(
        //                 'Maksimal Bundle yang Bisa Dibuat',
        //                 style: TextStyle(
        //                   fontSize: 12,
        //                   fontWeight: FontWeight.w600,
        //                   color: Colors.blue[800],
        //                 ),
        //               ),
        //               const SizedBox(height: 4),
        //               Text(
        //                 '${_calculateMaxPossibleBundles()} bundle',
        //                 style: TextStyle(
        //                   fontSize: 16,
        //                   fontWeight: FontWeight.bold,
        //                   color: Colors.blue[900],
        //                 ),
        //               ),
        //               const SizedBox(height: 2),
        //               Text(
        //                 'Berdasarkan stock items yang tersedia',
        //                 style: TextStyle(
        //                   fontSize: 10,
        //                   color: Colors.blue[600],
        //                   fontStyle: FontStyle.italic,
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),

        //   const SizedBox(height: 16),

        //   // ✅ FIELD DENGAN VALIDASI
        //   _buildTextField(
        //     controller: _bundleStockLimit,
        //     label: "Batasan Stok Bundle",
        //     hint: "Contoh: 50",
        //     keyboardType: TextInputType.number,
        //     isNominal: true,
        //   ),

        //   const SizedBox(height: 8),

        //   // ✅ INFO & WARNING
        //   Container(
        //     padding: const EdgeInsets.all(8),
        //     decoration: BoxDecoration(
        //       color: Colors.orange.withOpacity(0.1),
        //       borderRadius: BorderRadius.circular(6),
        //       border: Border.all(color: Colors.orange.withOpacity(0.3)),
        //     ),
        //     child: Row(
        //       crossAxisAlignment: CrossAxisAlignment.start,
        //       children: [
        //         Icon(Icons.warning_amber, size: 16, color: Colors.orange[700]),
        //         const SizedBox(width: 6),
        //         Expanded(
        //           child: Text(
        //             'Batasan tidak boleh melebihi ${_calculateMaxPossibleBundles()} bundle (kapasitas maksimal dari items)',
        //             style: TextStyle(fontSize: 11, color: Colors.orange[800]),
        //           ),
        //         ),
        //       ],
        //     ),
        //   ),
        // ],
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

  void _fetchCategory() async {
    final result = await CategoryServices().fetchCategories();
    List<Category> filteredCategories = result.toList();
    if (mounted) {
      setState(() {
        categories = filteredCategories;
      });
    }
  }

  Future<void> _fetchAttributes() async {
    setState(() {
      _isLoadingAttributes = true;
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
      debugPrint('Error fetching attributes: $e');
      if (mounted) {
        setState(() {
          _isLoadingAttributes = false;
        });
      }
    }
  }

  Future<void> _navigateToManageAttributes() async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ManageProductAttributes()),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('Memuat atribut terbaru...'),
            ],
          ),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.cyan,
        ),
      );

      await _fetchAttributes();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Atribut berhasil dimuat'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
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
      setState(() => _image = imageData);
    }
  }

  Future<void> _pickVariantImage(Map<String, dynamic> variant) async {
    final imageData = await _pickImageCrossPlatform();
    if (imageData != null) {
      setState(() {
        variant['image_data'] = imageData;
      });
    }
  }

  void _generateVariants() {
    if (_selectedAttributeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih atribut terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedAttributeValueIds.isEmpty) {
      setState(() {
        _variants.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pilih minimal satu nilai untuk setiap atribut yang Anda gunakan.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    List<List<ProductAttributeValue>> listsToCombine = [];
    setState(() {
      _variants.clear();
    });

    List<ProductAttribute> selectedAttrs =
        attributes!
            .where((attr) => _selectedAttributeIds.contains(attr.id))
            .toList();

    for (var attr in selectedAttrs) {
      List<int>? valueIdsToKeep = _selectedAttributeValueIds[attr.id];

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

    if (listsToCombine.isEmpty) {
      setState(() {
        _variants.clear();
      });
      return;
    }

    List<List<ProductAttributeValue>> combinations = _generateCombinations(
      listsToCombine,
    );

    for (var combination in combinations) {
      String variantName = combination.map((v) => v.value).join(' - ');
      String skuSuffix = combination
          .map((v) => v.value.toUpperCase())
          .join('-');

      Map<String, dynamic> attributeValues = {};
      for (var value in combination) {
        attributeValues[value.attributeId.toString()] = value.id;
      }

      _variants.add({
        'sku': '${_namaProduk.text}-$skuSuffix',
        'variant_name': variantName,
        'price': null,
        'cost_price': null,
        'stock': 0.0,
        'min_stock_alert': null,
        'image_data': null,
        'attribute_values': attributeValues,
        'controllers': {
          'price': TextEditingController(),
          'cost_price': TextEditingController(),
          'stock': TextEditingController(text: '0'),
          'min_stock_alert': TextEditingController(),
        },
        // 🎯 TAMBAHAN untuk Tiered Pricing per Variant
        'has_tiered_pricing': false,
        'pricing_tiers': <Map<String, dynamic>>[],
      });
    }

    setState(() {});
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

        // ✅ VALIDASI STOCK OVERRIDE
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

          // if (requestedLimit <= 0) {
          //   ScaffoldMessenger.of(context).showSnackBar(
          //     const SnackBar(
          //       content: Text('Batasan stock bundle harus lebih dari 0'),
          //       backgroundColor: Colors.orange,
          //     ),
          //   );
          //   return;
          // }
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
                bool variantHasTieredPricing = v['has_tiered_pricing'] ?? false;

                // PERBAIKAN DI SINI: Samakan dengan logika Edit
                List<Map<String, dynamic>> variantTiers = [];
                if (v['pricing_tiers'] != null) {
                  // Lakukan mapping manual untuk menghindari error type mismatch
                  variantTiers =
                      (v['pricing_tiers'] as List)
                          .map((e) => e as Map<String, dynamic>)
                          .toList();
                }

                List<Map<String, dynamic>>? variantTieredPricingData;
                if (variantHasTieredPricing && variantTiers.isNotEmpty) {
                  variantTieredPricingData =
                      variantTiers.map((tier) {
                        return {
                          // Pada Tambah Produk, tidak ada 'id' karena data baru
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

        // Tiered pricing untuk single product (tidak berubah)
        List<Map<String, dynamic>>? tieredPricingData;
        if (_hasTieredPricing && _pricingTiers.isNotEmpty) {
          tieredPricingData =
              _pricingTiers.map((tier) {
                return {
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
                  'product_id': item['product_id'],
                  'variant_id': item['variant_id'],
                  'quantity': item['quantity'] ?? 1.0,
                  'notes': item['notes'] ?? '',
                };
              }).toList();
        }

        String? makeToMethod = await MainServices().getMakeToMethod();

        print("product type : $_selectedProductType");
        final result = await services.addProduct(
          kodeProduk: _kodeProduk.text,
          namaProduk: _namaProduk.text,
          category: _selectedCategory,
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

        if (result['success']) {
          await flushbar(
            context,
            "Berhasil menambah produk",
            Color(0xFF10B981),
            Icons.check_circle,
          );
          if (mounted) Navigator.pop(context, true);
        } else {
          flushbar(
            context,
            result['message'],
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

  Widget _buildAttributeValueSelector() {
    final selectedAttributes =
        attributes!
            .where((attr) => _selectedAttributeIds.contains(attr.id))
            .toList();

    if (selectedAttributes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Pilih Nilai Varian:',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        ...selectedAttributes.expand((attribute) {
          return [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                attribute.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.blueGrey,
                ),
              ),
            ),
            ...attribute.values.map((value) {
              final isSelected =
                  _selectedAttributeValueIds[attribute.id]?.contains(
                    value.id,
                  ) ??
                  false;

              return CheckboxListTile(
                title: Text(value.value),
                value: isSelected,
                onChanged: (bool? checked) {
                  setState(() {
                    if (checked == true) {
                      _selectedAttributeValueIds
                          .putIfAbsent(attribute.id, () => [])
                          .add(value.id);
                    } else {
                      _selectedAttributeValueIds[attribute.id]?.remove(
                        value.id,
                      );
                      if (_selectedAttributeValueIds[attribute.id]?.isEmpty ??
                          false) {
                        _selectedAttributeValueIds.remove(attribute.id);
                      }
                    }
                    _generateVariants();
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
              );
            }),
            const Divider(),
          ];
        }),
      ],
    );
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
                        _image?.hasImage == true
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
                      _image?.hasImage == true
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (kIsWeb && _image!.bytes != null)
                                  Image.memory(
                                    _image!.bytes!,
                                    fit: BoxFit.cover,
                                  )
                                else if (!kIsWeb && _image!.file != null)
                                  Image.file(_image!.file!, fit: BoxFit.cover),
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
                          : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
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
              if (_image?.hasImage == true) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: () => setState(() => _image = null),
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                _hasVariants
                    ? Colors.cyan.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  _hasVariants
                      ? Colors.cyan.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                _hasVariants ? Icons.check_circle : Icons.inventory_2_outlined,
                color: _hasVariants ? Colors.cyan : Colors.grey[600],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Produk dengan Variasi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color:
                            _hasVariants ? Colors.cyan[800] : Colors.grey[600],
                      ),
                    ),
                    Text(
                      _hasVariants
                          ? 'Produk ini memiliki variasi (temperatur, toping, dll)'
                          : 'Aktifkan jika produk memiliki variasi',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            _hasVariants ? Colors.cyan[600] : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _hasVariants,
                onChanged: (value) {
                  setState(() {
                    if (_namaProduk.text == "") {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Nama Produk harus diisi dulu.'),
                        ),
                      );
                      return;
                    }
                    _hasVariants = value;
                    if (!value) {
                      _variants.clear();
                      _selectedAttributeIds.clear();
                    }
                  });
                },
                activeColor: Colors.white,
                activeTrackColor: Colors.cyan,
              ),
            ],
          ),
        ),
        if (_hasVariants) ...[
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pilih Atribut Variasi',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                ),
              ),
              GestureDetector(
                onTap: _navigateToManageAttributes,
                child: const Text(
                  "Buat Atribut",
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isLoadingAttributes)
            Container(
              padding: const EdgeInsets.all(16),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Memuat atribut...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          else if (attributes != null && attributes!.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  attributes!.map((attr) {
                    bool isSelected = _selectedAttributeIds.contains(attr.id);
                    return FilterChip(
                      label: Text(attr.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedAttributeIds.add(attr.id);
                          } else {
                            _selectedAttributeIds.remove(attr.id);
                          }
                          _variants.clear();
                        });
                      },
                      selectedColor: Colors.cyan.withOpacity(0.2),
                      checkmarkColor: Colors.cyan,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.cyan[800] : Colors.grey[700],
                      ),
                    );
                  }).toList(),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Text(
                      'Belum ada atribut tersedia. Buat atribut terlebih dahulu.',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                  TextButton(
                    onPressed: _navigateToManageAttributes,
                    child: const Text(
                      'BUAT ATRIBUT',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  _selectedAttributeIds.isEmpty ? null : _generateVariants,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate Variasi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.cyan,
                side: const BorderSide(color: Colors.cyan),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          _buildAttributeValueSelector(),
          if (_variants.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Daftar Variasi (${_variants.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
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
    bool hasTieredPricing = variant['has_tiered_pricing'] ?? false;
    List<Map<String, dynamic>> variantTiers = variant['pricing_tiers'] ?? [];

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
              GestureDetector(
                onTap: () => _pickVariantImage(variant),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color:
                        variantImage?.hasImage == true
                            ? Colors.transparent
                            : Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                  ),
                  child:
                      variantImage?.hasImage == true
                          ? ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child:
                                kIsWeb && variantImage!.bytes != null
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

          // 🎯 TIERED PRICING untuk VARIANT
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
                        (tier['min_quantity'] as TextEditingController)
                            .dispose();
                        (tier['price'] as TextEditingController).dispose();
                      }
                      variant['pricing_tiers'] = [];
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
            ...List.generate(variantTiers.length, (tierIndex) {
              var tier = variantTiers[tierIndex];
              return _buildVariantTierRow(variant, tier, tierIndex);
            }),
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
    // List<Map<String, dynamic>> variantTiers = variant['pricing_tiers'];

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
              if (tierIndex > 0)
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
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13),
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                      trailingSymbol: '',
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Harga',
                    hintText: '5000',
                    prefixText: 'Rp ',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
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
      List<Map<String, dynamic>> tiers = variant['pricing_tiers'] ?? [];
      tiers.add({
        'min_quantity': TextEditingController(),
        'price': TextEditingController(),
      });
      variant['pricing_tiers'] = tiers;
    });
  }

  void _removeVariantTier(Map<String, dynamic> variant, int tierIndex) {
    setState(() {
      List<Map<String, dynamic>> tiers = variant['pricing_tiers'];
      (tiers[tierIndex]['min_quantity'] as TextEditingController).dispose();
      (tiers[tierIndex]['price'] as TextEditingController).dispose();
      tiers.removeAt(tierIndex);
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
                      _addTier();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.cyan),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Tambah Produk',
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
                  categories != null && categories!.isNotEmpty
                      ? _buildDropdown<Category>(
                        label: "Kategori",
                        value: _selectedCategory,
                        hint: "Pilih kategori produk",
                        items:
                            categories!.map<DropdownMenuItem<Category>>((
                              Category category,
                            ) {
                              return DropdownMenuItem<Category>(
                                value: category,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Text(category.name ?? ""),
                                ),
                              );
                            }).toList(),
                        onChanged: (Category? newValue) {
                          setState(() {
                            _selectedCategory = newValue;
                          });
                        },
                      )
                      : Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber,
                              color: Colors.orange,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Tidak ada kategori tersedia',
                                style: TextStyle(color: Colors.orange[800]),
                              ),
                            ),
                          ],
                        ),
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
                  // TAMBAHKAN INI SETELAH _buildDropdown<String> untuk Metode Perhitungan HPP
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
                        // Reset variant & tiered pricing jika pilih bundle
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

                  const SizedBox(height: 20),
                  if (makeToMethod == "make_to_stock")
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color:
                            _isStockTracked
                                ? Colors.blue.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              _isStockTracked
                                  ? Colors.blue.withOpacity(0.3)
                                  : Colors.grey.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  _isStockTracked
                                      ? Colors.blue.withOpacity(0.2)
                                      : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _isStockTracked
                                  ? Icons.inventory_2
                                  : Icons.inventory_2_outlined,
                              color:
                                  _isStockTracked
                                      ? Colors.blue
                                      : Colors.grey[600],
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Penggunaan Stok',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        _isStockTracked
                                            ? Colors.blue[800]
                                            : Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _isStockTracked
                                      ? 'Stok produk akan dilacak secara otomatis'
                                      : 'Untuk produk jasa atau produk tanpa stok fisik',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        _isStockTracked
                                            ? Colors.blue[600]
                                            : Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isStockTracked,
                            onChanged: (value) {
                              setState(() {
                                _isStockTracked = value;
                                if (!value) {
                                  _stokProduk.clear();
                                  _minStockAlertProduk.clear();
                                }
                              });
                            },
                            activeColor: Colors.white,
                            activeTrackColor: Colors.blue,
                          ),
                        ],
                      ),
                    ),
                  if (!_isStockTracked) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.orange.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Produk ini tidak akan memiliki pencatatan stok dan tidak akan berkurang saat dijual',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              if (_selectedProductType == "bundle")
                _buildBundleSection()
              else ...[
                _buildVariantsSection(),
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
                _hasVariants ? Center() : _buildTieredPricingSection(),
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
                      const Icon(Icons.add_circle_outline, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        _isLoading ? "Menambahkan Produk..." : "Tambah Produk",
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

  @override
  void dispose() {
    _kodeProduk.dispose();
    _namaProduk.dispose();
    _hargaProduk.dispose();
    _hargaPokokPembelian.dispose();
    _stokProduk.dispose();
    _minStockAlertProduk.dispose();
    _jmlProdukPerBundling.dispose();

    // Dispose variant controllers
    for (var variant in _variants) {
      (variant['controllers']['price'] as TextEditingController).dispose();
      (variant['controllers']['cost_price'] as TextEditingController).dispose();
      (variant['controllers']['stock'] as TextEditingController).dispose();
      (variant['controllers']['min_stock_alert'] as TextEditingController)
          .dispose();

      // 🎯 Dispose tiered pricing controllers untuk variant
      List<Map<String, dynamic>> variantTiers = variant['pricing_tiers'] ?? [];
      for (var tier in variantTiers) {
        (tier['min_quantity'] as TextEditingController).dispose();
        (tier['price'] as TextEditingController).dispose();
      }
    }

    // Dispose tiered pricing controllers untuk single product
    for (var tier in _pricingTiers) {
      (tier['min_quantity'] as TextEditingController).dispose();
      (tier['price'] as TextEditingController).dispose();
    }

    // Dispose bundle items controllers
    for (var bundleItem in _bundleItems) {
      (bundleItem['controllers']['quantity'] as TextEditingController)
          .dispose();
      (bundleItem['controllers']['notes'] as TextEditingController).dispose();
    }

    _bundleServiceFee.dispose();
    _bundleStockLimit.dispose();

    super.dispose();
  }
}
