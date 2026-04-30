import 'package:flutter/material.dart';
import 'package:pos/controller/order_management_controller.dart';
import 'package:pos/utils/formatter.dart';
import 'package:provider/provider.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({Key? key}) : super(key: key);

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Color scheme - serasi dengan halaman karyawan
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Breakpoints
  static const double drawerBreakpoint = 910;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<OrderManagementController>();
      controller.fetchPendingOrders();
      controller.fetchStatistics();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
        'Manajemen Order',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryCyan,
      elevation: 4,
      iconTheme: const IconThemeData(color: Colors.white),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: Container(
          color: Colors.white,
          child: TabBar(
            controller: _tabController,
            labelColor: primaryCyan,
            unselectedLabelColor: Colors.grey,
            indicatorColor: primaryCyan,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            onTap: (index) {
              final controller = context.read<OrderManagementController>();
              if (index == 0) {
                controller.fetchPendingOrders();
              } else if (index == 1) {
                controller.fetchOrdersByStatus('approved');
              } else {
                controller.fetchOrdersByStatus('completed');
              }
            },
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Pending'),
                    const SizedBox(width: 8),
                    Consumer<OrderManagementController>(
                      builder: (context, controller, _) {
                        if (controller.pendingCount > 0) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${controller.pendingCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ],
                ),
              ),
              const Tab(text: 'Diproses'),
              const Tab(text: 'Selesai'),
            ],
          ),
        ),
      ),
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

    return Column(
      children: [
        // Statistics Section
        Consumer<OrderManagementController>(
          builder: (context, controller, _) {
            return Container(
              padding: EdgeInsets.all(padding),
              color: Colors.white,
              child: _buildStatisticsSection(controller),
            );
          },
        ),

        // Divider
        Divider(height: 1, color: Colors.grey[200]),

        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildPendingOrdersTab(),
              _buildApprovedOrdersTab(),
              _buildCompletedOrdersTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsSection(OrderManagementController controller) {
    final stats = controller.statistics;
    final crossAxisCount = _getCrossAxisCount(context);

    final pendingValue = stats?['paid_waiting_approval']?.toString() ?? '0';
    final todayValue = stats?['approved_today']?.toString() ?? '0';
    final completedValue = stats?['completed_today']?.toString() ?? '0';

    // Desktop: Grid 3 kolom
    if (crossAxisCount >= 3) {
      return GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.8,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _buildStatCard(
            title: 'Pending',
            value: pendingValue,
            icon: Icons.schedule_rounded,
            color: const Color(0xFFF59E0B),
          ),
          _buildStatCard(
            title: 'Hari Ini',
            value: todayValue,
            icon: Icons.check_circle_rounded,
            color: const Color(0xFF3B82F6),
          ),
          _buildStatCard(
            title: 'Selesai',
            value: completedValue,
            icon: Icons.done_all_rounded,
            color: const Color(0xFF10B981),
          ),
        ],
      );
    }

    // Tablet: 2 kolom
    if (crossAxisCount == 2) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Pending',
                    value: pendingValue,
                    icon: Icons.schedule_rounded,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    title: 'Hari Ini',
                    value: todayValue,
                    icon: Icons.check_circle_rounded,
                    color: const Color(0xFF3B82F6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Selesai',
                    value: completedValue,
                    icon: Icons.done_all_rounded,
                    color: const Color(0xFF10B981),
                  ),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ],
      );
    }

    // Mobile: Horizontal scroll
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [
          SizedBox(
            width: 130,
            child: _buildStatCard(
              title: 'Pending',
              value: pendingValue,
              icon: Icons.schedule_rounded,
              color: const Color(0xFFF59E0B),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: _buildStatCard(
              title: 'Hari Ini',
              value: todayValue,
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF3B82F6),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: _buildStatCard(
              title: 'Selesai',
              value: completedValue,
              icon: Icons.done_all_rounded,
              color: const Color(0xFF10B981),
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
    final crossAxisCount = _getCrossAxisCount(context);
    final isHorizontalScroll = crossAxisCount == 1;

    return Container(
      width: isHorizontalScroll ? 130 : null,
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
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.grey[800],
            ),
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

  // ==================== PENDING ORDERS TAB ====================

  Widget _buildPendingOrdersTab() {
    return Consumer<OrderManagementController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.errorMessage != null) {
          return _buildErrorState(
            controller.errorMessage!,
            () => controller.fetchPendingOrders(),
          );
        }

        if (controller.pendingOrders.isEmpty) {
          return _buildEmptyState(
            icon: Icons.inbox_outlined,
            title: 'Tidak Ada Order Pending',
            subtitle: 'Belum ada order yang menunggu persetujuan',
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshPendingOrders,
          color: Colors.cyan,
          backgroundColor: Colors.white, // Background spinner
          strokeWidth: 3.0,
          child: _buildOrdersList(
            controller.pendingOrders as List<Map<String, dynamic>>,
            'pending',
          ),
        );
      },
    );
  }

  // ==================== APPROVED ORDERS TAB ====================

  Widget _buildApprovedOrdersTab() {
    return Consumer<OrderManagementController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.approvedOrders.isEmpty) {
          return _buildEmptyState(
            icon: Icons.restaurant_outlined,
            title: 'Tidak Ada Order Diproses',
            subtitle: 'Belum ada order yang sedang diproses',
          );
        }

        return _buildOrdersList(
          controller.approvedOrders as List<Map<String, dynamic>>,
          'approved',
        );
      },
    );
  }

  // ==================== COMPLETED ORDERS TAB ====================

  Widget _buildCompletedOrdersTab() {
    return Consumer<OrderManagementController>(
      builder: (context, controller, _) {
        if (controller.isLoading) {
          return _buildLoadingState();
        }

        if (controller.completedOrders.isEmpty) {
          return _buildEmptyState(
            icon: Icons.check_circle_outline,
            title: 'Belum Ada Order Selesai',
            subtitle: 'Belum ada order yang diselesaikan hari ini',
          );
        }

        return _buildOrdersList(
          controller.completedOrders as List<Map<String, dynamic>>,
          'completed',
        );
      },
    );
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> orders, String status) {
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

    final crossAxisCount = _getCrossAxisCount(context);

    if (crossAxisCount == 1) {
      return ListView.builder(
        padding: EdgeInsets.all(padding),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          return _buildOrderCard(orders[index], status);
        },
      );
    } else {
      return GridView.builder(
        padding: EdgeInsets.all(padding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          return _buildOrderCard(orders[index], status);
        },
      );
    }
  }

  Widget _buildLoadingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
            const SizedBox(height: 16),
            Text(
              'Memuat data order...',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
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
                color: Colors.red[300],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text(
                'Coba Lagi',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryCyan,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: backgroundCyan,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 80, color: primaryCyan),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkCyan,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== ORDER CARD ====================

  Widget _buildOrderCard(Map<String, dynamic> order, String status) {
    Color statusColor = const Color(0xFFF59E0B);
    IconData statusIcon = Icons.schedule_rounded;

    if (status == 'approved') {
      statusColor = const Color(0xFF3B82F6);
      statusIcon = Icons.restaurant_rounded;
    } else if (status == 'completed') {
      statusColor = const Color(0xFF10B981);
      statusIcon = Icons.check_circle_rounded;
    }

    return GestureDetector(
      onTap: () => _showOrderDetail(order),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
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
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order['order_code'] ?? '-',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Meja ${order['table_number'] ?? '-'}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[200]),
            const SizedBox(height: 12),

            // Customer Info
            Row(
              children: [
                Icon(Icons.person_outline, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    order['customer_name'] ?? '-',
                    style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            if (order['items'] != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_getTotalItems(order['items'])} item',
                    style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 12),

            // Total Amount
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.payments_outlined, size: 14, color: statusColor),
                  const SizedBox(width: 6),
                  Text(
                    formatter(
                      num.tryParse(order['total_amount']?.toString() ?? '') ??
                          0,
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),

            // Actions
            if (status == 'pending' || status == 'approved') ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: Colors.grey[200]),
              const SizedBox(height: 12),
            ],

            if (status == 'pending') ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showRejectDialog(order),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text(
                        'Tolak',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _approveOrder(order),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text(
                        'Setujui',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (status == 'approved') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _completeOrder(order),
                  icon: const Icon(Icons.done_rounded, size: 16),
                  label: const Text('Selesai', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  int _getTotalItems(dynamic items) {
    if (items is List) {
      return items.fold(
        0,
        (sum, item) => sum + (item['quantity'] as int? ?? 0),
      );
    }
    return 0;
  }

  // ==================== ACTIONS ====================

  void _showOrderDetail(Map<String, dynamic> order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => OrderDetailBottomSheet(order: order),
    );
  }

  Future<void> _approveOrder(Map<String, dynamic> order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Setujui Order', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
            content: Text(
              'Apakah Anda yakin ingin menyetujui order ${order['order_code']}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Setujui'),
              ),
            ],
          ),
    );

    if (confirmed == true && mounted) {
      final controller = context.read<OrderManagementController>();
      final success = await controller.approveOrder(order['id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  success ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    success
                        ? 'Order berhasil disetujui'
                        : 'Gagal menyetujui order',
                  ),
                ),
              ],
            ),
            backgroundColor: success ? const Color(0xFF10B981) : Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  void _showRejectDialog(Map<String, dynamic> order) {
    showDialog(
      context: context,
      builder: (context) => RejectOrderDialog(order: order),
    );
  }

  Future<void> _completeOrder(Map<String, dynamic> order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF3B82F6),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Selesaikan Order',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Text(
              'Tandai order ${order['order_code']} sebagai selesai?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Selesai'),
              ),
            ],
          ),
    );

    if (confirmed == true && mounted) {
      final controller = context.read<OrderManagementController>();
      final success = await controller.completeOrder(order['id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  success ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    success ? 'Order selesai' : 'Gagal menyelesaikan order',
                  ),
                ),
              ],
            ),
            backgroundColor: success ? const Color(0xFF10B981) : Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }
}

