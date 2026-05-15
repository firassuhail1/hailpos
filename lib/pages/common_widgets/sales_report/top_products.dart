import 'package:flutter/material.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class TopProductsPage extends StatefulWidget {
  const TopProductsPage({Key? key}) : super(key: key);

  @override
  State<TopProductsPage> createState() => _TopProductsPageState();
}

class _TopProductsPageState extends State<TopProductsPage> {
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String _sortBy = 'revenue'; // revenue, quantity, profit

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final controller = context.read<SalesReportController>();
    await controller.loadTopProducts(
      startDate: controller.startDate,
      endDate: controller.endDate,
      limit: 20,
      sortBy: _sortBy,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FA),
      appBar: AppBar(
        title: const Text(
          'Produk Terlaris',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
        backgroundColor: const Color(0xFF00ACC1),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: Material(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _showSortDialog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        _getSortLabel(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Consumer<SalesReportController>(
        builder: (context, controller, child) {
          if (controller.isLoading && controller.topProducts.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00ACC1)),
            );
          }

          if (controller.error != null && controller.topProducts.isEmpty) {
            return _buildErrorState(controller.error!);
          }

          if (controller.topProducts.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            color: const Color(0xFF00ACC1),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // Header Section with Period Info
                  _buildHeaderSection(controller),

                  // Main Content
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),

                        // Top 3 Podium
                        if (controller.topProducts.length >= 3)
                          _buildPodium(controller.topProducts.take(3).toList()),

                        const SizedBox(height: 28),

                        // Products List Title
                        _buildSectionTitle('Semua Produk'),
                        const SizedBox(height: 16),

                        // Product List
                        _buildProductList(controller.topProducts),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getSortLabel() {
    switch (_sortBy) {
      case 'quantity':
        return 'Qty';
      case 'profit':
        return 'Profit';
      default:
        return 'Revenue';
    }
  }

  Widget _buildHeaderSection(SalesReportController controller) {
    String dateText = 'Semua Periode';
    if (controller.startDate != null && controller.endDate != null) {
      final start = DateTime.parse(controller.startDate!);
      final end = DateTime.parse(controller.endDate!);
      dateText =
          '${DateFormat('dd MMM yyyy').format(start)} - ${DateFormat('dd MMM yyyy').format(end)}';
    }

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(color: Color(0xFF00ACC1)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Periode Analisis',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        dateText,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPodium(List<TopProduct> topThree) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00ACC1).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.emoji_events,
                color: Color(0xFFFFB300),
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'TOP 3 PRODUCTS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF263238),
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Second Place
              Expanded(child: _buildPodiumCard(topThree[1], 2, 110)),
              const SizedBox(width: 12),
              // First Place
              Expanded(child: _buildPodiumCard(topThree[0], 1, 140)),
              const SizedBox(width: 12),
              // Third Place
              Expanded(child: _buildPodiumCard(topThree[2], 3, 90)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumCard(TopProduct product, int rank, double height) {
    Color getColor() {
      switch (rank) {
        case 1:
          return const Color(0xFFFFB300);
        case 2:
          return const Color(0xFF78909C);
        case 3:
          return const Color(0xFFFF8A65);
        default:
          return const Color(0xFF00ACC1);
      }
    }

    IconData getMedal() {
      switch (rank) {
        case 1:
          return Icons.workspace_premium;
        case 2:
          return Icons.military_tech;
        case 3:
          return Icons.stars;
        default:
          return Icons.star;
      }
    }

    String getValue() {
      switch (_sortBy) {
        case 'quantity':
          return '${product.totalQuantity.toInt()} pcs';
        case 'profit':
          return _currencyFormat.format(product.totalProfit);
        default:
          return _currencyFormat.format(product.totalRevenue);
      }
    }

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 16),
              width: rank == 1 ? 72 : 60,
              height: rank == 1 ? 72 : 60,
              decoration: BoxDecoration(
                color: getColor().withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  Icons.inventory_2,
                  size: rank == 1 ? 32 : 28,
                  color: getColor(),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: getColor(),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: getColor().withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  getMedal(),
                  color: Colors.white,
                  size: rank == 1 ? 18 : 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          product.productName.capitalize(),
          style: TextStyle(
            fontSize: rank == 1 ? 13 : 11,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF263238),
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (product.variantName != null) ...[
          const SizedBox(height: 2),
          Text(
            product.variantName!.capitalize(),
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 6),
        Text(
          getValue(),
          style: TextStyle(
            fontSize: rank == 1 ? 12 : 10,
            fontWeight: FontWeight.w700,
            color: getColor(),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Container(
          height: height,
          decoration: BoxDecoration(
            color: getColor().withOpacity(0.12),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                fontSize: rank == 1 ? 32 : 28,
                fontWeight: FontWeight.w800,
                color: getColor().withOpacity(0.6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF00ACC1),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF263238),
          ),
        ),
        const Spacer(),
        Text(
          '${_getSortLabel()} ↓',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildProductList(List<TopProduct> products) {
    return Column(
      children:
          products.asMap().entries.map((entry) {
            final index = entry.key;
            final product = entry.value;
            final rank = index + 1;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border:
                    rank <= 3
                        ? Border.all(
                          color: _getRankColor(rank).withOpacity(0.3),
                          width: 1.5,
                        )
                        : null,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    // Detail action
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // Rank Badge
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: _getRankColor(rank).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  '$rank',
                                  style: TextStyle(
                                    color: _getRankColor(rank),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Product Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.productName.capitalize(),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF263238),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  if (product.variantName != null)
                                    Text(
                                      product.variantName!.capitalize(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  if (product.productCode != null)
                                    Text(
                                      product.productCode!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[500],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Main Metric (based on sort)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF00ACC1,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        _getSortLabel().toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.grey[600],
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _getMainValue(product),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF00ACC1),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Metrics Grid
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F9FA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildMetric(
                                      'Revenue',
                                      _currencyFormat.format(
                                        product.totalRevenue,
                                      ),
                                      Icons.monetization_on_outlined,
                                      const Color(0xFF00ACC1),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 36,
                                    color: Colors.grey[300],
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildMetric(
                                      'Profit',
                                      _currencyFormat.format(
                                        product.totalProfit,
                                      ),
                                      Icons.trending_up,
                                      const Color(0xFF4CAF50),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildMetric(
                                      'Quantity',
                                      '${product.totalQuantity.toInt()} pcs',
                                      Icons.inventory_2_outlined,
                                      const Color(0xFFFF9800),
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 36,
                                    color: Colors.grey[300],
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildMetric(
                                      'Margin',
                                      '${product.profitMargin.toStringAsFixed(1)}%',
                                      Icons.percent,
                                      const Color(0xFF9C27B0),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  String _getMainValue(TopProduct product) {
    switch (_sortBy) {
      case 'quantity':
        return '${product.totalQuantity.toInt()}';
      case 'profit':
        return _currencyFormat.format(product.totalProfit);
      default:
        return _currencyFormat.format(product.totalRevenue);
    }
  }

  Widget _buildMetric(String label, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFB300);
      case 2:
        return const Color(0xFF78909C);
      case 3:
        return const Color(0xFFFF8A65);
      default:
        return const Color(0xFF00ACC1);
    }
  }

  void _showSortDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00ACC1).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.sort,
                        color: Color(0xFF00ACC1),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Urutkan Berdasarkan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF263238),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSortOption(
                  'Revenue',
                  'revenue',
                  Icons.monetization_on_outlined,
                ),
                _buildSortOption(
                  'Quantity',
                  'quantity',
                  Icons.inventory_2_outlined,
                ),
                _buildSortOption('Profit', 'profit', Icons.trending_up),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSortOption(String label, String value, IconData icon) {
    final isSelected = _sortBy == value;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {
          Navigator.pop(context);
          setState(() => _sortBy = value);
          _loadData();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color:
                isSelected
                    ? const Color(0xFF00ACC1).withOpacity(0.1)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color:
                  isSelected ? const Color(0xFF00ACC1) : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? const Color(0xFF00ACC1) : Colors.grey[600],
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color:
                        isSelected ? const Color(0xFF00ACC1) : Colors.grey[700],
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF00ACC1),
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('NetworkException') ||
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
      message =
          'Server terlalu lama merespons. Periksa koneksi Anda lalu coba lagi.';
      icon = Icons.timer_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else {
      title = 'Gagal Memuat Data';
      message =
          'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';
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
                fontWeight: FontWeight.w700,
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
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00ACC1),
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

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Data produk terlaris akan muncul di sini',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
