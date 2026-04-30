import 'package:flutter/material.dart';
import 'package:pos/controller/owner_activity_controller.dart';
import 'package:pos/models/OwnerActivity.dart';
import 'package:pos/pages/owner/screens/beranda/log_activity/all_log_activities.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:provider/provider.dart';

class OwnerActivityWidget extends StatefulWidget {
  const OwnerActivityWidget({Key? key}) : super(key: key);

  @override
  State<OwnerActivityWidget> createState() => _OwnerActivityWidgetState();
}

class _OwnerActivityWidgetState extends State<OwnerActivityWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OwnerActivityController>().loadRecentActivities();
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
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Aktivitas Semua Outlet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                'Pantau seluruh aktivitas outlet Anda',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => AllOwnerActivitiesPage()));
          },
          child: Text('Lihat Semua', style: TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildActivitiesList() {
    return Consumer<OwnerActivityController>(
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
                  SizedBox(height: 4),
                  Text(
                    provider.recentError!,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center,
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
              child: Column(
                children: [
                  Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada aktivitas',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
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

  Widget _buildActivityItem(OwnerActivity activity) {
    return InkWell(
      onTap: () => _showActivityDetail(activity),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon with priority indicator
            Stack(
              children: [
                Container(
                  width: 44,
                  height: 44,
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
                if (activity.isCritical)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Outlet badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      activity.outletName,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 6),
                  // Title
                  Text(
                    activity.title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 4),
                  // Description (truncated)
                  Text(
                    activity.description,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 6),
                  // Footer: time and causer
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 12,
                        color: Colors.grey[500],
                      ),
                      SizedBox(width: 4),
                      Text(
                        activity.timeAgo,
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                      if (activity.causerName != null) ...[
                        SizedBox(width: 8),
                        Text('•', style: TextStyle(color: Colors.grey[400])),
                        SizedBox(width: 8),
                        Icon(
                          Icons.person_outline,
                          size: 12,
                          color: Colors.grey[500],
                        ),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${activity.causerName}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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

  void _showActivityDetail(OwnerActivity activity) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ActivityDetailSheet(activity: activity),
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
      case 'check-circle':
        return Icons.check_circle;
      case 'alert-triangle':
        return Icons.warning_amber_rounded;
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

// Activity Detail Bottom Sheet
class _ActivityDetailSheet extends StatelessWidget {
  final OwnerActivity activity;

  const _ActivityDetailSheet({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.all(24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Detail Aktivitas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            SizedBox(height: 16),
            Text(
              activity.title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              activity.description,
              style: TextStyle(color: Colors.grey[700]),
            ),
            SizedBox(height: 16),
            if (activity.formattedRevenue != null) ...[
              _buildDetailRow('Revenue', activity.formattedRevenue!),
              SizedBox(height: 8),
            ],
            if (activity.formattedGrossProfit != null) ...[
              _buildDetailRow('Gross Profit', activity.formattedGrossProfit!),
              SizedBox(height: 8),
            ],
            if (activity.formattedVariance != null) ...[
              _buildDetailRow('Selisih', activity.formattedVariance!),
              SizedBox(height: 8),
            ],
            if (activity.formattedAmount != null) ...[
              _buildDetailRow('Jumlah', activity.formattedAmount!),
              SizedBox(height: 8),
            ],
            _buildDetailRow('Outlet', activity.outletName),
            SizedBox(height: 8),
            _buildDetailRow('Waktu', activity.timeAgo),
            if (activity.causerName != null) ...[
              SizedBox(height: 8),
              _buildDetailRow(
                'Dilakukan oleh',
                '${activity.causerName?.capitalize()}',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: TextStyle(color: Colors.grey[600])),
        ),
        Text(': ', style: TextStyle(color: Colors.grey[600])),
        Expanded(
          child: Text(value, style: TextStyle(fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }
}
