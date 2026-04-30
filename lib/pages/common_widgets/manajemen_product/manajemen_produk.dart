import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/inventory_shrinkage_page.dart';
import 'package:pos/pages/common_widgets/inventory_shrinkage/shrinkage_history_page.dart';
import 'package:pos/pages/common_widgets/manajemen_product/category/edit_category.dart';
import 'package:pos/pages/common_widgets/manajemen_product/category/tambah_category.dart';
import 'package:pos/pages/common_widgets/manajemen_product/detail_manajemen_produk.dart';
import 'package:pos/pages/common_widgets/manajemen_product/edit_produk.dart';
import 'package:pos/pages/common_widgets/manajemen_product/manage_product_attribute.dart';
import 'package:pos/pages/common_widgets/manajemen_product/tambah_produk.dart';
import 'package:pos/pages/common_widgets/manajemen_product/widgets/manajemen_produk_widget.dart';
import 'package:pos/services/category_services.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/utils/price_variant_display.dart';
import 'package:pos/utils/showdialog.dart';
import 'package:pos/utils/total_variant_display.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:shimmer/shimmer.dart';

class ManajemenProduk extends StatefulWidget {
  const ManajemenProduk({super.key});

  @override
  State<ManajemenProduk> createState() => _ManajemenProdukState();
}

class _ManajemenProdukState extends State<ManajemenProduk> {
  final ProductServices productServices = ProductServices();
  final MainServices services = MainServices();

  PageController _pageController = PageController();
  RefreshController _refreshControllerKelolaProduk = RefreshController();
  int _selectedTabTop = 0;
  TextEditingController searchController = TextEditingController();

  Outlet? outlet;
  late List<Product> products = [];
  late List<Product> _filteredProduct;

  List<Category> categories = [];
  List<Category> filteredCategory = [];
  bool isCategoryLoading = true;

  bool isLoading = true;
  String _filterQuery = '';

