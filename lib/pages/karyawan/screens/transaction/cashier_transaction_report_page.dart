import 'package:flutter/material.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/pages/common_widgets/drawer/karyawan_drawer.dart';
import 'package:pos/pages/common_widgets/transaction_report/detail_transaction_report.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

enum PeriodFilter { today, thisWeek, thisMonth, custom }

class CashierTransactionReportPage extends StatefulWidget {
  const CashierTransactionReportPage({Key? key}) : super(key: key);

  @override
  State<CashierTransactionReportPage> createState() =>
      _CashierTransactionReportPageState();
}

class _CashierTransactionReportPageState
    extends State<CashierTransactionReportPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String? _selectedStatus;
  String? _selectedPaymentMethod;
  DateTimeRange? _dateRange;
  PeriodFilter _selectedPeriod = PeriodFilter.today;

  @override
  void initState() {
    super.initState();
    _setDateRangeFromPeriod(PeriodFilter.today);
    _loadTransactions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _setDateRangeFromPeriod(PeriodFilter period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (period) {
      case PeriodFilter.today:
        _dateRange = DateTimeRange(start: today, end: today);
        break;
      case PeriodFilter.thisWeek:
        final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
        _dateRange = DateTimeRange(start: startOfWeek, end: today);
        break;
      case PeriodFilter.thisMonth:
        final startOfMonth = DateTime(now.year, now.month, 1);
        _dateRange = DateTimeRange(start: startOfMonth, end: today);
        break;
      case PeriodFilter.custom:
        break;
    }
    _selectedPeriod = period;
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      _loadMoreTransactions();
    }
  }

  void _loadTransactions() {
    context.read<SalesReportController>().loadCashierTransactionList(
      startDate: _dateRange?.start.toIso8601String().split('T')[0],
      endDate: _dateRange?.end.toIso8601String().split('T')[0],
      status: _selectedStatus,
      paymentMethod: _selectedPaymentMethod,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
      page: 1,
      type: "cashier_transactions",
    );
  }

  void _loadMoreTransactions() {
    final controller = context.read<SalesReportController>();
    final currentPage = controller.transactionList?.pagination.currentPage ?? 1;
    final lastPage = controller.transactionList?.pagination.lastPage ?? 1;
    if (currentPage < lastPage && !controller.isLoading) {
      controller.loadCashierTransactionList(
        startDate: _dateRange?.start.toIso8601String().split('T')[0],
        endDate: _dateRange?.end.toIso8601String().split('T')[0],
        status: _selectedStatus,
        paymentMethod: _selectedPaymentMethod,
        search:
            _searchController.text.isNotEmpty ? _searchController.text : null,
        page: currentPage + 1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: KaryawanDrawer(currentRoute: 'transaction'),
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Laporan Transaksi', style: TextStyle(fontSize: 18)),
            Text(
              'Transaksi Saya',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadTransactions),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadTransactions(),
        color: Colors.cyan,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;

            // Padding horizontal — center content on very wide screens
            final double hPad =
                width > 1100
                    ? (width - 1080) / 2
                    : width > 600
                    ? 24.0
                    : 0.0;

            final bool isWide = width >= 840;

            return SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: isWide ? _buildWideBody(width) : _buildNarrowBody(),
            );
          },
        ),
      ),
    );
  }

  // ─── NARROW layout (< 840px) ─────────────────────────────────────────────

  Widget _buildNarrowBody() {
    return Column(
      children: [
        _buildFilterSection(),
        _buildSummaryCard(),
        _buildTransactionList(),
      ],
    );
  }

  // ─── WIDE layout (>= 840px) ──────────────────────────────────────────────
  // Kiri: filter panel (sticky feel)
  // Kanan: summary card + daftar transaksi

  Widget _buildWideBody(double width) {
    final bool isExpanded = width >= 1200;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Kolom kiri: Filter panel ──
          SizedBox(width: isExpanded ? 300 : 260, child: _buildFilterPanel()),
          const SizedBox(width: 16),
          // ── Kolom kanan: Summary + List ──
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSummaryCard(removeSideMargin: true),
                _buildTransactionList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── FILTER SECTION (narrow — inline) ────────────────────────────────────

  Widget _buildFilterSection() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(16),
      child: _buildFilterContent(),
    );
  }

  // ─── FILTER PANEL (wide — card di sisi kiri) ─────────────────────────────

  Widget _buildFilterPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(16),
      child: _buildFilterContent(),
    );
  }

  // Konten filter yang dipakai oleh keduanya
  Widget _buildFilterContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari kode transaksi...',
            prefixIcon: Icon(Icons.search, color: Colors.cyan),
            suffixIcon:
                _searchController.text.isNotEmpty
                    ? IconButton(
                      icon: Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _loadTransactions();
                      },
                    )
                    : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.cyan),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.cyan.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.cyan, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          onSubmitted: (value) => _loadTransactions(),
        ),
        SizedBox(height: 20),

        // Period Filter
        Text(
          'Periode',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        _buildPeriodButtons(),
        SizedBox(height: 20),

        // Other Filters
        Text(
          'Filter Lainnya',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        // Pada wide panel, chip filter bisa wrap; pada narrow, scroll horizontal
        LayoutBuilder(
          builder: (ctx, cons) {
            final isNarrowCtx = cons.maxWidth < 600;
            if (isNarrowCtx) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: _buildFilterChips(),
              );
            }
            return _buildFilterChipsWrap();
          },
        ),
      ],
    );
  }

  // Filter chips — horizontal scroll (narrow)
  Widget _buildFilterChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilterChip(
          label:
              _selectedStatus == null
                  ? 'Status'
                  : _getStatusLabel(_selectedStatus!),
          icon: Icons.check_circle_outline,
          onTap: _showStatusFilter,
          isActive: _selectedStatus != null,
        ),
        SizedBox(height: 8),
        _buildFilterChip(
          label:
              _selectedPaymentMethod == null
                  ? 'Pembayaran'
                  : _getPaymentLabel(_selectedPaymentMethod!),
          icon: Icons.payment,
          onTap: _showPaymentFilter,
          isActive: _selectedPaymentMethod != null,
        ),
        if (_selectedStatus != null || _selectedPaymentMethod != null)
          Padding(
            padding: EdgeInsets.only(left: 8),
            child: _buildResetButton(),
          ),
      ],
    );
  }

  // Filter chips — wrap (wide panel)
  Widget _buildFilterChipsWrap() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFilterChip(
          label:
              _selectedStatus == null
                  ? 'Status'
                  : _getStatusLabel(_selectedStatus!),
          icon: Icons.check_circle_outline,
          onTap: _showStatusFilter,
          isActive: _selectedStatus != null,
        ),
        _buildFilterChip(
          label:
              _selectedPaymentMethod == null
                  ? 'Pembayaran'
                  : _getPaymentLabel(_selectedPaymentMethod!),
          icon: Icons.payment,
          onTap: _showPaymentFilter,
          isActive: _selectedPaymentMethod != null,
        ),
        if (_selectedStatus != null || _selectedPaymentMethod != null)
          _buildResetButton(),
      ],
    );
  }

  Widget _buildResetButton() {
    return TextButton.icon(
      onPressed: () {
        setState(() {
          _selectedStatus = null;
          _selectedPaymentMethod = null;
        });
        _loadTransactions();
      },
      icon: Icon(Icons.close, size: 16),
      label: Text('Reset Filter'),
      style: TextButton.styleFrom(
        foregroundColor: Colors.red,
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildPeriodButtons() {
    // Pada wide panel, susun 2x2; pada narrow, 4 tombol sebaris
    return LayoutBuilder(
      builder: (ctx, cons) {
        final isWideCtx = cons.maxWidth >= 240;
        if (isWideCtx) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildPeriodButton(
                      label: 'Hari Ini',
                      period: PeriodFilter.today,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _buildPeriodButton(
                      label: 'Minggu Ini',
                      period: PeriodFilter.thisWeek,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildPeriodButton(
                      label: 'Bulan Ini',
                      period: PeriodFilter.thisMonth,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: _buildPeriodButton(
                      label: 'Custom',
                      period: PeriodFilter.custom,
                    ),
                  ),
                ],
              ),
            ],
          );
        }
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildPeriodButton(
                    label: 'Hari Ini',
                    period: PeriodFilter.today,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _buildPeriodButton(
                    label: 'Minggu Ini',
                    period: PeriodFilter.thisWeek,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildPeriodButton(
                    label: 'Bulan Ini',
                    period: PeriodFilter.thisMonth,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: _buildPeriodButton(
                    label: 'Custom',
                    period: PeriodFilter.custom,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildPeriodButton({
    required String label,
    required PeriodFilter period,
  }) {
    final isActive = _selectedPeriod == period;

    return InkWell(
      onTap: () {
        if (period == PeriodFilter.custom) {
          _showDateRangePicker();
        } else {
          setState(() => _setDateRangeFromPeriod(period));
          _loadTransactions();
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? Colors.cyan : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? Colors.cyan : Colors.grey[300]!,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[700],
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            if (period == PeriodFilter.custom && _dateRange != null && isActive)
              Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(
                  '${DateFormat('dd/MM').format(_dateRange!.start)} - ${DateFormat('dd/MM').format(_dateRange!.end)}',
                  style: TextStyle(color: Colors.white, fontSize: 9),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? Colors.cyan : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? Colors.cyan : Colors.grey[300]!,
            width: isActive ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isActive ? Colors.white : Colors.grey[600],
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[700],
                fontSize: 13,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SUMMARY CARD ─────────────────────────────────────────────────────────

  Widget _buildSummaryCard({bool removeSideMargin = false}) {
    return Consumer<SalesReportController>(
      builder: (context, controller, child) {
        final transactionList = controller.transactionList;
        if (transactionList == null) return SizedBox.shrink();

        final totalTransactions = transactionList.pagination.total;
        final totalAmount = transactionList.data.fold<double>(
          0,
          (sum, item) => sum + item.totalAmount,
        );
        final totalProfit = transactionList.data.fold<double>(
          0,
          (sum, item) => sum + item.grossProfit,
        );

        return Container(
          margin:
              removeSideMargin
                  ? EdgeInsets.only(bottom: 12)
                  : EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.cyan[600]!, Colors.cyan[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (ctx, cons) {
              // Pada layar sangat lebar, tampilkan 3 metric sejajar
              final bool threeCol = cons.maxWidth >= 500;
              if (threeCol) {
                return Row(
                  children: [
                    Expanded(
                      child: _buildSummaryItem(
                        'Total Transaksi',
                        totalTransactions.toString(),
                        Icons.receipt_long,
                      ),
                    ),
                    Container(width: 1, height: 50, color: Colors.white30),
                    Expanded(
                      child: _buildSummaryItem(
                        'Total Penjualan',
                        NumberFormat.currency(
                          locale: 'id',
                          symbol: 'Rp ',
                          decimalDigits: 0,
                        ).format(totalAmount),
                        Icons.payments,
                      ),
                    ),
                    Container(width: 1, height: 50, color: Colors.white30),
                    Expanded(
                      child: _buildSummaryItem(
                        'Total Profit',
                        NumberFormat.currency(
                          locale: 'id',
                          symbol: 'Rp ',
                          decimalDigits: 0,
                        ).format(totalProfit),
                        Icons.trending_up,
                      ),
                    ),
                  ],
                );
              }
              // Narrow: 2 item atas + profit full-width di bawah
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryItem(
                          'Total Transaksi',
                          totalTransactions.toString(),
                          Icons.receipt_long,
                        ),
                      ),
                      Container(width: 1, height: 50, color: Colors.white30),
                      Expanded(
                        child: _buildSummaryItem(
                          'Total Penjualan',
                          NumberFormat.currency(
                            locale: 'id',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(totalAmount),
                          Icons.payments,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.trending_up, color: Colors.white, size: 24),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Profit',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              NumberFormat.currency(
                                locale: 'id',
                                symbol: 'Rp ',
                                decimalDigits: 0,
                              ).format(totalProfit),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(color: Colors.white70, fontSize: 11),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ─── TRANSACTION LIST ─────────────────────────────────────────────────────

  Widget _buildTransactionList() {
    return Consumer<SalesReportController>(
      builder: (context, controller, child) {
        if (controller.isLoading && controller.transactionList == null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: CircularProgressIndicator(color: Colors.cyan),
            ),
          );
        }

        if (controller.error != null && controller.transactionList == null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  SizedBox(height: 16),
                  Text(
                    'Gagal memuat transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    controller.error ?? '',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _loadTransactions,
                    icon: Icon(Icons.refresh),
                    label: Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      foregroundColor: Colors.white,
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

        final transactions = controller.transactionList?.data ?? [];

        if (transactions.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[300]),
                  SizedBox(height: 16),
                  Text(
                    'Tidak ada transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada transaksi untuk periode ini',
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          );
        }

        // Pada layar lebar (kolom kanan lebar), tampilkan transaksi dalam grid
        return LayoutBuilder(
          builder: (ctx, cons) {
            final bool useGrid = cons.maxWidth >= 600;
            final itemCount =
                transactions.length + (controller.isLoading ? 1 : 0);

            if (useGrid) {
              return GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.only(top: 8, bottom: 16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cons.maxWidth >= 900 ? 3 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.35,
                ),
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  if (index == transactions.length) {
                    return Center(
                      child: CircularProgressIndicator(color: Colors.cyan),
                    );
                  }
                  return _buildTransactionCard(transactions[index]);
                },
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index == transactions.length) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(color: Colors.cyan),
                    ),
                  );
                }
                return _buildTransactionCard(transactions[index]);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(TransactionItem transaction) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (_) => TransactionDetailPage(transactionId: transaction.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.transactionCode,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.cyan[700],
                          ),
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                DateFormat(
                                  'dd MMM yyyy, HH:mm',
                                ).format(transaction.createdAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  _buildStatusBadge(transaction.status),
                ],
              ),
              Divider(height: 24, thickness: 1),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Penjualan',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          NumberFormat.currency(
                            locale: 'id',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(transaction.totalAmount),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.cyan[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Profit',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.green[700],
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          NumberFormat.currency(
                            locale: 'id',
                            symbol: 'Rp ',
                            decimalDigits: 0,
                          ).format(transaction.grossProfit),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.cyan[50],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPaymentIcon(transaction.paymentMethod),
                      size: 14,
                      color: Colors.cyan[700],
                    ),
                    SizedBox(width: 4),
                    Text(
                      _getPaymentLabel(transaction.paymentMethod),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.cyan[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String label;
    switch (status) {
      case 'completed':
        color = Colors.green;
        label = 'Selesai';
        break;
      case 'pending':
        color = Colors.orange;
        label = 'Pending';
        break;
      case 'cancelled':
        color = Colors.red;
        label = 'Batal';
        break;
      case 'expired':
        color = Colors.grey;
        label = 'Expired';
        break;
      default:
        color = Colors.grey;
        label = status;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ─── FILTER DIALOGS ───────────────────────────────────────────────────────

  Future<void> _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _dateRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(
            context,
          ).copyWith(colorScheme: ColorScheme.light(primary: Colors.cyan)),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
        _selectedPeriod = PeriodFilter.custom;
      });
      _loadTransactions();
    }
  }

  Future<void> _showStatusFilter() async {
    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Filter Status'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRadioOption('Semua', null, _selectedStatus),
                _buildRadioOption('Selesai', 'completed', _selectedStatus),
                _buildRadioOption('Pending', 'pending', _selectedStatus),
                _buildRadioOption('Batal', 'cancelled', _selectedStatus),
                _buildRadioOption('Expired', 'expired', _selectedStatus),
              ],
            ),
          ),
    );
    if (result != null) {
      setState(() => _selectedStatus = result == 'null' ? null : result);
      _loadTransactions();
    }
  }

  Future<void> _showPaymentFilter() async {
    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Filter Pembayaran'),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRadioOption('Semua', null, _selectedPaymentMethod),
                _buildRadioOption('Cash', 'cash', _selectedPaymentMethod),
                _buildRadioOption(
                  'Transfer Bank',
                  'bank_transfer',
                  _selectedPaymentMethod,
                ),
                _buildRadioOption(
                  'E-Wallet',
                  'e_wallet',
                  _selectedPaymentMethod,
                ),
                _buildRadioOption('QRIS', 'qris', _selectedPaymentMethod),
              ],
            ),
          ),
    );
    if (result != null) {
      setState(() => _selectedPaymentMethod = result == 'null' ? null : result);
      _loadTransactions();
    }
  }

  Widget _buildRadioOption(String label, String? value, String? groupValue) {
    return RadioListTile<String>(
      title: Text(label),
      value: value ?? 'null',
      groupValue: groupValue ?? 'null',
      activeColor: Colors.cyan,
      onChanged: (val) => Navigator.pop(context, val),
    );
  }

  // ─── HELPERS ──────────────────────────────────────────────────────────────

  String _getStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'pending':
        return 'Pending';
      case 'cancelled':
        return 'Batal';
      case 'expired':
        return 'Expired';
      default:
        return status;
    }
  }

  String _getPaymentLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'bank_transfer':
        return 'Transfer Bank';
      case 'e_wallet':
        return 'E-Wallet';
      case 'qris':
        return 'QRIS';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      default:
        return method;
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'e_wallet':
        return Icons.account_balance_wallet;
      case 'qris':
        return Icons.qr_code;
      case 'qris_static':
        return Icons.qr_code;
      case 'qris_dynamic':
        return Icons.qr_code;
      default:
        return Icons.payment;
    }
  }
}
