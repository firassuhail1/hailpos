import 'package:flutter/material.dart';
import 'package:pos/controller/overtime_controller.dart';
import 'package:pos/models/Overtime.dart';
import 'package:pos/pages/common_widgets/overtime/overtime_detail_page.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class OvertimeApprovalPage extends StatefulWidget {
  const OvertimeApprovalPage({Key? key}) : super(key: key);

  @override
  State<OvertimeApprovalPage> createState() => _OvertimeApprovalPageState();
}

class _OvertimeApprovalPageState extends State<OvertimeApprovalPage> {
  int? _outletId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final controller = context.read<OvertimeController>();
    await controller.loadPendingApprovals(outletId: _outletId);
  }

  Future<void> _handleQuickApprove(Overtime overtime) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Setujui Lembur'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Karyawan: ${overtime.user?.name ?? '-'}'),
                Text(
                  'Tanggal: ${DateFormat('dd MMM yyyy').format(overtime.overtimeDate)}',
                ),
                Text('Durasi: ${overtime.totalHours} jam'),
                Text('Total: ${overtime.formattedAmount}'),
                const SizedBox(height: 16),
                const Text('Apakah Anda yakin ingin menyetujui?'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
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
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lembur berhasil disetujui'),
              backgroundColor: Colors.green,
            ),
          );
          _loadData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(controller.error ?? 'Gagal menyetujui lembur'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleQuickReject(Overtime overtime) async {
    final reasonController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Tolak Lembur'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Karyawan: ${overtime.user?.name ?? '-'}'),
                Text(
                  'Tanggal: ${DateFormat('dd MMM yyyy').format(overtime.overtimeDate)}',
                ),
                const SizedBox(height: 16),
                const Text('Alasan penolakan:'),
                const SizedBox(height: 8),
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
                child: const Text('Batal'),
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
                      const SnackBar(
                        content: Text('Alasan penolakan harus diisi'),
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
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lembur berhasil ditolak'),
              backgroundColor: Colors.red,
            ),
          );
          _loadData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(controller.error ?? 'Gagal menolak lembur'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }

    reasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        title: const Text('Approval Lembur'),
      ),
      body: Consumer<OvertimeController>(
        builder: (context, controller, _) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${controller.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (controller.pendingApprovals.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Tidak ada lembur yang menunggu approval',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            color: Colors.cyan,
            backgroundColor: Colors.white, // Background spinner
            strokeWidth: 3.0,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: controller.pendingApprovals.length,
              itemBuilder: (context, index) {
                final overtime = controller.pendingApprovals[index];
                return _buildApprovalCard(overtime);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildApprovalCard(Overtime overtime) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.cyan,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Text(
                    overtime.user?.name.substring(0, 1).toUpperCase() ?? '?',
                    style: const TextStyle(
                      color: Colors.cyan,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        overtime.user?.name ?? '-',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        overtime.outlet?.outletName ?? '-',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow(
                  Icons.calendar_today,
                  'Tanggal',
                  DateFormat(
                    'EEEE, dd MMMM yyyy',
                  ).format(overtime.overtimeDate),
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  Icons.access_time,
                  'Waktu',
                  '${overtime.startTime} - ${overtime.endTime}',
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  Icons.timer,
                  'Durasi',
                  '${overtime.totalHours} jam (${overtime.multiplier}x)',
                ),
                const SizedBox(height: 8),
                _buildDetailRow(
                  Icons.payments,
                  'Total',
                  overtime.formattedAmount,
                  isBold: true,
                ),
                if (overtime.notes != null && overtime.notes!.isNotEmpty) ...[
                  const Divider(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.note, size: 20, color: Colors.grey),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          overtime.notes!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Actions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleQuickReject(overtime),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleQuickApprove(overtime),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Setujui'),
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () {
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    OvertimeDetailPage(overtimeId: overtime.id),
                          ),
                        )
                        .then((_) => _loadData());
                  },
                  icon: const Icon(Icons.arrow_forward_ios, size: 18),
                  tooltip: 'Lihat Detail',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.cyan),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.cyan : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
