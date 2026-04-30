import 'package:flutter/material.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/formatter.dart';

class BuyXGetYConfigWidget extends StatefulWidget {
  // final String promotionType;
  // final String discountType;
  final List<Map<String, dynamic>> initialSelectedProducts;
  final Function(List<Map<String, dynamic>>) onProductsSelected;

  const BuyXGetYConfigWidget({
    Key? key,
    // required this.promotionType,
    // required this.discountType,
    required this.initialSelectedProducts,
    required this.onProductsSelected,
  }) : super(key: key);

  @override
  State<BuyXGetYConfigWidget> createState() => _BuyXGetYConfigWidgetState();
}

class _BuyXGetYConfigWidgetState extends State<BuyXGetYConfigWidget> {
  final ProductServices _productServices = ProductServices();
  final TextEditingController _searchController = TextEditingController();

  List<Product> _allProducts = [];
  Map<int, Category> _categoriesMap = {};
  Map<int, List<Product>> _productsByCategory = {};
  List<Map<String, dynamic>> _selectedProducts = [];

  bool _isLoading = true;
  String _searchQuery = '';
  String _sortBy = 'name'; // name, price_asc, price_desc, category
  bool _groupByCategory = true;
  Set<int> _expandedCategories = {};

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
      final result = await _productServices.fetchProducts('for-list');

      final products = result;

      setState(() {
        _allProducts = products;
        _groupProductsByCategory();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Terjadi kesalahan: $e');
    }
  }

  void _groupProductsByCategory() {
    _productsByCategory.clear();
    _categoriesMap.clear();

    for (var product in _allProducts) {
      final categoryId = product.categoryId ?? 0;

      if (!_productsByCategory.containsKey(categoryId)) {
        _productsByCategory[categoryId] = [];
      }
      _productsByCategory[categoryId]!.add(product);

      // Store category info
      if (product.category != null) {
        _categoriesMap[categoryId] = product.category!;
      }
    }

    // Auto expand categories that have selected products
    _expandedCategories.clear();
    for (var selected in _selectedProducts) {
      final productId = selected['product_id'];
      final product = _allProducts.firstWhere(
        (p) => p.id == productId,
        orElse: () => _allProducts.first,
      );
      if (product.categoryId != null) {
        _expandedCategories.add(product.categoryId!);
      }
    }
  }

  List<Product> _getFilteredProducts() {
    var products = List<Product>.from(_allProducts);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      products =
          products.where((p) {
            final name = p.namaProduct.toLowerCase();
            final query = _searchQuery.toLowerCase();
            return name.contains(query);
          }).toList();
    }

    // Apply sorting
    switch (_sortBy) {
      case 'name':
        products.sort((a, b) => a.namaProduct.compareTo(b.namaProduct));
        break;
      case 'price_asc':
        products.sort(
          (a, b) => (a.defaultSellingPrice).compareTo(b.defaultSellingPrice),
        );
        break;
      case 'price_desc':
        products.sort(
          (a, b) => (b.defaultSellingPrice).compareTo(a.defaultSellingPrice),
        );
        break;
      case 'category':
        products.sort((a, b) {
          final catA = a.category?.name ?? '';
          final catB = b.category?.name ?? '';
          if (catA == catB) {
            return a.namaProduct.compareTo(b.namaProduct);
          }
          return catA.compareTo(catB);
        });
        break;
    }

