import 'package:flutter/material.dart';
import 'package:pos/models/ProductBundleItem.dart';
import 'package:pos/pages/common_widgets/manajemen_product/edit_produk.dart';
import 'package:pos/pages/common_widgets/manajemen_product/widgets/detail_produk_widget.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductInventoryBatch.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/showdialog.dart';

class DetailManajemenProduk extends StatefulWidget {
  final Product product;

  const DetailManajemenProduk({super.key, required this.product});

  @override
  State<DetailManajemenProduk> createState() => _DetailManajemenProdukState();
}

class _DetailManajemenProdukState extends State<DetailManajemenProduk>
    with TickerProviderStateMixin {
  final ProductServices productServices = ProductServices();
  final MainServices services = MainServices();

  late TabController _tabController;
  bool isLoadingBatches = false;
  bool isLoadingVariants = false;
  bool isLoadingBundleItems = false;

  late Product data;
  Outlet? outlet;
  List<ProductInventoryBatch> batches = [];
  List<ProductVariant> variants = [];
  // List<ProductBundleItem> bundleItems = []; // Tambahkan ini

  String? _variantError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    data = widget.product;

    fetchOutlet();
    fetchBatches();
    fetchVariants();

    // // Fetch bundle items jika product adalah bundle
    // if (data.productType == 'bundle') {
    //   fetchBundleItems();
    // }
  }

  void fetchOutlet() async {
    final _outlet = await services.getOutlet();
    setState(() {
      outlet = _outlet;
    });
  }

  void fetchBatches() async {
    setState(() {
      isLoadingBatches = true;
    });

    try {
      setState(() {
        isLoadingBatches = false;
      });
    } catch (e) {
      setState(() {
        isLoadingBatches = false;
      });
    }
  }

  void fetchVariants() async {
    setState(() {
      isLoadingVariants = true;
      _variantError = null; // ✅ clear error
    });

    try {
      final result = await productServices.getProductVariants(data.id);
      setState(() {
        variants = result;
        isLoadingVariants = false;
      });
    } catch (e) {
      setState(() {
        isLoadingVariants = false;
        _variantError = e.toString(); // ✅ simpan error
      });
    }
  }

  // // Tambahkan method untuk fetch bundle items
  // void fetchBundleItems() async {
  //   setState(() {
  //     isLoadingBundleItems = true;
  //   });

  //   try {
  //     // Ganti dengan API call yang sesuai
  //     final result = await productServices.getBundleItems(data.id);
  //     setState(() {
  //       bundleItems = result;
  //       isLoadingBundleItems = false;
  //     });
  //   } catch (e) {
  //     setState(() {
  //       isLoadingBundleItems = false;
  //     });
  //   }
  // }

  void getProduct(int identifier) async {
    final result = await productServices.getProduct(identifier.toString());
    setState(() {
      data = result;
      fetchBatches();
      fetchVariants();
      // if (data.productType == 'bundle') {
      //   fetchBundleItems();
      // }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            Navigator.pop(context, true);
          }
        },
        child: NestedScrollView(
          headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
            return <Widget>[
              SliverAppBar(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                elevation: 0,
                pinned: true,
                floating: false,
                expandedHeight: 0,
                title: const Text(
                  'Detail Produk',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                actions: [
                  if (outlet != null)
                    IconButton(
                      icon: Icon(Icons.edit_outlined),
                      onPressed: () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EditProduk(product: data),
                          ),
                        );

                        if (result) {
                          getProduct(data.id);
                        }
                      },
                    ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'duplicate') {
                        final result = await productServices.duplicateProduct(
                          data.id,
                        );
                        final newProductId = result['new_product_id'];

                        Product newProduct = await productServices.getProduct(
                          newProductId.toString(),
                        );

                        final editResult = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProduk(product: newProduct),
                          ),
                        );

                        Navigator.pop(context, editResult);
                      } else if (value == "delete") {
                        final result = await confirmDialog(
                          context,
                          "Peringatan",
                          "Apakah anda yakin ingin menghapus product ini?",
                        );
                        if (result) {
                          await productServices.deleteProduct(
                            widget.product.id,
                          );
                          Navigator.of(context).pop(true);
                        }
                      }
                    },
                    itemBuilder:
                        (context) => [
                          PopupMenuItem(
                            value: 'duplicate',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.copy_outlined,
                                  size: 20,
                                  color: Colors.black,
                                ),
                                SizedBox(width: 8),
                                Text('Duplikat Produk'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_forever_outlined,
                                  size: 20,
                                  color: Colors.black,
                                ),
                                SizedBox(width: 8),
                                Text('Hapus Produk'),
                              ],
                            ),
                          ),
                        ],
                  ),
                ],
              ),
              SliverToBoxAdapter(child: imageHeader(data)),
              SliverPersistentHeader(
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    controller: _tabController,
                    labelColor: Colors.blue[600],
                    unselectedLabelColor: Colors.grey[600],
                    indicatorColor: Colors.blue[600],
                    indicatorWeight: 3,
                    tabs: [
                      Tab(text: 'Informasi'),
                      Tab(text: 'Variant'),
                      Tab(text: 'Riwayat'),
                    ],
                  ),
                ),
                pinned: true,
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(),
              _buildVariantTab(),
              _buildBatchTab(data),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Name
            Text(
              data.namaProduct.capitalize(),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            // Product Type Badge
            _buildProductTypeBadge(),
            SizedBox(height: 12),

            // Product Code
            if (data.kodeProduct != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Text(
                      'Kode: ',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      data.kodeProduct!,
                      style: TextStyle(
                        color: Colors.cyan[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            // Price Section
            priceSection(data, outlet, 0),
            SizedBox(height: 20),

            // Bundle Items Section (Tampilkan hanya jika bundle)
            if (data.productType == 'bundle') ...[
              _buildBundleItemsSection(),
              SizedBox(height: 24),
            ],

            // Stock and Bundling Info
            if (!data.hasVariants()) stockAndBundlingInfo(data, outlet),
            SizedBox(height: 24),

            // Description
            descriptionProduct(data),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTypeBadge() {
    String label;
    Color color;
    IconData icon;

    switch (data.productType) {
      case 'bundle':
        label = 'Produk Bundle';
        color = Colors.purple;
        icon = Icons.widgets_rounded;
        break;
      case 'single':
        label = 'Produk';
        color = Colors.green;
        icon = Icons.shopping_bag_rounded;
      case 'is_producible':
        label = 'Produk Jadi';
        color = Colors.blue;
        icon = Icons.precision_manufacturing;
        break;
      case 'is_not_producible':
        label = 'Bahan Baku';
        color = Colors.orange;
        icon = Icons.inventory_2_rounded;
        break;
      default:
        label = 'Produk Single';
        color = Colors.green;
        icon = Icons.shopping_bag_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBundleItemsSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.1),
                  Colors.purple.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.widgets_rounded,
                    color: Colors.purple,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Komposisi Bundle',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.purple.shade700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Item yang termasuk dalam bundle ini',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (data.bundleServiceFee != null && data.bundleServiceFee! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_offer_rounded,
                          size: 12,
                          color: Colors.green,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Biaya Jasa',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child:
                isLoadingBundleItems
                    ? _buildBundleLoadingState()
                    : widget.product.bundleItems == null
                    ? _buildBundleEmptyState()
                    : _buildBundleItemsList(),
          ),

          // Bundle Service Fee (jika ada)
          if (data.bundleServiceFee != null && data.bundleServiceFee! > 0)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_offer_rounded,
                    size: 16,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Biaya Jasa Bundle (Packaging, Assembly, dll)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    'Rp${formatter(data.bundleServiceFee!)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBundleLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.purple),
            ),
            const SizedBox(height: 12),
            Text(
              'Memuat komposisi bundle...',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBundleEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'Belum ada item dalam bundle',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBundleItemsList() {
    // Hitung total cost dari semua items
    double totalItemsCost = 0;
    for (var item in widget.product.bundleItems ?? []) {
      double itemPrice = 0;
      if (item.itemVariant != null) {
        itemPrice = item.itemVariant!.inventory.costPrice;
      } else if (item.itemProduct != null) {
        // Ambil cost price dari product inventory
        itemPrice = item.itemProduct!.inventory?.costPrice ?? 0;
      }
      totalItemsCost += (itemPrice * item.quantity);
    }

    return Column(
      children: [
        // List of items
        ...(widget.product.bundleItems ?? []).asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return _buildBundleItemCard(item, index);
        }).toList(),

        // Divider
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Divider(color: Colors.grey.shade300),
        ),

        // Summary
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Biaya Item',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Rp${formatter(totalItemsCost)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              if (data.bundleServiceFee != null &&
                  data.bundleServiceFee! > 0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Biaya Jasa',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Rp${formatter(data.bundleServiceFee!)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Divider(color: Colors.grey.shade400),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Bundle',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Rp${formatter(totalItemsCost + data.bundleServiceFee!)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBundleItemCard(ProductBundleItem item, int index) {
    // Tentukan nama dan info produk/variant
    String itemName = '';
    String itemCode = '';
    String? itemImage;
    double itemPrice = 0;
    String unitOfMeasure = 'pcs';

    if (item.itemVariant != null) {
      itemName =
          '${item.itemProduct?.namaProduct ?? ''} - ${item.itemVariant!.variantName}';
      itemCode = item.itemVariant!.sku;
      itemImage = item.itemVariant!.image;
      itemPrice = item.itemVariant!.inventory.costPrice;
      unitOfMeasure = item.itemProduct?.unitOfMeasure ?? 'pcs';
    } else if (item.itemProduct != null) {
      itemName = item.itemProduct!.namaProduct;
      itemCode = item.itemProduct!.kodeProduct ?? '';
      itemImage = item.itemProduct!.image;
      itemPrice = item.itemProduct!.inventory?.costPrice ?? 0;
      unitOfMeasure = item.itemProduct!.unitOfMeasure;
    }

    final subtotal = itemPrice * item.quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Number Badge
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Image
          if (itemImage != null)
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(itemImage),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.image_outlined,
                color: Colors.grey.shade400,
                size: 24,
              ),
            ),
          const SizedBox(width: 12),

          // Item Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemName,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                if (itemCode.isNotEmpty)
                  Text(
                    itemCode,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${item.quantity.toStringAsFixed(0)} $unitOfMeasure',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '× Rp${formatter(itemPrice)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                if (item.notes != null && item.notes!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.notes!,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.orange.shade700,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          // Subtotal
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Rp${formatter(subtotal)}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Rest of the code remains the same...
  Widget _buildVariantTab() {
    return Container(
      decoration: BoxDecoration(color: Colors.white),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLoadingVariants)
              _buildVariantLoadingState()
            else if (_variantError != null)
              _buildVariantErrorState() // ✅ tambah ini
            else if (variants.isEmpty)
              _buildVariantEmptyState()
            else
              _buildVariantContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantLoadingState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan.shade600),
            ),
            const SizedBox(height: 16),
            Text(
              'Memuat data variant...',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantErrorState() {
    final bool isOffline =
        _variantError!.contains('SocketException') ||
        _variantError!.contains('Failed host lookup') ||
        _variantError!.contains('ClientException');

    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isOffline ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
                size: 48,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isOffline ? 'Tidak Ada Koneksi' : 'Gagal Memuat Variant',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isOffline
                  ? 'Periksa koneksi internet Anda, lalu coba lagi.'
                  : 'Terjadi kesalahan saat memuat data variant.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: fetchVariants,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.orange,
                  side: BorderSide(color: Colors.orange.shade300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.cyan.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.tune_outlined,
                size: 64,
                color: Colors.cyan.shade300,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Produk Tanpa Variant',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Produk ini belum memiliki variant.\nTambahkan variant untuk menawarkan pilihan kepada pelanggan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVariantContent() {
    return Column(
      children: [
        _buildVariantQuickStats(),
        const SizedBox(height: 24),
        _buildVariantList(),
      ],
    );
  }

  Widget _buildVariantQuickStats() {
    final totalVariants = variants.length;
    final activeVariants = variants.where((v) => v.isActive).length;
    final totalStock = variants.fold(
      0.0,
      (sum, v) => sum + v.inventory.currentStock,
    );
    final lowStockVariants =
        variants
            .where(
              (v) =>
                  v.minStockAlert != null &&
                  v.inventory.currentStock <= (v.minStockAlert ?? 0),
            )
            .length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Variant',
                '$totalVariants',
                Icons.tune_rounded,
                Colors.cyan,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Aktif',
                '$activeVariants',
                Icons.check_circle_rounded,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Total Stok',
                '${totalStock.toStringAsFixed(0)}',
                Icons.inventory_rounded,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Stok Rendah',
                '$lowStockVariants',
                Icons.warning_rounded,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVariantList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.list_rounded, color: Colors.cyan.shade600, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Daftar Variant',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...variants.map((variant) => _buildVariantCard(variant)).toList(),
      ],
    );
  }

  Widget _buildVariantCard(ProductVariant variant) {
    final isLowStock =
        variant.minStockAlert != null &&
        variant.inventory.currentStock <= (variant.minStockAlert ?? 0);
    final stockColor = isLowStock ? Colors.red : Colors.green;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: variant.isActive ? Colors.grey.shade100 : Colors.red.shade100,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.cyan.withOpacity(0.1),
                  Colors.cyan.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                if (variant.image != null)
                  Container(
                    width: 60,
                    height: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(variant.image!),
                        fit: BoxFit.cover,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 60,
                    height: 60,
                    margin: const EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.cyan.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.image_outlined,
                      color: Colors.cyan.shade400,
                      size: 30,
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        variant.variantName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'SKU: ${variant.sku}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color:
                        variant.isActive
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    variant.isActive ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      color: variant.isActive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (variant.variantAttributes.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          variant.variantAttributes.map((attr) {
                            final hasColor =
                                attr.attributeValue?.colorCode != null;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (hasColor) ...[
                                    Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: Color(
                                          int.parse(
                                            attr.attributeValue!.colorCode!
                                                .replaceAll('#', '0xFF'),
                                          ),
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.grey.shade400,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(
                                    '${attr.attribute?.name ?? 'Attr'}: ${attr.attributeValue?.value ?? '-'}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Expanded(
                      child: _buildVariantDetailCard(
                        'Harga Jual',
                        'Rp${formatter(variant.inventory.sellingPrice)}',
                        Icons.sell_rounded,
                        Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildVariantDetailCard(
                        'HPP',
                        'Rp${formatter(variant.inventory.costPrice)}',
                        Icons.monetization_on_rounded,
                        Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildVariantDetailCard(
                        'Stok',
                        '${variant.inventory.currentStock.toStringAsFixed(0)} ${data.unitOfMeasure}',
                        Icons.inventory_rounded,
                        stockColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildVariantDetailCard(
                        'Min. Stok Alert',
                        variant.minStockAlert != null
                            ? '${variant.minStockAlert!.toStringAsFixed(0)} ${data.unitOfMeasure}'
                            : 'Tidak ada',
                        Icons.notification_important_rounded,
                        Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantDetailCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatchTab(Product product) {
    batches = product.inventoryBatch;

    return Container(
      decoration: BoxDecoration(color: Colors.white),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isLoadingBatches)
              _buildLoadingState()
            else if (batches.isEmpty)
              _buildEmptyState()
            else
              _buildBatchContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan.shade600),
            ),
            const SizedBox(height: 16),
            Text(
              'Memuat data batch...',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.cyan.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.cyan.shade300,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Belum Ada Batch',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada batch inventory untuk produk ini.\nTambahkan batch pertama Anda untuk memulai.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBatchContent() {
    return Column(
      children: [
        _buildQuickStats(),
        const SizedBox(height: 24),
        _buildBatchList(),
        const SizedBox(height: 24),
        _buildDetailedSummary(),
      ],
    );
  }

  Widget _buildQuickStats() {
    final totalBatches = batches.length;
    final totalRemaining = batches.fold(
      0.0,
      (sum, batch) => sum + batch.quantityRemaining,
    );
    final lowStockBatches =
        batches
            .where((batch) => batch.quantityRemaining / batch.quantityIn < 0.2)
            .length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Batch',
            '$totalBatches',
            Icons.layers_rounded,
            Colors.cyan,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Total Sisa',
            '${totalRemaining.toStringAsFixed(0)}',
            Icons.inventory_rounded,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Stok Rendah',
            '$lowStockBatches',
            Icons.warning_rounded,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBatchList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.list_rounded, color: Colors.cyan.shade600, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Daftar Batch',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...batches.map((batch) => _buildModernBatchCard(batch)).toList(),
      ],
    );
  }

  Widget _buildModernBatchCard(ProductInventoryBatch batch) {
    final quantityIn = batch.quantityIn;
    final remainingPercentage =
        (quantityIn > 0) ? (batch.quantityRemaining / quantityIn) * 100 : 0.0;

    final isLowStock = remainingPercentage < 20 && remainingPercentage > 0;
    final isMediumStock = remainingPercentage < 50 && remainingPercentage >= 20;

    Color stockColor =
        isLowStock
            ? Colors.red
            : (isMediumStock ? Colors.orange : Colors.green);
    Color sourceColor = _getSourceColor(batch.sourceType);
    IconData sourceIcon = _getSourceIcon(batch.sourceType);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  sourceColor.withOpacity(0.1),
                  sourceColor.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: sourceColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(sourceIcon, color: sourceColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getSourceDisplayName(batch.sourceType),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: sourceColor,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Batch #${batch.id}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: stockColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${remainingPercentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: stockColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sisa Stok',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        Text(
                          '${batch.quantityRemaining.toStringAsFixed(0)} / ${batch.quantityIn.toStringAsFixed(0)} ${data.unitOfMeasure}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value:
                            (batch.quantityIn != 0)
                                ? batch.quantityRemaining / batch.quantityIn
                                : 0.0,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(stockColor),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailCard(
                        'Tanggal Masuk',
                        '${batch.entryDatetime.day}/${batch.entryDatetime.month}/${batch.entryDatetime.year}',
                        Icons.calendar_today_rounded,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDetailCard(
                        'Unit Cost',
                        'Rp${formatter(batch.unitCost)}',
                        Icons.monetization_on_rounded,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailCard(
                        'Total Value',
                        'Rp${formatter(batch.quantityRemaining * batch.unitCost)}',
                        Icons.account_balance_wallet_rounded,
                        Colors.purple,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDetailCard(
                        'Status',
                        isLowStock
                            ? 'Stok Rendah'
                            : (isMediumStock ? 'Stok Sedang' : 'Stok Aman'),
                        Icons.info_rounded,
                        stockColor,
                      ),
                    ),
                  ],
                ),
                if (batch.notes != null && batch.notes!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.notes_rounded,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Catatan',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          batch.notes!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedSummary() {
    if (batches.isEmpty) return const SizedBox.shrink();

    final totalQuantityIn = batches.fold(
      0.0,
      (sum, batch) => sum + batch.quantityIn,
    );
    final totalQuantityRemaining = batches.fold(
      0.0,
      (sum, batch) => sum + batch.quantityRemaining,
    );
    final totalValue = batches.fold(
      0.0,
      (sum, batch) => sum + (batch.quantityRemaining * batch.unitCost),
    );
    final avgUnitCost =
        batches.fold(0.0, (sum, batch) => sum + batch.unitCost) /
        batches.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.cyan.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.summarize_rounded,
                  color: Colors.cyan.shade600,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Ringkasan Batch',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
            children: [
              _buildSummaryCard(
                'Total Masuk',
                formatter(totalQuantityIn),
                Icons.input_rounded,
                Colors.blue,
              ),
              _buildSummaryCard(
                'Total Sisa',
                formatter(totalQuantityRemaining),
                Icons.inventory_rounded,
                Colors.green,
              ),
              _buildSummaryCard(
                'Nilai Total',
                'Rp${shortFormatter(totalValue)}',
                Icons.monetization_on_rounded,
                Colors.purple,
              ),
              _buildSummaryCard(
                'Rata-rata Cost',
                'Rp${shortFormatter(avgUnitCost)}',
                Icons.calculate_rounded,
                Colors.orange,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getSourceColor(String sourceType) {
    switch (sourceType.toLowerCase()) {
      case 'production':
        return Colors.blue;
      case 'purchase':
        return Colors.green;
      case 'transfer_in':
        return Colors.orange;
      case 'initial_stock':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getSourceIcon(String sourceType) {
    switch (sourceType.toLowerCase()) {
      case 'production':
        return Icons.precision_manufacturing;
      case 'purchase':
        return Icons.shopping_cart;
      case 'transfer_in':
        return Icons.move_to_inbox;
      case 'initial_stock':
        return Icons.inventory_2;
      default:
        return Icons.help_outline;
    }
  }

  String _getSourceDisplayName(String sourceType) {
    switch (sourceType.toLowerCase()) {
      case 'production':
        return 'Produksi';
      case 'purchase':
        return 'Pembelian';
      case 'transfer_in':
        return 'Transfer Masuk';
      case 'initial_stock':
        return 'Stok Awal';
      default:
        return sourceType;
    }
  }
}

// Custom delegate for sticky TabBar
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(color: Colors.white, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
