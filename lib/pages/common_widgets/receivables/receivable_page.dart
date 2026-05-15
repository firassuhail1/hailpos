import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/AccountReceivable.dart';
import 'package:pos/pages/common_widgets/receivables/receivable_detail_page.dart';
import 'package:pos/services/receivable_services.dart';
import 'package:pos/utils/capitalize.dart';

class ReceivablesPage extends StatefulWidget {
  const ReceivablesPage({Key? key}) : super(key: key);

  @override
  State<ReceivablesPage> createState() => _ReceivablesPageState();
}

class _ReceivablesPageState extends State<ReceivablesPage> {
  final ReceivableService _receivableService = ReceivableService();
  final TextEditingController _searchController = TextEditingController();

  List<AccountReceivable> _receivables = [];
  List<AccountReceivable> _filteredReceivables = [];
  bool _isLoading = true;
  String _selectedStatus = 'all';
  String _searchQuery = '';

  // Color scheme - konsisten dengan halaman lain
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints
  static const double drawerBreakpoint = 910;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadReceivables();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _showPermanentDrawer(BuildContext context) {
    return MediaQuery.of(context).size.width >= drawerBreakpoint;
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final effectiveWidth = _showPermanentDrawer(context) ? width - 280 : width;

    if (effectiveWidth >= 1000) return 3;
    if (effectiveWidth >= 700) return 2;
    return 1;
  }

  Future<void> _loadReceivables() async {
    setState(() => _isLoading = true);
    try {
      final receivables = await _receivableService.getAllReceivables(
        status: _selectedStatus == 'all' ? null : _selectedStatus,
      );
      setState(() {
        _receivables = receivables;
        _filterReceivables(_searchQuery);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memuat data, periksa koneksi anda.');
    }
  }

  void _filterReceivables(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredReceivables = _receivables;
      } else {
        _filteredReceivables =
            _receivables
                .where(
                  (r) =>
                      r.customerName.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ||
                      r.invoiceNumber.toLowerCase().contains(
                        query.toLowerCase(),
                      ),
                )
                .toList();
      }
    });
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Piutang Customer',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  Widget _buildBody() {
    final width = MediaQuery.of(context).size.width;
    final showPermanentDrawer = _showPermanentDrawer(context);

    double padding = 16.0;
    if (showPermanentDrawer) {
      if (width >= 1200) {
        padding = 32.0;
      } else {
        padding = 20.0;
      }
    } else {
      if (width >= 600) {
        padding = 24.0;
      }
    }

    if (_isLoading) {
      return _buildLoadingState();
    }

    return RefreshIndicator(
      onRefresh: _loadReceivables,
      color: primaryCyan,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatisticsSection(),
              const SizedBox(height: 20),
              _buildSearchBar(),
              const SizedBox(height: 20),
              _buildStatusTabs(),
              const SizedBox(height: 20),
              _filteredReceivables.isEmpty
                  ? _buildEmptyStateContent()
                  : _buildReceivablesContent(),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsSection() {
    final totalReceivables = _receivables.length;
    final totalAmount = _receivables.fold<double>(
      0,
      (sum, r) => sum + r.totalAmount,
    );
    final totalOutstanding = _receivables.fold<double>(
      0,
      (sum, r) => sum + r.outstandingAmount,
    );
    final overdueCount = _receivables.where((r) => r.isOverdue).length;

    final crossAxisCount = _getCrossAxisCount(context);

    // Desktop: Grid 4 kolom
    if (crossAxisCount >= 3) {
      return GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.8,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _buildStatCard(
            title: 'Total Piutang',
            value: totalReceivables.toString(),
            icon: Icons.receipt_long_rounded,
            color: const Color(0xFF3B82F6),
          ),
          _buildStatCard(
            title: 'Total Tagihan',
            value: 'Rp ${NumberFormat('#,###').format(totalAmount)}',
            icon: Icons.account_balance_wallet_rounded,
            color: const Color(0xFF10B981),
          ),
          _buildStatCard(
            title: 'Belum Dibayar',
            value: 'Rp ${NumberFormat('#,###').format(totalOutstanding)}',
            icon: Icons.money_off_rounded,
            color: Colors.red,
          ),
          _buildStatCard(
            title: 'Terlambat',
            value: overdueCount.toString(),
            icon: Icons.warning_rounded,
            color: const Color(0xFFF59E0B),
          ),
        ],
      );
    }