    return products;
  }

  bool _isProductSelected(int productId, int? variantId) {
    return _selectedProducts.any(
      (p) => p['product_id'] == productId && p['variant_id'] == variantId,
    );
  }

  void _toggleProduct(Product product, {int? variantId, String? variantName}) {
    setState(() {
      final isSelected = _isProductSelected(product.id, variantId);

      if (isSelected) {
        _selectedProducts.removeWhere(
          (p) => p['product_id'] == product.id && p['variant_id'] == variantId,
        );
      } else {
        _selectedProducts.add({
          'product_id': product.id,
          'product_name': product.namaProduct,
          'variant_id': variantId,
          'variant_name': variantName,
          'image': product.image,
          'price': product.defaultSellingPrice,

          // For buy_x_get_y, these will be configured later
          'buy_quantity': null,
          'get_quantity': null,
          'free_product_id': null,
          'free_product_name': null,
          'free_variant_id': null,
          'free_variant_name': null,
        });
      }

      widget.onProductsSelected(_selectedProducts);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search & Filter Bar
        _buildSearchAndFilterBar(),

        // Selected Count Badge
        if (_selectedProducts.isNotEmpty) _buildSelectedBadge(),

        // Content
        Expanded(
          child:
              _isLoading
                  ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
                  )
                  : _groupByCategory
                  ? _buildGroupedByCategory()
                  : _buildFlatList(),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          // Search Field
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari produk...',
              prefixIcon: const Icon(Icons.search, color: Color(0xFF00BCD4)),
              suffixIcon:
                  _searchQuery.isNotEmpty
                      ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                      : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: (value) {
              setState(() => _searchQuery = value);
            },
          ),

          const SizedBox(height: 12),

          // Filter & Sort Row
          Row(
            children: [
              // Group by Category Toggle
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() => _groupByCategory = !_groupByCategory);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _groupByCategory
                              ? const Color(0xFF00BCD4)
                              : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            _groupByCategory
                                ? const Color(0xFF00BCD4)
                                : Colors.grey[300]!,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.category,
                          size: 16,
                          color:
                              _groupByCategory
                                  ? Colors.white
                                  : Colors.grey[700],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Group by Category',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color:
                                _groupByCategory
                                    ? Colors.white
                                    : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Sort Dropdown
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _sortBy,
                      isExpanded: true,
                      icon: const Icon(Icons.sort, size: 18),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'name',
                          child: Text('Sort: Name'),
                        ),
                        DropdownMenuItem(
                          value: 'price_asc',
                          child: Text('Sort: Price ↑'),
                        ),
                        DropdownMenuItem(
                          value: 'price_desc',
                          child: Text('Sort: Price ↓'),
                        ),
                        DropdownMenuItem(
                          value: 'category',
                          child: Text('Sort: Category'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _sortBy = value);
                        }
                      },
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

  Widget _buildSelectedBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 20),
          const SizedBox(width: 8),
          Text(
            '${_selectedProducts.length} produk dipilih',
            style: const TextStyle(
              color: Color(0xFF065F46),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () {
              setState(() {
                _selectedProducts.clear();
                widget.onProductsSelected(_selectedProducts);
              });
            },
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: Color(0xFFEF4444),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupedByCategory() {
    final filteredProducts = _getFilteredProducts();

    // Re-group filtered products
    Map<int, List<Product>> groupedProducts = {};
    for (var product in filteredProducts) {
      final categoryId = product.categoryId ?? 0;
      if (!groupedProducts.containsKey(categoryId)) {
        groupedProducts[categoryId] = [];
      }
      groupedProducts[categoryId]!.add(product);
    }

    final sortedCategoryIds =
        groupedProducts.keys.toList()..sort((a, b) {
          final catA = _categoriesMap[a]?.name ?? 'Uncategorized';
          final catB = _categoriesMap[b]?.name ?? 'Uncategorized';
          return catA.compareTo(catB);
        });

    if (sortedCategoryIds.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: sortedCategoryIds.length,
      itemBuilder: (context, index) {
        final categoryId = sortedCategoryIds[index];
        final products = groupedProducts[categoryId]!;
        final category = _categoriesMap[categoryId];
        final isExpanded = _expandedCategories.contains(categoryId);

        return _buildCategorySection(
          categoryId: categoryId,
          categoryName: category?.name ?? 'Uncategorized',
          products: products,
          isExpanded: isExpanded,
        );
      },
    );
  }

  Widget _buildCategorySection({
    required int categoryId,
    required String categoryName,
    required List<Product> products,
    required bool isExpanded,
  }) {
    final selectedCount =
        products.where((p) {
          return _selectedProducts.any((s) => s['product_id'] == p.id);
        }).length;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedCategories.remove(categoryId);
                } else {
                  _expandedCategories.add(categoryId);
                }
              });
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey[50],
              child: Row(
                children: [
                  Icon(
                    isExpanded ? Icons.expand_more : Icons.chevron_right,
                    color: const Color(0xFF00BCD4),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      categoryName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0F2F1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${products.length} item',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00838F),
                      ),
                    ),
                  ),
                  if (selectedCount > 0) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$selectedCount ✓',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isExpanded)
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              itemBuilder: (context, index) {
                return _buildProductItem(products[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildFlatList() {
    final filteredProducts = _getFilteredProducts();

    if (filteredProducts.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: filteredProducts.length,
      itemBuilder: (context, index) {
        return _buildProductItem(filteredProducts[index]);
      },
    );
  }

  Widget _buildProductItem(Product product) {
    final hasVariants =
        product.variants != null && product.variants!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          // Main Product
          InkWell(
            onTap: hasVariants ? null : () => _toggleProduct(product),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // Checkbox
                  if (!hasVariants)
                    Checkbox(
                      value: _isProductSelected(product.id, null),
                      onChanged: (value) => _toggleProduct(product),
                      activeColor: const Color(0xFF00BCD4),
                    ),

                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child:
                        product.image != null
                            ? Image.network(
                              product.image!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) => _buildPlaceholderImage(),
                            )
                            : _buildPlaceholderImage(),
                  ),

                  const SizedBox(width: 12),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.namaProduct,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1A202C),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rp ${formatNumber(product.inventory?.sellingPrice)}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF00BCD4),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (hasVariants) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${product.variants!.length} varian',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Expand icon for variants
                  if (hasVariants)
                    const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
                ],
              ),
            ),
          ),

          // Variants
          if (hasVariants)
            ...product.variants!.map((variant) {
              return InkWell(
                onTap:
                    () => _toggleProduct(
                      product,
                      variantId: variant.id,
                      variantName: variant.variantName,
                    ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  margin: const EdgeInsets.only(left: 24),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    border: Border(top: BorderSide(color: Colors.grey[200]!)),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _isProductSelected(product.id, variant.id),
                        onChanged:
                            (value) => _toggleProduct(
                              product,
                              variantId: variant.id,
                              variantName: variant.variantName,
                            ),
                        activeColor: const Color(0xFF00BCD4),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              variant.variantName,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF374151),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Rp ${formatNumber(variant.inventory.sellingPrice)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF00BCD4),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.inventory_2, color: Colors.grey, size: 30),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Produk tidak ditemukan',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba kata kunci lain',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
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
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
