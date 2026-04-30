import 'package:flutter/material.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:intl/intl.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/price_variant_display.dart';

class ProductPickerWidget extends StatefulWidget {
  final String promotionType;
  final String discountType;
  final List<Map<String, dynamic>> initialSelectedProducts;
  final Function(List<Map<String, dynamic>>) onProductsSelected;

  const ProductPickerWidget({
    Key? key,
    required this.promotionType,
    required this.discountType,
    required this.initialSelectedProducts,
    required this.onProductsSelected,
  }) : super(key: key);

  @override
  State<ProductPickerWidget> createState() => _ProductPickerWidgetState();
}

class _ProductPickerWidgetState extends State<ProductPickerWidget> {
  final ProductServices _productServices = ProductServices();
  final TextEditingController _searchController = TextEditingController();

  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  List<Map<String, dynamic>> _selectedProducts = [];

  bool _isLoading = false;
  String? _selectedCategory;
  List<String> _categories = [];

  // Cyan Color Scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color lightCyan = Color(0xFFB2EBF2);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    _selectedProducts = List.from(widget.initialSelectedProducts);
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);

    try {
      final products = await _productServices.fetchProducts('for-kasir');

      final categorySet = <String>{};
      for (var product in products) {
        if (product.category != null && product.category!.name!.isNotEmpty) {
          categorySet.add(product.category?.name ?? "Kategori");
        }
      }

      setState(() {
        _allProducts = products.where((p) => p.isActive).toList();
        _filteredProducts = _allProducts;
        _categories = categorySet.toList()..sort();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Gagal memuat produk: $e');
    }
  }

  void _filterProducts() {
    setState(() {
      _filteredProducts =
          _allProducts.where((product) {
            bool matchSearch = true;
            if (_searchController.text.isNotEmpty) {
              final search = _searchController.text.toLowerCase();
              matchSearch =
                  product.namaProduct.toLowerCase().contains(search) ||
                  (product.kodeProduct?.toLowerCase().contains(search) ??
                      false);
            }

            bool matchCategory = true;
            if (_selectedCategory != null) {
              matchCategory = product.category?.name == _selectedCategory;
            }

            return matchSearch && matchCategory;
          }).toList();
    });
  }

  void _toggleProduct(Product product, {ProductVariant? variant}) {
    setState(() {
      final existingIndex = _selectedProducts.indexWhere(
        (item) =>
            item['product_id'] == product.id &&
            (variant == null || item['variant_id'] == variant.id),
      );

      if (existingIndex >= 0) {
        _selectedProducts.removeAt(existingIndex);
      } else {
        _selectedProducts.add({
          'product_id': product.id,
          'product_name': product.namaProduct,
          'variant_id': variant?.id,
          'variant_name': variant?.variantName,
          'price':
              variant?.inventory.sellingPrice ?? product.defaultSellingPrice,
          'image': variant?.image ?? product.image,
          if (widget.discountType == 'buy_x_get_y') ...{
            'buy_quantity': null,
            'get_quantity': null,
            'free_product_id': null,
            'free_variant_id': null,
          },
        });
      }

      widget.onProductsSelected(_selectedProducts);
    });
  }

  bool _isProductSelected(Product product, {ProductVariant? variant}) {
    return _selectedProducts.any(
      (item) =>
          item['product_id'] == product.id &&
          (variant == null || item['variant_id'] == variant.id),
    );
  }

  void _showProductVariants(Product product) {
    if (product.variants == null || product.variants!.isEmpty) {
      _toggleProduct(product);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setModalState) => Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: DraggableScrollableSheet(
                    initialChildSize: 0.7,
                    minChildSize: 0.5,
                    maxChildSize: 0.95,
                    expand: false,
                    builder:
                        (context, scrollController) => Column(
                          children: [
                            // Header
                            Container(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                16,
                                24,
                                20,
                              ),
                              decoration: BoxDecoration(
                                color: backgroundCyan,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                              child: Column(
                                children: [
                                  // Drag Handle
                                  Container(
                                    width: 48,
                                    height: 5,
                                    decoration: BoxDecoration(
                                      color: primaryCyan.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  // Title
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: primaryCyan.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.inventory_2_outlined,
                                          color: primaryCyan,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.namaProduct,
                                              style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: darkCyan,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Pilih varian produk',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[600],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Variants List
                            Expanded(
                              child: ListView.builder(
                                controller: scrollController,
                                padding: const EdgeInsets.all(20),
                                itemCount: product.variants!.length,
                                itemBuilder: (context, index) {
                                  final variant = product.variants![index];
                                  final isSelected = _isProductSelected(
                                    product,
                                    variant: variant,
                                  );

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? primaryCyan
                                                : Colors.grey[200]!,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      boxShadow:
                                          isSelected
                                              ? [
                                                BoxShadow(
                                                  color: primaryCyan
                                                      .withOpacity(0.2),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ]
                                              : [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.04),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                    ),
                                    child: InkWell(
                                      onTap: () {
                                        _toggleProduct(
                                          product,
                                          variant: variant,
                                        );
                                        if (!mounted) return;
                                        // Update modal state untuk UI langsung berubah
                                        setModalState(() {});
                                        // Update parent widget state untuk data tersimpan
                                        setState(() {});
                                      },
                                      borderRadius: BorderRadius.circular(16),
                                      child: Padding(
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          children: [
                                            // Variant Image
                                            Container(
                                              width: 70,
                                              height: 70,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                color: backgroundCyan,
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child:
                                                    variant.image != null
                                                        ? Image.network(
                                                          variant.image!,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (
                                                                _,
                                                                __,
                                                                ___,
                                                              ) => const Icon(
                                                                Icons
                                                                    .image_not_supported_outlined,
                                                                color:
                                                                    primaryCyan,
                                                                size: 32,
                                                              ),
                                                        )
                                                        : const Icon(
                                                          Icons
                                                              .inventory_2_outlined,
                                                          color: primaryCyan,
                                                          size: 32,
                                                        ),
                                              ),
                                            ),
                                            const SizedBox(width: 14),

                                            // Variant Info
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    variant.variantName,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF263238),
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 8,
                                                                vertical: 4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: lightCyan,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  6,
                                                                ),
                                                          ),
                                                          child: Text(
                                                            'SKU: ${variant.sku}',
                                                            style:
                                                                const TextStyle(
                                                                  fontSize: 11,
                                                                  color:
                                                                      darkCyan,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                      ...[
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 8,
                                                                vertical: 4,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                Colors
                                                                    .grey[100],
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  6,
                                                                ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .inventory_outlined,
                                                                size: 12,
                                                                color:
                                                                    Colors
                                                                        .grey[700],
                                                              ),
                                                              const SizedBox(
                                                                width: 4,
                                                              ),
                                                              Text(
                                                                '${variant.inventory.currentStock.toStringAsFixed(0)}',
                                                                style: TextStyle(
                                                                  fontSize: 11,
                                                                  color:
                                                                      Colors
                                                                          .grey[700],
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    'Rp ${NumberFormat('#,###').format(variant.inventory.sellingPrice)}',
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: primaryCyan,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Checkbox
                                            Container(
                                              width: 28,
                                              height: 28,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color:
                                                    isSelected
                                                        ? primaryCyan
                                                        : Colors.transparent,
                                                border: Border.all(
                                                  color:
                                                      isSelected
                                                          ? primaryCyan
                                                          : Colors.grey[400]!,
                                                  width: 2,
                                                ),
                                              ),
                                              child:
                                                  isSelected
                                                      ? const Icon(
                                                        Icons.check,
                                                        size: 18,
                                                        color: Colors.white,
                                                      )
                                                      : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                  ),
                ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search & Filter Bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: backgroundCyan,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primaryCyan.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Search Field
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari produk atau SKU...',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: primaryCyan,
                          size: 24,
                        ),
                        suffixIcon:
                            _searchController.text.isNotEmpty
                                ? IconButton(
                                  icon: Icon(
                                    Icons.clear_rounded,
                                    color: Colors.grey[400],
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    _filterProducts();
                                  },
                                )
                                : null,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      onChanged: (_) => _filterProducts(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Filter Button
                Container(
                  decoration: BoxDecoration(
                    color:
                        _selectedCategory != null ? primaryCyan : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color:
                            _selectedCategory != null
                                ? primaryCyan.withOpacity(0.3)
                                : Colors.black.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: PopupMenuButton<String>(
                    icon: Icon(
                      Icons.filter_list_rounded,
                      color:
                          _selectedCategory != null
                              ? Colors.white
                              : primaryCyan,
                      size: 24,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    offset: const Offset(0, 8),
                    onSelected: (value) {
                      setState(() {
                        _selectedCategory = value == 'all' ? null : value;
                        _filterProducts();
                      });
                    },
                    itemBuilder:
                        (context) => [
                          PopupMenuItem(
                            value: 'all',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.apps_rounded,
                                  size: 20,
                                  color:
                                      _selectedCategory == null
                                          ? primaryCyan
                                          : Colors.grey[600],
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Semua Kategori',
                                  style: TextStyle(
                                    fontWeight:
                                        _selectedCategory == null
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                    color:
                                        _selectedCategory == null
                                            ? primaryCyan
                                            : Colors.grey[800],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(),
                          ..._categories.map(
                            (category) => PopupMenuItem(
                              value: category,
                              child: Row(
                                children: [
                                  Icon(
                                    _selectedCategory == category
                                        ? Icons.check_circle_rounded
                                        : Icons.circle_outlined,
                                    size: 20,
                                    color:
                                        _selectedCategory == category
                                            ? primaryCyan
                                            : Colors.grey[400],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      category,
                                      style: TextStyle(
                                        fontWeight:
                                            _selectedCategory == category
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                        color:
                                            _selectedCategory == category
                                                ? primaryCyan
                                                : Colors.grey[800],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Selected Products Summary
          if (_selectedProducts.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: primaryCyan, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: primaryCyan.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: backgroundCyan,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_circle_rounded,
                      color: primaryCyan,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_selectedProducts.length} Produk Dipilih',
                          style: const TextStyle(
                            color: darkCyan,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Siap untuk ditambahkan',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _selectedProducts.clear();
                        widget.onProductsSelected(_selectedProducts);
                      });
                    },
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    label: const Text('Hapus'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red[400],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Products List
          if (_isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48.0),
                child: Column(
                  children: [
                    const CircularProgressIndicator(
                      color: primaryCyan,
                      strokeWidth: 3,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat produk...',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else if (_filteredProducts.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48.0),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: backgroundCyan,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.search_off_rounded,
                        size: 64,
                        color: primaryCyan,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Produk tidak ditemukan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkCyan,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Coba kata kunci lain atau ubah filter',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _filteredProducts.length,
              itemBuilder: (context, index) {
                final product = _filteredProducts[index];
                final hasVariants = product.hasVariants();

                bool isAnyVariantSelected = false;
                if (hasVariants) {
                  isAnyVariantSelected = product.variants!.any(
                    (variant) => _isProductSelected(product, variant: variant),
                  );
                } else {
                  isAnyVariantSelected = _isProductSelected(product);
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          isAnyVariantSelected
                              ? primaryCyan
                              : Colors.grey[200]!,
                      width: isAnyVariantSelected ? 2 : 1,
                    ),
                    boxShadow:
                        isAnyVariantSelected
                            ? [
                              BoxShadow(
                                color: primaryCyan.withOpacity(0.15),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                            : [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                  ),
                  child: InkWell(
                    onTap: () {
                      if (hasVariants) {
                        _showProductVariants(product);
                      } else {
                        _toggleProduct(product);
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(
                        children: [
                          // Product Image
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: backgroundCyan,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child:
                                  product.image != null
                                      ? Image.network(
                                        product.image!,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (_, __, ___) => const Icon(
                                              Icons
                                                  .image_not_supported_outlined,
                                              color: primaryCyan,
                                              size: 40,
                                            ),
                                      )
                                      : const Icon(
                                        Icons.inventory_2_outlined,
                                        color: primaryCyan,
                                        size: 40,
                                      ),
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Product Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.namaProduct,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF263238),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (product.kodeProduct != null) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: lightCyan,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      product.kodeProduct!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: darkCyan,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                if (!product.hasVariants())
                                  Text(
                                    'Rp ${NumberFormat('#,###').format(product.defaultSellingPrice)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: primaryCyan,
                                    ),
                                  ),
                                if (product.hasVariants())
                                  Wrap(
                                    children: [
                                      Text(
                                        priceVariantDisplay(product),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: primaryCyan,
                                        ),
                                      ),
                                    ],
                                  ),
                                const SizedBox(height: 8),
                                Wrap(
                                  children: [
                                    if (product.category != null) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: backgroundCyan,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.category_outlined,
                                              size: 12,
                                              color: darkCyan,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              product.category?.name ??
                                                  "Kategori",
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: darkCyan,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                    if (hasVariants) ...[
                                      if (product.category != null)
                                        const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amber[50],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.view_module_outlined,
                                              size: 12,
                                              color: Colors.amber[900],
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              '${product.variants!.length} Varian',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.amber[900],
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Selection Indicator & Action
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (hasVariants && isAnyVariantSelected)
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: primaryCyan,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryCyan.withOpacity(0.4),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                                )
                              else if (!hasVariants)
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color:
                                        isAnyVariantSelected
                                            ? primaryCyan
                                            : Colors.transparent,
                                    border: Border.all(
                                      color:
                                          isAnyVariantSelected
                                              ? primaryCyan
                                              : Colors.grey[400]!,
                                      width: 2,
                                    ),
                                  ),
                                  child:
                                      isAnyVariantSelected
                                          ? const Icon(
                                            Icons.check,
                                            size: 18,
                                            color: Colors.white,
                                          )
                                          : null,
                                )
                              else
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.grey[400]!,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              if (hasVariants) ...[
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: primaryCyan,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryCyan.withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap:
                                          () => _showProductVariants(product),
                                      borderRadius: BorderRadius.circular(8),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        child: Text(
                                          'Pilih',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(message, style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
        backgroundColor: Colors.red[400],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
