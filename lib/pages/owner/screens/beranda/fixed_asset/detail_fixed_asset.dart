import 'package:flutter/material.dart';
import 'package:pos/controller/fixed_asset_controller.dart';
import 'package:pos/pages/owner/screens/beranda/fixed_asset/fixed_asset_form.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class FixedAssetDetailScreen extends StatefulWidget {
  final int assetId;

  const FixedAssetDetailScreen({Key? key, required this.assetId})
    : super(key: key);

  @override
  State<FixedAssetDetailScreen> createState() => _FixedAssetDetailScreenState();
}

class _FixedAssetDetailScreenState extends State<FixedAssetDetailScreen> {
  // Cyan Color Scheme (sama dengan screen lainnya)
  static const Color primaryCyan = Colors.cyan;
  static const Color darkCyan = Color(0xFF0097A7);
  // static const Color backgroundCyan = Color(0xFFE0F7FA);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FixedAssetController>().fetchAssetDetail(widget.assetId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Detail Asset',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryCyan,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Consumer<FixedAssetController>(
            builder: (context, controller, _) {
              if (controller.selectedAsset?.status == 'active') {
                return PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: Colors.white),
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => FixedAssetFormScreen(
                                asset: controller.selectedAsset,
                              ),
                        ),
                      ).then(
                        (_) => controller.fetchAssetDetail(widget.assetId),
                      );
                    } else if (value == 'adjust') {
                      _showComingSoonDialog(context, 'Adjustment');
                    } else if (value == 'dispose') {
                      _showComingSoonDialog(context, 'Disposal');
                    }
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: primaryCyan,
                              ),
                              SizedBox(width: 12),
                              Text('Edit Info'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'adjust',
                          child: Row(
                            children: [
                              Icon(
                                Icons.tune_outlined,
                                size: 20,
                                color: Color(0xFFF59E0B),
                              ),
                              SizedBox(width: 12),
                              Text('Adjustment'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'dispose',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: Colors.red,
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Disposal',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: Consumer<FixedAssetController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
                  SizedBox(height: 16),
                  Text(
                    'Memuat detail asset...',
                    style: TextStyle(color: Colors.grey[600], fontSize: 14),
                  ),
                ],
              ),
            );
          }

          if (controller.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(48.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 80,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Terjadi Kesalahan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.error!,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed:
                          () => controller.fetchAssetDetail(widget.assetId),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryCyan,
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final asset = controller.selectedAsset;
          if (asset == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Asset tidak ditemukan',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card dengan Nama Asset
                _buildHeaderCard(asset),
                const SizedBox(height: 16),

                // Quick Stats
                _buildQuickStats(asset, currencyFormat),
                const SizedBox(height: 24),

                // Basic Info Section
                _buildSectionHeader(
                  icon: Icons.info_outline,
                  title: 'Informasi Dasar',
                  color: Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),
                _buildCard(
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Kode Asset',
                        asset.assetCode,
                        icon: Icons.qr_code_2_outlined,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Tipe Asset',
                        _getAssetTypeLabel(asset.assetType),
                        icon: Icons.category_outlined,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Kategori',
                        asset.category == 'tangible'
                            ? 'Tangible (Berwujud)'
                            : 'Intangible (Tidak Berwujud)',
                        icon: Icons.label_outlined,
                      ),
                      if (asset.outlet != null) ...[
                        _buildDivider(),
                        _buildInfoRow(
                          'Outlet',
                          asset.outlet!.outletName,
                          icon: Icons.store_outlined,
                        ),
                      ],
                      if (asset.location != null) ...[
                        _buildDivider(),
                        _buildInfoRow(
                          'Lokasi',
                          asset.location!,
                          icon: Icons.place_outlined,
                        ),
                      ],
                      if (asset.serialNumber != null) ...[
                        _buildDivider(),
                        _buildInfoRow(
                          'Serial Number',
                          asset.serialNumber!,
                          icon: Icons.confirmation_number_outlined,
                        ),
                      ],
                      if (asset.description != null) ...[
                        _buildDivider(),
                        _buildDescriptionRow('Deskripsi', asset.description!),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Financial Info Section
                _buildSectionHeader(
                  icon: Icons.payment,
                  title: 'Informasi Keuangan',
                  color: Color(0xFF10B981),
                ),
                const SizedBox(height: 12),
                _buildCard(
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Harga Beli',
                        currencyFormat.format(asset.purchasePrice),
                        icon: Icons.shopping_cart_outlined,
                        valueColor: Colors.grey[800],
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Nilai Sisa',
                        currencyFormat.format(asset.salvageValue),
                        icon: Icons.attach_money_outlined,
                        valueColor: Colors.grey[800],
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Nilai Buku Saat Ini',
                        currencyFormat.format(asset.bookValue),
                        icon: Icons.account_balance_wallet_outlined,
                        valueColor: primaryCyan,
                        isBold: true,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Akumulasi Depresiasi',
                        currencyFormat.format(asset.accumulatedDepreciation),
                        icon: Icons.trending_down_outlined,
                        valueColor: Colors.red[600],
                        isBold: true,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Depresiasi per Bulan',
                        currencyFormat.format(asset.monthlyDepreciation),
                        icon: Icons.calendar_month_outlined,
                        valueColor: Colors.grey[800],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Depreciation Info Section
                _buildSectionHeader(
                  icon: Icons.trending_down_outlined,
                  title: 'Informasi Depresiasi',
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(height: 12),
                _buildCard(
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Umur Ekonomis',
                        '${asset.usefulLifeYears} Tahun',
                        icon: Icons.access_time_outlined,
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Sisa Umur',
                        '${asset.remainingUsefulLifeMonths} Bulan',
                        icon: Icons.hourglass_bottom_outlined,
                        valueColor:
                            asset.remainingUsefulLifeMonths < 12
                                ? Colors.orange[700]
                                : Colors.grey[800],
                      ),
                      _buildDivider(),
                      _buildInfoRow(
                        'Metode Depresiasi',
                        asset.depreciationMethod == 'straight_line'
                            ? 'Garis Lurus (Straight Line)'
                            : 'Saldo Menurun',
                        icon: Icons.calculate_outlined,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Purchase Info Section
                _buildSectionHeader(
                  icon: Icons.business_outlined,
                  title: 'Informasi Pembelian',
                  color: Color(0xFF8B5CF6),
                ),
                const SizedBox(height: 12),
                _buildCard(
                  child: Column(
                    children: [
                      _buildInfoRow(
                        'Tanggal Beli',
                        DateFormat('dd MMMM yyyy').format(asset.purchaseDate),
                        icon: Icons.calendar_today_outlined,
                      ),
                      if (asset.supplierName != null) ...[
                        _buildDivider(),
                        _buildInfoRow(
                          'Supplier',
                          asset.supplierName!,
                          icon: Icons.local_shipping_outlined,
                        ),
                      ],
                      if (asset.purchaseInvoiceNumber != null) ...[
                        _buildDivider(),
                        _buildInfoRow(
                          'No. Invoice',
                          asset.purchaseInvoiceNumber!,
                          icon: Icons.receipt_long_outlined,
                        ),
                      ],
                      if (asset.warrantyEndDate != null) ...[
                        _buildDivider(),
                        _buildInfoRow(
                          'Garansi Sampai',
                          DateFormat(
                            'dd MMMM yyyy',
                          ).format(asset.warrantyEndDate!),
                          icon: Icons.verified_user_outlined,
                          valueColor:
                              asset.warrantyEndDate!.isAfter(DateTime.now())
                                  ? Color(0xFF10B981)
                                  : Colors.red[600],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Depreciation Schedule
                if (controller.depreciationSchedule.isNotEmpty) ...[
                  _buildSectionHeader(
                    icon: Icons.schedule_outlined,
                    title: 'Jadwal Depresiasi',
                    color: Color(0xFF6366F1),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Color(0xFF6366F1).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 16,
                                color: Color(0xFF6366F1),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '12 Bulan Ke Depan',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6366F1),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowHeight: 48,
                            dataRowHeight: 56,
                            headingRowColor: MaterialStateProperty.all(
                              primaryCyan.withOpacity(0.1),
                            ),
                            columnSpacing: 20,
                            horizontalMargin: 0,
                            columns: [
                              DataColumn(
                                label: Text(
                                  'Periode',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryCyan,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Depresiasi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryCyan,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Akumulasi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryCyan,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Nilai Buku',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryCyan,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                            rows:
                                controller.depreciationSchedule.map((schedule) {
                                  return DataRow(
                                    cells: [
                                      DataCell(
                                        Text(
                                          schedule.period,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          currencyFormat.format(
                                            schedule.depreciationAmount,
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          currencyFormat.format(
                                            schedule.accumulatedDepreciation,
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.red[600],
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          currencyFormat.format(
                                            schedule.bookValue,
                                          ),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: primaryCyan,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(asset) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryCyan, darkCyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryCyan.withOpacity(0.3),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.inventory_2, color: Colors.white, size: 28),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.assetName,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      _getAssetTypeLabel(asset.assetType),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildStatusChip(asset.status),
        ],
      ),
    );
  }

  Widget _buildQuickStats(asset, NumberFormat currencyFormat) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            label: 'Nilai Buku',
            value: currencyFormat.format(asset.bookValue),
            icon: Icons.account_balance_wallet_outlined,
            color: Color(0xFF10B981),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            label: 'Depresiasi',
            value: currencyFormat.format(asset.accumulatedDepreciation),
            icon: Icons.trending_down_outlined,
            color: Color(0xFFEF4444),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: 12),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    IconData? icon,
    Color? valueColor,
    bool isBold = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: primaryCyan),
          SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? Colors.grey[800],
            ),
            textAlign: TextAlign.right,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.notes_outlined, size: 18, color: primaryCyan),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Divider(height: 32, color: Colors.grey[200]);
  }

  Widget _buildStatusChip(String status) {
    // Color color;
    String label;
    IconData icon;

    switch (status) {
      case 'active':
        // color = Color(0xFF10B981);
        label = 'Aktif';
        icon = Icons.check_circle;
        break;
      case 'under_maintenance':
        // color = Color(0xFFF59E0B);
        label = 'Maintenance';
        icon = Icons.build_circle;
        break;
      case 'disposed':
        // color = Color(0xFFEF4444);
        label = 'Disposed';
        icon = Icons.cancel;
        break;
      default:
        // color = Colors.grey;
        label = status;
        icon = Icons.circle;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  String _getAssetTypeLabel(String type) {
    const labels = {
      'property': 'Properti',
      'equipment': 'Peralatan',
      'furniture': 'Furniture',
      'vehicle': 'Kendaraan',
      'computer': 'Komputer',
      'intangible': 'Intangible',
    };
    return labels[type] ?? type;
  }

  void _showComingSoonDialog(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.info_outline, color: primaryCyan),
                SizedBox(width: 12),
                Text('Coming Soon'),
              ],
            ),
            content: Text('Fitur $feature akan segera hadir!'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('OK', style: TextStyle(color: primaryCyan)),
              ),
            ],
          ),
    );
  }
}
