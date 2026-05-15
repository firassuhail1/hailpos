import 'package:flutter/material.dart';
import 'package:pos/controller/expense_controller.dart';
import 'package:pos/models/Expense.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'expense_form_page.dart';
import 'expense_detail_page.dart';

class ExpenseListPage extends StatefulWidget {
  const ExpenseListPage({Key? key}) : super(key: key);

  @override
  State<ExpenseListPage> createState() => _ExpenseListPageState();
}

class _ExpenseListPageState extends State<ExpenseListPage> {
  late ExpenseController _controller;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller = context.read<ExpenseController>();
      _setThisMonthFilter();
      _loadData();
    });
  }

  void _setThisMonthFilter() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    _controller.setDateRange(
      DateFormat('yyyy-MM-dd').format(startOfMonth),
      DateFormat('yyyy-MM-dd').format(endOfMonth),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await _controller.loadExpenses();
    await _controller.loadCategories();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      _controller.loadExpenses(loadMore: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: CommonDrawer(currentRoute: 'expenses'),
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFAB(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Pengeluaran',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: _showSearchDialog,
          tooltip: 'Cari',
        ),
        IconButton(
          icon: const Icon(Icons.filter_list, color: Colors.white),
          onPressed: _showFilterDialog,
          tooltip: 'Filter',
        ),
        IconButton(
          icon: const Icon(Icons.download, color: Colors.white),
          onPressed: _showExportDialog,
          tooltip: 'Export',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<ExpenseController>(
      builder: (context, controller, child) {
        if (controller.isLoading && controller.expenses.isEmpty) {
          return _buildLoadingState();
        }

        if (controller.error != null && controller.expenses.isEmpty) {
          return _buildErrorState(controller.error!);
        }

        return RefreshIndicator(
          onRefresh: _loadData,
          color: Colors.cyan,
          backgroundColor: Colors.white, // Background spinner
          strokeWidth: 3.0,
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Date Range Selector
              SliverToBoxAdapter(child: _buildDateRangeSelector(controller)),

              // Summary Card
              SliverToBoxAdapter(child: _buildSummaryCard(controller)),

              // Active Filters
              if (controller.statusFilter != null ||
                  controller.categoryFilter != null ||
                  controller.searchQuery != null)
                SliverToBoxAdapter(child: _buildActiveFilters(controller)),

              // Empty State or Expense List
              if (controller.expenses.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == controller.expenses.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: Color(0xFF00BCD4),
                              ),
                            ),
                          );
                        }

                        final expense = controller.expenses[index];
                        return _buildExpenseCard(expense);
                      },
                      childCount:
                          controller.expenses.length +
                          (controller.hasMore ? 1 : 0),
                    ),
                  ),
                ),

              // Bottom padding
              SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF00BCD4)),
          const SizedBox(height: 16),
          Text(
            'Memuat pengeluaran...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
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

    final bool isParseError =
        error.contains('type Null') ||
        error.contains('is not a subtype') ||
        error.contains('FormatException');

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
    } else if (isParseError) {
      title = 'Data Tidak Valid';
      message =
          'Format data dari server tidak sesuai. Silakan hubungi administrator.';
      icon = Icons.data_object;
      iconColor = Colors.purple[400]!;
      bgColor = Colors.purple;
    } else {
      title = 'Gagal Memuat Laporan';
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
                onPressed: () => _loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BCD4),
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt_long,
                size: 64,
                color: Colors.grey[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Pengeluaran',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tidak ada data pengeluaran\nsesuai dengan filter yang dipilih',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector(ExpenseController controller) {
    String dateText;
    if (controller.startDate != null && controller.endDate != null) {
      final start = DateTime.parse(controller.startDate!);
      final end = DateTime.parse(controller.endDate!);
      dateText =
          '${DateFormat('dd MMM').format(start)} - ${DateFormat('dd MMM yyyy').format(end)}';
    } else {
      dateText = 'Semua Tanggal';
    }

    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.date_range, color: Color(0xFF00BCD4), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Periode',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _showDateRangePicker,
                icon: Icon(Icons.edit_calendar, size: 16),
                label: Text('Ubah', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Color(0xFFEF4444).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              dateText,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEF4444),
              ),
            ),
          ),
          SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildQuickFilterChip('Hari Ini', () => _setTodayFilter()),
                _buildQuickFilterChip('Minggu Ini', () => _setThisWeekFilter()),
                _buildQuickFilterChip('Bulan Ini', () => _setThisMonthFilter()),
                _buildQuickFilterChip(
                  'Bulan Lalu',
                  () => _setLastMonthFilter(),
                ),
                _buildQuickFilterChip('Semua', () => _clearDateFilter()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilterChip(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        onPressed: () {
          onTap();
          _loadData();
        },
        backgroundColor: Colors.grey[100],
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        padding: EdgeInsets.symmetric(horizontal: 12),
      ),
    );
  }

  Widget _buildSummaryCard(ExpenseController controller) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color.fromARGB(255, 2, 173, 196), Colors.cyan],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.cyan, blurRadius: 4, offset: Offset(0, 0.2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.receipt_long,
              color: Colors.grey.shade600,
              size: 36,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total Pengeluaran',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _currencyFormat.format(controller.totalExpensesAmount),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${controller.expenses.length} transaksi',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveFilters(ExpenseController controller) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.filter_alt, size: 16, color: Colors.grey[600]),
              SizedBox(width: 6),
              Text(
                'Filter Aktif',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (controller.statusFilter != null)
                Chip(
                  label: Text(
                    'Status: ${_getStatusLabel(controller.statusFilter!)}',
                    style: TextStyle(fontSize: 12),
                  ),
                  deleteIcon: Icon(Icons.close, size: 16),
                  onDeleted: () {
                    controller.setFilters(
                      category: controller.categoryFilter,
                      startDate: controller.startDate,
                      endDate: controller.endDate,
                    );
                    controller.loadExpenses();
                  },
                  backgroundColor: Colors.grey[100],
                  padding: EdgeInsets.symmetric(horizontal: 8),
                ),
              if (controller.categoryFilter != null)
                Chip(
                  label: Text(
                    'Kategori dipilih',
                    style: TextStyle(fontSize: 12),
                  ),
                  deleteIcon: Icon(Icons.close, size: 16),
                  onDeleted: () {
                    controller.setFilters(
                      status: controller.statusFilter,
                      startDate: controller.startDate,
                      endDate: controller.endDate,
                    );
                    controller.loadExpenses();
                  },
                  backgroundColor: Colors.grey[100],
                  padding: EdgeInsets.symmetric(horizontal: 8),
                ),
              if (controller.searchQuery != null)
                Chip(
                  label: Text(
                    'Pencarian: ${controller.searchQuery}',
                    style: TextStyle(fontSize: 12),
                  ),
                  deleteIcon: Icon(Icons.close, size: 16),
                  onDeleted: () {
                    controller.setFilters(
                      status: controller.statusFilter,
                      category: controller.categoryFilter,
                      startDate: controller.startDate,
                      endDate: controller.endDate,
                    );
                    controller.loadExpenses();
                  },
                  backgroundColor: Colors.grey[100],
                  padding: EdgeInsets.symmetric(horizontal: 8),
                ),
              TextButton.icon(
                onPressed: () {
                  controller.clearFilters();
                  controller.loadExpenses();
                },
                icon: Icon(Icons.clear_all, size: 16),
                label: Text('Hapus Semua', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(Expense expense) {
    final statusColor = _getStatusColor(expense.status);
    final statusIcon = _getStatusIcon(expense.status);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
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
      child: InkWell(
        onTap: () => _navigateToDetail(context, expense.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Color(0xFFEF4444).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.receipt_long,
                      color: Color(0xFFEF4444),
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.category?.name ?? 'Kategori tidak diketahui',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.grey[800],
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          expense.expenseCode,
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 12, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          _getStatusLabel(expense.status),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (expense.description != null &&
                  expense.description!.isNotEmpty) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    expense.description!,
                    style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              SizedBox(height: 12),
              Divider(height: 1, color: Colors.grey[200]),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currencyFormat.format(expense.amount),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF4444),
                        ),
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            _getPaymentIcon(expense.paymentMethod),
                            size: 12,
                            color: Colors.grey[500],
                          ),
                          SizedBox(width: 4),
                          Text(
                            _getPaymentMethodLabel(expense.paymentMethod),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: Colors.grey[500],
                          ),
                          SizedBox(width: 4),
                          Text(
                            expense.expenseDate,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      ...[
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 12,
                              color: Colors.grey[500],
                            ),
                            SizedBox(width: 4),
                            Text(
                              expense.createdByUser.name,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _navigateToForm(context),
      icon: Icon(Icons.add, color: Colors.white),
      label: Text('Buat Pengeluaran', style: TextStyle(color: Colors.white)),
      backgroundColor: Colors.cyan,
    );
  }

  void _setTodayFilter() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _controller.setDateRange(today, today);
  }

  void _setThisWeekFilter() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(Duration(days: 6));

    _controller.setDateRange(
      DateFormat('yyyy-MM-dd').format(startOfWeek),
      DateFormat('yyyy-MM-dd').format(endOfWeek),
    );
  }

  void _setLastMonthFilter() {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1, 1);
    final endOfLastMonth = DateTime(now.year, now.month, 0);

    _controller.setDateRange(
      DateFormat('yyyy-MM-dd').format(lastMonth),
      DateFormat('yyyy-MM-dd').format(endOfLastMonth),
    );
  }

  void _clearDateFilter() {
    _controller.setDateRange(null, null);
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.search, color: Color(0xFFEF4444)),
              SizedBox(width: 12),
              Text('Cari Pengeluaran'),
            ],
          ),
          content: TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Kode atau keterangan...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Color(0xFFEF4444), width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                _searchController.clear();
                Navigator.pop(context);
              },
              child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
            ),
            ElevatedButton(
              onPressed: () {
                _controller.setFilters(
                  status: _controller.statusFilter,
                  category: _controller.categoryFilter,
                  startDate: _controller.startDate,
                  endDate: _controller.endDate,
                  search:
                      _searchController.text.isEmpty
                          ? null
                          : _searchController.text,
                );
                _controller.loadExpenses();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFFEF4444),
              ),
              child: Text('Cari'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDateRangePicker() async {
    try {
      final DateTimeRange? picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime.now().add(Duration(days: 365)),
        initialDateRange:
            _controller.startDate != null && _controller.endDate != null
                ? DateTimeRange(
                  start: DateTime.parse(_controller.startDate!),
                  end: DateTime.parse(_controller.endDate!),
                )
                : DateTimeRange(
                  start: DateTime.now().subtract(Duration(days: 30)),
                  end: DateTime.now(),
                ),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Color(0xFFEF4444),
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black,
              ),
              textButtonTheme: TextButtonThemeData(
                style: TextButton.styleFrom(foregroundColor: Color(0xFFEF4444)),
              ),
            ),
            child: child!,
          );
        },
      );

      if (picked != null) {
        _controller.setDateRange(
          DateFormat('yyyy-MM-dd').format(picked.start),
          DateFormat('yyyy-MM-dd').format(picked.end),
        );
        await _loadData();
      }
    } catch (e) {
      print('Error showing date range picker: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka kalender: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final controller = context.read<ExpenseController>();
        String? selectedStatus = controller.statusFilter;
        int? selectedCategory = controller.categoryFilter;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(Icons.filter_list, color: Color(0xFFEF4444)),
                  SizedBox(width: 12),
                  Text('Filter Pengeluaran'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilterChip(
                          label: Text('Semua'),
                          selected: selectedStatus == null,
                          onSelected: (selected) {
                            setState(() => selectedStatus = null);
                          },
                          selectedColor: Color(0xFFEF4444).withOpacity(0.2),
                        ),
                        FilterChip(
                          label: Text('Pending'),
                          selected: selectedStatus == 'pending',
                          onSelected: (selected) {
                            setState(() => selectedStatus = 'pending');
                          },
                          selectedColor: Colors.orange.withOpacity(0.2),
                        ),
                        FilterChip(
                          label: Text('Disetujui'),
                          selected: selectedStatus == 'approved',
                          onSelected: (selected) {
                            setState(() => selectedStatus = 'approved');
                          },
                          selectedColor: Colors.green.withOpacity(0.2),
                        ),
                        FilterChip(
                          label: Text('Ditolak'),
                          selected: selectedStatus == 'rejected',
                          onSelected: (selected) {
                            setState(() => selectedStatus = 'rejected');
                          },
                          selectedColor: Colors.red.withOpacity(0.2),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Kategori',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: selectedCategory,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        hintText: 'Pilih kategori',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text('Semua Kategori'),
                        ),
                        ...controller.categories.map((category) {
                          return DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          );
                        }).toList(),
                      ],
                      onChanged: (value) {
                        setState(() => selectedCategory = value);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    controller.setFilters(
                      status: selectedStatus,
                      category: selectedCategory,
                    );
                    controller.loadExpenses();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                  child: Text(
                    'Terapkan',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _navigateToForm(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ExpenseFormPage()),
    );

    if (result == true) {
      _loadData();
    }
  }

  void _navigateToDetail(BuildContext context, int expenseId) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExpenseDetailPage(expenseId: expenseId),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'approved':
        return Icons.check_circle;
      case 'rejected':
        return Icons.cancel;
      case 'pending':
        return Icons.access_time;
      default:
        return Icons.help;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      case 'pending':
        return 'Pending';
      default:
        return status;
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'e_wallet':
        return Icons.wallet;
      case 'qris_static':
        return Icons.qr_code;
      case 'qris_dynamic':
        return Icons.qr_code;
      default:
        return Icons.payment;
    }
  }

  String _getPaymentMethodLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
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

  void _showExportDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.download, color: Color(0xFF00BCD4)),
                SizedBox(width: 12),
                Text('Export Laporan'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildExportOption(
                  icon: Icons.picture_as_pdf,
                  title: 'PDF',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    _exportReport('pdf');
                  },
                ),
                _buildExportOption(
                  icon: Icons.table_chart,
                  title: 'Excel',
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(context);
                    _exportReport('excel');
                  },
                ),
                // _buildExportOption(
                //   icon: Icons.description,
                //   title: 'CSV',
                //   color: Colors.blue,
                //   onTap: () {
                //     Navigator.pop(context);
                //     _exportReport('csv');
                //   },
                // ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
            ],
          ),
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Future<void> _exportReport(String format) async {
    final controller = context.read<ExpenseController>();

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 16),
              Text('Mengexport laporan...'),
            ],
          ),
          backgroundColor: Color(0xFF00BCD4),
          duration: Duration(seconds: 2),
        ),
      );

      await controller.exportReport(
        outletId: controller.currentOutletId,
        startDate: controller.startDate!,
        endDate: controller.endDate!,
        format: format,
        reportType: 'expenses',
        context: context,
      );

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Row(
      //       children: [
      //         Icon(Icons.check_circle, color: Colors.white),
      //         SizedBox(width: 12),
      //         Text('Laporan berhasil diexport'),
      //       ],
      //     ),
      //     backgroundColor: Colors.green,
      //   ),
      // );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Gagal export: $e')),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