// ==================== ORDER DETAIL BOTTOM SHEET ====================

class OrderDetailBottomSheet extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderDetailBottomSheet({Key? key, required this.order})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                order['order_code'] ?? '-',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                children: [
                  Icon(
                    Icons.table_restaurant,
                    size: 16,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Meja ${order['table_number']}',
                    style: TextStyle(color: Colors.grey[700]),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.person, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order['customer_name'] ?? '-',
                      style: TextStyle(color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const Divider(height: 32),

              const Text(
                'Item Pesanan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (order['items'] != null) ...[
                ...List.generate(order['items'].length, (index) {
                  final item = order['items'][index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00BCD4).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item['quantity']}x',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: Color(0xFF00BCD4),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['product_name'] ?? '-',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (item['variant_name'] != null) ...[
                                Text(
                                  item['variant_name'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Text(
                          formatter(
                            (item['final_price'] ??
                                    item['selling_price'] ??
                                    0) *
                                (item['quantity'] ?? 1),
                          ),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                }),
              ],

              const Divider(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Subtotal', style: TextStyle(fontSize: 14)),
                  Text(formatter(order['subtotal'].toString())),
                ],
              ),

              if ((num.tryParse(order['discount']?.toString() ?? '') ?? 0) >
                  0) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Diskon',
                      style: TextStyle(fontSize: 14, color: Color(0xFF10B981)),
                    ),
                    Text(
                      '- ${formatter(order['discount'])}',
                      style: const TextStyle(color: Color(0xFF10B981)),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatter(order['total_amount'] ?? 0),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00BCD4),
                    ),
                  ),
                ],
              ),

              if (order['notes'] != null &&
                  order['notes'].toString().isNotEmpty) ...[
                const Divider(height: 32),
                const Text(
                  'Catatan',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber[200]!),
                  ),
                  child: Text(
                    order['notes'],
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ==================== REJECT DIALOG ====================

class RejectOrderDialog extends StatefulWidget {
  final Map<String, dynamic> order;

  const RejectOrderDialog({Key? key, required this.order}) : super(key: key);

  @override
  State<RejectOrderDialog> createState() => _RejectOrderDialogState();
}

class _RejectOrderDialogState extends State<RejectOrderDialog> {
  final _reasonController = TextEditingController();
  String _refundType = 'full';
  final _refundAmountController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _reasonController.dispose();
    _refundAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.cancel_rounded,
              color: Colors.red,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Tolak Order', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Order: ${widget.order['order_code']}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _reasonController,
              decoration: const InputDecoration(
                labelText: 'Alasan Penolakan',
                border: OutlineInputBorder(),
                hintText: 'Contoh: Stok habis, Menu tidak tersedia',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            const Text(
              'Tipe Refund:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            RadioListTile<String>(
              title: const Text('Full Refund'),
              value: 'full',
              groupValue: _refundType,
              onChanged: (value) => setState(() => _refundType = value!),
              activeColor: const Color(0xFF00BCD4),
            ),
            RadioListTile<String>(
              title: const Text('Partial Refund'),
              value: 'partial',
              groupValue: _refundType,
              onChanged: (value) => setState(() => _refundType = value!),
              activeColor: const Color(0xFF00BCD4),
            ),

            if (_refundType == 'partial') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _refundAmountController,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Refund',
                  border: OutlineInputBorder(),
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _submitReject,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child:
              _isLoading
                  ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                  : const Text('Tolak Order'),
        ),
      ],
    );
  }

  Future<void> _submitReject() async {
    if (_reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.warning, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Alasan penolakan harus diisi')),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final controller = context.read<OrderManagementController>();

    double? refundAmount;
    if (_refundType == 'partial') {
      refundAmount = double.tryParse(
        _refundAmountController.text.replaceAll(',', ''),
      );
      if (refundAmount == null || refundAmount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.warning, color: Colors.white),
                SizedBox(width: 12),
                Expanded(child: Text('Jumlah refund tidak valid')),
              ],
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        setState(() => _isLoading = false);
        return;
      }
    }

    final success = await controller.rejectOrder(
      orderId: widget.order['id'],
      reason: _reasonController.text.trim(),
      refundType: _refundType,
      refundAmount: refundAmount,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                success ? Icons.check_circle : Icons.error,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  success ? 'Order berhasil ditolak' : 'Gagal menolak order',
                ),
              ),
            ],
          ),
          backgroundColor: success ? const Color(0xFF10B981) : Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }
}
