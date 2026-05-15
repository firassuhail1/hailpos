import 'package:flutter/material.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/pages/common_widgets/transaction_report/detail_transaction_report.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class CashierSessionTransactionPage extends StatefulWidget {
  final int? outletId;
  final int cashierSessionId;
  final String? cashierSessionLocalId;
  final String sessionDate; // Untuk display di AppBar
  final bool isOpen; // true = session masih open, false = closed

  const CashierSessionTransactionPage({
    Key? key,
    this.outletId,
    required this.cashierSessionId,
    this.cashierSessionLocalId,
    required this.sessionDate,
    required this.isOpen,
  }) : super(key: key);

  @override
  State<CashierSessionTransactionPage> createState() =>
      _CashierSessionTransactionPageState();
}

class _CashierSessionTransactionPageState
    extends State<CashierSessionTransactionPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  // Filter state
  String? _selectedStatus;
  String? _selectedPaymentMethod;

  @override
  void initState() {
    super.initState();
    // _loadTransactions();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactions();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      _loadMoreTransactions();
    }
  }

  void _loadTransactions() {
    final controller = context.read<SalesReportController>();
    controller.loadCashierTransactionList(
      outletId: widget.outletId,
      status: _selectedStatus,
      paymentMethod: _selectedPaymentMethod,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
      page: 1,
      cashierSessionId: widget.cashierSessionId,
      cashierSessionLocalId: widget.cashierSessionLocalId,
      type: 'cashier_session_transactions',
    );
  }

  void _loadMoreTransactions() {
    final controller = context.read<SalesReportController>();
    final currentPage = controller.transactionList?.pagination.currentPage ?? 1;
    final lastPage = controller.transactionList?.pagination.lastPage ?? 1;

    if (currentPage < lastPage && !controller.isLoading) {
      controller.loadCashierTransactionList(
        status: _selectedStatus,
        paymentMethod: _selectedPaymentMethod,
        search:
            _searchController.text.isNotEmpty ? _searchController.text : null,
        page: currentPage + 1,
        cashierSessionId: widget.cashierSessionId,
        cashierSessionLocalId: widget.cashierSessionLocalId,
        type: 'cashier_session_transactions',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: widget.isOpen ? Colors.green : Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Transaksi Sesi', style: TextStyle(fontSize: 18)),
            Text(
              widget.sessionDate,
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 12),
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  widget.isOpen ? Icons.lock_open : Icons.lock_outline,
                  size: 16,
                ),
                SizedBox(width: 4),
                Text(
                  widget.isOpen ? 'OPEN' : 'CLOSED',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(icon: Icon(Icons.refresh), onPressed: _loadTransactions),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadTransactions(),
        color: widget.isOpen ? Colors.green : Colors.cyan,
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
          // Info Session
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: widget.isOpen ? Colors.green[50] : Colors.cyan[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.isOpen ? Colors.green : Colors.cyan,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: widget.isOpen ? Colors.green : Colors.cyan,
                  size: 20,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.isOpen
                        ? 'Sesi ini masih aktif. Transaksi akan terupdate otomatis.'
                        : 'Menampilkan riwayat transaksi dari sesi yang sudah ditutup.',
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          widget.isOpen ? Colors.green[700] : Colors.cyan[700],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),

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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            onSubmitted: (value) => _loadTransactions(),
          ),
          SizedBox(height: 16),

          // Filters
          Text(
            'Filter',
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

        final totalTransactionsFromItem = transactionList.pagination.total;
        final totalAmountFromItem = transactionList.data.fold<double>(
          0,
          (sum, item) => sum + item.totalAmount,
        );
        final totalProfitFromItem = transactionList.data.fold<double>(
          0,
          (sum, item) => sum + item.grossProfit,
        );

        // Gunakan summary dari API jika ada
        final totalTransactions =
            transactionList.summary?.totalTransactions ??
            totalTransactionsFromItem;
        final totalAmount =
            transactionList.summary?.totalSales ?? totalAmountFromItem;
        final totalProfit =
            transactionList.summary?.totalProfit ?? totalProfitFromItem;

        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors:
                  widget.isOpen
                      ? [Colors.green[600]!, Colors.green[400]!]
                      : [Colors.cyan[600]!, Colors.cyan[400]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (widget.isOpen ? Colors.green : Colors.cyan).withOpacity(
                  0.3,
                ),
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
                          'Total Profit Sesi',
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
    return Consumer<SalesReportController>(
      builder: (context, controller, child) {
        if (controller.isLoading && controller.transactionList == null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: CircularProgressIndicator(
                color: widget.isOpen ? Colors.green : Colors.cyan,
              ),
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
                      backgroundColor:
                          widget.isOpen ? Colors.green : Colors.cyan,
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
        final totalPage = controller.transactionList?.pagination.total;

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
                    'Belum ada transaksi di sesi ini',
                    style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: transactions.length + (controller.isLoading ? 1 : 0),
          itemBuilder: (context, index) {
            final displayIndex = (totalPage ?? 0) - index;

            if (index == transactions.length) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(
                    color: widget.isOpen ? Colors.green : Colors.cyan,
                  ),
                ),
              );
            }

            return _buildTransactionCard(transactions[index], displayIndex);
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(TransactionItem transaction, int index) {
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
                  (_) => TransactionDetailPage(
                    transactionId: transaction.id,
                    transactionCode: transaction.transactionCode,
                  ),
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
                          "#$index ${transaction.transactionCode}",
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
                                  'HH:mm',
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
      case 'open':
        color = Colors.orange;
        label = 'Open';
        break;
      case 'cancelled':
        color = Colors.red;
        label = 'Batal';
        break;
      case 'expired':
        color = Colors.grey.shade700;
        label = 'Kadaluarsa';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  IconData _getPaymentIcon(String paymentMethod) {
    switch (paymentMethod) {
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

  String _getPaymentLabel(String paymentMethod) {
    switch (paymentMethod) {
      case 'cash':
        return 'Tunai';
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
        return paymentMethod;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'pending':
        return 'Pending';
      case 'cancelled':
        return 'Batal';
      case 'expired':
        return 'Kadaluarsa';
      default:
        return status;
    }
  }

  void _showStatusFilter() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              _buildFilterOption(
                label: 'Semua Status',
                value: null,
                currentValue: _selectedStatus,
                onTap: () {
                  setState(() => _selectedStatus = null);
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'Selesai',
                value: 'completed',
                currentValue: _selectedStatus,
                onTap: () {
                  setState(() => _selectedStatus = 'completed');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'Pending',
                value: 'pending',
                currentValue: _selectedStatus,
                onTap: () {
                  setState(() => _selectedStatus = 'pending');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'Batal',
                value: 'cancelled',
                currentValue: _selectedStatus,
                onTap: () {
                  setState(() => _selectedStatus = 'cancelled');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'Kadaluarsa',
                value: 'expired',
                currentValue: _selectedStatus,
                onTap: () {
                  setState(() => _selectedStatus = 'expired');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPaymentFilter() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filter Metode Pembayaran',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              _buildFilterOption(
                label: 'Semua Metode',
                value: null,
                currentValue: _selectedPaymentMethod,
                onTap: () {
                  setState(() => _selectedPaymentMethod = null);
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'Tunai',
                value: 'cash',
                currentValue: _selectedPaymentMethod,
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'cash');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'Transfer Bank',
                value: 'bank_transfer',
                currentValue: _selectedPaymentMethod,
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'bank_transfer');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'E-Wallet',
                value: 'e_wallet',
                currentValue: _selectedPaymentMethod,
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'e_wallet');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
              _buildFilterOption(
                label: 'QRIS',
                value: 'qris',
                currentValue: _selectedPaymentMethod,
                onTap: () {
                  setState(() => _selectedPaymentMethod = 'qris');
                  Navigator.pop(context);
                  _loadTransactions();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterOption({
    required String label,
    required String? value,
    required String? currentValue,
    required VoidCallback onTap,
  }) {
    final isSelected = value == currentValue;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        margin: EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyan[50] : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.cyan : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? Colors.cyan : Colors.grey[400],
            ),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? Colors.cyan[700] : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
