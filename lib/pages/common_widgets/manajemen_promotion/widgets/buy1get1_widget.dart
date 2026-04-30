import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:intl/intl.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/price_variant_display.dart';

class BuyXGetYConfigWidget extends StatefulWidget {
  final Map<String, dynamic> productData;
  final Function(Map<String, dynamic>) onConfigUpdated;

  const BuyXGetYConfigWidget({
    Key? key,
    required this.productData,
    required this.onConfigUpdated,
  }) : super(key: key);

  @override
  State<BuyXGetYConfigWidget> createState() => _BuyXGetYConfigWidgetState();
}

class _BuyXGetYConfigWidgetState extends State<BuyXGetYConfigWidget> {
  final ProductServices _productServices = ProductServices();
  final TextEditingController _buyQtyController = TextEditingController();
  final TextEditingController _getQtyController = TextEditingController();

  List<Product> _allProducts = [];
  Product? _selectedFreeProduct;
  ProductVariant? _selectedFreeVariant;
  bool _isLoadingProducts = false;

  @override
  void initState() {
    super.initState();
    _buyQtyController.text =
        widget.productData['buy_quantity']?.toString() ?? '';
    _getQtyController.text =
        widget.productData['get_quantity']?.toString() ?? '';
    _loadProducts();
  }

  @override
  void dispose() {
    _buyQtyController.dispose();
    _getQtyController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoadingProducts = true);

