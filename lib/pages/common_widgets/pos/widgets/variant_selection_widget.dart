import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/utils/capitalize.dart';

class VariantSelectionDialog extends StatefulWidget {
  final Product product;
  final Function(ProductVariant variant, int quantity) onVariantSelected;

  const VariantSelectionDialog({
    Key? key,
    required this.product,
    required this.onVariantSelected,
  }) : super(key: key);

  @override
  State<VariantSelectionDialog> createState() => _VariantSelectionDialogState();
}

class _VariantSelectionDialogState extends State<VariantSelectionDialog> {
  // Map untuk menyimpan variant yang dipilih beserta quantity-nya
  final Map<int, double> _selectedVariants = {};

  // Map untuk controller quantity setiap variant
  final Map<int, TextEditingController> _qtyControllers = {};

  @override
  void initState() {
    super.initState();
    // Initialize controllers untuk setiap variant
    for (var variant in widget.product.variants ?? []) {
      _qtyControllers[variant.id] = TextEditingController(text: '1');
    }
  }

  @override
  void dispose() {
    // Dispose semua controllers
    for (var controller in _qtyControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // Toggle selection variant
  void _toggleVariantSelection(ProductVariant variant) {
    setState(() {
      if (_selectedVariants.containsKey(variant.id)) {
        _selectedVariants.remove(variant.id);
      } else {
        final qty =
            double.tryParse(_qtyControllers[variant.id]?.text ?? '1') ?? 1;
        _selectedVariants[variant.id!] = qty;
      }
    });
  }

  // Update quantity untuk variant tertentu
  void _updateQuantity(ProductVariant variant, double newQty) {
    setState(() {
      if (_selectedVariants.containsKey(variant.id)) {
        _selectedVariants[variant.id!] = newQty;
      }
    });
  }

  // Increment quantity
  void _incrementQty(ProductVariant variant) {
    final currentQty = _selectedVariants[variant.id] ?? 1;
    final newQty = currentQty + 1;

    // Check stock jika tracked
    if (widget.product.isStockTracked) {
      final stock = variant.inventory.currentStock;
      if (newQty > stock) {
        _showStockWarning(stock);
        return;
      }
    }

    _qtyControllers[variant.id]?.text = newQty.toStringAsFixed(0);
    _updateQuantity(variant, newQty);
  }

  // Decrement quantity
  void _decrementQty(ProductVariant variant) {
    final currentQty = _selectedVariants[variant.id] ?? 1;
    if (currentQty > 1) {
      final newQty = currentQty - 1;
      _qtyControllers[variant.id]?.text = newQty.toStringAsFixed(0);
      _updateQuantity(variant, newQty);
    }
  }

  // Show stock warning
  void _showStockWarning(double stock) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Text('Stok tersedia: ${stock.toStringAsFixed(0)}'),
          ],
        ),
        backgroundColor: Colors.orange.shade600,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Calculate total items selected
  int _getTotalItems() {
    return _selectedVariants.values.fold(0, (sum, qty) => sum + qty.toInt());
  }

  // Calculate total price
  double _getTotalPrice() {
    double total = 0;
    for (var entry in _selectedVariants.entries) {
      final variant = widget.product.variants?.firstWhere(
        (v) => v.id == entry.key,
      );
      if (variant != null) {
        total += variant.inventory.sellingPrice * entry.value;
      }
    }
    return total;
  }

