import 'package:flutter/material.dart';
import 'package:pos/controller/overtime_controller.dart';
import 'package:pos/models/Overtime.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class OvertimeDetailPage extends StatefulWidget {
  final int overtimeId;

  const OvertimeDetailPage({Key? key, required this.overtimeId})
    : super(key: key);

  @override
  State<OvertimeDetailPage> createState() => _OvertimeDetailPageState();
}

class _OvertimeDetailPageState extends State<OvertimeDetailPage> {
  bool _isGlobalUser = false;

  // Color scheme - konsisten dengan halaman lain
  static const Color primaryCyan = Color(0xFF00BCD4);

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final storage = SecureStorage();
    final roleStr = await storage.read(key: 'user_role');
    final isGlobal = roleStr == 'owner' || roleStr == 'finance';

    setState(() {
      _isGlobalUser = isGlobal;
    });

    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final controller = context.read<OvertimeController>();
    await controller.loadOvertimeDetail(widget.overtimeId);
  }

  Future<void> _showRejectDialog(Overtime overtime) async {
    final reasonController = TextEditingController();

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
                  child: Text('Tolak Lembur', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alasan penolakan:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Masukkan alasan penolakan...',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (reasonController.text.trim().isNotEmpty) {
                    Navigator.pop(context, true);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: const [
                            Icon(Icons.warning, color: Colors.white),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text('Alasan penolakan harus diisi'),
                            ),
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
                  }
                },
                child: const Text('Tolak'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final controller = context.read<OvertimeController>();
      final success = await controller.rejectOvertime(
        overtime.id,
        reasonController.text.trim(),
      );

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
                        ? 'Lembur berhasil ditolak'
                        : controller.error ?? 'Gagal menolak lembur',
                  ),
                ),
              ],
            ),
            backgroundColor: success ? Colors.red : Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );

        if (success) {
          _loadDetail();
        }
      }
    }

    reasonController.dispose();
  }

  Future<void> _handleApprove(Overtime overtime) async {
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
                  child: Text('Setujui Lembur', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
            content: const Text(
              'Apakah Anda yakin ingin menyetujui lembur ini?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Setujui'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final controller = context.read<OvertimeController>();
      final success = await controller.approveOvertime(overtime.id);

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
                        ? 'Lembur berhasil disetujui'
                        : controller.error ?? 'Gagal menyetujui lembur',
                  ),
                ),
              ],
            ),
            backgroundColor:
                success ? const Color(0xFF10B981) : Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );

        if (success) {
          _loadDetail();
        }
      }
    }
  }

  Future<void> _handleDelete(Overtime overtime) async {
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
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_rounded,
                    color: Colors.red,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('Hapus Lembur', style: TextStyle(fontSize: 18)),
                ),
              ],
            ),
            content: const Text(
              'Apakah Anda yakin ingin menghapus request lembur ini?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      final controller = context.read<OvertimeController>();
      final success = await controller.deleteOvertime(overtime.id);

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
                        ? 'Lembur berhasil dihapus'
                        : controller.error ?? 'Gagal menghapus lembur',
                  ),
                ),
              ],
            ),
            backgroundColor:
                success ? const Color(0xFF10B981) : Colors.red[700],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );

        if (success) {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryCyan,
        foregroundColor: Colors.white,
        title: const Text(
          'Detail Lembur',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 4,
      ),
      body: Consumer<OvertimeController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return _buildLoadingState();
          }

          final overtime = controller.selectedOvertime;
          if (overtime == null) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _loadDetail,
            color: primaryCyan,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Card
                  _buildStatusCard(overtime),
                  const SizedBox(height: 16),

                  // Basic Info
                  _buildInfoCard(
                    'Informasi Dasar',
                    Icons.info_outline,
                    primaryCyan,
                    [
                      _buildInfoRow(
                        'Tanggal',
                        DateFormat(
                          'EEEE, dd MMMM yyyy',
                        ).format(overtime.overtimeDate),
                        Icons.calendar_today_outlined,
                      ),
                      _buildInfoRow(
                        'Waktu',
                        '${overtime.startTime} - ${overtime.endTime}',
                        Icons.access_time_outlined,
                      ),
                      _buildInfoRow(
                        'Durasi',
                        '${overtime.totalHours} jam',
                        Icons.timer_outlined,
                      ),
                      _buildInfoRow(
                        'Tipe Lembur',
                        _getOvertimeTypeLabel(overtime.overtimeType),
                        Icons.category_outlined,
                      ),
                    ],
                  ),

                  // Employee Info
                  _buildInfoCard(
                    'Informasi Karyawan',
                    Icons.person_outline,
                    const Color(0xFF3B82F6),
                    [
                      _buildInfoRow(
                        'Nama',
                        overtime.user?.name ?? '-',
                        Icons.badge_outlined,
                      ),
                      _buildInfoRow(
                        'Outlet',
                        overtime.outlet?.outletName ?? '-',
                        Icons.store_outlined,
                      ),
                    ],
                  ),

                  // Calculation
                  _buildInfoCard(
                    'Perhitungan',
                    Icons.calculate_outlined,
                    const Color(0xFF10B981),
                    [
                      _buildInfoRow(
                        'Tarif/Jam',
                        'Rp ${NumberFormat('#,###').format(overtime.hourlyRate)}',
                        Icons.attach_money_outlined,
                      ),
                      _buildInfoRow(
                        'Multiplier',
                        '${overtime.multiplier}x',
                        Icons.close_outlined,
                      ),
                      const Divider(height: 24),
                      _buildTotalRow(overtime.formattedAmount),
                    ],
                  ),

                  // Notes
                  if (overtime.notes != null && overtime.notes!.isNotEmpty)
                    _buildInfoCard(
                      'Catatan',
                      Icons.notes_outlined,
                      const Color(0xFFF59E0B),
                      [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber[200]!),
                          ),
                          child: Text(
                            overtime.notes!,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),

                  // Rejection Reason
                  if (overtime.status == 'rejected' &&
                      overtime.rejectionReason != null)
                    _buildInfoCard(
                      'Alasan Penolakan',
                      Icons.warning_outlined,
                      Colors.red,
                      [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Text(
                            overtime.rejectionReason!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.red[700],
                            ),
                          ),
                        ),
                      ],
                    ),

                  // Approver Info
                  if (overtime.approver != null)
                    _buildInfoCard(
                      overtime.status == 'approved'
                          ? 'Disetujui Oleh'
                          : 'Ditolak Oleh',
                      Icons.person_pin_outlined,
                      Colors.purple,
                      [
                        _buildInfoRow(
                          'Nama',
                          overtime.approver!.name,
                          Icons.account_circle_outlined,
                        ),
                        if (overtime.approvedAt != null)
                          _buildInfoRow(
                            'Waktu',
                            DateFormat(
                              'dd MMM yyyy HH:mm',
                            ).format(overtime.approvedAt!),
                            Icons.schedule_outlined,
                          ),
                      ],
                    ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(overtime),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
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
            'Memuat detail lembur...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.red[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
          ),
          const SizedBox(height: 24),
          Text(
            'Data Tidak Ditemukan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Detail lembur tidak dapat dimuat',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(Overtime overtime) {
    final statusColor = _getStatusColor(overtime.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3), width: 2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _getStatusIcon(overtime.status),
              color: statusColor,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overtime.statusLabel,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                if (overtime.approvedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'pada ${DateFormat('dd MMM yyyy HH:mm').format(overtime.approvedAt!)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String amount) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: primaryCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, size: 20, color: primaryCyan),
              const SizedBox(width: 8),
              const Text(
                'Total Lembur',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primaryCyan,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Overtime overtime) {
    if (_isGlobalUser) {
      // Owner/Finance in read-only mode
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF3B82F6).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.3)),
        ),
        child: Row(
          children: const [
            Icon(Icons.info_outline, color: Color(0xFF3B82F6), size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Mode Monitoring: Read-only view. Gunakan Override jika diperlukan.',
                style: TextStyle(
                  color: Color(0xFF3B82F6),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (overtime.status != 'pending') {
      return const SizedBox.shrink();
    }

    return FutureBuilder<int?>(
      future: _getCurrentUserId(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();

        final currentUserId = snapshot.data;
        final isCreator = currentUserId == overtime.userId;

        if (isCreator) {
          // Creator can only delete
          return SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _handleDelete(overtime),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.delete_rounded, size: 20),
              label: const Text(
                'Hapus Request',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          );
        } else {
          // Approver can approve/reject
          return Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRejectDialog(overtime),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 20),
                  label: const Text(
                    'Tolak',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleApprove(overtime),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: const Text(
                    'Setujui',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'approved':
        return const Color(0xFF10B981);
      case 'rejected':
        return Colors.red;
      case 'paid':
        return const Color(0xFF3B82F6);
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule_rounded;
      case 'approved':
        return Icons.check_circle_rounded;
      case 'rejected':
        return Icons.cancel_rounded;
      case 'paid':
        return Icons.payments_rounded;
      default:
        return Icons.info_outlined;
    }
  }

  String _getOvertimeTypeLabel(String type) {
    switch (type) {
      case 'weekday':
        return 'Hari Kerja';
      case 'weekend':
        return 'Weekend';
      case 'holiday':
        return 'Hari Libur';
      default:
        return type;
    }
  }

  Future<int?> _getCurrentUserId() async {
    final storage = SecureStorage();
    final userIdStr = await storage.read(key: 'user_id');
    return userIdStr != null ? int.tryParse(userIdStr) : null;
  }
}