    try {
      final products = await _productServices.fetchProducts('for-kasir');
      setState(() {
        _allProducts = products.where((p) => p.isActive).toList();
        _isLoadingProducts = false;

        // Restore previously selected free product if exists
        if (widget.productData['free_product_id'] != null) {
          _selectedFreeProduct = _allProducts.firstWhere(
            (p) => p.id == widget.productData['free_product_id'],
            orElse: () => _allProducts.first,
          );

          // Restore variant if exists
          if (widget.productData['free_variant_id'] != null &&
              _selectedFreeProduct?.variants != null) {
            _selectedFreeVariant = _selectedFreeProduct!.variants!.firstWhere(
              (v) => v.id == widget.productData['free_variant_id'],
              orElse: () => _selectedFreeProduct!.variants!.first,
            );
          }
        }
      });
    } catch (e) {
      setState(() => _isLoadingProducts = false);
      _showError('Gagal memuat produk: $e');
    }
  }

  void _updateConfig() {
    final updatedData = Map<String, dynamic>.from(widget.productData);

    updatedData['buy_quantity'] = int.tryParse(_buyQtyController.text);
    updatedData['get_quantity'] = int.tryParse(_getQtyController.text);
    updatedData['free_product_id'] = _selectedFreeProduct?.id;
    updatedData['free_variant_id'] = _selectedFreeVariant?.id;

    widget.onConfigUpdated(updatedData);
  }

  void _showFreeProductPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Pilih Produk Gratis',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Products List
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _allProducts.length,
                        itemBuilder: (context, index) {
                          final product = _allProducts[index];
                          final isSelected =
                              _selectedFreeProduct?.id == product.id;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              onTap: () {
                                setState(() {
                                  _selectedFreeProduct = product;
                                  _selectedFreeVariant = null;
                                });
                                _updateConfig();

                                if (product.hasVariants()) {
                                  Navigator.pop(context);
                                  _showFreeVariantPicker(product);
                                } else {
                                  Navigator.pop(context);
                                }
                              },
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    product.image != null
                                        ? Image.network(
                                          product.image!,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, __, ___) => Container(
                                                width: 50,
                                                height: 50,
                                                color: Colors.grey[300],
                                                child: const Icon(
                                                  Icons.image_not_supported,
                                                ),
                                              ),
                                        )
                                        : Container(
                                          width: 50,
                                          height: 50,
                                          color: Colors.grey[300],
                                          child: const Icon(Icons.inventory_2),
                                        ),
                              ),
                              title: Text(product.namaProduct),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (product.kodeProduct != null)
                                    Text(product.kodeProduct!),
                                  Text(
                                    priceVariantDisplay(product),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              trailing:
                                  isSelected
                                      ? const Icon(
                                        Icons.check_circle,
                                        color: Colors.blue,
                                      )
                                      : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
          ),
    );
  }

  void _showFreeVariantPicker(Product product) {
    if (product.variants == null || product.variants!.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[400],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            product.namaProduct,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text('Pilih Varian Gratis'),
                        ],
                      ),
                    ),

                    // Variants List
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: product.variants!.length,
                        itemBuilder: (context, index) {
                          final variant = product.variants![index];
                          final isSelected =
                              _selectedFreeVariant?.id == variant.id;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              onTap: () {
                                setState(() {
                                  _selectedFreeVariant = variant;
                                });
                                _updateConfig();
                                Navigator.pop(context);
                              },
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child:
                                    variant.image != null
                                        ? Image.network(
                                          variant.image!,
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (_, __, ___) => Container(
                                                width: 50,
                                                height: 50,
                                                color: Colors.grey[300],
                                                child: const Icon(
                                                  Icons.image_not_supported,
                                                ),
                                              ),
                                        )
                                        : Container(
                                          width: 50,
                                          height: 50,
                                          color: Colors.grey[300],
                                          child: const Icon(Icons.inventory_2),
                                        ),
                              ),
                              title: Text(variant.variantName),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('SKU: ${variant.sku}'),
                                  Text(
                                    'Rp ${NumberFormat('#,###').format(variant.inventory.sellingPrice)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                              trailing:
                                  isSelected
                                      ? const Icon(
                                        Icons.check_circle,
                                        color: Colors.blue,
                                      )
                                      : null,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Info
            Row(
              children: [
                if (widget.productData['image'] != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      widget.productData['image'],
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder:
                          (_, __, ___) => Container(
                            width: 60,
                            height: 60,
                            color: Colors.grey[300],
                            child: const Icon(Icons.inventory_2),
                          ),
                    ),
                  )
                else
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.inventory_2),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.productData['product_name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (widget.productData['variant_name'] != null)
                        Text(
                          widget.productData['variant_name'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 32),

            // Buy Quantity
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _buyQtyController,
                    decoration: const InputDecoration(
                      labelText: 'Beli (Qty)',
                      hintText: 'Contoh: 2',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.shopping_cart),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _updateConfig(),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _getQtyController,
                    decoration: const InputDecoration(
                      labelText: 'Gratis (Qty)',
                      hintText: 'Contoh: 1',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.card_giftcard),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _updateConfig(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Free Product Selection
            const Text(
              'Produk Gratis',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _isLoadingProducts ? null : _showFreeProductPicker,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    if (_selectedFreeProduct != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child:
                            _selectedFreeProduct!.image != null
                                ? Image.network(
                                  _selectedFreeProduct!.image!,
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) => Container(
                                        width: 40,
                                        height: 40,
                                        color: Colors.grey[300],
                                        child: const Icon(
                                          Icons.image_not_supported,
                                          size: 20,
                                        ),
                                      ),
                                )
                                : Container(
                                  width: 40,
                                  height: 40,
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.inventory_2,
                                    size: 20,
                                  ),
                                ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedFreeProduct!.namaProduct,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_selectedFreeVariant != null)
                              Text(
                                _selectedFreeVariant!.variantName,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: Text(
                          _isLoadingProducts
                              ? 'Memuat produk...'
                              : 'Pilih produk gratis',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),

            if (_selectedFreeProduct?.hasVariants() == true &&
                _selectedFreeVariant == null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => _showFreeVariantPicker(_selectedFreeProduct!),
                icon: const Icon(Icons.tune),
                label: const Text('Pilih Varian'),
              ),
            ],

            // Info Box
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _buyQtyController.text.isNotEmpty &&
                              _getQtyController.text.isNotEmpty
                          ? 'Beli ${_buyQtyController.text} gratis ${_getQtyController.text}'
                          : 'Contoh: Beli 2 gratis 1',
                      style: TextStyle(color: Colors.blue[900], fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