  // Add all selected variants to cart
  void _addToCart() {
    if (_selectedVariants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.info_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Pilih minimal 1 variant'),
            ],
          ),
          backgroundColor: Colors.orange.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // ⭐ PERBAIKAN: Kirim semua variant sekaligus dengan quantity-nya
    for (var entry in _selectedVariants.entries) {
      final variant = widget.product.variants?.firstWhere(
        (v) => v.id == entry.key,
      );
      if (variant != null) {
        // ⭐ UBAH: Kirim quantity langsung, jangan loop
        widget.onVariantSelected(variant, entry.value.toInt());
      }
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final variants = widget.product.variants ?? [];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _buildHeader(),

            // Variant List
            Expanded(
              child:
                  variants.isEmpty
                      ? _buildEmptyState()
                      : _buildVariantList(variants),
            ),

            // Footer with total & action buttons
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // Header Section
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.cyan.shade700, Colors.cyan.shade500],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pilih Variant',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      widget.product.namaProduct.capitalize(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Pilih 1 atau lebih variant',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.95),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Variant List
  Widget _buildVariantList(List<ProductVariant> variants) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: variants.length,
      itemBuilder: (context, index) {
        final variant = variants[index];
        final isSelected = _selectedVariants.containsKey(variant.id);
        final currentQty = _selectedVariants[variant.id] ?? 1;

        return _buildVariantCard(variant, isSelected, currentQty);
      },
    );
  }

  // Single Variant Card
  Widget _buildVariantCard(
    ProductVariant variant,
    bool isSelected,
    double currentQty,
  ) {
    final isStockTracked = widget.product.isStockTracked;
    final stock = variant.inventory.currentStock;
    final isOutOfStock = isStockTracked && stock < 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected ? Colors.cyan.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? Colors.cyan.shade400 : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        boxShadow:
            isSelected
                ? [
                  BoxShadow(
                    color: Colors.cyan.shade200.withOpacity(0.5),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
                : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: isOutOfStock ? null : () => _toggleVariantSelection(variant),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Checkbox, Name, Price
                Row(
                  children: [
                    // Checkbox
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? Colors.cyan.shade600
                                : Colors.transparent,
                        border: Border.all(
                          color:
                              isSelected
                                  ? Colors.cyan.shade600
                                  : Colors.grey.shade400,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child:
                          isSelected
                              ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              )
                              : null,
                    ),
                    const SizedBox(width: 12),

                    // Variant Name & SKU
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            variant.getDisplayName(),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color:
                                  isOutOfStock
                                      ? Colors.grey
                                      : Colors.grey.shade800,
                            ),
                          ),
                          if (variant.sku.isNotEmpty)
                            Text(
                              'SKU: ${variant.sku}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Price
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isSelected
                                ? Colors.cyan.shade600
                                : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Rp${NumberFormat("#,###", "id_ID").format(variant.inventory.sellingPrice).replaceAll(",", ".")}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color:
                              isSelected ? Colors.white : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Stock Info
                Row(
                  children: [
                    Icon(
                      isStockTracked
                          ? (isOutOfStock
                              ? Icons.block
                              : Icons.inventory_2_outlined)
                          : Icons.all_inclusive,
                      size: 16,
                      color:
                          isOutOfStock
                              ? Colors.red.shade400
                              : (isStockTracked
                                  ? Color(0xFF10B981)
                                  : Colors.blue.shade600),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isStockTracked
                          ? (isOutOfStock
                              ? 'Stok Habis'
                              : 'Stok: ${stock.toStringAsFixed(0)}')
                          : 'Stok Unlimited',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color:
                            isOutOfStock
                                ? Colors.red.shade600
                                : (isStockTracked
                                    ? Colors.green.shade700
                                    : Colors.blue.shade700),
                      ),
                    ),

                    // Warning jika stok menipis
                    if (isStockTracked && !isOutOfStock && stock <= 5) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.warning_amber,
                              size: 10,
                              color: Colors.orange.shade700,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Stok Terbatas',
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                // Quantity Control (only if selected)
                if (isSelected) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.cyan.shade200),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Jumlah:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),

                        // Minus Button
                        _buildQtyButton(
                          icon: Icons.remove,
                          onTap: () => _decrementQty(variant),
                          color: Colors.orange.shade600,
                        ),

                        // Quantity Display
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.cyan.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            currentQty.toStringAsFixed(0),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.cyan.shade700,
                            ),
                          ),
                        ),

                        // Plus Button
                        _buildQtyButton(
                          icon: Icons.add,
                          onTap: () => _incrementQty(variant),
                          color: Color(0xFF10B981),
                        ),
                      ],
                    ),
                  ),

                  // Subtotal
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Subtotal: ',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        'Rp${NumberFormat("#,###", "id_ID").format(variant.inventory.sellingPrice * currentQty).replaceAll(",", ".")}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan.shade700,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Quantity Button
  Widget _buildQtyButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  // Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada variant tersedia',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Footer with Summary & Actions
  Widget _buildFooter() {
    final totalItems = _getTotalItems();
    final totalPrice = _getTotalPrice();
    final hasSelection = _selectedVariants.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Summary
          if (hasSelection) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.cyan.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.cyan.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Item',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        '$totalItems item',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan.shade700,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Total Harga',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Text(
                        'Rp${NumberFormat("#,###", "id_ID").format(totalPrice).replaceAll(",", ".")}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan.shade700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Action Buttons
          Row(
            children: [
              // Cancel Button
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.grey.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Batal',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Add to Cart Button
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: hasSelection ? _addToCart : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan.shade600,
                    disabledBackgroundColor: Colors.grey.shade300,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: hasSelection ? 3 : 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_cart,
                        color:
                            hasSelection ? Colors.white : Colors.grey.shade500,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        hasSelection ? 'Tambah' : 'Pilih Variant',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color:
                              hasSelection
                                  ? Colors.white
                                  : Colors.grey.shade500,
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
    );
  }
}