  // Fungsi untuk mengubah tab atas
  void _onTopTabTapped(int index) {
    setState(() {
      _selectedTabTop = index;
    });
    // Mengubah halaman pada PageView sesuai tab yang dipilih
    _pageController.animateToPage(
      index,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void initState() {
    super.initState();
    fetchProducts("for-kelola");
    fetchCategories();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _refreshControllerKelolaProduk.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchProducts(String tipe) async {
    await fetchProductsForKelola("for-kelola");
  }

  Future<void> fetchProductsForKelola(String tipe) async {
    final result = await productServices.fetchProducts(tipe);
    final _outlet = await services.getOutlet();

    setState(() {
      products = result;
      _filteredProduct = products;
      outlet = _outlet;
      isLoading = false;
    });
  }

  Future<void> fetchCategories() async {
    final result = await CategoryServices().fetchCategories();
    setState(() {
      categories = result;
      filteredCategory = result;
      isCategoryLoading = false;
    });
  }

  void _applyFilterAndSort() {
    // Apply search filter
    List<Product> filteredList = products;

    if (_filterQuery.isNotEmpty) {
      filteredList =
          filteredList.where((product) {
            // Filter by name
            if (product.namaProduct.toLowerCase().contains(
              _filterQuery.toLowerCase(),
            )) {
              return true;
            }
            // Filter by code
            if (product.kodeProduct == _filterQuery) {
              return true;
            }

            return false;
          }).toList();
    }

    setState(() {
      _filteredProduct = filteredList;
    });

    if (_filteredProduct.isNotEmpty) {
      // print("hello : ${_filteredProduct[0].namaProduct}");
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filterQuery = query;
      _applyFilterAndSort();
    });
  }

  void _scanByCode() async {
    // final result = await Navigator.of(context).push(
    //   MaterialPageRoute(builder: (_) => const Scanner()),
    // );

    // Product? foundProduct;

    // if (result != null) {
    //   try {
    //     foundProduct = products.firstWhere(
    //         (item) => item.kodeProduct?.toLowerCase() == result.toLowerCase());

    //     // Navigator.of(context).push(
    //     //   MaterialPageRoute(
    //     //     builder: (_) => DetailProduk(product: foundProduct!),
    //     //   ),
    //     // );
    //     print(foundProduct);
    //   } catch (e) {
    //     await Flushbar(
    //       margin: const EdgeInsets.all(16),
    //       borderRadius: BorderRadius.circular(12),
    //       backgroundColor: Colors.red.shade600,
    //       icon: Icon(Icons.error, color: Colors.white),
    //       duration: const Duration(seconds: 2),
    //       messageText: Text(
    //         'Produk tidak ada',
    //         style: const TextStyle(color: Colors.white),
    //       ),
    //     ).show(context);

    //     _scanByCode();
    //   }
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(),
      drawer: CommonDrawer(currentRoute: 'product'),
      body: Column(
        children: [
          // Header dengan search bar
          Container(
            color: Colors.white,
            // padding: EdgeInsets.only(top: 30),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                        hintText: 'Cari Produk',
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        hintStyle: TextStyle(fontWeight: FontWeight.w200),
                        filled: true,
                        fillColor: Colors.white,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            width: 0.2,
                            color: Colors.grey,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            width: 1.0,
                            color: Colors.cyan,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: products.isNotEmpty ? _scanByCode : null,
                    icon: Icon(MdiIcons.barcodeScan),
                  ),
                ],
              ),
            ),
          ),

          // Tab bar
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _onTopTabTapped(0),
                  child: Container(
                    padding: EdgeInsets.only(top: 6, bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color:
                              _selectedTabTop == 0
                                  ? Colors.cyan
                                  : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Kelola Produk',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                _selectedTabTop == 0
                                    ? Colors.cyan
                                    : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => _onTopTabTapped(1),
                  child: Container(
                    padding: EdgeInsets.only(top: 6, bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color:
                              _selectedTabTop == 1
                                  ? Colors.cyan
                                  : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Kelola Kategori',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                _selectedTabTop == 1
                                    ? Colors.cyan
                                    : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => _onTopTabTapped(2),
                  child: Container(
                    padding: EdgeInsets.only(top: 6, bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        bottom: BorderSide(
                          color:
                              _selectedTabTop == 2
                                  ? Colors.cyan
                                  : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Kelola Attribute',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                _selectedTabTop == 2
                                    ? Colors.cyan
                                    : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // PageView untuk konten
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _selectedTabTop = index;
                });
              },
              physics: const ClampingScrollPhysics(),
              children: [
                // Halaman 1: Kelola Produk (halaman yang sudah ada)
                _buildKelolaProductPage(),
                // Halaman 2: Kelola Kategori (halaman yang sudah ada)
                _buildKelolaCategoryPage(),
                // Halaman 3: Kelola Attribute Variant (halaman yang sudah ada)
                ManageProductAttributes(withAppBar: false),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton:
          _selectedTabTop == 0
              ? FloatingActionButton(
                onPressed: () async {
                  final result = await Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => TambahProduk()));
                  if (result == true) fetchProducts("for-kelola");
                },
                backgroundColor: Colors.orange,
                child: Icon(Icons.add, color: Colors.white),
              )
              : _selectedTabTop == 1
              ? FloatingActionButton(
                onPressed: () async {
                  final result = await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TambahKategoriPage()),
                  );
                  if (result == true) fetchCategories();
                },
                backgroundColor: Colors.blue,
                child: Icon(Icons.add, color: Colors.white),
              )
              : null,
    );
  }

