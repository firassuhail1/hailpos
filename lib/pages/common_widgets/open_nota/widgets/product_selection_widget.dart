import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/controller/promotion_controller.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/pages/common_widgets/pos/keranjang_pesanan.dart';
import 'package:pos/pages/common_widgets/pos/widgets/variant_selection_widget.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/price_variant_display.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/widgets/promo/promo_badge_widget.dart';
import 'package:provider/provider.dart';

class ProductSelectionModal extends StatefulWidget {
  final Function(Map<String, dynamic>) onProductSelected;

  const ProductSelectionModal({super.key, required this.onProductSelected});

  @override
  State<ProductSelectionModal> createState() => _ProductSelectionModalState();
}

class _ProductSelectionModalState extends State<ProductSelectionModal>
    with SingleTickerProviderStateMixin {
  final SecureStorage storage = SecureStorage();
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _openingCashController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _showClearButton = false;
  bool _startDialogShown = false;

  // ⭐ Tab Controller & Categories
  TabController? _tabController;
  String _selectedCategoryId = 'all';
  List<Map<String, String>> _categories = [];

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        _showClearButton = _searchController.text.isNotEmpty;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final posController = context.read<PosController>();
      final promoController = context.read<PromotionController>();
      posController.setPromotionController(promoController);
      await posController.initialize();

      // ⭐ Setup categories after products loaded
      _setupCategories();
    });
  }

  void _setupCategories() {
    final posController = context.read<PosController>();

    // Extract unique categories
    final categoryMap = <String, String>{};
    for (var product in posController.products) {
      if (product.category != null) {
        categoryMap[product.category!.id.toString()] =
            product.category?.name ?? "-";
      }
    }

    // Create category list with "All" at the beginning
    _categories = [
      {'id': 'all', 'name': 'Semua Produk'},
      ...categoryMap.entries
          .map((e) => {'id': e.key, 'name': e.value})
          .toList(),
    ];

    // Setup tab controller
    if (_categories.isNotEmpty) {
      _tabController = TabController(length: _categories.length, vsync: this);
      _tabController!.addListener(() {
        if (!_tabController!.indexIsChanging) {
          setState(() {
            _selectedCategoryId = _categories[_tabController!.index]['id']!;
            _filterProductsByCategory();
          });
        }
      });

      setState(() {});
    }
  }

  void _filterProductsByCategory() {
    final posController = context.read<PosController>();

    if (_selectedCategoryId == 'all') {
      // Show all products
      posController.filterProducts(_searchController.text);
    } else {
      // Filter by category
      final filtered =
          posController.products.where((product) {
            final matchCategory =
                product.category?.id.toString() == _selectedCategoryId;
            final matchSearch =
                _searchController.text.isEmpty ||
                product.namaProduct.toLowerCase().contains(
                  _searchController.text.toLowerCase(),
                );
            return matchCategory && matchSearch;
          }).toList();

      // Update filtered products
      posController.updateFilteredProducts(filtered);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _qtyController.dispose();
    _openingCashController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _notesController.dispose();
    _tabController?.dispose();
    super.dispose();
  }

  bool _isTabletMode(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600;
  }

  void handleSideEffects(PosController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.message != null) {
        final message = controller.message!;
        final messageType = controller.messageType ?? 'error';

        Color color;
        IconData icon;

        switch (messageType) {
          case 'success':
            color = Color(0xFF10B981);
            icon = Icons.check_circle;
            break;
          case 'warning':
            color = Colors.orange.shade600;
            icon = Icons.warning;
            break;
          default:
            color = Colors.red.shade600;
            icon = Icons.error;
        }

        if (mounted) {
          flushbar(context, message, color, icon);
        }

        controller.reset();
      }

      if (controller.needShowStartDialog && !_startDialogShown) {
        _startDialogShown = true;
        Future.microtask(() {
          if (mounted) {
            _showStartCashierDialog(context);
          }
        });
      }

      if (controller.selectedProductForVariant != null) {
        final product = controller.selectedProductForVariant!;
        controller.clearSelectedProductForVariant();

        Future.microtask(() {
          if (mounted) {
            _showVariantSelectionDialog(context, product, controller);
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PosController>();
    handleSideEffects(controller);

    if (controller.shouldClosePage && !controller.isProcessing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
        controller.resetClosePageFlag();
      });
    }

    final isTablet = _isTabletMode(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.of(context).pop(true);
          }
        },
        child:
            isTablet
                ? _buildTabletLayout(controller)
                : _buildMobileLayout(controller),
      ),
    );
  }

  Widget _buildMobileLayout(PosController controller) {
    return Column(
      children: [
        _buildHeader(),
        _buildTabBar(),
        _buildProductList(controller),
        _buildCartFooter(controller),
      ],
    );
  }

  Widget _buildTabletLayout(PosController controller) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildHeader(),
              _buildTabBar(),
              _buildProductList(controller),
            ],
          ),
        ),
        Container(width: 1, color: Colors.grey[300]),
        Expanded(
          flex: 2,
          child: Container(
            color: Colors.white,
            child: const KeranjangPesanan(isEmbedded: true),
          ),
        ),
      ],
    );
  }

  // void _showVariantSelectionDialog(
  //   BuildContext context,
  //   Product product,
  //   PosController controller,
  // ) {
  //   showDialog(
  //     context: context,
  //     builder:
  //         (context) => VariantSelectionDialog(
  //           product: product,
  //           onVariantSelected: (variant) {
  //             controller.addToCart(product, variant: variant);
  //           },
  //         ),
  //   );
  // }

  Widget _buildHeader() {
    final controller = context.read<PosController>();

    return Container(
      padding: const EdgeInsets.only(top: 30),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Builder(
              builder: (BuildContext innerContext) {
                return IconButton(
                  onPressed: () => Scaffold.of(innerContext).openDrawer(),
                  icon: const Icon(Icons.menu, size: 30),
                  color: Colors.black87,
                );
              },
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  _filterProductsByCategory();
                },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  hintText: 'Cari Produk',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  hintStyle: const TextStyle(fontWeight: FontWeight.w200),
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      width: 0.2,
                      color: Colors.grey,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      width: 1.0,
                      color: Colors.cyan,
                    ),
                  ),
                  suffixIcon:
                      _showClearButton
                          ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              _filterProductsByCategory();
                            },
                            icon: const Icon(
                              Icons.close,
                              color: Colors.black54,
                            ),
                          )
                          : null,
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: controller.products.isEmpty ? null : () {},
              icon: Icon(MdiIcons.barcodeScan),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    if (_tabController == null || _categories.isEmpty) {
      return Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  bottom: BorderSide(color: Colors.cyan, width: 2),
                ),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Semua Produk Tersedia',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.cyan,
            indicatorWeight: 3,
            labelColor: Colors.cyan,
            unselectedLabelColor: Colors.grey[600],
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.normal,
              fontSize: 14,
            ),
            tabs:
                _categories.map((category) {
                  return Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 6),
                        Text(category['name']!),
                      ],
                    ),
                  );
                }).toList(),
          ),
          Divider(height: 1, color: Colors.grey[200]),
        ],
      ),
    );
  }

  Widget _buildProductList(PosController controller) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            controller.isLoading
                ? _buildShimmerGrid()
                : _buildProductGrid(controller),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 9,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.80,
      ),
      itemBuilder: (context, index) => Center(),
    );
  }

  Widget _buildProductGrid(PosController controller) {
    if (controller.filteredProducts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 80,
                color: Colors.grey[300],
              ),
              const SizedBox(height: 16),
              Text(
                'Tidak ada produk',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Belum ada produk di kategori ini',
                style: TextStyle(fontSize: 14, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: controller.filteredProducts.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.80,
      ),
      itemBuilder: (context, index) {
        return _buildProductCard(
          controller,
          controller.filteredProducts[index],
        );
      },
    );
  }

  Widget _buildProductCard(PosController controller, Product product) {
    final cartItems =
        controller.cartItems.where((element) {
          if (element.product.id != product.id) return false;
          if (product.hasVariants()) {
            return element.variant != null;
          } else {
            return element.variant == null;
          }
        }).toList();

    final hasCartItem = cartItems.isNotEmpty;
    final totalQuantity = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.quantity,
    );

    // final promoController = context.watch<PromotionController>();
    // final productPromo = promoController.getBestPromotionForProduct(
    //   product.id,
    //   variantId: null,
    //   price: product.inventory?.sellingPrice,
    // );

    return GestureDetector(
      onTap: () async {
        // ⭐ PERBAIKAN: Handle product tap
        if (product.hasVariants()) {
          // Produk dengan variant - tampilkan dialog pilih variant
          _showVariantSelectionDialog(context, product, controller);
        } else {
          // Produk tanpa variant - langsung add to cart
          controller.addToCart(product);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProductImage(product),
                _buildProductInfo(product),
              ],
            ),
            // if (productPromo != null)
            //   Positioned(
            //     top: 8,
            //     left: 8,
            //     child: PromoBadge(promotion: productPromo, isSmall: true),
            //   ),
            if (hasCartItem && product.hasVariants())
              _buildVariantCartBadge(totalQuantity),
            if (hasCartItem && !product.hasVariants() && cartItems.isNotEmpty)
              _buildCartOverlay(controller, cartItems.first, product),
          ],
        ),
      ),
    );
  }

  // ⭐ TAMBAHKAN: Helper method untuk variant selection
  void _showVariantSelectionDialog(
    BuildContext context,
    Product product,
    PosController controller,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => VariantSelectionDialog(
            product: product,
            onVariantSelected: (variant, quantity) {
              controller.addToCartWithQuantity(
                product,
                variant: variant,
                quantity: quantity,
              );
            },
          ),
    );
  }

  Widget _buildVariantCartBadge(double totalQuantity) {
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.cyan.shade700,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_cart, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            Text(
              totalQuantity.toStringAsFixed(0),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductImage(Product product) {
    return Container(
      width: double.infinity,
      height: 100,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: FittedBox(
          fit: BoxFit.cover,
          child: CachedNetworkImage(
            imageUrl: product.image ?? "",
            placeholder:
                (context, url) => const SizedBox(
                  width: 160,
                  height: 160,
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.cyan),
                  ),
                ),
            errorWidget: (context, url, error) {
              return _buildCategoryErrorPlaceholder(product.category?.name);
            },
            fit: BoxFit.cover,
            width: 160,
            height: 160,
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(Product product) {
    final promoController = context.watch<PromotionController>();
    final productPromo = promoController.getBestPromotionForProduct(
      product.id,
      price: product.inventory?.sellingPrice,
    );

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.namaProduct.capitalize(),
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
          ),
          if (product.hasVariants())
            Text(
              priceVariantDisplay(product),
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          if (!product.hasVariants())
            Text(
              'Rp${NumberFormat("#,###", "id_ID").format(product.inventory?.sellingPrice).replaceAll(",", ".")}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          if (product.hasTieredPricing == true &&
              product.pricingTiers != null &&
              product.pricingTiers!.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: Colors.purple.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.local_offer, size: 10, color: Colors.purple[700]),
                  const SizedBox(width: 3),
                  Text(
                    'Harga Grosir',
                    style: TextStyle(
                      fontSize: 9,
                      color: Colors.purple[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (productPromo != null && productPromo.isFlashSale())
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: FlashSaleTimer(promotion: productPromo),
            ),
          if (product.isStockTracked && !product.hasVariants())
            Text(
              'Stock : ${product.inventory?.availableStock.toStringAsFixed(0)}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          if (!product.isStockTracked)
            const Row(
              children: [
                Text(
                  'Stok : ',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                Icon(Icons.all_inclusive, color: Colors.grey, size: 14),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCartOverlay(
    PosController controller,
    CartItems cartItem,
    Product product,
  ) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 100,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (cartItem.appliedTier != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.local_offer,
                          size: 10,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tier ${cartItem.appliedTier!.minQuantity}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!cartItem.isPlusMinusInvisible)
                      _buildMinusButton(controller, cartItem),
                    const SizedBox(width: 10),
                    _buildQuantityDisplay(controller, cartItem, product),
                    const SizedBox(width: 10),
                    if (!cartItem.isPlusMinusInvisible)
                      _buildPlusButton(controller, cartItem),
                  ],
                ),
                const SizedBox(height: 8),
                if (!cartItem.isPlusMinusInvisible)
                  _buildEditButton(controller, cartItem, product),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMinusButton(PosController controller, CartItems cartItem) {
    return GestureDetector(
      onTap:
          () => controller.updateCartItemQuantity(
            cartItem,
            cartItem.quantity - 1,
          ),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.orange,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: const Icon(Icons.remove, size: 15, color: Colors.white),
      ),
    );
  }

  Widget _buildPlusButton(PosController controller, CartItems cartItem) {
    return GestureDetector(
      onTap:
          () => controller.updateCartItemQuantity(
            cartItem,
            cartItem.quantity + 1,
          ),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: const Icon(Icons.add, size: 15, color: Colors.white),
      ),
    );
  }

  Widget _buildQuantityDisplay(
    PosController controller,
    CartItems cartItem,
    Product product,
  ) {
    return GestureDetector(
      onTap: () => controller.toggleCartItemVisibility(cartItem),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          cartItem.quantity.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildEditButton(
    PosController controller,
    CartItems cartItem,
    Product product,
  ) {
    return GestureDetector(
      onTap: () {
        controller.toggleCartItemVisibility(cartItem);
        _showFormDialogQty(
          cartItem: cartItem,
          product: product,
          controller: controller,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: Colors.cyan[600],
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: const Icon(Icons.edit, color: Colors.white, size: 14),
      ),
    );
  }

  Widget _buildCartFooter(PosController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (controller.isCalculatingPrice)
            Container(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.cyan.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Menghitung harga...',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.shopping_cart_rounded,
                      size: 28,
                      color: Colors.cyan,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        alignment: Alignment.centerLeft,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Rp${NumberFormat("#,###", "id_ID").format(controller.getTotalHarga()).replaceAll(",", ".")}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Row(
                children: [
                  PhysicalModel(
                    color: Colors.white70,
                    elevation: 4,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: controller.clearCart,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 7,
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          size: 26,
                          color: Colors.cyan,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // ElevatedButton(
                  //   onPressed: () async {
                  //     final result = await Navigator.of(context).push(
                  //       MaterialPageRoute(
                  //         builder: (context) => const KeranjangPesanan(),
                  //       ),
                  //     );

                  //     if (result == true) {
                  //       setState(() {});
                  //     }
                  //   },
                  //   style: ElevatedButton.styleFrom(
                  //     backgroundColor: Colors.cyan,
                  //     padding: const EdgeInsets.symmetric(
                  //       vertical: 6,
                  //       horizontal: 14,
                  //     ),
                  //     shape: RoundedRectangleBorder(
                  //       borderRadius: BorderRadius.circular(8),
                  //     ),
                  //     elevation: 3,
                  //   ),
                  //   child: const Text(
                  //     "Lihat Keranjang",
                  //     style: TextStyle(
                  //       fontWeight: FontWeight.bold,
                  //       fontSize: 14,
                  //       color: Colors.white,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showFormDialogQty({
    required CartItems cartItem,
    required Product product,
    required PosController controller,
  }) {
    final focusNode = FocusNode();
    _qtyController.text = cartItem.quantity.toString();

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!focusNode.hasFocus) {
                  FocusScope.of(context).requestFocus(focusNode);
                }
              });

              return AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.edit),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Jumlah Produk',
                        style: TextStyle(fontSize: 20),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                content: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        focusNode: focusNode,
                        decoration: InputDecoration(
                          labelText: 'Jml Produk',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: Colors.cyan,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      if (_qtyController.text.isNotEmpty) {
                        controller.updateCartItemQuantity(
                          cartItem,
                          double.parse(_qtyController.text),
                        );
                      }
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Simpan',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }

  void _showStartCashierDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final controller = context.read<PosController>();
    bool isProcessing = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return PopScope(
              canPop: !isProcessing,
              child: Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 8,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.cyan.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.point_of_sale_rounded,
                                size: 48,
                                color: Colors.cyan.shade700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Mulai Shift Kasir',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Masukkan modal awal untuk memulai shift',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1.5,
                                ),
                              ),
                              child: TextFormField(
                                controller: _openingCashController,
                                keyboardType: TextInputType.number,
                                autofocus: true,
                                enabled: !isProcessing,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                                inputFormatters: [
                                  CurrencyInputFormatter(
                                    thousandSeparator: ThousandSeparator.Period,
                                    mantissaLength: 0,
                                    trailingSymbol: '',
                                  ),
                                ],
                                decoration: InputDecoration(
                                  labelText: 'Modal Awal Kasir',
                                  labelStyle: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 16,
                                      right: 8,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Rp',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  prefixIconConstraints: const BoxConstraints(
                                    minWidth: 0,
                                    minHeight: 0,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  hintText: '0',
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 20,
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Modal awal tidak boleh kosong';
                                  }
                                  final amount = value.replaceAll('.', '');
                                  if (int.tryParse(amount) == null) {
                                    return 'Masukkan nominal yang valid';
                                  }
                                  if (int.parse(amount) < 0) {
                                    return 'Nominal tidak boleh negatif';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Text(
                                  '💡 Tip: Pastikan jumlah uang fisik sesuai',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    onPressed:
                                        isProcessing
                                            ? null
                                            : () {
                                              if (!mounted) return;
                                              Navigator.of(dialogContext).pop();
                                              controller.resetStartDialogFlag();
                                            },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: Colors.grey[300]!,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Batal',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isProcessing
                                                ? Colors.grey
                                                : Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed:
                                        isProcessing
                                            ? null
                                            : () async {
                                              if (formKey.currentState!
                                                  .validate()) {
                                                setDialogState(() {
                                                  isProcessing = true;
                                                });

                                                try {
                                                  String amount =
                                                      _openingCashController
                                                          .text
                                                          .replaceAll('.', '');

                                                  await controller.startCashier(
                                                    amount,
                                                  );

                                                  if (!mounted) return;

                                                  _startDialogShown = false;

                                                  if (Navigator.canPop(
                                                    dialogContext,
                                                  )) {
                                                    Navigator.of(
                                                      dialogContext,
                                                    ).pop();
                                                  }
                                                } catch (e) {
                                                  if (!mounted) return;

                                                  setDialogState(() {
                                                    isProcessing = false;
                                                  });

                                                  if (dialogContext.mounted) {
                                                    ScaffoldMessenger.of(
                                                      dialogContext,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Terjadi kesalahan: $e',
                                                        ),
                                                        backgroundColor:
                                                            Colors.red,
                                                      ),
                                                    );
                                                  }
                                                }
                                              }
                                            },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.cyan.shade700,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    child:
                                        isProcessing
                                            ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(Colors.white),
                                              ),
                                            )
                                            : const Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.play_arrow_rounded,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Mulai Shift',
                                                  style: TextStyle(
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
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      controller.resetStartDialogFlag();
      _openingCashController.clear();
    });
  }

  Widget _buildCategoryErrorPlaceholder(String? categoryName) {
    IconData iconData;
    String label;
    Color color = Colors.grey;

    switch (categoryName?.toLowerCase()) {
      case 'makanan':
        iconData = Icons.fastfood;
        label = 'Makanan';
        color = Colors.orange;
        break;
      case 'minuman':
        iconData = Icons.local_drink;
        label = 'Minuman';
        color = Colors.blue;
        break;
      case 'cemilan':
        iconData = Icons.cookie;
        label = 'Cemilan';
        color = Colors.cyan;
        break;
      case 'peralatan':
        iconData = Icons.handyman;
        label = 'Peralatan';
        color = Colors.teal;
        break;
      default:
        iconData = Icons.category;
        label = 'Tidak Ada Gambar';
        color = Colors.cyan;
        break;
    }
    return Container(
      width: 70,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(iconData, size: 24, color: color),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class ProductSelectionForOpenNota extends StatefulWidget {
  const ProductSelectionForOpenNota({Key? key}) : super(key: key);

  @override
  State<ProductSelectionForOpenNota> createState() =>
      _ProductSelectionForOpenNotaState();
}

class _ProductSelectionForOpenNotaState
    extends State<ProductSelectionForOpenNota> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final posController = context.read<PosController>();
      final promoController = context.read<PromotionController>();

      // Clear cart dulu (fresh start)
      posController.clearCart();

      posController.setPromotionController(promoController);
      await posController.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Item ke Open Nota'),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
      ),
      body: Consumer<PosController>(
        builder: (context, posController, child) {
          // Desktop/Tablet Mode: Side by side
          if (MediaQuery.of(context).size.width >= 600) {
            return Row(
              children: [
                // Product List
                Expanded(
                  flex: 3,
                  child: ProductSelectionModal(
                    onProductSelected: (product) {
                      // Product akan masuk ke cart otomatis
                      // dengan promo & tier pricing
                    },
                  ),
                ),

                // Cart
                Container(width: 1, color: Colors.grey[300]),

                Expanded(
                  flex: 2,
                  child: const KeranjangPesanan(isEmbedded: true),
                ),
              ],
            );
          }

          // Mobile Mode: Full screen product list
          // Cart bisa diakses via floating button
          return Stack(
            children: [
              ProductSelectionModal(onProductSelected: (product) {}),

              // // Floating Cart Button
              // if (posController.cartItems.isNotEmpty)
              //   Positioned(
              //     bottom: 16,
              //     right: 16,
              //     child: FloatingActionButton.extended(
              //       onPressed: () async {
              //         await Navigator.push(
              //           context,
              //           MaterialPageRoute(
              //             builder: (context) => const KeranjangPesanan(),
              //           ),
              //         );
              //       },
              //       backgroundColor: Colors.cyan,
              //       icon: const Icon(Icons.shopping_cart),
              //       label: Text(
              //         '${posController.cartItems.length} Items',
              //         style: const TextStyle(fontWeight: FontWeight.bold),
              //       ),
              //     ),
              //   ),
            ],
          );
        },
      ),

      // Bottom Bar: Confirm button
      bottomNavigationBar: Consumer<PosController>(
        builder: (context, posController, child) {
          if (posController.cartItems.isEmpty) return const SizedBox();

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: ElevatedButton(
                onPressed: () {
                  final items =
                      posController.cartItems.map((e) => e.copyWith()).toList();

                  posController.clearCart(); // ✅ bersihkan dulu
                  Navigator.pop(context, items); // ✅ baru kirim hasil
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Tambahkan ${posController.cartItems.length} Item ke Nota',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
