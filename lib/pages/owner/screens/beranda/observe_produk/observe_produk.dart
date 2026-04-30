import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/pages/common_widgets/manajemen_product/detail_manajemen_produk.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/price_variant_display.dart';
import 'package:pos/utils/total_variant_display.dart';
import 'package:shimmer/shimmer.dart';

class ObserveProduk extends StatefulWidget {
  const ObserveProduk({super.key});

  @override
  State<ObserveProduk> createState() => _ObserveProdukState();
}

class _ObserveProdukState extends State<ObserveProduk> {
  final ProductServices productServices = ProductServices();
  final OutletService outletServices = OutletService();

  TextEditingController searchController = TextEditingController();

  List<Outlet> outlets = [];
  List<Product> products = [];
  List<Product> _filteredProduct = [];

  bool isLoading = false;
  String _filterQuery = '';
  Outlet? _selectedOutlet;
  String?
  _selectedStatsFilter; // 'lowStock', 'outOfStock', 'hasVariant', 'bundle'

  // Cyan Color Scheme
  static const Color primaryCyan = Colors.cyan;
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints untuk responsiveness
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool _isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= desktopBreakpoint;
  }

  bool _isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= tabletBreakpoint && width < desktopBreakpoint;
  }

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < tabletBreakpoint;
  }

  int _getCrossAxisCount(BuildContext context) {
    if (_isDesktop(context)) return 3;
    if (_isTablet(context)) return 2;
    return 1;
  }

  Future<void> _initializeData() async {
    setState(() => isLoading = true);
    await _fetchOutlets();
    await _fetchProducts();
    setState(() => isLoading = false);
  }

  Future<void> _fetchOutlets() async {
    try {
      final result = await outletServices.getAllOutlets();
      setState(() => outlets = result);
    } catch (e) {
      print('Error fetching outlets: $e');
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final result = await productServices.fetchProducts("for-owner");
      setState(() {
        products = result;
        _filteredProduct = products;
        _applyFilterAndSort();
      });
    } catch (e) {
      print('Error fetching products: $e');
    }
  }

  void _applyFilterAndSort() {
    List<Product> filteredList = products;

    // Filter by outlet
    if (_selectedOutlet != null) {
      filteredList =
          filteredList.where((product) {
            final productInventory = product.getInventoryForOutlet(
              _selectedOutlet!.id,
            );
            return productInventory != null;
          }).toList();
    }

    // Filter by stats category
    if (_selectedStatsFilter != null) {
      filteredList =
          filteredList.where((product) {
            switch (_selectedStatsFilter) {
              case 'lowStock':
                return _isLowStock(product);
              case 'outOfStock':
                return _isOutOfStock(product);
              case 'hasVariant':
                return product.variants != null && product.variants!.isNotEmpty;
              case 'bundle':
                return product.isBundle();
              default:
                return true;
            }
          }).toList();
    }

    // Filter by search query
    if (_filterQuery.isNotEmpty) {
      filteredList =
          filteredList.where((product) {
            return product.namaProduct.toLowerCase().contains(
                  _filterQuery.toLowerCase(),
                ) ||
                product.kodeProduct?.toLowerCase() ==
                    _filterQuery.toLowerCase();
          }).toList();
    }

    setState(() => _filteredProduct = filteredList);
  }

  bool _isLowStock(Product product) {
    if (product.variants != null && product.variants!.isNotEmpty) {
      // Check if any variant has low stock
      return product.variants!.any((variant) {
        final stock = variant.inventory.currentStock;
        final minStock = variant.inventory.minStockAlert;
        return stock > 0 && stock <= minStock;
      });
    } else {
      final stock = product.inventory?.currentStock ?? 0;
      final minStock = product.inventory?.minStockAlert ?? 10;
      return stock > 0 && stock <= minStock;
    }
  }

  bool _isOutOfStock(Product product) {
    if (product.variants != null && product.variants!.isNotEmpty) {
      // Check if any variant is out of stock
      return product.variants!.any((variant) {
        return variant.inventory.currentStock == 0;
      });
    } else {
      final stock = product.inventory?.currentStock ?? 0;
      return stock == 0;
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filterQuery = query;
      _applyFilterAndSort();
    });
  }

  void _onStatsFilterTapped(String? filterType) {
    setState(() {
      // Toggle filter: if same filter is tapped, remove it
      _selectedStatsFilter =
          _selectedStatsFilter == filterType ? null : filterType;
      _applyFilterAndSort();
    });
  }

  void _showOutletFilter() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryCyan.withOpacity(0.1),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryCyan.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.filter_list,
                        color: primaryCyan,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Filter Berdasarkan Outlet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                constraints: BoxConstraints(maxHeight: 400),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    ListTile(
                      leading: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryCyan.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.store, color: primaryCyan),
                      ),
                      title: Text(
                        'Semua Outlet',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing:
                          _selectedOutlet == null
                              ? Icon(Icons.check_circle, color: primaryCyan)
                              : null,
                      onTap: () {
                        setState(() {
                          _selectedOutlet = null;
                          _applyFilterAndSort();
                        });
                        Navigator.pop(context);
                      },
                    ),
                    Divider(height: 1),
                    ...outlets.map((outlet) {
                      bool isSelected = _selectedOutlet?.id == outlet.id;
                      return ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? primaryCyan.withOpacity(0.1)
                                    : Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.storefront,
                            color: isSelected ? primaryCyan : Colors.grey[600],
                          ),
                        ),
                        title: Text(
                          outlet.outletName,
                          style: TextStyle(
                            fontWeight:
                                isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          outlet.streetAddress ?? '',
                          style: TextStyle(fontSize: 12),
                        ),
                        trailing:
                            isSelected
                                ? Icon(Icons.check_circle, color: primaryCyan)
                                : null,
                        onTap: () {
                          setState(() {
                            _selectedOutlet = outlet;
                            _applyFilterAndSort();
                          });
                          Navigator.pop(context);
                        },
                      );
                    }).toList(),
                  ],
                ),
              ),
              SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Map<String, dynamic> _calculateStats() {
    int totalProducts = products.length;
    double totalStockValue = 0;
    int totalVariants = 0;
    int totalBundles = 0;
    int lowStockCount = 0;
    int outOfStockCount = 0;

    for (var product in products) {
      if (product.variants != null && product.variants!.isNotEmpty) {
        totalVariants += product.variants!.length;
        for (var variant in product.variants!) {
          double stock = variant.inventory.currentStock;
          double price = variant.inventory.sellingPrice;
          double minStock = variant.inventory.minStockAlert;
          totalStockValue += stock * price;

          if (stock == 0) outOfStockCount++;
          if (stock > 0 && stock <= minStock) lowStockCount++;
        }
      } else {
        double stock = product.inventory?.currentStock ?? 0;
        double minStock = product.inventory?.minStockAlert ?? 10;
        totalStockValue += stock * (product.inventory?.sellingPrice ?? 0);

        if (stock == 0) outOfStockCount++;
        if (stock > 0 && stock <= minStock) lowStockCount++;
      }

      if (product.isBundle()) {
        totalBundles += 1;
      }
    }

    return {
      'totalProducts': totalProducts,
      'totalStockValue': totalStockValue,
      'totalVariants': totalVariants,
      'totalBundles': totalBundles,
      'lowStockCount': lowStockCount,
      'outOfStockCount': outOfStockCount,
    };
  }

  String _getFilterDisplayName() {
    switch (_selectedStatsFilter) {
      case 'lowStock':
        return 'Stok Rendah';
      case 'outOfStock':
        return 'Stok Habis';
      case 'hasVariant':
        return 'Produk dengan Varian';
      case 'bundle':
        return 'Produk Bundle';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = _isDesktop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isDesktop ? null : OwnerDrawer(currentRoute: 'produk'),
      appBar: _buildAppBar(),
      body: Row(
        children: [
          // Permanent drawer untuk desktop
          if (isDesktop)
            Container(
              width: 280,
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(2, 0),
                  ),
                ],
              ),
              child: OwnerDrawer(currentRoute: 'produk'),
            ),
          // Main content
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final isDesktop = _isDesktop(context);

    return AppBar(
      title: const Text(
        'Observasi Produk Global',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      automaticallyImplyLeading: !isDesktop,
      actions: [
        IconButton(
          icon: Icon(Icons.filter_list, color: Colors.white),
          onPressed: _showOutletFilter,
          tooltip: 'Filter Outlet',
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    final isDesktop = _isDesktop(context);
    final padding = isDesktop ? 32.0 : 16.0;
    final stats = _calculateStats();

    return RefreshIndicator(
      onRefresh: () async {
        _initializeData();
      },
      color: primaryCyan,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(stats),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 16),
              if (_selectedOutlet != null || _selectedStatsFilter != null) ...[
                _buildActiveFilters(),
                const SizedBox(height: 16),
              ],
              isLoading
                  ? _buildLoadingState()
                  : _filteredProduct.isNotEmpty
                  ? _buildProductList()
                  : _buildEmptyState(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> stats) {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    // Desktop/Tablet: Grid layout
    if (isDesktop || isTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: isDesktop ? 4 : 2,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _buildStatCard(
                title: 'Total Produk',
                value: stats['totalProducts'].toString(),
                icon: Icons.inventory_2_outlined,
                color: Color(0xFF10B981),
                filterType: null,
                onTap: () => _onStatsFilterTapped(null), // Reset filter
              ),
              _buildStatCard(
                title: 'Total Varian',
                value: stats['totalVariants'].toString(),
                icon: Icons.widgets_outlined,
                color: Color(0xFF8B5CF6),
                filterType: 'hasVariant',
                onTap: () => _onStatsFilterTapped('hasVariant'),
              ),
              _buildStatCard(
                title: 'Total Bundle',
                value: stats['totalBundles'].toString(),
                icon: Icons.widgets_outlined,
                color: Color(0xFF8B5CF6),
                filterType: 'bundle',
                onTap: () => _onStatsFilterTapped('bundle'),
              ),
              _buildStatCard(
                title: 'Stok Rendah',
                value: stats['lowStockCount'].toString(),
                icon: Icons.warning_amber_outlined,
                color: Color(0xFFF59E0B),
                filterType: 'lowStock',
                onTap: () => _onStatsFilterTapped('lowStock'),
              ),
              _buildStatCard(
                title: 'Stok Habis',
                value: stats['outOfStockCount'].toString(),
                icon: Icons.remove_circle_outline,
                color: Color(0xFFEF4444),
                filterType: 'outOfStock',
                onTap: () => _onStatsFilterTapped('outOfStock'),
              ),
            ],
          ),
          // SizedBox(height: 12),
          // _buildStockValueCard(stats['totalStockValue']),
        ],
      );
    }

    // Mobile: Horizontal scroll
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 130,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(vertical: 8),
            children: [
              _buildStatCard(
                title: 'Total Produk',
                value: stats['totalProducts'].toString(),
                icon: Icons.inventory_2_outlined,
                color: Color(0xFF10B981),
                filterType: null,
                onTap: () => _onStatsFilterTapped(null),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Total Varian',
                value: stats['totalVariants'].toString(),
                icon: Icons.widgets_outlined,
                color: Color(0xFF8B5CF6),
                filterType: 'hasVariant',
                onTap: () => _onStatsFilterTapped('hasVariant'),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Total Bundle',
                value: stats['totalBundles'].toString(),
                icon: Icons.widgets_outlined,
                color: Color(0xFF8B5CF6),
                filterType: 'bundle',
                onTap: () => _onStatsFilterTapped('bundle'),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Stok Rendah',
                value: stats['lowStockCount'].toString(),
                icon: Icons.warning_amber_outlined,
                color: Color(0xFFF59E0B),
                filterType: 'lowStock',
                onTap: () => _onStatsFilterTapped('lowStock'),
              ),
              SizedBox(width: 12),
              _buildStatCard(
                title: 'Stok Habis',
                value: stats['outOfStockCount'].toString(),
                icon: Icons.remove_circle_outline,
                color: Color(0xFFEF4444),
                filterType: 'outOfStock',
                onTap: () => _onStatsFilterTapped('outOfStock'),
              ),
            ],
          ),
        ),
        // SizedBox(height: 12),
        // _buildStockValueCard(stats['totalStockValue']),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    String? filterType,
    VoidCallback? onTap,
  }) {
    final isDesktop = _isDesktop(context);
    final isTablet = _isTablet(context);

    // Total Produk active ketika tidak ada filter stats
    // Card lain active ketika filterType-nya sama dengan _selectedStatsFilter
    final isActive =
        (filterType == null && _selectedStatsFilter == null) ||
        (_selectedStatsFilter == filterType && filterType != null);

    final cardContent = Container(
      width: (isDesktop || isTablet) ? null : 140,
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isActive ? color.withOpacity(0.15) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: isActive ? Border.all(color: color, width: 2) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isActive ? 0.12 : 0.08),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              if (onTap != null)
                Icon(
                  isActive ? Icons.check_circle : Icons.touch_app,
                  size: 16,
                  color: isActive ? color : Colors.grey[400],
                ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isActive ? color : Colors.grey[800],
            ),
          ),
          SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? color : Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: cardContent,
      );
    }

    return cardContent;
  }

  // Widget _buildStockValueCard(double totalStockValue) {
  //   return Container(
  //     width: double.infinity,
  //     padding: EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       gradient: LinearGradient(
  //         colors: [Colors.cyan, Colors.cyan.shade400],
  //         begin: Alignment.topLeft,
  //         end: Alignment.bottomRight,
  //       ),
  //       borderRadius: BorderRadius.circular(10),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Color(0xFF10B981).withOpacity(0.3),
  //           blurRadius: 8,
  //           offset: Offset(0, 3),
  //         ),
  //       ],
  //     ),
  //     child: Row(
  //       children: [
  //         Container(
  //           padding: EdgeInsets.all(10),
  //           decoration: BoxDecoration(
  //             color: Colors.white.withOpacity(0.2),
  //             borderRadius: BorderRadius.circular(10),
  //           ),
  //           child: Icon(
  //             Icons.account_balance_wallet_outlined,
  //             color: Colors.white,
  //             size: 28,
  //           ),
  //         ),
  //         SizedBox(width: 16),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 'Total Nilai Stok',
  //                 style: TextStyle(
  //                   color: Colors.white.withOpacity(0.9),
  //                   fontSize: 12,
  //                   fontWeight: FontWeight.w500,
  //                 ),
  //               ),
  //               SizedBox(height: 4),
  //               FittedBox(
  //                 fit: BoxFit.scaleDown,
  //                 alignment: Alignment.centerLeft,
  //                 child: Text(
  //                   'Rp ${formatter(totalStockValue)}',
  //                   style: TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 20,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildSearchBar() {
    return Container(
      constraints: BoxConstraints(maxWidth: 600),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: searchController,
        onChanged: _onSearchChanged,
        decoration: InputDecoration(
          hintText: 'Cari produk atau kode...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
          prefixIcon: Icon(Icons.search_rounded, color: primaryCyan, size: 24),
          suffixIcon:
              _filterQuery.isNotEmpty
                  ? IconButton(
                    icon: Icon(Icons.clear_rounded, color: Colors.grey[400]),
                    onPressed: () {
                      searchController.clear();
                      _onSearchChanged('');
                    },
                  )
                  : null,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (_selectedOutlet != null)
          _buildFilterChip(
            label: _selectedOutlet!.outletName,
            icon: Icons.store,
            onRemove: () {
              setState(() {
                _selectedOutlet = null;
                _applyFilterAndSort();
              });
            },
          ),
        if (_selectedStatsFilter != null)
          _buildFilterChip(
            label: _getFilterDisplayName(),
            icon: Icons.filter_alt,
            onRemove: () {
              setState(() {
                _selectedStatsFilter = null;
                _applyFilterAndSort();
              });
            },
          ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required VoidCallback onRemove,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: primaryCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryCyan.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: primaryCyan,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, size: 14, color: Colors.white),
          ),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: primaryCyan,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 6),
          InkWell(
            onTap: onRemove,
            child: Icon(Icons.close, size: 16, color: primaryCyan),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    final crossAxisCount = _getCrossAxisCount(context);

    if (crossAxisCount == 1) {
      // Mobile: List view
      return ListView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        itemCount: _filteredProduct.length,
        itemBuilder: (context, index) {
          final product = _filteredProduct[index];
          return _buildProductCard(product);
        },
      );
    } else {
      // Tablet/Desktop: Grid view
      return GridView.builder(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: _filteredProduct.length,
        itemBuilder: (context, index) {
          final product = _filteredProduct[index];
          return _buildProductCard(product);
        },
      );
    }
  }

  Widget _buildProductCard(Product product) {
    double totalStock = 0;
    String priceDisplay = '';

    priceDisplay = priceVariantDisplay(product);
    totalStock = totalVariantDisplay(product);

    Color stockColor =
        totalStock > 10
            ? Color(0xFF10B981)
            : totalStock > 0
            ? Color(0xFFF59E0B)
            : Color(0xFFEF4444);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailManajemenProduk(product: product),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header dengan gambar dan info dasar
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: product.image ?? "",
                      fit: BoxFit.cover,
                      placeholder:
                          (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(color: Colors.grey),
                          ),
                      errorWidget:
                          (context, url, error) => Container(
                            color: Colors.grey[100],
                            child: Icon(
                              Icons.image_not_supported_outlined,
                              color: Colors.grey[400],
                              size: 24,
                            ),
                          ),
                    ),
                  ),
                ),
                SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              product.namaProduct.capitalize(),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (product.variants != null &&
                              product.variants!.isNotEmpty)
                            Container(
                              margin: EdgeInsets.only(left: 6),
                              padding: EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFF8B5CF6).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.widgets,
                                    size: 10,
                                    color: Color(0xFF8B5CF6),
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    '${product.variants!.length}',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF8B5CF6),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (product.kodeProduct != null) ...[
                        SizedBox(height: 3),
                        Text(
                          'Kode: ${product.kodeProduct}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          priceDisplay,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 12),
            Divider(height: 1),
            SizedBox(height: 12),

            // Stock Info
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: stockColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: stockColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: stockColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(Icons.inventory_2, size: 18, color: stockColor),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Stok',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${totalStock.toStringAsFixed(0)} ${product.unitOfMeasure}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: stockColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (product.category != null)
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF3B82F6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.category?.name ?? "-",
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Variants - Only show on mobile
            if (product.variants != null &&
                product.variants!.isNotEmpty &&
                _isMobile(context)) ...[
              SizedBox(height: 12),
              Text(
                'Variasi Produk:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ...product.variants!.take(3).map((variant) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              variant.variantName,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[700],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '(${variant.inventory.currentStock.toStringAsFixed(0)})',
                            style: TextStyle(
                              fontSize: 10,
                              color:
                                  variant.inventory.currentStock > 10
                                      ? Color(0xFF10B981)
                                      : variant.inventory.currentStock > 0
                                      ? Color(0xFFF59E0B)
                                      : Color(0xFFEF4444),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  if (product.variants!.length > 3)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                        color: Color(0xFF8B5CF6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '+${product.variants!.length - 3}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8B5CF6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
            SizedBox(height: 16),
            Text(
              'Memuat data produk...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: backgroundCyan,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _filterQuery.isEmpty && _selectedStatsFilter == null
                    ? Icons.inventory_2_outlined
                    : Icons.search_off_rounded,
                size: 80,
                color: primaryCyan,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _filterQuery.isEmpty && _selectedStatsFilter == null
                  ? 'Belum Ada Produk'
                  : 'Produk Tidak Ditemukan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _filterQuery.isEmpty && _selectedStatsFilter == null
                  ? 'Belum ada produk tersedia'
                  : 'Tidak ada produk yang sesuai dengan filter',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
