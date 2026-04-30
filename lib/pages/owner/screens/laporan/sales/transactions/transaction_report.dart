import 'package:flutter/material.dart';
import 'package:pos/controller/transaction_history_controller.dart';
import 'package:pos/models/OwnerTransactionReport.dart';
import 'package:pos/models/TransactionSummary.dart';
import 'package:pos/services/owner_transaction_report_services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TransactionHistoryController>(
        context,
        listen: false,
      ).loadTransactionHistory();
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      Provider.of<TransactionHistoryController>(
        context,
        listen: false,
      ).loadMoreTransactions();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Transaction History',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.download, color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) {
            final provider = Provider.of<TransactionHistoryController>(
              context,
              listen: false,
            );
            if (value == 'excel') {
              provider.exportExcel('transactions', 'excel');
            } else if (value == 'pdf') {
              // provider.exportPdf();
            }
          },
          itemBuilder:
              (context) => [
                const PopupMenuItem(
                  value: 'excel',
                  child: Row(
                    children: [
                      Icon(Icons.table_chart, color: Color(0xFF00BCD4)),
                      SizedBox(width: 12),
                      Text('Export Excel'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'pdf',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf, color: Color(0xFF00BCD4)),
                      SizedBox(width: 12),
                      Text('Export PDF'),
                    ],
                  ),
                ),
              ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<TransactionHistoryController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.historyData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null && provider.historyData == null) {
          return _buildErrorState(provider);
        }

        if (provider.historyData == null) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          color: const Color(0xFF00BCD4),
          onRefresh: () => provider.loadTransactionHistory(isRefresh: true),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Search Bar
              SliverToBoxAdapter(child: _buildSearchBar(provider)),

              // Filter Chips
              SliverToBoxAdapter(child: _buildFiltersRow(provider)),

              // Summary Cards
              SliverToBoxAdapter(
                child: _buildSummaryCards(provider.historyData!.summary),
              ),

              // Transactions List Header
              SliverToBoxAdapter(
                child: _buildListHeader(provider.paginationData!),
              ),

              // Transactions List
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index == provider.historyData!.transactions.length) {
                      return provider.isLoadingMore
                          ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(
                                color: Color(0xFF00BCD4),
                              ),
                            ),
                          )
                          : const SizedBox();
                    }

                    final transaction =
                        provider.historyData!.transactions[index];
                    return _buildTransactionCard(transaction);
                  },
                  childCount:
                      provider.historyData!.transactions.length +
                      (provider.isLoadingMore ? 1 : 0),
                ),
              ),

              // Bottom Padding
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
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
            'Loading transactions...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(TransactionHistoryController provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red[400],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to Load Transactions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              provider.errorMessage ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => provider.loadTransactionHistory(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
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
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No Transactions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No transaction data available',
              style: TextStyle(color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(TransactionHistoryController provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search transaction, outlet, cashier...',
          hintStyle: TextStyle(color: Colors.grey[400]),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF00BCD4)),
          suffixIcon:
              _searchController.text.isNotEmpty
                  ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                      provider.updateSearch(null);
                    },
                  )
                  : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF00BCD4), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        onSubmitted:
            (value) => provider.updateSearch(value.isEmpty ? null : value),
      ),
    );
  }

  Widget _buildFiltersRow(TransactionHistoryController provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.filter_list, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Filter Period',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPeriodChip('Today', 'today', provider),
                _buildPeriodChip('Yesterday', 'yesterday', provider),
                _buildPeriodChip('This Week', 'this_week', provider),
                _buildPeriodChip('This Month', 'this_month', provider),
                _buildCustomRangeChip(provider),
                const SizedBox(width: 8),
                _buildFilterButton(provider),
                const SizedBox(width: 8),
                _buildSortButton(provider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(
    String label,
    String value,
    TransactionHistoryController provider,
  ) {
    bool isSelected = provider.selectedPeriod == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: const Color(0xFF00BCD4),
        backgroundColor: const Color(0xFFE0F2F1),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF00838F),
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
        onSelected: (selected) {
          if (selected) provider.updatePeriod(value);
        },
      ),
    );
  }

  Widget _buildCustomRangeChip(TransactionHistoryController provider) {
    return ActionChip(
      avatar: const Icon(Icons.date_range, size: 16, color: Color(0xFF00838F)),
      label: const Text('Custom'),
      backgroundColor: const Color(0xFFE0F2F1),
      labelStyle: const TextStyle(
        color: Color(0xFF00838F),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      onPressed: () => _showCustomDatePicker(context, provider),
    );
  }

  Widget _buildFilterButton(TransactionHistoryController provider) {
    bool hasActiveFilter =
        provider.selectedPaymentMethods.isNotEmpty ||
        provider.selectedStatus != null;

    return ActionChip(
      avatar: Icon(
        Icons.filter_alt,
        color: hasActiveFilter ? Colors.white : const Color(0xFF00838F),
        size: 16,
      ),
      label: Text(hasActiveFilter ? 'Filtered' : 'Filter'),
      backgroundColor:
          hasActiveFilter ? const Color(0xFF00BCD4) : const Color(0xFFE0F2F1),
      labelStyle: TextStyle(
        color: hasActiveFilter ? Colors.white : const Color(0xFF00838F),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      onPressed: () => _showFilterModal(context, provider),
    );
  }

  Widget _buildSortButton(TransactionHistoryController provider) {
    return ActionChip(
      avatar: Icon(
        provider.sortOrder == 'desc'
            ? Icons.arrow_downward
            : Icons.arrow_upward,
        size: 16,
        color: const Color(0xFF00838F),
      ),
      label: Text(_getSortLabel(provider.sortBy)),
      backgroundColor: const Color(0xFFE0F2F1),
      labelStyle: const TextStyle(
        color: Color(0xFF00838F),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      onPressed: () => _showSortModal(context, provider),
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'date':
        return 'Date';
      case 'amount':
        return 'Amount';
      case 'transaction_code':
        return 'Code';
      default:
        return 'Sort';
    }
  }

  Future<void> _showCustomDatePicker(
    BuildContext context,
    TransactionHistoryController provider,
  ) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00BCD4),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      provider.updateCustomDateRange(
        DateFormat('yyyy-MM-dd').format(picked.start),
        DateFormat('yyyy-MM-dd').format(picked.end),
      );
    }
  }

  void _showFilterModal(
    BuildContext context,
    TransactionHistoryController provider,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => StatefulBuilder(
            builder: (context, setState) {
              List<String> tempPaymentMethods = List.from(
                provider.selectedPaymentMethods,
              );
              String? tempStatus = provider.selectedStatus;

              return Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Options',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Payment Method',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          ['cash', 'bank_transfer', 'e_wallet', 'qris'].map((
                            method,
                          ) {
                            bool isSelected = tempPaymentMethods.contains(
                              method,
                            );
                            return FilterChip(
                              label: Text(_formatPaymentMethod(method)),
                              selected: isSelected,
                              selectedColor: const Color(0xFF00BCD4),
                              backgroundColor: const Color(0xFFE0F2F1),
                              labelStyle: TextStyle(
                                color:
                                    isSelected
                                        ? Colors.white
                                        : const Color(0xFF00838F),
                                fontSize: 12,
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    tempPaymentMethods.add(method);
                                  } else {
                                    tempPaymentMethods.remove(method);
                                  }
                                });
                              },
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          ['completed', 'pending', 'cancelled'].map((status) {
                            bool isSelected = tempStatus == status;
                            return FilterChip(
                              label: Text(status.toUpperCase()),
                              selected: isSelected,
                              selectedColor: _getStatusColor(status),
                              backgroundColor: _getStatusColor(
                                status,
                              ).withOpacity(0.1),
                              labelStyle: TextStyle(
                                color:
                                    isSelected
                                        ? Colors.white
                                        : _getStatusColor(status),
                                fontSize: 12,
                              ),
                              onSelected: (selected) {
                                setState(() {
                                  tempStatus = selected ? status : null;
                                });
                              },
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              provider.updatePaymentMethodFilter([]);
                              provider.updateStatusFilter(null);
                              Navigator.pop(context);
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              side: const BorderSide(color: Color(0xFF00BCD4)),
                            ),
                            child: const Text('Clear All'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              provider.updatePaymentMethodFilter(
                                tempPaymentMethods,
                              );
                              provider.updateStatusFilter(tempStatus);
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF00BCD4),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }

  void _showSortModal(
    BuildContext context,
    TransactionHistoryController provider,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        String tempSortBy = provider.sortBy;
        String tempSortOrder = provider.sortOrder;

        return StatefulBuilder(
          builder:
              (context, setState) => Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sort Options',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RadioListTile<String>(
                      title: const Text('Date'),
                      value: 'date',
                      groupValue: tempSortBy,
                      activeColor: const Color(0xFF00BCD4),
                      onChanged: (value) => setState(() => tempSortBy = value!),
                    ),
                    RadioListTile<String>(
                      title: const Text('Amount'),
                      value: 'amount',
                      groupValue: tempSortBy,
                      activeColor: const Color(0xFF00BCD4),
                      onChanged: (value) => setState(() => tempSortBy = value!),
                    ),
                    RadioListTile<String>(
                      title: const Text('Transaction Code'),
                      value: 'transaction_code',
                      groupValue: tempSortBy,
                      activeColor: const Color(0xFF00BCD4),
                      onChanged: (value) => setState(() => tempSortBy = value!),
                    ),
                    const Divider(),
                    SwitchListTile(
                      title: const Text('Descending Order'),
                      value: tempSortOrder == 'desc',
                      activeColor: const Color(0xFF00BCD4),
                      onChanged: (value) {
                        setState(() => tempSortOrder = value ? 'desc' : 'asc');
                      },
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        provider.updateSorting(tempSortBy, tempSortOrder);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00BCD4),
                        minimumSize: const Size.fromHeight(45),
                      ),
                      child: const Text('Apply'),
                    ),
                  ],
                ),
              ),
        );
      },
    );
  }

  Widget _buildSummaryCards(TransactionSummary summary) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.3,
        children: [
          _buildSummaryCard(
            'Total',
            summary.totalTransactions.toString(),
            Icons.receipt_long_outlined,
            const Color(0xFF3B82F6),
          ),
          _buildSummaryCard(
            'Completed',
            summary.completedCount.toString(),
            Icons.check_circle_outline,
            const Color(0xFF10B981),
          ),
          _buildSummaryCard(
            'Total Sales',
            'Rp ${_formatNumber(summary.totalSales)}',
            Icons.payments_outlined,
            const Color(0xFFF59E0B),
          ),
          _buildSummaryCard(
            'Cancel Rate',
            '${summary.cancellationRate.toStringAsFixed(1)}%',
            Icons.cancel_outlined,
            const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A202C),
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListHeader(PaginationData pagination) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Transactions (${pagination.total})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A202C),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Page ${pagination.currentPage}/${pagination.lastPage}',
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF00838F),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionCard(TransactionListItem transaction) {
    Color statusColor = _getStatusColor(transaction.status);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showTransactionDetail(transaction.id),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: Color(0xFF1A202C),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.store,
                                size: 14,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  transaction.outletName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B7280),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        transaction.status.toUpperCase(),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rp ${_formatNumber(transaction.netAmount)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00BCD4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (transaction.totalRefunded > 0) ...[
                            Text(
                              'Pengembalian dana Rp ${_formatNumber(transaction.totalRefunded)}',
                              style: const TextStyle(
                                fontSize: 13,
                                // fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic,
                                color: Color.fromARGB(255, 118, 118, 118),
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          Row(
                            children: [
                              Icon(
                                _getPaymentIcon(transaction.paymentMethod),
                                size: 14,
                                color: const Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  _formatPaymentMethod(
                                    transaction.paymentMethod,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (transaction.cashierName != null)
                          Row(
                            children: [
                              const Icon(
                                Icons.person,
                                size: 14,
                                color: Color(0xFF6B7280),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                transaction.cashierName!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 14,
                              color: Color(0xFF6B7280),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDateTime(transaction.createdAt),
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method.toLowerCase()) {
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

  void _showTransactionDetail(int transactionId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => const Center(
            child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
          ),
    );

    try {
      final service = TransactionHistoryService();

      final response = await service.getTransactionDetail(transactionId);

      Navigator.pop(context); // Close loading

      if (response.success) {
        _showDetailModal(response.data);
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showDetailModal(TransactionDetailData data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.9,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            builder:
                (context, scrollController) => Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00BCD4).withOpacity(0.1),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: const [
                                Icon(
                                  Icons.receipt_long,
                                  color: Color(0xFF00BCD4),
                                  size: 24,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Transaction Detail',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A202C),
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                      // Content
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.all(20),
                          children: [
                            _buildDetailSection('Transaction Info', [
                              _buildDetailRow(
                                'Code',
                                data.transaction.transactionCode,
                              ),
                              _buildDetailRow(
                                'Outlet',
                                data.transaction.outletName,
                              ),
                              if (data.transaction.cashierName != null)
                                _buildDetailRow(
                                  'Cashier',
                                  data.transaction.cashierName!,
                                ),
                              _buildDetailRow(
                                'Date',
                                _formatDateTime(data.transaction.createdAt),
                              ),
                              _buildDetailRow(
                                'Payment',
                                _formatPaymentMethod(
                                  data.transaction.paymentMethod,
                                ),
                              ),
                              _buildDetailRow(
                                'Status',
                                data.transaction.status.toUpperCase(),
                                valueColor: _getStatusColor(
                                  data.transaction.status,
                                ),
                              ),
                            ]),
                            const SizedBox(height: 20),
                            _buildItemsSection(data.items),
                            const SizedBox(height: 20),
                            _buildDetailSection('Payment Details', [
                              _buildDetailRow(
                                'Subtotal',
                                'Rp ${_formatNumber(data.transaction.subtotal)}',
                              ),
                              _buildDetailRow(
                                'Discount',
                                'Rp ${_formatNumber(data.transaction.discount)}',
                              ),
                              _buildDetailRow(
                                'Tax',
                                'Rp ${_formatNumber(data.transaction.tax)}',
                              ),
                              const Divider(height: 20),
                              _buildDetailRow(
                                'Total',
                                'Rp ${_formatNumber(data.transaction.totalAmount)}',
                                isTotal: true,
                              ),
                              _buildDetailRow(
                                'Amount Paid',
                                'Rp ${_formatNumber(data.transaction.amountPaid)}',
                              ),
                              _buildDetailRow(
                                'Change',
                                'Rp ${_formatNumber(data.transaction.changeAmount)}',
                              ),
                            ]),
                            const SizedBox(height: 20),
                            _buildDetailSection('Profit Analysis', [
                              _buildDetailRow(
                                'Gross Profit',
                                'Rp ${_formatNumber(data.transaction.grossProfit)}',
                                valueColor: const Color(0xFF10B981),
                              ),
                              _buildDetailRow(
                                'Profit Margin',
                                '${data.transaction.profitMarginPercentage.toStringAsFixed(2)}%',
                                valueColor: const Color(0xFF10B981),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    bool isTotal = false,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF6B7280),
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
                fontSize: isTotal ? 16 : 13,
                color: valueColor ?? const Color(0xFF1A202C),
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection(List<TransactionItemDetail> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Items',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((item) => _buildItemCard(item)),
        ],
      ),
    );
  }

  Widget _buildItemCard(TransactionItemDetail item) {
    // 1. Logika pengecekan refund
    // Pastikan field 'refundedQuantity' sudah ada di model TransactionItemDetail Anda
    final double refundedQty = item.refundedQuantity;
    final bool isFullyRefunded =
        refundedQty >= item.quantity && item.quantity > 0;
    final bool isPartialRefund = refundedQty > 0 && refundedQty < item.quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            isFullyRefunded
                ? Colors.grey[50]
                : Colors.white, // Background lebih gelap jika refund
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isFullyRefunded ? Colors.red[100]! : Colors.grey[200]!,
        ),
      ),
      child: Row(
        children: [
          // Icon Inventory dengan warna yang menyesuaikan status
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color:
                  isFullyRefunded
                      ? Colors.red.withOpacity(0.1)
                      : const Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Icon(
                isFullyRefunded ? Icons.assignment_return : Icons.inventory_2,
                color: isFullyRefunded ? Colors.red : const Color(0xFF00BCD4),
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.productName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color:
                              isFullyRefunded
                                  ? Colors.grey[500]
                                  : const Color(0xFF1A202C),
                          // Efek CORET jika fully refunded
                          decoration:
                              isFullyRefunded
                                  ? TextDecoration.lineThrough
                                  : null,
                        ),
                      ),
                    ),
                    // Badge Status Refund
                    if (isFullyRefunded || isPartialRefund)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isFullyRefunded ? Colors.red : Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isFullyRefunded ? 'REFUNDED' : 'PARTIAL REFUND',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                if (item.variantName != null)
                  Text(
                    item.variantName!,
                    style: TextStyle(
                      fontSize: 11,
                      color: const Color(0xFF6B7280),
                      decoration:
                          isFullyRefunded ? TextDecoration.lineThrough : null,
                    ),
                  ),
                const SizedBox(height: 4),
                // Info detail Qty
                Row(
                  children: [
                    Text(
                      '${item.quantity.toStringAsFixed(0)} × Rp ${_formatNumber(item.sellingPrice)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    if (isPartialRefund) ...[
                      const SizedBox(width: 8),
                      Text(
                        '(Refunded: ${refundedQty.toStringAsFixed(0)})',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Total Harga per Item
          Text(
            'Rp ${_formatNumber(item.subtotal)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color:
                  isFullyRefunded ? Colors.grey[400] : const Color(0xFF00BCD4),
              decoration: isFullyRefunded ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(number);
  }

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'CASH';
      case 'bank_transfer':
        return 'BANK TRANSFER';
      case 'e_wallet':
        return 'E-WALLET';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      default:
        return method.replaceAll('_', ' ').toUpperCase();
    }
  }

  String _formatDateTime(String dateTime) {
    try {
      return DateFormat('dd MMM yyyy HH:mm').format(DateTime.parse(dateTime));
    } catch (e) {
      return dateTime;
    }
  }
}