  // Halaman untuk tab "Kelola Produk"
  Widget _buildKelolaProductPage() {
    return SmartRefresher(
      controller: _refreshControllerKelolaProduk,
      onRefresh: () async {
        await fetchProducts("for-kelola");
        _refreshControllerKelolaProduk.refreshCompleted();
      },
      header: WaterDropHeader(
        complete: Text("Sudah up to date!"),
        waterDropColor: Colors.cyan,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 16),
            // List produk dengan padding
            isLoading
                ? ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 5, // Jumlah dummy shimmer
                  itemBuilder: (context, index) {
                    return Column(
                      children: [buildShimmerCard(), SizedBox(height: 16)],
                    );
                  },
                )
                : _filteredProduct.isEmpty
                ? buildProductCardEmpty()
                : ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filteredProduct.length,
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        buildKelolaProductCardWithVariants(
                          context,
                          _filteredProduct[index],
                          index,
                          () async {
                            await fetchProducts("for-kelola");
                          },
                          (int index, bool value) async {
                            // setState(() {
                            //   _filteredProduct[index]
                            //       .productInventory
                            //       .isAvailableInOutlet = value;
                            // });
                          },
                        ),
                        SizedBox(height: 16),
                      ],
                    );
                  },
                ),
            SizedBox(height: 70),
          ],
        ),
      ),
    );
  }

  Widget buildKelolaProductCardWithVariants(
    BuildContext context,
    Product product,
    int index,
    Function() onRefresh,
    Function(int, bool) onToggle,
  ) {
    final infinity = !product.isStockTracked;
    final totalStock = totalVariantDisplay(product);
    final ditangguhkan = totalVariantDisplayBundle(product);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetailManajemenProduk(product: product),
            ),
          );

          if (result) {
            await fetchProducts('for-kelola');
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Image
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: CachedNetworkImage(
                          imageUrl: product.image ?? "",
                          placeholder:
                              (context, url) => Shimmer.fromColors(
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(color: Colors.grey),
                                ),
                                baseColor: Colors.grey[300]!,
                                highlightColor: Colors.grey[100]!,
                              ),
                          errorWidget:
                              (context, url, error) => Icon(
                                Icons.broken_image,
                                size: 50,
                                color: Colors.cyan,
                              ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),

                  // Product Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Name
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
                            // Badge jika punya variant
                            if (product.hasVariant)
                              Container(
                                margin: EdgeInsets.only(left: 8),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.purple.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.purple.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.widgets,
                                      size: 12,
                                      color: Colors.purple[700],
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      '${product.variants?.length ?? 0}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.purple[700],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 4),

                        // Product Code
                        if (product.kodeProduct != null)
                          Text(
                            'Kode: ${product.kodeProduct}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        SizedBox(height: 8),

                        // Price Display
                        if (product.hasVariant)
                          Text(
                            priceVariantDisplay(product),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        if (!product.hasVariant)
                          Text(
                            formatter(product.inventory?.sellingPrice),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Actions Menu
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                    onSelected: (value) async {
                      switch (value) {
                        case 'edit':
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EditProduk(product: product),
                            ),
                          );

                          if (result) {
                            fetchProducts("for-kelola");
                          }
                          break;
                        case 'shrinkage':
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (_) =>
                                      InventoryShrinkagePage(product: product),
                            ),
                          );
                          if (result) {
                            // Refresh data setelah shrinkage
                            await fetchProducts("for-kelola");
                          }
                          break;
                        case 'history_shrinkage':
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ShrinkageHistoryPage(product: product),
                            ),
                          );
                          break;
                        case 'detail':
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) =>
                                      DetailManajemenProduk(product: product),
                            ),
                          );

                          if (result) {
                            await fetchProducts('for-kelola');
                          }
                          break;
                        case 'duplicate':
                          final result = await productServices.duplicateProduct(
                            product.id,
                          );
                          final newProductId = result['new_product_id'];

                          Product newProduct = await productServices.getProduct(
                            newProductId.toString(),
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditProduk(product: newProduct),
                            ),
                          );
                          break;
                        case 'delete':
                          final result = await confirmDialog(
                            context,
                            "Peringatan",
                            "Apakah anda yakin ingin menghapus product ini?",
                          );
                          if (result) {
                            await productServices.deleteProduct(product.id);
                            await fetchProducts('for-kelola');
                          }

                          break;
                      }
                    },
                    itemBuilder:
                        (context) => [
                          PopupMenuItem(
                            value: 'detail',
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, size: 18),
                                SizedBox(width: 8),
                                Text('Detail'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 18),
                                SizedBox(width: 8),
                                Text('Edit'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'shrinkage',
                            child: Row(
                              children: [
                                Icon(Icons.trending_down, size: 18),
                                SizedBox(width: 8),
                                Text('Shrinkage'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'history_shrinkage',
                            child: Row(
                              children: [
                                Icon(Icons.history, size: 18),
                                SizedBox(width: 8),
                                Text('History Shrinkage'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'duplicate',
                            child: Row(
                              children: [
                                Icon(Icons.copy_outlined, size: 18),
                                SizedBox(width: 8),
                                Text('Duplikat'),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  size: 18,
                                  color: Colors.red,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Hapus',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                          ),
                        ],
                  ),
                ],
              ),

              Divider(height: 16),

              // Bottom Info Row
              Row(
                children: [
                  // Stock Info
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color:
                            totalStock > 0 || infinity
                                ? Colors.green.withOpacity(0.1)
                                : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.inventory_2,
                            size: 16,
                            color:
                                totalStock > 0 || infinity
                                    ? Colors.green[700]
                                    : Colors.red[700],
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child:
                                infinity
                                    ? Row(
                                      children: [
                                        Text(
                                          'Stok : ',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Icon(
                                          Icons.all_inclusive,
                                          color: Colors.grey,
                                          size: 14,
                                        ),
                                      ],
                                    )
                                    : Text(
                                      product.variants != []
                                          ? product.productType == "bundle"
                                              ? 'Total: ${totalStock.toStringAsFixed(0)} ${product.unitOfMeasure}'
                                              : 'Total: ${totalStock.toStringAsFixed(0)} ${product.unitOfMeasure} ${ditangguhkan > 0 ? ' (${ditangguhkan} in bundle)' : ''}'
                                          : 'Stok: ${totalStock.toStringAsFixed(0)} ${product.unitOfMeasure}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            totalStock > 0
                                                ? Colors.green[700]
                                                : Colors.red[700],
                                      ),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8),

                  // Category
                  if (product.category != null)
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.category,
                              size: 16,
                              color: Colors.blue[700],
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                product.category?.name ?? "-",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),

              // Variant Preview (jika ada variant, tampilkan preview 3 variant pertama)
              if (product.variants != null &&
                  product.variants != null &&
                  product.variants!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 12),
                    Text(
                      'Variasi:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        // Tampilkan max 3 variant sebagai preview
                        ...product.variants!.take(3).map((variant) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: Text(
                              variant.variantName,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[700],
                              ),
                            ),
                          );
                        }).toList(),

                        // Jika lebih dari 3, tampilkan +X lainnya
                        if (product.variants!.length > 3)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.purple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: Colors.purple.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              '+${product.variants!.length - 3} lainnya',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.purple[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKelolaCategoryPage() {
    return Column(
      children: [
        SizedBox(height: 10),

        // ====== LIST CATEGORY ======
        Expanded(
          child:
              isCategoryLoading
                  ? ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 6,
                    itemBuilder:
                        (context, index) => Column(
                          children: [
                            Shimmer.fromColors(
                              baseColor: Colors.grey[300]!,
                              highlightColor: Colors.grey[100]!,
                              child: Container(
                                height: 60,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            SizedBox(height: 16),
                          ],
                        ),
                  )
                  : filteredCategory.isEmpty
                  ? Center(
                    child: Text(
                      "Belum ada kategori",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                  : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filteredCategory.length,
                    itemBuilder: (context, index) {
                      final category = filteredCategory[index];
                      return Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 5,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              title: Text(
                                category.name!.capitalize(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),

                              // subtitle: Text(
                              //   "Total produk: ${category.totalProduct}",
                              //   style: TextStyle(
                              //     fontSize: 12,
                              //     color: Colors.grey[600],
                              //   ),
                              // ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  switch (value) {
                                    case 'edit':
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder:
                                              (_) => EditKategoriPage(
                                                category: category,
                                              ),
                                        ),
                                      ).then((value) {
                                        if (value == true) fetchCategories();
                                      });
                                      break;

                                    case 'delete':
                                      showDialog(
                                        context: context,
                                        builder:
                                            (_) => AlertDialog(
                                              title: Text("Hapus Kategori"),
                                              content: Text(
                                                "Yakin ingin menghapus kategori ini?",
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                      ),
                                                  child: Text("Batal"),
                                                ),
                                                TextButton(
                                                  onPressed: () async {
                                                    await CategoryServices()
                                                        .deleteCategory(
                                                          category.id,
                                                        );

                                                    Navigator.pop(context);
                                                    fetchCategories();
                                                  },
                                                  child: Text(
                                                    "Hapus",
                                                    style: TextStyle(
                                                      color: Colors.red,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                      );
                                      break;
                                  }
                                },
                                itemBuilder:
                                    (context) => [
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Row(
                                          children: [
                                            Icon(Icons.edit, size: 18),
                                            SizedBox(width: 8),
                                            Text("Edit"),
                                          ],
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.delete_outline,
                                              size: 18,
                                              color: Colors.red,
                                            ),
                                            SizedBox(width: 8),
                                            Text("Hapus"),
                                          ],
                                        ),
                                      ),
                                    ],
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                        ],
                      );
                    },
                  ),
        ),
      ],
    );
  }

  Widget buildProductCardEmpty() {
    return SizedBox(
      height: 400,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              color: Colors.grey[400],
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'Tidak ada produk ditemukan',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada produk yang tersedia atau\ncoba gunakan filter pencarian yang berbeda',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// class NoOverscrollBehavior extends ScrollBehavior {
//   @override
//   Widget buildOverscrollIndicator(
//     BuildContext context,
//     Widget child,
//     ScrollableDetails details,
//   ) {
//     return child; // Tidak ada indicator overscroll
//   }

//   @override
//   ScrollPhysics getScrollPhysics(BuildContext context) {
//     return const ClampingScrollPhysics(); // Menghentikan scroll mentok
//   }
// }
