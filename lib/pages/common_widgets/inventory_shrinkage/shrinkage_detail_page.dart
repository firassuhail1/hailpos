import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/services/product_services.dart';
import 'package:pos/utils/formatter.dart';

class ShrinkageDetailPage extends StatefulWidget {
  final int shrinkageId;

  const ShrinkageDetailPage({super.key, required this.shrinkageId});

  @override
  State<ShrinkageDetailPage> createState() => _ShrinkageDetailPageState();
}

class _ShrinkageDetailPageState extends State<ShrinkageDetailPage> {
  final ProductServices productServices = ProductServices();

  bool isLoading = true;
  Map<String, dynamic> shrinkageData = {};
  String? errorMessage;

  // Color scheme - matching shrinkage report page
  static const Color primaryColor = Colors.cyan;

  @override
  void initState() {
    super.initState();
    _fetchShrinkageDetail();
  }

  Future<void> _fetchShrinkageDetail() async {
    setState(() => isLoading = true);
    try {
      final data = await productServices.getShrinkageDetail(widget.shrinkageId);

      if (data != null) {
        setState(() {
          shrinkageData = data;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Gagal memuat detail penyusutan';
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _deleteShrinkage() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
                SizedBox(width: 12),
                Text('Hapus Penyusutan?', style: TextStyle(fontSize: 18)),
              ],
            ),
            content: Text(
              'Penyusutan ini akan dihapus dan stok akan dikembalikan. Tindakan ini tidak bisa dibatalkan.',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                child: Text('Batal', style: TextStyle(color: Colors.grey[600])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Hapus', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    try {
      final success = await productServices.deleteShrinkage(widget.shrinkageId);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(child: Text('Penyusutan berhasil dihapus')),
                ],
              ),
              backgroundColor: Colors.green[600],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: EdgeInsets.all(16),
            ),
          );
          Navigator.pop(context, true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(child: Text('Gagal menghapus penyusutan')),
                ],
              ),
              backgroundColor: Colors.red[600],
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              margin: EdgeInsets.all(16),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text('Error: $e')),
              ],
            ),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Detail Penyusutan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryColor,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!isLoading && shrinkageData.isNotEmpty)
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') {
                  _deleteShrinkage();
                }
              },
              icon: Icon(Icons.more_vert, color: Colors.white),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                          SizedBox(width: 12),
                          Text('Hapus', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
            ),
        ],
      ),
      body:
          isLoading
              ? _buildLoadingShimmer()
              : errorMessage != null
              ? _buildErrorState()
              : SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProductInfoCard(),
                      SizedBox(height: 16),
                      _buildDetailsCard(),
                      SizedBox(height: 16),
                      if (shrinkageData['notes'] != null &&
                          shrinkageData['notes'].toString().isNotEmpty)
                        Column(
                          children: [_buildNotesCard(), SizedBox(height: 16)],
                        ),
                      if (shrinkageData['photo'] != null &&
                          shrinkageData['photo'].toString().isNotEmpty)
                        _buildPhotoCard(),
                      SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: primaryColor, strokeWidth: 3),
            SizedBox(height: 16),
            Text(
              'Memuat detail penyusutan...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    final error = errorMessage ?? '';

    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException');

    final bool isTimeout =
        error.contains('timeout') || error.contains('TimeoutException');

    final String title;
    final String message;
    final IconData icon;
    final Color iconColor;
    final Color bgColor;

    if (isOffline) {
      title = 'Tidak Ada Koneksi Internet';
      message = 'Periksa koneksi Wi-Fi atau data seluler Anda, lalu coba lagi.';
      icon = Icons.wifi_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else if (isTimeout) {
      title = 'Koneksi Timeout';
      message = 'Server terlalu lama merespons. Coba lagi beberapa saat.';
      icon = Icons.timer_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else {
      title = 'Gagal Memuat Data';
      message = 'Terjadi kesalahan pada server. Silakan coba lagi.';
      icon = Icons.cloud_off_rounded;
      iconColor = Colors.red[400]!;
      bgColor = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: bgColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: iconColor),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _fetchShrinkageDetail,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductInfoCard() {
    final product = shrinkageData['product'] ?? {};
    final variant = shrinkageData['product_variant'];
    final variantName = variant != null ? ' (${variant['variant_name']})' : '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.inventory_2_rounded,
                  color: primaryColor,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Informasi Produk',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            '${product['nama_product'] ?? 'Unknown'}$variantName',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          if (product['kode_product'] != null) ...[
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Kode: ${product['kode_product']}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailsCard() {
    final reason = shrinkageData['reason'] ?? '';
    final quantity = shrinkageData['quantity_lost'] ?? 0;
    final cost = shrinkageData['total_cost'] ?? 0;
    final unitCost = shrinkageData['unit_cost'] ?? 0;
    final date = shrinkageData['shrinkage_date'] ?? '';
    final creator = shrinkageData['creator'] ?? {};
    final shrinkageType = shrinkageData['shrinkage_type'] ?? '';
    final createdAt = shrinkageData['created_at'] ?? '';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 18, color: primaryColor),
              SizedBox(width: 8),
              Text(
                'Rincian Penyusutan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.bookmark_outline_rounded,
            label: 'Alasan',
            value: reason.toString().toUpperCase(),
            valueColor: Color(0xFFF59E0B),
          ),
          SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.category_outlined,
            label: 'Tipe',
            value:
                shrinkageType == 'product'
                    ? 'MTS (Produk)'
                    : 'MTO (Bahan Baku)',
          ),
          SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.inventory_2_outlined,
            label: 'Jumlah',
            value: '$quantity unit',
          ),
          SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.payments_outlined,
            label: 'Harga Satuan',
            value: formatter(double.parse(unitCost.toString())),
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.money_off_rounded, size: 18, color: Colors.red[600]),
                SizedBox(width: 10),
                Text(
                  'Total Kerugian',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacer(),
                Text(
                  formatter(double.parse(cost.toString())),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
          SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.calendar_today_rounded,
            label: 'Tanggal Penyusutan',
            value: DateFormat('dd MMM yyyy').format(DateTime.parse(date)),
          ),
          SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.person_outline_rounded,
            label: 'Dicatat oleh',
            value: creator['name'] ?? 'Unknown',
          ),
          SizedBox(height: 12),
          _buildDetailRow(
            icon: Icons.access_time_rounded,
            label: 'Waktu Pencatatan',
            value: DateFormat(
              'dd MMM yyyy HH:mm',
            ).format(DateTime.parse(createdAt)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[500]),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? Colors.grey[800],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.note_outlined, size: 18, color: Colors.blue[600]),
              SizedBox(width: 8),
              Text(
                'Catatan',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              shrinkageData['notes'] ?? '',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[700],
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoCard() {
    final photoUrl =
        'http://192.168.0.5:8000/storage/${shrinkageData['photo']}';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.image_outlined, size: 18, color: Colors.green[600]),
              SizedBox(width: 8),
              Text(
                'Foto Evidence',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder:
                      (context) => Dialog(
                        backgroundColor: Colors.transparent,
                        insetPadding: EdgeInsets.all(16),
                        child: Stack(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                constraints: BoxConstraints(
                                  maxHeight:
                                      MediaQuery.of(context).size.height * 0.8,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    photoUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        height: 300,
                                        color: Colors.black87,
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.broken_image,
                                                size: 50,
                                                color: Colors.white,
                                              ),
                                              SizedBox(height: 16),
                                              Text(
                                                'Gagal memuat foto',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 16,
                              right: 16,
                              child: IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: Icon(Icons.close, color: Colors.white),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                );
              },
              child: Image.network(
                photoUrl,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.broken_image,
                          size: 50,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Gagal memuat foto',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: double.infinity,
                    height: 300,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: primaryColor,
                        strokeWidth: 3,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.touch_app_rounded, size: 12, color: Colors.grey[500]),
              SizedBox(width: 4),
              Text(
                'Tap untuk melihat ukuran penuh',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