    // Mobile/Tablet: Horizontal scroll
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Total Piutang',
              value: totalReceivables.toString(),
              icon: Icons.receipt_long_rounded,
              color: const Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Total Tagihan',
              value: 'Rp ${NumberFormat('#,###').format(totalAmount)}',
              icon: Icons.account_balance_wallet_rounded,
              color: const Color(0xFF10B981),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Belum Dibayar',
              value: 'Rp ${NumberFormat('#,###').format(totalOutstanding)}',
              icon: Icons.money_off_rounded,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 150,
            child: _buildStatCard(
              title: 'Terlambat',
              value: overdueCount.toString(),
              icon: Icons.warning_rounded,
              color: const Color(0xFFF59E0B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 600),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterReceivables,
        decoration: InputDecoration(
          hintText: 'Cari customer atau nomor invoice...',
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: primaryCyan,
            size: 22,
          ),
          suffixIcon:
              _searchQuery.isNotEmpty
                  ? IconButton(
                    icon: Icon(
                      Icons.clear_rounded,
                      color: Colors.grey[400],
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      _filterReceivables('');
                    },
                  )
                  : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildStatusChip('all', 'Semua', Colors.grey),
          _buildStatusChip('unpaid', 'Belum Dibayar', const Color(0xFFF59E0B)),
          _buildStatusChip(
            'partially_paid',
            'Dibayar Sebagian',
            const Color(0xFF3B82F6),
          ),
          _buildStatusChip('overdue', 'Terlambat', Colors.red),
          _buildStatusChip('paid', 'Lunas', const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status, String label, Color color) {
    final isSelected = _selectedStatus == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onSelected: (selected) {
          setState(() {
            _selectedStatus = status;
            _loadReceivables();
          });
        },
        backgroundColor: Colors.grey[200],
        selectedColor: color.withOpacity(0.2),
        checkmarkColor: color,
        side: BorderSide(
          color: isSelected ? color : Colors.transparent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildReceivablesContent() {
    final crossAxisCount = _getCrossAxisCount(context);

    if (crossAxisCount == 1) {
      return Column(
        children:
            _filteredReceivables
                .map((receivable) => _buildReceivableCard(receivable))
                .toList(),
      );
    } else {
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: _filteredReceivables.length,
        itemBuilder: (context, index) {
          return _buildReceivableCard(_filteredReceivables[index]);
        },
      );
    }
  }

  Widget _buildEmptyStateContent() {
    return Container(
      constraints: BoxConstraints(
        minHeight: MediaQuery.of(context).size.height * 0.4,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: backgroundCyan,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inbox_outlined,
                size: 80,
                color: primaryCyan,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _searchQuery.isEmpty
                  ? 'Tidak Ada Data Piutang'
                  : 'Piutang Tidak Ditemukan',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _searchQuery.isEmpty
                  ? 'Belum ada piutang customer yang tercatat'
                  : 'Coba kata kunci lain',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            'Memuat data piutang...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildReceivableCard(AccountReceivable receivable) {
    final statusColor = receivable.getStatusColor();

    return GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => ReceivableDetailPage(receivableId: receivable.id),
          ),
        );
        if (result == true) {
          _loadReceivables();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          receivable.customerName.capitalize(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          receivable.invoiceNumber,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[700],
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
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      receivable.getStatusText(),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Amounts
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Tagihan',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currencyFormatter.format(receivable.totalAmount),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Sisa Hutang',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currencyFormatter.format(
                              receivable.outstandingAmount,
                            ),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color:
                                  receivable.outstandingAmount > 0
                                      ? Colors.red
                                      : const Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  Divider(height: 1, color: Colors.grey[200]),
                  const SizedBox(height: 12),

                  // Due Date
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Jatuh Tempo: ${DateFormat('dd MMM yyyy').format(receivable.dueDate)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // Overdue Warning
                  if (receivable.isOverdue) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_rounded,
                            size: 14,
                            color: Colors.red[700],
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Terlambat ${receivable.daysOverdue} hari',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.red[900],
                                fontWeight: FontWeight.w600,
                              ),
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
      ),
    );
  }
}
