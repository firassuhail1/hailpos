import 'package:flutter/material.dart';
import 'package:pos/controller/outlet_activity_controller.dart';
import 'package:pos/models/OutletActivity.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AllActivitiesPage extends StatefulWidget {
  const AllActivitiesPage({Key? key}) : super(key: key);

  @override
  State<AllActivitiesPage> createState() => _AllActivitiesPageState();
}

class _AllActivitiesPageState extends State<AllActivitiesPage> {
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'today';
  String? _customStartDate;
  String? _customEndDate;

  // Cyan Theme Colors
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color lightCyan = Color(0xFFE0F7FA);
  static const Color darkCyan = Color(0xFF0097A7);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadActivities();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      final provider = context.read<OutletActivityController>();
      if (!provider.isLoadingAll) {
        provider.loadNextPage();
      }
    }
  }

  void _loadActivities() {
    context.read<OutletActivityController>().loadAllActivities(
      filter: _selectedFilter,
      startDate: _customStartDate,
      endDate: _customEndDate,
    );
  }

  Future<void> _showFilterDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder:
          (context) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: lightCyan,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.filter_list,
                          color: primaryCyan,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Filter Aktivitas',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  _buildFilterOption('Hari Ini', 'today', Icons.today),
                  _buildFilterOption(
                    'Minggu Ini',
                    'this_week',
                    Icons.view_week,
                  ),
                  _buildFilterOption(
                    'Bulan Ini',
                    'this_month',
                    Icons.calendar_month,
                  ),
                  _buildFilterOption(
                    'Rentang Tanggal',
                    'custom',
                    Icons.date_range,
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'BATAL',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
    );

    if (result != null) {
      if (result == 'custom') {
        _showCustomDatePicker();
      } else {
        setState(() {
          _selectedFilter = result;
          _customStartDate = null;
          _customEndDate = null;
        });
        _loadActivities();
      }
    }
  }

  Widget _buildFilterOption(String label, String value, IconData icon) {
    final isSelected = _selectedFilter == value;
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? lightCyan : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? primaryCyan : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => Navigator.pop(context, value),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? primaryCyan : Colors.grey[600],
                size: 20,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.normal,
                    color: isSelected ? darkCyan : Colors.grey[700],
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: primaryCyan, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCustomDatePicker() async {
    DateTimeRange? dateRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: DateTime.now().subtract(Duration(days: 7)),
        end: DateTime.now(),
      ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryCyan,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.grey[800]!,
            ),
          ),
          child: child!,
        );
      },
    );

    if (dateRange != null) {
      setState(() {
        _selectedFilter = 'custom';
        _customStartDate = dateRange.start.toIso8601String().split('T')[0];
        _customEndDate = dateRange.end.toIso8601String().split('T')[0];
      });

      context.read<OutletActivityController>().loadAllActivities(
        filter: 'custom',
        startDate: _customStartDate,
        endDate: _customEndDate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Aktivitas Outlet',
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lightCyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.filter_list, color: primaryCyan, size: 20),
              ),
              onPressed: _showFilterDialog,
            ),
          ),
          Container(
            margin: EdgeInsets.only(right: 12),
            child: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: lightCyan,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.refresh, color: primaryCyan, size: 20),
              ),
              onPressed: () {
                context.read<OutletActivityController>().refreshAllActivities();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [_buildFilterChip(), Expanded(child: _buildActivitiesList())],
      ),
    );
  }

  Widget _buildFilterChip() {
    String filterLabel = _getFilterLabel(_selectedFilter);
    String dateInfo = '';

    if (_selectedFilter == 'custom' &&
        _customStartDate != null &&
        _customEndDate != null) {
      final startDate = DateFormat(
        'dd MMM',
      ).format(DateTime.parse(_customStartDate!));
      final endDate = DateFormat(
        'dd MMM yyyy',
      ).format(DateTime.parse(_customEndDate!));
      dateInfo = ' ($startDate - $endDate)';
    }

    return Container(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: lightCyan,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryCyan.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.filter_alt, color: darkCyan, size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$filterLabel$dateInfo',
                      style: TextStyle(
                        color: darkCyan,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (_selectedFilter != 'today')
                    InkWell(
                      onTap: () {
                        setState(() {
                          _selectedFilter = 'today';
                          _customStartDate = null;
                          _customEndDate = null;
                        });
                        _loadActivities();
                      },
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: primaryCyan,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'today':
        return 'Hari Ini';
      case 'this_week':
        return 'Minggu Ini';
      case 'this_month':
        return 'Bulan Ini';
      case 'custom':
        return 'Rentang Tanggal';
      default:
        return 'Semua';
    }
  }

  Widget _buildActivitiesList() {
    return Consumer<OutletActivityController>(
      builder: (context, provider, child) {
        if (provider.isLoadingAll && provider.allActivities.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: primaryCyan),
                SizedBox(height: 16),
                Text(
                  'Memuat aktivitas...',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        if (provider.allError != null && provider.allActivities.isEmpty) {
          return Center(
            child: Container(
              margin: EdgeInsets.all(32),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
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
                  SizedBox(height: 16),
                  Text(
                    'Gagal Memuat Data',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Terjadi kesalahan saat memuat aktivitas',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _loadActivities,
                    icon: Icon(Icons.refresh),
                    label: Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryCyan,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.allActivities.isEmpty) {
          return Center(
            child: Container(
              margin: EdgeInsets.all(32),
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: lightCyan,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.inbox_outlined,
                      size: 48,
                      color: primaryCyan,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Belum Ada Aktivitas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada aktivitas pada periode ini',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: primaryCyan,
          onRefresh: () async {
            await provider.refreshAllActivities();
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.all(16),
            itemCount:
                provider.allActivities.length + (provider.isLoadingAll ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == provider.allActivities.length) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: primaryCyan),
                  ),
                );
              }

              final activity = provider.allActivities[index];
              return _buildActivityCard(activity);
            },
          ),
        );
      },
    );
  }

  Widget _buildActivityCard(OutletActivity activity) {
    final activityColor = _getColorFromString(activity.color);
    final activityIcon = _getIconFromString(activity.icon);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: activityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(activityIcon, color: activityColor, size: 28),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    activity.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: Colors.grey[400],
                      ),
                      SizedBox(width: 4),
                      Text(
                        activity.timeAgo,
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'cyan':
        return primaryCyan;
      case 'green':
        return Color(0xFF4CAF50);
      case 'orange':
        return Color(0xFFFF9800);
      case 'purple':
        return Color(0xFF9C27B0);
      case 'red':
        return Color(0xFFF44336);
      case 'yellow':
        return Color(0xFFFFC107);
      case 'blue':
        return Color(0xFF2196F3);
      default:
        return primaryCyan;
    }
  }

  IconData _getIconFromString(String iconName) {
    switch (iconName) {
      case 'log-in':
        return Icons.login;
      case 'log-out':
        return Icons.logout;
      case 'calendar-off':
        return Icons.event_busy;
      case 'check-circle':
        return Icons.check_circle;
      case 'x-circle':
        return Icons.cancel;
      case 'package-plus':
        return Icons.add_shopping_cart;
      case 'alert-triangle':
        return Icons.warning_amber_rounded;
      case 'shopping-cart':
        return Icons.shopping_cart;
      case 'repeat':
        return Icons.swap_horiz;
      case 'arrow-down-circle':
        return Icons.arrow_circle_down;
      case 'arrow-up-circle':
        return Icons.arrow_circle_up;
      case 'arrow-right-circle':
        return Icons.arrow_forward;
      case 'arrow-left-circle':
        return Icons.arrow_back;
      case 'credit-card':
        return Icons.credit_card;
      case 'dollar-sign':
        return Icons.attach_money;
      default:
        return Icons.notifications;
    }
  }
}
