import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/controller/promotion_controller.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/DraftOrder.dart';
import 'package:pos/models/OrderType.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/pages/common_widgets/pos/keranjang_pesanan.dart';
import 'package:pos/pages/common_widgets/pos/widgets/custom_item_dialog_widget.dart';
import 'package:pos/pages/common_widgets/pos/widgets/drawer_widget.dart';
import 'package:pos/pages/common_widgets/pos/widgets/order_type_selector_widget.dart';
import 'package:pos/pages/common_widgets/pos/widgets/variant_selection_widget.dart';
import 'package:pos/services/table_services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/price_variant_display.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/widgets/promo/promo_badge_widget.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class Pos extends StatefulWidget {
  const Pos({super.key});

  @override
  State<Pos> createState() => _PosState();
}

class _PosState extends State<Pos> with TickerProviderStateMixin {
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
  bool _isRefreshing = false; // ⭐ NEW: Refresh state

  // ⭐ Tab Controller & Categories
  TabController? _tabController;
  String _selectedCategoryId = 'all';
  List<Map<String, String>> _categories = [];
  String _lastCategoriesRaw = ""; // Untuk mengecek perubahan data

  // ⭐ Draft Orders State
  List<DraftOrder> _draftOrders = [];
  bool _showDraftPanel = false;

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      setState(() {
        _showClearButton = _searchController.text.isNotEmpty;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initializeData();
    });
  }

  // ⭐ NEW: Fungsi untuk inisialisasi/refresh data
  Future<void> _initializeData() async {
    final posController = context.read<PosController>();
    final promoController = context.read<PromotionController>();

    posController.setPromotionController(promoController);

    // ✅ Initialize akan otomatis load cache dulu, baru fetch API
    await posController.initialize();

    _setupCategories();
    await _loadDraftOrders();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Setiap kali notifyListeners() dipanggil di PosController,
    // fungsi ini akan dipicu (jika menggunakan context.watch)
    _setupCategories();
  }

  // ⭐ TAMBAHKAN: Ekstrak listener ke fungsi terpisah
  void _tabListener() {
    if (!_tabController!.indexIsChanging && mounted) {
      setState(() {
        _selectedCategoryId = _categories[_tabController!.index]['id']!;
        _filterProductsByCategory();
      });
    }
  }

  // ⭐ NEW: Fungsi untuk refresh manual
  Future<void> _refreshData() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
      _lastCategoriesRaw = "";
      _categories = [];
    });

    try {
      final posController = context.read<PosController>();

      // Dispose tab controller sebelum refresh
      _tabController?.removeListener(_tabListener);
      _tabController?.dispose();
      _tabController = null;

      // ⚡ Gunakan method refresh baru yang lebih cepat
      await posController.initialize();

      _setupCategories();

      await _loadDraftOrders();
    } catch (e) {
      if (mounted) {
        flushbar(
          context,
          'Gagal memperbarui data: $e',
          Colors.red.shade600,
          Icons.error,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _setupCategories() {
    final posController = context.read<PosController>();

    final categoryMap = <String, String>{};
    for (var product in posController.products) {
      if (product.category != null) {
        categoryMap[product.category!.id.toString()] =
            product.category?.name ?? "-";
      }
    }

    final sortedEntries =
        categoryMap.entries.toList()..sort(
          (a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()),
        );

    final newCategories = [
      {'id': 'all', 'name': 'Semua Produk'},
      ...sortedEntries.map((e) => {'id': e.key, 'name': e.value}).toList(),
    ];

    String currentRaw = newCategories.toString();
    if (currentRaw == _lastCategoriesRaw) return;

    _lastCategoriesRaw = currentRaw;

    // ✅ Simpan selected category ID sebelum reset
    final previousCategoryId = _selectedCategoryId;

    _categories = newCategories;

    // ✅ Cari index yang sesuai dengan kategori yang sedang dipilih
    int initialIndex = newCategories.indexWhere(
      (cat) => cat['id'] == previousCategoryId,
    );
    if (initialIndex < 0) initialIndex = 0;

    _tabController?.removeListener(_tabListener);
    _tabController?.dispose();
    _tabController = TabController(
      length: _categories.length,
      vsync: this,
      initialIndex: initialIndex, // ✅ Restore ke tab yang sama
    );

    _tabController!.addListener(_tabListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
        // ✅ Re-apply filter sesuai kategori yang aktif
        _filterProductsByCategory();
      }
    });
  }

  // void _filterProductsByCategory() {
  //   final posController = context.read<PosController>();

  //   if (_selectedCategoryId == 'all') {
  //     posController.filterProducts(_searchController.text);
  //   } else {
  //     final filtered =
  //         posController.products.where((product) {
  //           final matchCategory =
  //               product.category?.id.toString() == _selectedCategoryId;
  //           final matchSearch =
  //               _searchController.text.isEmpty ||
  //               product.namaProduct.toLowerCase().contains(
  //                 _searchController.text.toLowerCase(),
  //               );
  //           return matchCategory && matchSearch;
  //         }).toList();

  //     posController.updateFilteredProducts(filtered);
  //   }
  // }

  void _filterProductsByCategory() {
    final posController = context.read<PosController>();

    // Jika sedang search, filter dari SEMUA produk tanpa peduli category
    if (_searchController.text.isNotEmpty) {
      posController.filterProducts(_searchController.text);
      return;
    }

    // Jika search kosong, baru filter by category seperti biasa
    if (_selectedCategoryId == 'all') {
      posController.filterProducts('');
    } else {
      final filtered =
          posController.products.where((product) {
            return product.category?.id.toString() == _selectedCategoryId;
          }).toList();

      posController.updateFilteredProducts(filtered);
    }
  }

  Future<void> _loadDraftOrders() async {
    final _draft = await storage.read(key: '_draft_order');
    final List<dynamic> draftJson = json.decode(_draft ?? '[]');
    final List<DraftOrder> draft =
        draftJson.map((e) => DraftOrder.fromJson(e)).toList();

    setState(() {
      _draftOrders = draft;
    });
  }

  void _saveDraftOrder() {
    final controller = context.read<PosController>();

    if (controller.cartItems.isEmpty) {
      flushbar(
        context,
        'Keranjang masih kosong',
        Colors.orange.shade600,
        Icons.warning,
      );
      return;
    }

    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              return AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.save),
                    SizedBox(width: 8),
                    Text('Simpan Sebagai Draft'),
                  ],
                ),
                content: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: _customerNameController,
                          decoration: InputDecoration(
                            labelText: 'Nama Customer (Opsional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.person),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _customerPhoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Nomor HP (Opsional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.phone),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Catatan (Opsional)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            prefixIcon: const Icon(Icons.note),
                            alignLabelWithHint: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      _customerNameController.clear();
                      _customerPhoneController.clear();
                      _notesController.clear();
                      Navigator.pop(context);
                    },
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      final draftItems =
                          controller.cartItems.map((cartItem) {
                            return DraftCartItem(
                              productId: cartItem.product.id.toString(),
                              productName: cartItem.product.namaProduct,
                              sellingPrice:
                                  cartItem.product.hasVariant
                                      ? cartItem
                                              .variant
                                              ?.inventory
                                              .sellingPrice ??
                                          0
                                      : cartItem
                                              .product
                                              .inventory
                                              ?.sellingPrice ??
                                          0,
                              quantity: cartItem.quantity,
                              variantId: cartItem.variant?.id.toString(),
                              variantName: cartItem.variant?.variantName,
                            );
                          }).toList();

                      final newDraft = DraftOrder(
                        id: const Uuid().v4(),
                        customerName:
                            _customerNameController.text.isEmpty
                                ? null
                                : _customerNameController.text,
                        customerPhone:
                            _customerPhoneController.text.isEmpty
                                ? null
                                : _customerPhoneController.text,
                        items: draftItems,
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                        notes: _notesController.text,
                      );

                      Navigator.pop(context);
                      setState(() {
                        _draftOrders.add(newDraft);
                      });

                      await storage.write(
                        key: '_draft_order',
                        value: json.encode(_draftOrders),
                      );

                      _customerNameController.clear();
                      _customerPhoneController.clear();
                      _notesController.clear();

                      if (!mounted) return;
                      Navigator.pop(context);

                      controller.clearCart();
                      flushbar(
                        context,
                        'Draft order berhasil disimpan',
                        Color(0xFF10B981),
                        Icons.check_circle,
                      );
                    },
                    child: const Text(
                      'Simpan Draft',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              );
            },
          ),
    );
  }

  void _loadDraftOrder(DraftOrder draft) {
    final controller = context.read<PosController>();

    if (controller.cartItems.isNotEmpty) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: const Text('Perhatian'),
              content: const Text(
                'Keranjang Anda sudah ada pesanan. Apakah Anda ingin mengganti dengan draft ini?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                  onPressed: () {
                    Navigator.pop(context);
                    _performLoadDraft(draft, controller);
                  },
                  child: const Text(
                    'Ya, Ganti',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
      );
    } else {
      _performLoadDraft(draft, controller);
    }
  }

  void _performLoadDraft(DraftOrder draft, PosController controller) {
    controller.clearCart();

    for (var draftItem in draft.items) {
      final productOrNull = controller.products.firstWhereOrNull(
        (p) => p.id.toString() == draftItem.productId,
      );
      if (productOrNull == null) continue; // skip item yang sudah tidak ada
      final product = productOrNull;

      late dynamic variant;

      if (product.variants != null && product.variants!.isNotEmpty) {
        variant = product.variants!.firstWhere(
          (v) => v.id.toString() == draftItem.variantId,
        );
      } else {
        variant = null;
      }

      for (var i = 0; i < draftItem.quantity; i++) {
        controller.addToCart(product, variant: variant);
      }
    }

    setState(() {
      _showDraftPanel = false;
    });

    flushbar(
      context,
      'Draft order dimuat ke keranjang',
      Color(0xFF10B981),
      Icons.check_circle,
    );
  }

  void _deleteDraftOrder(DraftOrder draft) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hapus Draft'),
            content: Text('Hapus draft "${draft.displayName}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () async {
                  setState(() {
                    _draftOrders.removeWhere((d) => d.id == draft.id);
                    if (_draftOrders.isEmpty) _showDraftPanel = false;
                  });

                  await storage.write(
                    key: '_draft_order',
                    value: json.encode(_draftOrders),
                  );

                  if (!mounted) return;
                  Navigator.pop(context);
                  flushbar(
                    context,
                    'Draft order dihapus',
                    Colors.orange.shade600,
                    Icons.delete,
                  );
                },
                child: const Text(
                  'Hapus',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _qtyController.dispose();
    _openingCashController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _notesController.dispose();
    // ⭐ PERBAIKAN: Remove listener sebelum dispose
    _tabController?.removeListener(_tabListener);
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
      drawer: DrawerWidget(
        controller: controller,
        isShiftOn: controller.isShiftOn,
        attemptEndingCashier:
            (value) => controller.closeCashier(value, context),
        // Update attemptCashIn - gunakan positional parameter
        attemptCashIn:
            (cashAmount, description, [imageFile]) => controller.cashMovement(
              cashAmount,
              description,
              'in',
              imageFile: imageFile,
            ),

        // Update attemptCashOut - gunakan positional parameter
        attemptCashOut:
            (cashAmount, description, [imageFile, category]) =>
                controller.cashMovement(
                  cashAmount,
                  description,
                  'out',
                  imageFile: imageFile,
                  category: category,
                ),
      ),
      body: SafeArea(
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              Navigator.of(context).pop(true);
            }
          },
          child:
              isTablet
                  ? _buildTabletLayout(controller, isTablet)
                  : _buildMobileLayout(controller),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(PosController controller) {
    return Column(
      children: [
        _buildHeader(),
        _buildTabBar(),
        _buildOrderType(controller),
        _buildProductList(controller),
        _buildDraftOrdersBar(controller),
        _buildCartFooter(controller),
      ],
    );
  }

  Widget _buildTabletLayout(PosController controller, bool isTablet) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildHeader(),
              _buildTabBar(),
              _buildOrderType(controller),
              _buildProductList(controller, isTablet: isTablet),
              _buildDraftOrdersBar(controller),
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

  Widget _buildDraftOrdersBar(PosController controller) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Divider(height: 1, color: Colors.grey[300]),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showDraftPanel = !_showDraftPanel;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          _showDraftPanel
                              ? Colors.cyan.shade50
                              : Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            _showDraftPanel ? Colors.cyan : Colors.grey[300]!,
                        width: _showDraftPanel ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.drafts,
                          color:
                              _showDraftPanel ? Colors.cyan : Colors.grey[600],
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Draft (${_draftOrders.length})',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color:
                                _showDraftPanel
                                    ? Colors.cyan
                                    : Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _saveDraftOrder,
                  icon: const Icon(Icons.save, size: 16),
                  label: const Text(
                    'Simpan Draft',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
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
          ),
          if (_showDraftPanel && _draftOrders.isNotEmpty)
            Container(
              color: Colors.grey[50],
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _draftOrders.length,
                itemBuilder: (context, index) {
                  final draft = _draftOrders[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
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
                                      draft.displayName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${draft.totalItems} item - Rp${NumberFormat("#,###", "id_ID").format(draft.totalPrice).replaceAll(",", ".")}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    Text(
                                      DateFormat(
                                        'dd MMM HH:mm',
                                        'id_ID',
                                      ).format(draft.createdAt),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  IconButton(
                                    iconSize: 18,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => _loadDraftOrder(draft),
                                    icon: const Icon(
                                      Icons.restore,
                                      color: Colors.cyan,
                                    ),
                                    tooltip: 'Muat',
                                  ),
                                  IconButton(
                                    iconSize: 18,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    onPressed: () => _deleteDraftOrder(draft),
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    tooltip: 'Hapus',
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (draft.notes.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'Catatan: ${draft.notes}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          if (_showDraftPanel && _draftOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Belum ada draft order',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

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

  // ⭐ MODIFIED: Header dengan tombol back dan menu dipindahkan ke kanan
  Widget _buildHeader() {
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // ⭐ NEW: Tombol Back
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back, size: 28),
              color: Colors.black87,
              tooltip: 'Kembali',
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
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                _filterProductsByCategory();
                              });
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
            // ⭐ Tombol refresh
            IconButton(
              onPressed: _isRefreshing ? null : _refreshData,
              icon:
                  _isRefreshing
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.cyan,
                          ),
                        ),
                      )
                      : const Icon(Icons.refresh),
              color: Colors.cyan,
              tooltip: 'Refresh Data',
            ),
            // ⭐ Tombol Menu (Drawer) - dipindahkan ke kanan
            Builder(
              builder: (BuildContext innerContext) {
                return IconButton(
                  onPressed: () => Scaffold.of(innerContext).openDrawer(),
                  icon: const Icon(Icons.menu, size: 28),
                  color: Colors.black87,
                  tooltip: 'Menu',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ⭐ MODIFIED: Tab bar dengan tabs yang di-center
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
          // ⭐ CENTER: Membungkus TabBar dengan Center
          Center(
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment:
                  TabAlignment
                      .center, // ⭐ NEW: Alignment center untuk Flutter 3.16+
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
          ),
          Divider(height: 1, color: Colors.grey[200]),
        ],
      ),
    );
  }

  Widget _buildOrderType(PosController controller) {
    // final controller = context.read<PosController>();

    return Padding(
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
      child: OrderTypeSelector(
        selected: controller.orderType,
        onChanged: (type) {
          setState(() {
            controller.setOrderType(type);

            if (type == OrderType.dineIn) {
              // Tampilkan Bottom Sheet untuk pilih meja
              _showTablePicker(context);
            }
          });
        },
      ),
    );
  }

  void _showTablePicker(BuildContext context) {
    final controller = context.read<PosController>(); // Ambil controller

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Agar bisa tinggi
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.7, // Tinggi 70% layar
          child: Column(
            children: [
              const Text(
                "Pilih Meja",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // --- BAGIAN LEGEND (KETERANGAN WARNA) ---
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildLegend(Colors.green, "Tersedia"),
                  _buildLegend(Colors.grey, "Terisi"),
                  _buildLegend(Colors.orange, "Dipilih"),
                ],
              ),
              const SizedBox(height: 16),

              Expanded(
                child: FutureBuilder<List<dynamic>>(
                  future: TableService().fetchTables(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting)
                      return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData)
                      return const Center(child: Text("Data Kosong"));

                    final tables = snapshot.data!;

                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3, // 3 kolom biar agak besar
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                          ),
                      itemCount: tables.length,
                      itemBuilder: (context, index) {
                        // <--- INI ITEMBUILDER-NYA
                        final table = tables[index];
                        final bool isOccupied = table['status'] != 'available';
                        final bool isSelected =
                            controller.selectedTableId == table['id'];

                        return GestureDetector(
                          onTap:
                              isOccupied
                                  ? null
                                  : () {
                                    if (isSelected) {
                                      controller.clearTable();
                                    } else {
                                      controller.setTable(
                                        table['id'],
                                        table['table_number'],
                                      );
                                    }
                                    Navigator.pop(context);
                                  },
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? Colors.orange.shade50
                                      : (isOccupied
                                          ? Colors.grey.shade100
                                          : Colors.white),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? Colors.orange
                                        : (isOccupied
                                            ? Colors.grey
                                            : Colors.green),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.table_bar,
                                  color:
                                      isSelected
                                          ? Colors.orange
                                          : (isOccupied
                                              ? Colors.grey
                                              : Colors.green),
                                ),
                                Text(
                                  table['table_number'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  isOccupied
                                      ? "Terisi"
                                      : "${table['capacity']} Pax",
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget kecil untuk keterangan warna
  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildProductList(PosController controller, {bool? isTablet = false}) {
    return Expanded(
      child: RefreshIndicator(
        onRefresh: () async {
          await _refreshData();
        },
        color: Colors.cyan,
        backgroundColor: Colors.white,
        strokeWidth: 3.0,
        child: SingleChildScrollView(
          physics:
              const AlwaysScrollableScrollPhysics(), // ⚡ Penting untuk RefreshIndicator
          child: Column(
            children: [
              const SizedBox(height: 16),

              // // ⚡ Show cache indicator saat menggunakan data cache
              // if (controller.isUsingCachedData)
              //   Container(
              //     margin: const EdgeInsets.symmetric(
              //       horizontal: 16,
              //       vertical: 8,
              //     ),
              //     padding: const EdgeInsets.all(8),
              //     decoration: BoxDecoration(
              //       color: Colors.orange.shade50,
              //       borderRadius: BorderRadius.circular(8),
              //       border: Border.all(color: Colors.orange.shade200),
              //     ),
              //     child: Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         Icon(
              //           Icons.offline_bolt,
              //           size: 16,
              //           color: Colors.orange.shade700,
              //         ),
              //         const SizedBox(width: 8),
              //         Text(
              //           'Menampilkan data offline',
              //           style: TextStyle(
              //             fontSize: 12,
              //             color: Colors.orange.shade700,
              //             fontWeight: FontWeight.w500,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              controller.isLoading && controller.products.isEmpty
                  ? _buildShimmerGrid()
                  : _buildProductGrid(controller, isTablet: isTablet),
              const SizedBox(height: 16),
            ],
          ),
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

  Widget _buildProductGrid(PosController controller, {bool? isTablet = false}) {
    if (controller.filteredProducts.isEmpty) {
      // Jika tidak ada produk, tetap tampilkan Custom Amount Card
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            // Show custom card bahkan saat kosong
            AlignedGridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 1,
              crossAxisCount: isTablet ?? false ? 4 : 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              itemBuilder: (context, index) {
                return _buildCustomAmountCard(controller);
              },
            ),
            const SizedBox(height: 32),
            // Empty state
            Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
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
      );
    }

    return AlignedGridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount:
          controller.filteredProducts.length + 1, // ⭐ +1 untuk custom card
      crossAxisCount: isTablet ?? false ? 4 : 3,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      itemBuilder: (context, index) {
        // ⭐ Item pertama (index 0) adalah Custom Amount Card
        if (index == 0) {
          return _buildCustomAmountCard(controller);
        }

        // ⭐ Product cards dimulai dari index 1
        return _buildProductCard(
          controller,
          controller.filteredProducts[index -
              1], // -1 karena index 0 untuk custom card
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

    final promoController = context.watch<PromotionController>();
    final productPromo = promoController.getBestPromotionForProduct(
      product.id,
      variantId: null,
      price: product.inventory?.sellingPrice,
    );

    return GestureDetector(
      onTap: () => controller.handleProductTap(product),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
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
            if (productPromo != null &&
                productPromo.promotionType != "category")
              Positioned(
                top: 8,
                left: 8,
                child: PromoBadge(promotion: productPromo, isSmall: true),
              ),
            if (hasCartItem && product.hasVariants())
              _buildVariantCartBadge(totalQuantity),
            if (hasCartItem && !product.hasVariants() && cartItems.isNotEmpty)
              _buildCartOverlay(controller, cartItems.first, product),
          ],
        ),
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
      height: 80,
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
              'Rp${NumberFormat("#,###", "id_ID").format(product.inventory?.sellingPrice ?? 0).replaceAll(",", ".")}',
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
              'Stock : ${product.inventory?.availableStock.toStringAsFixed(0) ?? 0}',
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
      height: 80,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                          'Rp${NumberFormat("#,###", "id_ID").format(controller.grandTotal).replaceAll(",", ".")}',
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
                  ElevatedButton(
                    onPressed: () async {
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const KeranjangPesanan(),
                        ),
                      );

                      // ⭐ NEW: Refresh setelah kembali dari keranjang
                      if (result == true && mounted) {
                        await _refreshData();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 3,
                    ),
                    child: const Text(
                      "Lihat Keranjang",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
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
                                                    AlwaysStoppedAnimation(
                                                      Colors.white,
                                                    ),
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

  Widget _buildCustomAmountCard(PosController controller) {
    return GestureDetector(
      onTap: () => showCustomItemDialog(context, controller),
      child: Container(
        height: 170,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade400,
              Colors.purple.shade600,
              Colors.deepPurple.shade700,
            ],
          ),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.purple.shade300, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.shade300.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Main Content
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Text
                  const Text(
                    'Custom Item',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Subtitle dengan badge style
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.touch_app, size: 12, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Tap to add',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Price indicator (konsisten dengan product card)
                  const Text(
                    'Custom Price',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),

            // Badge "NEW" di pojok kanan atas (optional, bisa dihapus)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'NEW',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
      case 'bundling':
        iconData = Icons.business_center;
        label = "Bundle";
        color = Colors.green.shade700;
      case 'peralatan':
        iconData = Icons.handyman;
        label = 'Peralatan';
        color = Colors.teal;
        break;
      default:
        iconData = Icons.photo_size_select_actual;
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
        // border: Border.all(color: color.withOpacity(0.3)),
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

  void showCustomItemDialog(BuildContext context, PosController controller) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) => CustomItemDialog(controller: controller),
    );
  }
}
