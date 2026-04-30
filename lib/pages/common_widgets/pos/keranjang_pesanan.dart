import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/controller/promotion_controller.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/pages/common_widgets/pos/pembayaran.dart';
import 'package:pos/pages/common_widgets/pos/widgets/customer_selector_widget.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:provider/provider.dart';

class KeranjangPesanan extends StatefulWidget {
  final bool isEmbedded; // ⭐ NEW: Flag untuk mode embedded (tablet)

  const KeranjangPesanan({Key? key, this.isEmbedded = false}) : super(key: key);

  @override
  State<KeranjangPesanan> createState() => _KeranjangPesananState();
}

class _KeranjangPesananState extends State<KeranjangPesanan> {
  final currencyFormatter = NumberFormat("#,###", "id_ID");
  bool _isCheckoutVisible = true;
  bool _promoApplied = false;
  final TextEditingController _promoCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyPromotionsOnLoad();
    });
  }

  Future<void> _applyPromotionsOnLoad() async {
    final posController = Provider.of<PosController>(context, listen: false);

    if (posController.cartItems.isEmpty) return;
    if (_promoApplied) return;

    setState(() => _promoApplied = true);
    // await posController.applyPromotionsToCart();
    await posController.applyPromotionsAfterCartUpdate();
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  void handleMessages(PosController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.message != null) {
        Color color;
        IconData icon;

        switch (controller.messageType) {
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
          flushbar(context, controller.message!, color, icon);
        }

        controller.reset();
      }
    });
  }

  void handlePromoMessages(PromotionController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (controller.message != null) {
        Color color;
        IconData icon;

        switch (controller.messageType) {
          case 'success':
            color = Color(0xFF10B981);
            icon = Icons.check_circle;
            break;
          case 'info':
            color = Colors.blue.shade600;
            icon = Icons.info;
            break;
          default:
            color = Colors.red.shade600;
            icon = Icons.error;
        }

        if (mounted) {
          flushbar(context, controller.message!, color, icon);
        }

        controller.resetMessage();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PosController, PromotionController>(
      builder: (context, posController, promoController, child) {
        handleMessages(posController);
        handlePromoMessages(promoController);

        // ⭐ EMBEDDED MODE: Tanpa Scaffold, hanya body
        if (widget.isEmbedded) {
          return _buildEmbeddedCart(posController, promoController);
        }

        // ⭐ STANDALONE MODE: Dengan Scaffold (Mobile)
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: _buildAppBar(posController),
          body: PopScope(
            child: Column(
              children: [
                const CustomerSelector(), // ⭐ selalu di atas
                Expanded(
                  child:
                      posController.cartItems.isEmpty
                          ? _buildEmptyCart()
                          : _buildCartItems(posController, promoController),
                ),
              ],
            ),
          ),
          bottomNavigationBar:
              posController.cartItems.isEmpty
                  ? null
                  : _buildCheckoutSection(posController, promoController),
        );
      },
    );
  }

  // ⭐ NEW: Embedded Cart Layout (untuk Tablet)
  Widget _buildEmbeddedCart(
    PosController posController,
    PromotionController promoController,
  ) {
    if (posController.cartItems.isEmpty) {
      return _buildEmptyCart();
    }

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              Icon(Icons.shopping_cart, color: Colors.cyan[700], size: 24),
              const SizedBox(width: 8),
              const Text(
                'Keranjang Pesanan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              if (posController.cartItems.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                  onPressed: () => _showClearCartDialog(posController),
                ),
            ],
          ),
        ),

        const CustomerSelector(),

        // Content
        Expanded(child: _buildCartItems(posController, promoController)),

        // Checkout Section (Fixed at bottom)
        _buildCheckoutSection(posController, promoController),
      ],
    );
  }

  // ==================== APP BAR ====================

  PreferredSizeWidget _buildAppBar(PosController controller) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      title: const Text(
        'Keranjang Pesanan',
        style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 18),
        onPressed: () => Navigator.pop(context, true),
      ),
      actions: [
        if (controller.cartItems.isNotEmpty)
          IconButton(
            icon: Icon(Icons.delete_outline, color: Colors.red[400]),
            onPressed: () => _showClearCartDialog(controller),
          ),
      ],
    );
  }

  // ==================== EMPTY CART ====================

  Widget _buildEmptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Keranjang Kosong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada produk yang ditambahkan',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
          // ⭐ Only show button in standalone mode
          if (!widget.isEmbedded) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Kembali ke Produk',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ==================== CART ITEMS LIST ====================

  Widget _buildCartItems(
    PosController controller,
    PromotionController promoController,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeaderInfo(controller),

          if (_getTotalSavings(controller.cartItems) > 0)
            _buildTotalSavingsBadge(controller),

          // _buildPromoCodeSection(promoController),

          // ⭐ TAMBAH INI: Free Items Section
          _buildFreeItemsSection(controller),

          ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 8),
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: controller.cartItems.length,
            itemBuilder: (context, index) {
              final item = controller.cartItems[index];
              return _buildCartItemCard(controller, item, index);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(PosController controller) {
    final totalQty = controller.cartItems.fold<double>(
      0,
      (sum, item) => sum + item.quantity,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.cyan.withOpacity(0.1),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.cyan[700], size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Anda memiliki ${controller.cartItems.length} jenis produk (${totalQty.toStringAsFixed(0)} item)',
              style: TextStyle(fontSize: 12, color: Colors.cyan[700]),
            ),
          ),
        ],
      ),
    );
  }

  double _getTotalSavings(List<CartItems> items) {
    double savings = 0;
    for (var item in items) {
      final savingsInfo = item.getSavingsInfo();
      if (savingsInfo['hasSavings']) {
        savings += savingsInfo['savings'];
      }
    }
    return savings;
  }

  Widget _buildTotalSavingsBadge(PosController controller) {
    final totalSavings = _getTotalSavings(controller.cartItems);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.celebration, color: Colors.green[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Total Hemat: Rp${currencyFormatter.format(totalSavings).replaceAll(",", ".")}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.green[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // // ⭐ PROMO CODE SECTION
  // Widget _buildPromoCodeSection(PromotionController promoController) {
  //   final posController = Provider.of<PosController>(context, listen: false);

  //   return Container(
  //     margin: const EdgeInsets.all(16),
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       border: Border.all(color: Colors.grey.shade300),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withOpacity(0.05),
  //           blurRadius: 4,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Row(
  //           children: [
  //             Icon(Icons.local_offer, color: Colors.cyan[700], size: 20),
  //             const SizedBox(width: 8),
  //             const Text(
  //               'Kode Promo',
  //               style: TextStyle(
  //                 fontSize: 14,
  //                 fontWeight: FontWeight.w600,
  //                 color: Colors.black87,
  //               ),
  //             ),
  //           ],
  //         ),
  //         const SizedBox(height: 12),

  //         // Row(
  //         //   children: [
  //         //     Expanded(
  //         //       child: TextField(
  //         //         controller: _promoCodeController,
  //         //         textCapitalization: TextCapitalization.characters,
  //         //         decoration: InputDecoration(
  //         //           hintText: 'Masukkan kode promo',
  //         //           hintStyle: TextStyle(fontSize: 13, color: Colors.grey[400]),
  //         //           filled: true,
  //         //           fillColor: Colors.grey[50],
  //         //           contentPadding: const EdgeInsets.symmetric(
  //         //             horizontal: 12,
  //         //             vertical: 12,
  //         //           ),
  //         //           border: OutlineInputBorder(
  //         //             borderRadius: BorderRadius.circular(8),
  //         //             borderSide: BorderSide(color: Colors.grey.shade300),
  //         //           ),
  //         //           enabledBorder: OutlineInputBorder(
  //         //             borderRadius: BorderRadius.circular(8),
  //         //             borderSide: BorderSide(color: Colors.grey.shade300),
  //         //           ),
  //         //           focusedBorder: OutlineInputBorder(
  //         //             borderRadius: BorderRadius.circular(8),
  //         //             borderSide: BorderSide(
  //         //               color: Colors.cyan.shade600,
  //         //               width: 2,
  //         //             ),
  //         //           ),
  //         //         ),
  //         //       ),
  //         //     ),
  //         //     const SizedBox(width: 8),
  //         //     ElevatedButton(
  //         //       onPressed: () async {
  //         //         if (_promoCodeController.text.isEmpty) {
  //         //           ScaffoldMessenger.of(context).showSnackBar(
  //         //             const SnackBar(content: Text('Masukkan kode promo')),
  //         //           );
  //         //           return;
  //         //         }

  //         //         final success = await promoController.addManualPromoCode(
  //         //           _promoCodeController.text,
  //         //         );

  //         //         if (success) {
  //         //           _promoCodeController.clear();
  //         //           // await posController.applyPromotionsToCart();
  //         //           await posController.applyPromotionsAfterCartUpdate();
  //         //         }
  //         //       },
  //         //       style: ElevatedButton.styleFrom(
  //         //         backgroundColor: Colors.cyan,
  //         //         foregroundColor: Colors.white,
  //         //         padding: const EdgeInsets.symmetric(
  //         //           horizontal: 16,
  //         //           vertical: 12,
  //         //         ),
  //         //         shape: RoundedRectangleBorder(
  //         //           borderRadius: BorderRadius.circular(8),
  //         //         ),
  //         //       ),
  //         //       child: const Text(
  //         //         'Pakai',
  //         //         style: TextStyle(fontWeight: FontWeight.w600),
  //         //       ),
  //         //     ),
  //         //   ],
  //         // ),
  //         if (promoController.manualPromoCodes.isNotEmpty) ...[
  //           const SizedBox(height: 12),
  //           Wrap(
  //             spacing: 8,
  //             runSpacing: 8,
  //             children:
  //                 promoController.manualPromoCodes.map((code) {
  //                   return Chip(
  //                     label: Text(
  //                       code,
  //                       style: const TextStyle(
  //                         fontSize: 12,
  //                         fontWeight: FontWeight.w600,
  //                         color: Colors.white,
  //                       ),
  //                     ),
  //                     backgroundColor: Color(0xFF10B981),
  //                     deleteIcon: const Icon(
  //                       Icons.close,
  //                       size: 16,
  //                       color: Colors.white,
  //                     ),
  //                     onDeleted: () async {
  //                       promoController.removeManualPromoCode(code);
  //                       // await posController.applyPromotionsToCart();
  //                       await posController.applyPromotionsAfterCartUpdate();
  //                     },
  //                   );
  //                 }).toList(),
  //           ),
  //         ],
  //       ],
  //     ),
  //   );
  // }

  // ==================== CART ITEM CARD ====================

  Widget _buildCartItemCard(
    PosController controller,
    CartItems item,
    int index,
  ) {
    final savingsInfo = item.getSavingsInfo();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 16, right: 16),
      child: Dismissible(
        key: Key(item.getIdentifier()),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.red[400],
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.delete, color: Colors.white),
              Text(
                'Hapus',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
        onDismissed: (direction) {
          controller.cartItems.removeAt(index);
          controller.reset();
          controller.applyPromotionsAfterCartUpdate();
        },
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!widget.isEmbedded) _buildProductImage(item),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProductName(item),
                          const SizedBox(height: 4),
                          _buildPriceInfo(item),
                          const SizedBox(height: 8),
                          _buildQuantityAndTotal(controller, item),
                        ],
                      ),
                    ),
                  ],
                ),

                if (savingsInfo['hasSavings']) _buildSavingsBadge(savingsInfo),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(CartItems item) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: widget.isEmbedded ? 40 : 70,
        height: widget.isEmbedded ? 40 : 70,
        decoration: BoxDecoration(color: Colors.grey[100]),
        child:
            item.getImage() != null
                ? Image.network(
                  item.getImage()!,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) => const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      ),
                )
                : const Icon(Icons.image_not_supported, color: Colors.grey),
      ),
    );
  }

  Widget _buildProductName(CartItems item) {
    return Text(
      item.getDisplayName(),
      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildPriceInfo(CartItems item) {
    final basePrice = item.getBasePrice();
    // final effectivePrice = item.getEffectivePrice();
    final effectivePrice = item.getEffectivePrice();
    final hasDiscount = item.appliedTier != null;

    return Row(
      children: [
        if (hasDiscount)
          Text(
            'Rp${currencyFormatter.format(basePrice).replaceAll(",", ".")}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
              decoration: TextDecoration.lineThrough,
            ),
          ),
        if (hasDiscount) const SizedBox(width: 6),
        Text(
          'Rp${currencyFormatter.format(effectivePrice).replaceAll(",", ".")}',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: hasDiscount ? Colors.green[700] : Colors.cyan[700],
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '-${item.getSavingsInfo()['discountPercent']}%',
              style: const TextStyle(
                fontSize: 9,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuantityAndTotal(PosController controller, CartItems item) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildQuantityControls(controller, item),
        const SizedBox(width: 6),
        Text(
          'Rp${currencyFormatter.format(item.appliedTier != null ? item.appliedTier!.price * item.quantity : item.totalHarga ?? 0).replaceAll(",", ".")}',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildQuantityControls(PosController controller, CartItems item) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => controller.decrementCartItem(item),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.remove, size: 16, color: Colors.grey[700]),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: Colors.grey.shade300),
                right: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: Text(
              '${item.quantity.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
          InkWell(
            onTap: () => controller.incrementCartItem(item),
            child: Container(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.add, size: 16, color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsBadge(Map<String, dynamic> savingsInfo) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_offer, size: 12, color: Colors.green[700]),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              '${savingsInfo['tierInfo']} • Hemat Rp${currencyFormatter.format(savingsInfo['savings']).replaceAll(",", ".")}',
              style: TextStyle(
                fontSize: 11,
                color: Colors.green[800],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== CHECKOUT SECTION ====================

  Widget _buildCheckoutSection(
    PosController posController,
    PromotionController promoController,
  ) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -3),
            blurRadius: 6,
          ),
        ],
        borderRadius:
            widget.isEmbedded
                ? null
                : const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Toggle button (only in standalone mode)
          if (!widget.isEmbedded)
            IconButton(
              icon: Icon(
                _isCheckoutVisible
                    ? Icons.keyboard_arrow_down
                    : Icons.keyboard_arrow_up,
                color: Colors.grey,
              ),
              onPressed: () {
                setState(() {
                  _isCheckoutVisible = !_isCheckoutVisible;
                });
              },
            ),
          if (!widget.isEmbedded) const SizedBox(height: 6),

          if (_isCheckoutVisible) ...[
            _buildPriceSummary(posController, promoController),
            const SizedBox(height: 16),
          ],
          if (!_isCheckoutVisible && !widget.isEmbedded)
            const SizedBox(height: 4),

          _buildCheckoutButton(posController),
        ],
      ),
    );
  }

  Widget _buildPriceSummary(
    PosController posController,
    PromotionController promoController,
  ) {
    final subtotal = posController.getSubtotal();
    final tierSavings = _getTotalSavings(posController.cartItems);
    final itemPromoDiscount = posController.totalItemPromo;
    final cartPromoDiscount = posController.cartLevelPromoDiscount;
    final freeItems = posController.getFreeItems();
    final freeItemsDiscount = freeItems.fold(
      0.0,
      (total, item) => total + item.discountAmount,
    );
    final grandTotal = posController.grandTotal;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.cyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Subtotal',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              Text(
                'Rp${currencyFormatter.format(subtotal).replaceAll(",", ".")}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          if (tierSavings > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.celebration, size: 14, color: Colors.green[700]),
                    const SizedBox(width: 4),
                    Text(
                      'Hemat Tier',
                      style: TextStyle(fontSize: 14, color: Colors.green[700]),
                    ),
                  ],
                ),
                Text(
                  '- Rp${currencyFormatter.format(tierSavings).replaceAll(",", ".")}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.green[700],
                  ),
                ),
              ],
            ),
          ],

          if (itemPromoDiscount > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_offer,
                      size: 14,
                      color: Colors.purple[700],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Promo Item',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.purple[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Text(
                  '- Rp${currencyFormatter.format(itemPromoDiscount).replaceAll(",", ".")}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.purple[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item Total',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                Text(
                  'Rp${currencyFormatter.format(posController.getTotalHarga()).replaceAll(",", ".")}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ],

          if ((cartPromoDiscount ?? 0) > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_offer,
                      size: 14,
                      color: Colors.purple[700],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Diskon Promo',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.purple[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Text(
                  '- Rp${currencyFormatter.format(cartPromoDiscount).replaceAll(",", ".")}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.purple[700],
                  ),
                ),
              ],
            ),
          ],

          if (promoController.manualPromoCodes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, size: 14, color: Colors.purple[700]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Kode Promo: ${promoController.manualPromoCodes.join(", ")}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.purple[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // ⭐ TAMBAH: Free Items Discount Row
          if (freeItemsDiscount > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.card_giftcard,
                      size: 14,
                      color: Color(0xFF10B981),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Item Gratis (${freeItems.length})',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF10B981),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                // Text(
                //   '- Rp${currencyFormatter.format(freeItemsDiscount).replaceAll(",", ".")}',
                //   style: TextStyle(
                //     fontSize: 14,
                //     fontWeight: FontWeight.w600,
                //     color: Color(0xFF10B981),
                //   ),
                // ),
              ],
            ),
          ],

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pajak',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              Text(
                'Rp${currencyFormatter.format(posController.totalTaxAmount).replaceAll(",", ".")}',
                // 'Rp 0',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: Colors.grey[300]),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Bayar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                'Rp${currencyFormatter.format(grandTotal).replaceAll(",", ".")}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan[700],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(PosController controller) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed:
            controller.isCalculatingPrice
                ? null
                : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => Pembayaran(
                            cartItems: controller.cartItems,
                            totalAmount: controller.grandTotal,
                            customerName:
                                controller.customerName, // ⭐ tambah ini
                            customerId: controller.customerId,
                          ),
                    ),
                  );
                },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.cyan,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child:
            controller.isCalculatingPrice
                ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                : const Text(
                  'Proses Pesanan',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
      ),
    );
  }

  // ==================== DIALOGS ====================

  void _showClearCartDialog(PosController controller) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hapus Semua?'),
            content: const Text(
              'Yakin ingin menghapus semua item dari keranjang?',
            ),
            actions: [
              TextButton(
                child: const Text('Batal'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              TextButton(
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                onPressed: () {
                  controller.clearCart();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
    );
  }

  // ⭐ NEW: Build Free Items Section
  Widget _buildFreeItemsSection(PosController controller) {
    final freeItems = controller.getFreeItems();

    if (freeItems.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF10B981).withOpacity(0.1),
            Color(0xFF059669).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Color(0xFF10B981).withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Color(0xFF10B981),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.card_giftcard,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Item Gratis',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF065F46),
                      ),
                    ),
                    Text(
                      '${freeItems.length} item gratis untuk Anda!',
                      style: TextStyle(fontSize: 12, color: Color(0xFF059669)),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          const Divider(color: Color(0xFF10B981)),
          const SizedBox(height: 8),

          // Free Items List
          ...freeItems.map((freeItem) => _buildFreeItemCard(freeItem)).toList(),
        ],
      ),
    );
  }

  Widget _buildFreeItemCard(FreeItem freeItem) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color(0xFF10B981).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // FREE Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Color(0xFF10B981),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'GRATIS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  freeItem.displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF065F46),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.local_offer, size: 12, color: Color(0xFF059669)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        freeItem.note,
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF059669),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Quantity
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'x${freeItem.quantity}',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF065F46),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
