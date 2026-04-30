import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/OpenNota.dart';
import 'package:pos/models/ProductPricingTier.dart';
import 'package:pos/pages/common_widgets/open_nota/widgets/product_selection_widget.dart';
import 'package:pos/services/open_nota_services.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/formatter.dart';

class EditOpenNotaItemsPage extends StatefulWidget {
  final OpenNota nota;
  final OpenNotaService openNotaService;

  const EditOpenNotaItemsPage({
    Key? key,
    required this.nota,
    required this.openNotaService,
  }) : super(key: key);

  @override
  State<EditOpenNotaItemsPage> createState() => _EditOpenNotaItemsPageState();
}

class _EditOpenNotaItemsPageState extends State<EditOpenNotaItemsPage> {
  late List<CartItems> _items;
  bool _isLoading = false;

  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    print('=== INIT STATE ===');
    print('Transaction items from nota: ${widget.nota.items.length}');

    _items =
        widget.nota.items.toList(); // Langsung ambil, karena sudah CartItems

    // ⭐⭐⭐ CRITICAL: Recalculate tier pricing for all items on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeTierPricingForAllItems();
    });

    print('Items loaded: ${_items.length}');
    for (var item in _items) {
      print(
        '- ${item.product.namaProduct}: qty=${item.quantity}, total=${item.totalHarga}, promo=${item.promoDiscountAmount}',
      );
    }
  }

  // ⭐⭐⭐ NEW METHOD: Initialize tier pricing for items from OpenNota
  void _initializeTierPricingForAllItems() {
    print('\n=== INITIALIZING TIER PRICING ===');

    bool hasChanges = false;

    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];

      // Check if item has pricing tiers
      final pricingTiers =
          item.variant?.pricingTiers ?? item.product.pricingTiers;

      if (pricingTiers == null || pricingTiers.isEmpty) {
        print('${item.product.namaProduct}: No pricing tiers');
        continue;
      }

      // Find applicable tier based on current quantity
      ProductPricingTier? applicableTier;
      final sortedTiers = List<ProductPricingTier>.from(pricingTiers)
        ..sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

      for (var tier in sortedTiers) {
        if (item.quantity >= tier.minQuantity) {
          applicableTier = tier;
          print(
            '${item.product.namaProduct}: Tier applied (min: ${tier.minQuantity}, price: ${tier.price})',
          );
          break;
        }
      }

      // If tier found and not already set, update the item
      if (applicableTier != null && item.appliedTier == null) {
        hasChanges = true;

        // Get base price
        double basePrice = 0;
        if (item.variant?.inventory.sellingPrice != null) {
          basePrice = _parseDouble(item.variant!.inventory.sellingPrice);
        } else if (item.product.inventory?.sellingPrice != null) {
          basePrice = _parseDouble(item.product.inventory!.sellingPrice);
        } else {
          basePrice = _parseDouble(item.product.defaultSellingPrice);
        }

        if (basePrice == 0 && item.inventory?.sellingPrice != null) {
          basePrice = _parseDouble(item.inventory!.sellingPrice);
        }

        // Recalculate with tier pricing
        double effectivePrice = applicableTier.price;
        double subtotalBeforePromo = effectivePrice * item.quantity;

        // Preserve existing promo
        double promoDiscount = item.promoDiscountAmount ?? 0;
        double totalHarga = subtotalBeforePromo - promoDiscount;

        print('  Base: $basePrice → Tier: $effectivePrice');
        print(
          '  Subtotal: $subtotalBeforePromo, Promo: $promoDiscount, Total: $totalHarga',
        );

        // Update item with tier info
        _items[i] = CartItems(
          outletId: item.outletId,
          product: item.product,
          variant: item.variant,
          quantity: item.quantity,
          subtotal: subtotalBeforePromo,
          totalHarga: totalHarga,
          isPlusMinusInvisible: item.isPlusMinusInvisible,
          promoDiscountAmount: promoDiscount,
          promotionId: item.promotionId,
          appliedPromotion: item.appliedPromotion,
          inventory: item.inventory,
          appliedTier: applicableTier, // ⭐ Set the tier
        );
      }
    }

    for (int i = 0; i < _items.length; i++) {
      _recalculateItemPricing(i, _items[i].quantity);
    }

    if (hasChanges) {
      setState(() {
        print('✅ Tier pricing initialized for items');
      });
    } else {
      print('No tier pricing updates needed');
    }
  }

  double get _total =>
      _items.fold(0.0, (total, item) => total + (item.totalHarga ?? 0));

  void _updateQuantity(int index, double newQuantity) {
    if (newQuantity <= 0) {
      _showDeleteConfirmation(index);
      return;
    }

    if (_items[index].variant != null) {
      if (newQuantity > _items[index].variant!.inventory.currentStock) {
        flushbar(
          context,
          "Stok tidak mencukupi",
          Colors.red.shade600,
          Icons.warning,
        );

        return;
      }
    }

    print('\n=== UPDATE QUANTITY ===');
    print('Item: ${_items[index].product.namaProduct}');
    print('Old quantity: ${_items[index].quantity}');
    print('New quantity: $newQuantity');

    setState(() {
      // _reapplyPromotionsToAllItems();
      _recalculateItemPricing(index, newQuantity);
    });
  }

  // Helper function untuk safe parse double
  double _parseDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? defaultValue;
    return defaultValue;
  }

  // Recalculate pricing saat quantity berubah
  void _recalculateItemPricing(int index, double newQuantity) {
    final item = _items[index];

    // Get base price dengan safe parsing
    double basePrice = 0;

    if (item.variant?.inventory.sellingPrice != null) {
      basePrice = _parseDouble(item.variant!.inventory.sellingPrice);
    } else if (item.product.inventory?.sellingPrice != null) {
      basePrice = _parseDouble(item.product.inventory!.sellingPrice);
    } else
      basePrice = _parseDouble(item.product.defaultSellingPrice);

    print('Base Price: $basePrice');

    if (basePrice == 0) {
      print('ERROR: Base price is 0! Check inventory data');
      // Fallback: gunakan dari item.inventory jika ada
      if (item.inventory?.sellingPrice != null) {
        basePrice = _parseDouble(item.inventory!.sellingPrice);
        print('Using inventory selling price: $basePrice');
      }
    }

    // Check tiered pricing
    ProductPricingTier? applicableTier;
    final pricingTiers =
        item.variant?.pricingTiers ?? item.product.pricingTiers;

    print(pricingTiers);
    if (pricingTiers != null && pricingTiers.isNotEmpty) {
      print('Checking ${pricingTiers.length} pricing tiers');
      final sortedTiers = List<ProductPricingTier>.from(pricingTiers)
        ..sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

      for (var tier in sortedTiers) {
        print('Tier: min=${tier.minQuantity}, price=${tier.price}');
        if (newQuantity >= tier.minQuantity) {
          applicableTier = tier;
          print('✓ Applied Tier!');
          break;
        }
      }
    }

    // Effective price setelah tier discount
    double effectivePrice = applicableTier?.price ?? basePrice;
    print('Effective Price: $effectivePrice');

    // Calculate subtotal SEBELUM promo discount
    double subtotalBeforePromo = effectivePrice * newQuantity;
    print('Subtotal before promo: $subtotalBeforePromo');

    // CRITICAL: Handle promo discount dengan benar
    // Promo discount biasanya sudah per total, bukan per item
    // Jadi kita perlu recalculate berdasarkan ratio quantity
    double oldQuantity = item.quantity;
    double oldPromoDiscount = item.promoDiscountAmount ?? 0;
    double newPromoDiscount = 0;

    if (oldPromoDiscount > 0 && oldQuantity > 0) {
      // Hitung promo per item dari data lama
      double promoPerItem = oldPromoDiscount;
      // Apply ke quantity baru
      newPromoDiscount = promoPerItem;
      print('Promo per item: $promoPerItem');
      print('New promo discount: $newPromoDiscount');
    }

    // Calculate final total (subtotal - promo)
    double totalHarga = subtotalBeforePromo - newPromoDiscount;
    print('Total Harga: $totalHarga');

    // Update CartItems
    _items[index] = CartItems(
      outletId: item.outletId,
      product: item.product,
      variant: item.variant,
      quantity: newQuantity,
      subtotal: subtotalBeforePromo, // Subtotal sebelum promo
      totalHarga: totalHarga, // Total setelah promo
      isPlusMinusInvisible: item.isPlusMinusInvisible,
      promoDiscountAmount: newPromoDiscount,
      promotionId: item.promotionId,
      appliedPromotion: item.appliedPromotion,
      inventory: item.inventory,
      appliedTier: applicableTier,
    );

    print('✓ Recalculation done');
  }

  // // ⭐⭐⭐ NEW METHOD: Re-apply promotions to all items
  // Future<void> _reapplyPromotionsToAllItems() async {
  //   if (_items.isEmpty) return;

  //   final promotionController = context.read<PromotionController>();

  //   try {
  //     print('\n=== RE-APPLYING PROMOTIONS ===');

  //     // Convert items to API format
  //     final cartItemsForApi =
  //         _items.map((item) {
  //           return {
  //             'product_id': item.product.id,
  //             'variant_id': item.variant?.id,
  //             'product_name': item.product.namaProduct,
  //             'variant_name': item.variant?.variantName,
  //             'sku': item.variant?.sku ?? item.product.kodeProduct,
  //             'quantity': item.quantity,
  //             'base_price': item.getBasePrice(),
  //             'selling_price': item.getEffectivePrice(),
  //             'cost_price': item.product.inventory?.costPrice ?? 0,
  //             'unit_of_measure': item.product.unitOfMeasure,
  //             'has_tier_discount': item.appliedTier != null,
  //             'tier_min_quantity': item.appliedTier?.minQuantity,
  //             'tier_price': item.appliedTier?.price,
  //             'discount_amount':
  //                 item.appliedTier != null
  //                     ? (item.getBasePrice() - item.getEffectivePrice()) *
  //                         item.quantity
  //                     : 0,
  //           };
  //         }).toList();

  //     print('Calling promotion API with ${cartItemsForApi.length} items');

  //     final result = await promotionController.applyPromotionsToCart(
  //       cartItems: cartItemsForApi,
  //       customerId: null,
  //     );

  //     if (result != null && result.items.isNotEmpty) {
  //       print('✅ Got promotion result with ${result.items.length} items');

  //       setState(() {
  //         for (var i = 0; i < _items.length; i++) {
  //           final cartItem = _items[i];

  //           final resultItem = result.items.firstWhere(
  //             (item) =>
  //                 item['product_id'] == cartItem.product.id &&
  //                 (cartItem.variant == null ||
  //                     item['variant_id'] == cartItem.variant?.id),
  //             orElse: () => <String, dynamic>{},
  //           );

  //           if (resultItem.isNotEmpty) {
  //             print('Updating item ${cartItem.product.namaProduct}:');
  //             print('  Promo discount: ${resultItem['promo_discount_amount']}');
  //             print('  Final price: ${resultItem['final_price']}');

  //             _items[i] = cartItem.copyWith(
  //               promoDiscountAmount: _toDouble(
  //                 resultItem['promo_discount_amount'],
  //               ),
  //               promotionId: resultItem['promotion_id'],
  //               appliedPromotion: resultItem['applied_promotion'],
  //               totalHarga: _toDouble(resultItem['final_price']),
  //             );
  //           }
  //         }
  //       });

  //       print('✅ Promotions re-applied successfully');
  //     } else {
  //       print('⚠️ No promotion result or empty items');
  //     }
  //   } catch (e) {
  //     print('❌ Error re-applying promotions: $e');
  //   }
  // }

  // double _toDouble(dynamic value) {
  //   if (value == null) return 0.0;
  //   if (value is double) return value;
  //   if (value is int) return value.toDouble();
  //   if (value is String) return double.tryParse(value) ?? 0.0;
  //   return 0.0;
  // }

  void _showDeleteConfirmation(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_rounded,
                    color: Colors.red,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Hapus Item', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
            content: Text(
              'Hapus ${_items[index].product.namaProduct} dari nota?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _items.removeAt(index);

                    for (int i = 0; i < _items.length; i++) {
                      _recalculateItemPricing(i, _items[i].quantity);
                    }
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: const [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 12),
                          Expanded(child: Text('Item berhasil dihapus')),
                        ],
                      ),
                      backgroundColor: const Color(0xFF10B981),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
  }

  Future<void> _addNewItem() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProductSelectionForOpenNota(),
      ),
    );

    if (result != null && result is List<CartItems>) {
      print('\n=== ADDING NEW ITEMS ===');
      for (var newItem in result) {
        print('New item: ${newItem.product.namaProduct}');
        print('Quantity: ${newItem.quantity}');
        print('Promo: ${newItem.promoDiscountAmount}');
        print('Total: ${newItem.totalHarga}');
      }

      setState(() => _items.addAll(result));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text('${result.length} item berhasil ditambahkan'),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _saveChanges() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.warning, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Nota harus memiliki minimal 1 item')),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      print('\n=== SAVING CHANGES ===');
      for (var item in _items) {
        print('Item: ${item.product.namaProduct}');
        print('Qty: ${item.quantity}');
        print('Subtotal: ${item.subtotal}');
        print('Promo: ${item.promoDiscountAmount}');
        print('Total: ${item.totalHarga}');
        print('---');
      }

      await widget.openNotaService.updateItems(
        id: widget.nota.id,
        items: _items,
        discount: 0,
        tax: 0,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Items berhasil diupdate')),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      print('Error saving: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('Gagal update items: $e')),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Edit Items',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryCyan,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!_isLoading)
            IconButton(
              icon: const Icon(Icons.check_rounded, color: Colors.white),
              onPressed: _saveChanges,
              tooltip: 'Simpan',
            ),
        ],
      ),
      body:
          _isLoading
              ? _buildLoadingState()
              : Column(
                children: [
                  _buildInfoHeader(currencyFormat),
                  Expanded(
                    child:
                        _items.isEmpty
                            ? _buildEmptyState()
                            : _buildItemsList(currencyFormat),
                  ),
                  _buildBottomActions(currencyFormat),
                ],
              ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            'Menyimpan perubahan...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoHeader(NumberFormat currencyFormat) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryCyan.withOpacity(0.1),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long_rounded,
                      size: 16,
                      color: Colors.grey[700],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.nota.transactionCode,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (widget.nota.customerName != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.nota.customerName!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Total Saat Ini',
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                currencyFormat.format(_total),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryCyan,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: const BoxDecoration(
              color: backgroundCyan,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: primaryCyan,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Belum Ada Item',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkCyan,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tambahkan item untuk melanjutkan',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsList(NumberFormat currencyFormat) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      itemBuilder:
          (context, index) =>
              _buildItemCard(_items[index], index, currencyFormat),
    );
  }

  Widget _buildItemCard(
    CartItems item,
    int index,
    NumberFormat currencyFormat,
  ) {
    // Get base price dengan safe parsing
    double basePrice = 0;

    if (item.variant?.inventory.sellingPrice != null) {
      basePrice = _parseDouble(item.variant!.inventory.sellingPrice);
    } else if (item.product.inventory?.sellingPrice != null) {
      basePrice = _parseDouble(item.product.inventory!.sellingPrice);
    } else
      basePrice = _parseDouble(item.product.defaultSellingPrice);

    final effectivePrice = item.appliedTier?.price ?? basePrice;
    final hasTierDiscount = item.appliedTier != null;
    final hasPromoDiscount = (item.promoDiscountAmount ?? 0) > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Padding(
        padding: const EdgeInsets.all(14),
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
                        item.product.namaProduct,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      if (item.variant != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          item.variant!.variantName,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (hasTierDiscount) ...[
                            Text(
                              currencyFormat.format(basePrice),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[500],
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(height: 2),
                          ],
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (hasTierDiscount)
                                          ? Colors.red.shade50
                                          : primaryCyan.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  currencyFormat.format(effectivePrice),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        (hasTierDiscount)
                                            ? Colors.red.shade700
                                            : primaryCyan,
                                  ),
                                ),
                              ),
                              if (hasTierDiscount) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'Min ${item.appliedTier!.minQuantity.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.orange.shade800,
                                    ),
                                  ),
                                ),
                              ],
                              if (hasPromoDiscount) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'PROMO -${currencyFormat.format(item.promoDiscountAmount)}',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.green.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_rounded, color: Colors.red),
                  onPressed: () => _showDeleteConfirmation(index),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[200]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: primaryCyan),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => _updateQuantity(index, item.quantity - 1),
                        borderRadius: const BorderRadius.horizontal(
                          left: Radius.circular(8),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.remove_rounded,
                            size: 18,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          item.quantity.toStringAsFixed(0),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _updateQuantity(index, item.quantity + 1),
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(8),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: primaryCyan,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatter(item.totalHarga),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActions(NumberFormat currencyFormat) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: primaryCyan.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.shopping_cart_rounded,
                        size: 18,
                        color: primaryCyan,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_items.length} Item',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        'Total: ',
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                      Text(
                        currencyFormat.format(_total),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primaryCyan,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _addNewItem,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text(
                      'Tambah Item',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryCyan,
                      side: const BorderSide(color: primaryCyan, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveChanges,
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text(
                      'Simpan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
