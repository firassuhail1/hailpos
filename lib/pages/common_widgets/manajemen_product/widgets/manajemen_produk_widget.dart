import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Product.dart';
import 'package:pos/pages/common_widgets/manajemen_product/detail_manajemen_produk.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:shimmer/shimmer.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/services/product_services.dart';

final ProductServices services = ProductServices();

Widget buildKelolaProductCard(
  BuildContext context,
  Product product,
  int index,
  VoidCallback onRefresh,
  final Function(int, bool) updateProductStatus,
) {
  return GestureDetector(
    onTap: () async {
      final result = await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetailManajemenProduk(product: product),
        ),
      );

      if (result) {
        onRefresh();
      }
    },
    child: Container(
      padding: EdgeInsets.all(16),
      decoration: boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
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
                                    decoration: BoxDecoration(
                                      color: Colors.grey,
                                    ),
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
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.namaProduct.capitalize(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Rp${formatter(product.defaultSellingPrice)}', // jika fifo atau lifo ambil dari batch, sementara menggunakan default nya saja
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                elevation: 8,
                icon: Icon(Icons.more_vert, color: Colors.cyan),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                onSelected: (value) async {
                  if (value == 'detail') {
                    // Aksi detail
                    // final result = await Navigator.of(context).push(
                    //   MaterialPageRoute(
                    //     builder: (_) => DetailManajemenProduk(
                    //       product: product,
                    //     ),
                    //   ),
                    // );

                    // if (result) {
                    //   onRefresh();
                    // }
                  } else if (value == 'edit') {
                    // Aksi edit
                    // final result = await Navigator.of(context).push(
                    //   MaterialPageRoute(
                    //     builder: (_) => EditProduk(
                    //       product: product,
                    //     ),
                    //   ),
                    // );

                    // if (result) {
                    //   onRefresh();
                    // }
                    // } else if (value == 'kulakan') {
                    //   // Aksi kulakan
                    //   final result = await Navigator.of(context).push(
                    //     MaterialPageRoute(
                    //       builder: (_) => KulakanForm(
                    //         product: product,
                    //       ),
                    //     ),
                    //   );

                    //   if (result) {
                    //     onRefresh();
                    //   }
                    // } else if (value == 'produksi') {
                    // Aksi produksi
                    // final result = await Navigator.of(context).push(
                    //   MaterialPageRoute(
                    //     builder: (_) => Produksi(
                    //       product: product,
                    //     ),
                    //   ),
                    // );

                    // if (result) {
                    //   onRefresh();
                    // }
                  } else if (value == 'hapus') {
                    final response = await showDialog<bool>(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: const Text("Konfirmasi"),
                            content: Text(
                              'Apakah anda yakin ingin menghapus produk ini?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Batal"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.cyan,
                                ),
                                child: const Text(
                                  "Yakin",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                    );

                    if (response == true) {
                      final result = await services.deleteProduct(product.id);

                      if (result['success'] == true) {
                        onRefresh();
                        Flushbar(
                          margin: const EdgeInsets.all(16),
                          borderRadius: BorderRadius.circular(12),
                          backgroundColor: Color(0xFF10B981),
                          icon: const Icon(
                            Icons.check_circle,
                            color: Colors.white,
                          ),
                          duration: const Duration(seconds: 3),
                          messageText: Text(
                            result['message'],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ).show(context);
                      }
                    }
                  }
                },
                itemBuilder:
                    (context) => [
                      _buildPopupItem(
                        Icons.info_outline,
                        'Detail Produk',
                        Colors.grey.shade700,
                        'detail',
                      ),
                      _buildPopupItem(
                        Icons.edit_outlined,
                        'Edit Produk',
                        Colors.blueGrey,
                        'edit',
                      ),
                      // if (!product.isProducible)
                      //   _buildPopupItem(Icons.shopping_cart_outlined,
                      //       'Buat Pembelian', Colors.blueGrey, 'kulakan'),
                      // if (product.isProducible)
                      //   _buildPopupItem(Icons.precision_manufacturing_outlined,
                      //       'Produksi', Colors.blueGrey, 'produksi'),
                      _buildPopupItem(
                        Icons.delete_outline,
                        'Hapus Produk',
                        Colors.red.shade400,
                        'hapus',
                        isDanger: true,
                      ),
                    ],
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 20,
                      child: Transform.scale(
                        scaleY: 0.65,
                        scaleX: 0.68,
                        child: Switch(
                          // value: product.productInventory.isAvailableInOutlet,
                          value: true,
                          onChanged: (value) async {
                            try {
                              updateProductStatus(index, value);

                              services.editStatusProduct(product.id, value);
                            } catch (e) {
                              print('eror');
                            }
                          },
                          activeColor: Colors.white,
                          activeTrackColor: Colors.cyan,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      // product.isSwitched ? 'Tersedia' : 'Habis',
                      'Aktif',
                      style: TextStyle(color: Colors.cyan, fontSize: 14),
                    ),
                  ],
                ),
                SizedBox(width: 12),
                Text(
                  'Total Stok ${formatter(product.inventories.fold(0.0, (sum, item) => sum + item.currentStock))}',
                  style: TextStyle(color: Colors.cyan),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildProductOutletCard(
  BuildContext context,
  Product product,
  int index,
  VoidCallback onRefresh,
  final Function(int, bool) updateProductStatus,
  Outlet outlet,
) {
  final productInventory = product.inventories.firstWhere(
    (item) => item.outletId == outlet.id,
  );

  return GestureDetector(
    onTap: () async {
      // final result = await Navigator.of(context).push(
      //   MaterialPageRoute(
      //     builder: (_) => DetailProduk(
      //       product: product,
      //     ),
      //   ),
      // );

      // if (result) {
      //   onRefresh();
      // }
    },
    child: Container(
      padding: EdgeInsets.all(16),
      decoration: boxDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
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
                                    decoration: BoxDecoration(
                                      color: Colors.grey,
                                    ),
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
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.namaProduct.capitalize(),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Rp${formatter(productInventory.sellingPrice)}', // jika fifo atau lifo ambil dari batch, sementara menggunakan default nya saja
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                elevation: 8,
                icon: Icon(Icons.more_vert, color: Colors.cyan),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                onSelected: (value) async {
                  if (value == 'detail') {
                    // Aksi detail
                    // final result = await Navigator.of(context).push(
                    //   MaterialPageRoute(
                    //     builder: (_) => DetailProduk(
                    //       product: product,
                    //     ),
                    //   ),
                    // );

                    // if (result) {
                    //   onRefresh();
                    // }
                  } else if (value == 'edit') {
                    // Aksi edit
                    // final result = await Navigator.of(context).push(
                    //   MaterialPageRoute(
                    //     builder: (_) => EditProduk(
                    //       product: product,
                    //     ),
                    //   ),
                    // );

                    // if (result) {
                    //   onRefresh();
                    // }
                    // } else if (value == 'kulakan') {
                    //   // Aksi kulakan
                    //   final result = await Navigator.of(context).push(
                    //     MaterialPageRoute(
                    //       builder: (_) => KulakanForm(
                    //         product: product,
                    //       ),
                    //     ),
                    //   );

                    //   if (result) {
                    //     onRefresh();
                    //   }
                    // } else if (value == 'produksi') {
                    // Aksi produksi
                    // final result = await Navigator.of(context).push(
                    //   MaterialPageRoute(
                    //     builder: (_) => Produksi(
                    //       product: product,
                    //     ),
                    //   ),
                    // );

                    // if (result) {
                    //   onRefresh();
                    // }
                  } else if (value == 'hapus') {
                    final response = await showDialog<bool>(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: const Text("Konfirmasi"),
                            content: Text(
                              'Apakah anda yakin ingin menghapus produk ini?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text("Batal"),
                              ),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.cyan,
                                ),
                                child: const Text(
                                  "Yakin",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                    );

                    if (response == true) {
                      final result = await services.deleteProduct(product.id);

                      if (result['success'] == true) {
                        onRefresh();
                        Flushbar(
                          margin: const EdgeInsets.all(16),
                          borderRadius: BorderRadius.circular(12),
                          backgroundColor: Color(0xFF10B981),
                          icon: const Icon(
                            Icons.check_circle,
                            color: Colors.white,
                          ),
                          duration: const Duration(seconds: 3),
                          messageText: Text(
                            result['message'],
                            style: const TextStyle(color: Colors.white),
                          ),
                        ).show(context);
                      }
                    }
                  }
                },
                itemBuilder:
                    (context) => [
                      _buildPopupItem(
                        Icons.info_outline,
                        'Detail Produk',
                        Colors.grey.shade700,
                        'detail',
                      ),
                      _buildPopupItem(
                        Icons.edit_outlined,
                        'Edit Produk',
                        Colors.blueGrey,
                        'edit',
                      ),
                      // if (!product.isProducible)
                      //   _buildPopupItem(Icons.shopping_cart_outlined,
                      //       'Buat Pembelian', Colors.blueGrey, 'kulakan'),
                      // if (product.isProducible)
                      //   _buildPopupItem(Icons.precision_manufacturing_outlined,
                      //       'Produksi', Colors.blueGrey, 'produksi'),
                      _buildPopupItem(
                        Icons.delete_outline,
                        'Hapus Produk',
                        Colors.red.shade400,
                        'hapus',
                        isDanger: true,
                      ),
                    ],
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 20,
                      child: Transform.scale(
                        scaleY: 0.65,
                        scaleX: 0.68,
                        child: Switch(
                          // value: product.productInventory.isAvailableInOutlet,
                          value: true,
                          onChanged: (value) async {
                            try {
                              updateProductStatus(index, value);

                              services.editStatusProduct(product.id, value);
                            } catch (e) {
                              print('eror');
                            }
                          },
                          activeColor: Colors.white,
                          activeTrackColor: Colors.cyan,
                          inactiveThumbColor: Colors.grey.shade400,
                          inactiveTrackColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      // product.isSwitched ? 'Tersedia' : 'Habis',
                      'Tersedia',
                      style: TextStyle(color: Colors.cyan, fontSize: 14),
                    ),
                  ],
                ),
                SizedBox(width: 12),
                Text(
                  'Stok di Gudang ${formatter(productInventory.currentStock)}',
                  style: TextStyle(color: Colors.cyan),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

BoxDecoration boxDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(8),
  );
}

Widget buildShimmerCard() {
  return Container(
    padding: EdgeInsets.all(16),
    decoration: boxDecoration(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header (gambar + teks + icon)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar produk
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            SizedBox(width: 16),
            // Nama produk & harga
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  // Nama produk (panjang)
                  Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 12,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 8),
                  // Harga (pendek)
                  Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 10,
                      width: 80,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8),
            // Icon more
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                margin: EdgeInsets.only(top: 14),
                width: 12,
                height: 30,
                color: Colors.white,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        // Footer bawah (Switch dan stok)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Switch dan label 'Tersedia'
            Row(
              children: [
                SizedBox(width: 16),
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(height: 12, width: 50, color: Colors.white),
                ),
              ],
            ),
            // Info stok
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(height: 12, width: 60, color: Colors.white),
            ),
          ],
        ),
      ],
    ),
  );
}

PopupMenuItem<String> _buildPopupItem(
  IconData icon,
  String text,
  Color color,
  String value, {
  bool isDanger = false,
}) {
  return PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        Icon(icon, color: color, size: 20),
        SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(color: isDanger ? Colors.red[400] : Colors.black87),
        ),
      ],
    ),
  );
}
