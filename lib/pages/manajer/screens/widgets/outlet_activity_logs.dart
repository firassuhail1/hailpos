import 'package:flutter/material.dart';
import 'package:pos/controller/outlet_activity_controller.dart';
import 'package:pos/models/OutletActivity.dart';
import 'package:pos/pages/manajer/screens/log_activities/all_logs_activities.dart';
import 'package:provider/provider.dart';

class RecentActivityWidget extends StatefulWidget {
  const RecentActivityWidget({Key? key}) : super(key: key);

  @override
  State<RecentActivityWidget> createState() => _RecentActivityWidgetState();
}

class _RecentActivityWidgetState extends State<RecentActivityWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OutletActivityController>().loadRecentActivities();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          SizedBox(height: 16),
          _buildActivitiesList(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Aktivitas Terbaru',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        TextButton(
          onPressed: () {
            // Navigate ke halaman "Lihat Semua"
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => AllActivitiesPage()));
          },
          child: Text('Lihat Semua', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildActivitiesList() {
    return Consumer<OutletActivityController>(
      builder: (context, provider, child) {
        if (provider.isLoadingRecent) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.recentError != null) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red),
                  SizedBox(height: 8),
                  Text(
                    'Gagal memuat aktivitas',
                    style: TextStyle(color: Colors.red),
                  ),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      provider.loadRecentActivities();
                    },
                    child: Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        if (provider.recentActivities.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Belum ada aktivitas',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: provider.recentActivities.length,
          separatorBuilder: (context, index) => Divider(height: 24),
          itemBuilder: (context, index) {
            final activity = provider.recentActivities[index];
            return _buildActivityItem(activity);
          },
        );
      },
    );
  }

  Widget _buildActivityItem(OutletActivity activity) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getColorFromString(activity.color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getIconFromString(activity.icon),
            color: _getColorFromString(activity.color),
            size: 20,
          ),
        ),
        SizedBox(width: 12),
        // Content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity.title,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 4),
              Text(
                activity.description,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              SizedBox(height: 4),
              Text(
                activity.timeAgo,
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getColorFromString(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'cyan':
        return Colors.cyan;
      case 'green':
        return Colors.green;
      case 'orange':
        return Colors.orange;
      case 'purple':
        return Colors.purple;
      case 'red':
        return Colors.red;
      case 'yellow':
        return Colors.yellow;
      case 'blue':
        return Colors.blue;
      default:
        return Colors.blue;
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
