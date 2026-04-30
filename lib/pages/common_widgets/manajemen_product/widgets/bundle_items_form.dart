import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductVariant.dart';

// Helper class untuk autocomplete options
class ProductOption {
  final int productId;
  final int? variantId;
  final String displayName;
  final String? code;
  final Product product;
  final ProductVariant? variant;

  ProductOption({
    required this.productId,
    this.variantId,
    required this.displayName,
    this.code,
    required this.product,
    this.variant,
  });

  bool get isVariant => variantId != null;
}

class BundleItemsForm extends StatefulWidget {
  final List<Map<String, dynamic>> bundleItems;
  final List<Product> availableProducts;
  final Function(List<Map<String, dynamic>>) onChanged;

  const BundleItemsForm({
    Key? key,
    required this.bundleItems,
    required this.availableProducts,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<BundleItemsForm> createState() => _BundleItemsFormState();
}

class _BundleItemsFormState extends State<BundleItemsForm> {
  // Generate list of all available options (products + variants)
  List<ProductOption> _getProductOptions() {
    List<ProductOption> options = [];

    for (var product in widget.availableProducts) {
      if (product.hasVariant &&
          product.variants != null &&
          product.variants!.isNotEmpty) {
        // Jika produk punya varian, tambahkan setiap varian sebagai option
        for (var variant in product.variants!) {
          options.add(
            ProductOption(
              productId: product.id,
              variantId: variant.id,
              displayName: '${product.namaProduct} - ${variant.variantName}',
              code: product.kodeProduct,
              product: product,
              variant: variant,
            ),
          );
        }
      } else {
        // Jika produk tidak punya varian, tambahkan produk itu sendiri
        options.add(
          ProductOption(
            productId: product.id,
            variantId: null,
            displayName: product.namaProduct,
            code: product.kodeProduct,
            product: product,
            variant: null,
          ),
        );
      }
    }

    return options;
  }

  void _addBundleItem() {
    setState(() {
      widget.bundleItems.add({
        'product_id': null,
        'variant_id': null,
        'quantity': 1.0,
        'notes': '',
        'controllers': {
          'quantity': TextEditingController(text: '1'),
          'notes': TextEditingController(),
          'search': TextEditingController(),
        },
      });
      widget.onChanged(widget.bundleItems);
    });
  }

  void _removeBundleItem(int index) {
    setState(() {
      // Dispose controllers
      (widget.bundleItems[index]['controllers']['quantity']
              as TextEditingController)
          .dispose();
      (widget.bundleItems[index]['controllers']['notes']
              as TextEditingController)
          .dispose();
      (widget.bundleItems[index]['controllers']['search']
              as TextEditingController)
          .dispose();

      widget.bundleItems.removeAt(index);
      widget.onChanged(widget.bundleItems);
    });
  }

  void _updateBundleItem(int index, String key, dynamic value) {
    setState(() {
      widget.bundleItems[index][key] = value;
      widget.onChanged(widget.bundleItems);
    });
  }

  ProductOption? _getSelectedOption(int bundleItemIndex) {
    final item = widget.bundleItems[bundleItemIndex];
    final productId = item['product_id'];
    final variantId = item['variant_id'];

    if (productId == null) return null;

    final options = _getProductOptions();
    try {
      return options.firstWhere(
        (opt) => opt.productId == productId && opt.variantId == variantId,
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Item Bundle (${widget.bundleItems.length})',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            ElevatedButton.icon(
              onPressed: _addBundleItem,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Item'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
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
        const SizedBox(height: 16),

        if (widget.bundleItems.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Center(
              child: Column(
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada item dalam bundle',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Klik "Tambah Item" untuk menambahkan produk',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          )
        else
          ...List.generate(widget.bundleItems.length, (index) {
            return _buildBundleItemCard(index);
          }),
      ],
    );
  }

  Widget _buildBundleItemCard(int index) {
    final item = widget.bundleItems[index];
    final selectedOption = _getSelectedOption(index);
    final searchController =
        item['controllers']['search'] as TextEditingController;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item ${index + 1}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red, size: 20),
                onPressed: () => _removeBundleItem(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 🎯 AUTOCOMPLETE untuk Produk/Varian
          Autocomplete<ProductOption>(
            optionsBuilder: (TextEditingValue textEditingValue) {
              final options = _getProductOptions();

              if (textEditingValue.text.isEmpty) {
                return options;
              }

              // Filter berdasarkan input
              final String searchText = textEditingValue.text.toLowerCase();
              return options.where((option) {
                final displayName = option.displayName.toLowerCase();
                final code = option.code?.toLowerCase() ?? '';
                return displayName.contains(searchText) ||
                    code.contains(searchText);
              });
            },
            displayStringForOption: (option) => option.displayName,
            onSelected: (ProductOption option) {
              _updateBundleItem(index, 'product_id', option.productId);
              _updateBundleItem(index, 'variant_id', option.variantId);
              searchController.text = option.displayName;
            },
            fieldViewBuilder: (
              context,
              controller,
              focusNode,
              onFieldSubmitted,
            ) {
              // Sync dengan selectedOption
              if (selectedOption != null && controller.text.isEmpty) {
                controller.text = selectedOption.displayName;
              }

              return TextFormField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  labelText: 'Pilih Produk/Varian',
                  hintText: 'Ketik untuk mencari...',
                  prefixIcon: const Icon(Icons.search, color: Colors.cyan),
                  suffixIcon:
                      selectedOption != null
                          ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              controller.clear();
                              _updateBundleItem(index, 'product_id', null);
                              _updateBundleItem(index, 'variant_id', null);
                            },
                          )
                          : null,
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
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    width: MediaQuery.of(context).size.width - 72,
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      itemCount: options.length,
                      itemBuilder: (context, idx) {
                        final option = options.elementAt(idx);
                        return ListTile(
                          leading: Icon(
                            option.isVariant
                                ? Icons.category
                                : Icons.inventory_2,
                            color:
                                option.isVariant ? Colors.purple : Colors.blue,
                            size: 20,
                          ),
                          title: Text(option.displayName),
                          subtitle:
                              option.code != null
                                  ? Text(
                                    'Kode: ${option.code}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  )
                                  : null,
                          onTap: () => onSelected(option),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          // Quantity
          TextFormField(
            controller: item['controllers']['quantity'],
            keyboardType: TextInputType.number,
            inputFormatters: [
              CurrencyInputFormatter(
                thousandSeparator: ThousandSeparator.Period,
                mantissaLength: 0,
                trailingSymbol: '',
              ),
            ],
            decoration: InputDecoration(
              labelText: 'Jumlah',
              hintText: '1',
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
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            onChanged: (value) {
              final numValue =
                  double.tryParse(value.replaceAll('.', '')) ?? 1.0;
              _updateBundleItem(index, 'quantity', numValue);
            },
          ),

          const SizedBox(height: 12),

          // Notes
          TextFormField(
            controller: item['controllers']['notes'],
            decoration: InputDecoration(
              labelText: 'Catatan (Opsional)',
              hintText: 'Contoh: Packaging khusus',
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
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
            onChanged: (value) {
              _updateBundleItem(index, 'notes', value);
            },
            maxLines: 2,
          ),

          // Info Stock
          if (selectedOption != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory, size: 16, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _getStockInfo(selectedOption),
                      style: TextStyle(fontSize: 12, color: Colors.blue[800]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _getStockInfo(ProductOption option) {
    final product = option.product;

    if (option.isVariant && option.variant != null) {
      // Stock dari varian
      final stock = option.variant!.inventory.currentStock.toInt();
      return 'Stock tersedia: $stock ${product.unitOfMeasure}';
    }

    // Stock dari produk (tanpa varian)
    if (product.inventories.isNotEmpty) {
      final totalStock = product.inventories.fold<double>(
        0,
        (sum, inv) => sum + inv.currentStock,
      );
      return 'Stock tersedia: ${totalStock.toInt()} ${product.unitOfMeasure}';
    }

    return 'Stock tidak tersedia';
  }
}
