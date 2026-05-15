import 'dart:async';

import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/pages/common_widgets/transaction_report/detail_transaction_report.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

enum PeriodFilter { today, thisWeek, thisMonth, custom }

class TransactionReportPage extends StatefulWidget {
  const TransactionReportPage({Key? key}) : super(key: key);

  @override
  State<TransactionReportPage> createState() => _TransactionReportPageState();
}

class _TransactionReportPageState extends State<TransactionReportPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  // Filter state
  String? _selectedStatus;
  String? _selectedPaymentMethod;
  DateTimeRange? _dateRange;
  PeriodFilter _selectedPeriod = PeriodFilter.today;

  bool _isOffline = false;

  Timer? _debounceTimer;
  int _loadRequestId = 0;

  @override
  void initState() {
    super.initState();
    _setDateRangeFromPeriod(PeriodFilter.today);
    _loadTransactions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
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
        // Keep existing date range or null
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
    // ✅ Cancel debounce sebelumnya
    _debounceTimer?.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      // ✅ Cek koneksi dulu sebelum request
      final hasInternet = await InternetConnection().hasInternetAccess;
      if (mounted) {
        setState(() => _isOffline = !hasInternet);
      }

      if (!hasInternet) {
        context.read<SalesReportController>().resetTransactionLoadingState();
        return;
      }

      final requestId = ++_loadRequestId; // ✅ Increment token

      final controller = context.read<SalesReportController>();
      final startDate = _dateRange?.start.toIso8601String().split('T')[0];
      final endDate = _dateRange?.end.toIso8601String().split('T')[0];
      final status = _selectedStatus;
      final paymentMethod = _selectedPaymentMethod;
      final search =
          _searchController.text.isNotEmpty ? _searchController.text : null;

      controller.loadTransactionList(
        startDate: startDate,
        endDate: endDate,
        status: status,
        paymentMethod: paymentMethod,
        search: search,
        page: 1,
        requestId: requestId, // ✅ Pass token ke controller
      );
    });
  }

  void _loadMoreTransactions() {
    final controller = context.read<SalesReportController>();
    final currentPage = controller.transactionList?.pagination.currentPage ?? 1;
    final lastPage = controller.transactionList?.pagination.lastPage ?? 1;

    if (currentPage < lastPage && !controller.isLoading) {
      controller.loadTransactionList(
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
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Laporan Transaksi'),
        actions: [
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadTransactions),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadTransactions(),
        color: Colors.cyan,
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              _buildFilterSection(),
              _buildSummaryCard(),
              _buildTransactionList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Cari kode transaksi atau kasir...',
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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onSubmitted: (value) => _loadTransactions(),
          ),
          SizedBox(height: 16),

          // Period Filter Section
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

          SizedBox(height: 16),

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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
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
                SizedBox(width: 8),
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
                    child: TextButton.icon(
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
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodButtons() {
    return Row(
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
        SizedBox(width: 8),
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
            // showCalendarIcon: true,
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodButton({
    required String label,
    required PeriodFilter period,
    bool showCalendarIcon = false,
  }) {
    final isActive = _selectedPeriod == period;

    return InkWell(
      onTap: () {
        if (period == PeriodFilter.custom) {
          _showDateRangePicker();
        } else {
          setState(() {
            _setDateRangeFromPeriod(period);
          });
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
          children: [
            if (showCalendarIcon)
              Icon(
                Icons.calendar_today,
                size: 16,
                color: isActive ? Colors.white : Colors.grey[600],
              ),
            if (showCalendarIcon) SizedBox(height: 4),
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

  Widget _buildSummaryCard() {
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
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          child: Column(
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
                          style: TextStyle(color: Colors.white70, fontSize: 12),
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

  Widget _buildTransactionList() {
    // ✅ Offline state — tampilkan duluan sebelum cek controller
    if (_isOffline) {
      return _buildOfflineState();
    }

    return Consumer<SalesReportController>(
      builder: (context, controller, child) {
        if (controller.isTransactionLoading &&
            controller.transactionList == null) {
          return _buildLoadingState();
        }

        if (controller.transactionError != null &&
            controller.transactionList == null) {
          return _buildServerErrorState(controller.transactionError!);
        }

        final transactions = controller.transactionList?.data ?? [];

        if (transactions.isEmpty && !controller.isLoading) {
          return _buildEmptyState();
        }

        print('transactions isi : ${transactions.isEmpty}');
        print('controller loading : ${controller.isLoading}');
        print('controller error : ${controller.error}');
        print('controller transaction list : ${controller.transactionList}');

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: transactions.length + (controller.isLoading ? 1 : 0),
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
                              Icons.person_outline,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                transaction.cashierName,
                                style: TextStyle(
                                  fontSize: 13,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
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
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.grey[500],
                      ),
                      SizedBox(width: 4),
                      Text(
                        DateFormat(
                          'dd MMM yyyy, HH:mm',
                        ).format(transaction.createdAt),
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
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

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: List.generate(
          4,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 100,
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
              child: Shimmer.fromColors(
                baseColor: Colors.grey[200]!,
                highlightColor: Colors.grey[50]!,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 14,
                            width: 160,
                            color: Colors.white,
                          ),
                          Container(height: 24, width: 60, color: Colors.white),
                        ],
                      ),
                      SizedBox(height: 12),
                      Container(height: 12, width: 120, color: Colors.white),
                      SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            height: 18,
                            width: 100,
                            color: Colors.white,
                          ),
                          Container(height: 18, width: 80, color: Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineState() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // ✅ Placeholder cards dengan opacity rendah
          ...List.generate(
            3,
            (index) => Opacity(
              opacity: 0.25,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // ✅ Banner offline
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withOpacity(0.25)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.wifi_off_rounded,
                        color: Colors.orange,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tidak ada koneksi internet',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange[800],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Laporan transaksi memerlukan koneksi internet untuk ditampilkan.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange[700],
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loadTransactions,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Coba Lagi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange[800],
                      side: BorderSide(color: Colors.orange.withOpacity(0.5)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServerErrorState(String error) {
    // ✅ Bedakan error timeout vs server error
    final isTimeout =
        error.contains('timeout') || error.contains('TimeoutException');

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          ...List.generate(
            3,
            (index) => Opacity(
              opacity: 0.25,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isTimeout
                            ? Icons.timer_off_rounded
                            : Icons.cloud_off_rounded,
                        color: Colors.red[600],
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTimeout ? 'Koneksi timeout' : 'Gagal memuat data',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[800],
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            isTimeout
                                ? 'Server terlalu lama merespons. Periksa koneksi Anda.'
                                : 'Terjadi kesalahan saat mengambil data dari server.',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red[700],
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loadTransactions,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Coba Lagi'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[700],
                      side: BorderSide(color: Colors.red.withOpacity(0.4)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tidak ada transaksi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada transaksi pada periode yang dipilih.',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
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

  // Filter Methods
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

  // Helper Methods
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
      default:
        return Icons.payment;
    }
  }
}
