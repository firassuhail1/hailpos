// import 'package:flutter/material.dart';
// import 'package:pos/controller/payroll_controller.dart';
// import 'package:pos/pages/common_widgets/payroll/payroll_slip_page.dart';
// import 'package:pos/services/services.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';
// import 'package:pos/models/payroll.dart';

// class PayrollDetailPage extends StatefulWidget {
//   final int payrollId;

//   const PayrollDetailPage({super.key, required this.payrollId});

//   @override
//   State<PayrollDetailPage> createState() => _PayrollDetailPageState();
// }

// class _PayrollDetailPageState extends State<PayrollDetailPage> {
//   @override
//   void initState() {
//     super.initState();
//     _loadDetail();
//   }

//   Future<void> _loadDetail() async {
//     final controller = Provider.of<PayrollController>(context, listen: false);
//     await controller.loadPayrollDetail(widget.payrollId);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Detail Payroll'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf),
//             onPressed: _viewSlip,
//           ),
//         ],
//       ),
//       body: Consumer<PayrollController>(
//         builder: (context, controller, child) {
//           if (controller.isLoading) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (controller.error != null) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.error_outline, size: 48, color: Colors.red),
//                   const SizedBox(height: 16),
//                   Text(
//                     controller.error!,
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: _loadDetail,
//                     child: const Text('Retry'),
//                   ),
//                 ],
//               ),
//             );
//           }

//           final payroll = controller.selectedPayroll;
//           if (payroll == null) {
//             return const Center(child: Text('Payroll not found'));
//           }

//           return SingleChildScrollView(
//             child: Column(
//               children: [
//                 _buildHeader(payroll),
//                 _buildAttendanceSummary(payroll),
//                 _buildEarnings(payroll),
//                 _buildDeductions(payroll),
//                 _buildSummary(payroll),
//                 _buildActions(payroll),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildHeader(Payroll payroll) {
//     final dateFormat = DateFormat('dd MMM yyyy');

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Colors.blue[700]!, Colors.blue[500]!],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//       ),
//       child: SafeArea(
//         bottom: false,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               payroll.user?.name ?? 'Unknown',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               payroll.payrollNumber,
//               style: const TextStyle(color: Colors.white70, fontSize: 14),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 const Icon(
//                   Icons.calendar_today,
//                   color: Colors.white70,
//                   size: 16,
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   '${dateFormat.format(payroll.periodStart)} - ${dateFormat.format(payroll.periodEnd)}',
//                   style: const TextStyle(color: Colors.white70),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 const Icon(Icons.payment, color: Colors.white70, size: 16),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Payment Date: ${dateFormat.format(payroll.paymentDate)}',
//                   style: const TextStyle(color: Colors.white70),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAttendanceSummary(Payroll payroll) {
//     if (payroll.totalWorkingDays == null) return const SizedBox();

//     return Card(
//       margin: const EdgeInsets.all(16),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Ringkasan Kehadiran',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildAttendanceItem(
//                     'Hari Kerja',
//                     '${payroll.totalWorkingDays}',
//                     Colors.blue,
//                   ),
//                 ),
//                 Expanded(
//                   child: _buildAttendanceItem(
//                     'Hadir',
//                     '${payroll.totalPresentDays}',
//                     Colors.green,
//                   ),
//                 ),
//                 Expanded(
//                   child: _buildAttendanceItem(
//                     'Telat',
//                     '${payroll.totalLateDays ?? 0}',
//                     Colors.orange,
//                   ),
//                 ),
//                 Expanded(
//                   child: _buildAttendanceItem(
//                     'Alpha',
//                     '${payroll.totalAbsentDays ?? 0}',
//                     Colors.red,
//                   ),
//                 ),
//               ],
//             ),
//             if (payroll.totalOvertimeHours != null &&
//                 payroll.totalOvertimeHours! > 0) ...[
//               const Divider(height: 24),
//               Row(
//                 children: [
//                   const Icon(Icons.timer, color: Colors.purple, size: 20),
//                   const SizedBox(width: 8),
//                   Text(
//                     'Lembur: ${payroll.totalOvertimeHours} jam',
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAttendanceItem(String label, String value, Color color) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//           textAlign: TextAlign.center,
//         ),
//       ],
//     );
//   }

//   Widget _buildEarnings(Payroll payroll) {
//     final earnings =
//         payroll.components?.where((c) => c.type == "isEarning").toList() ?? [];

//     if (earnings.isEmpty) return const SizedBox();

//     final currencyFormat = NumberFormat.currency(
//       locale: 'id_ID',
//       symbol: 'Rp ',
//       decimalDigits: 0,
//     );

//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.add_circle, color: Colors.green[700], size: 20),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'Penghasilan',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const Divider(height: 24),
//             ...earnings.map(
//               (component) => Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             component.componentName,
//                             style: const TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           if (component.description != null) ...[
//                             const SizedBox(height: 4),
//                             Text(
//                               component.description!,
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                           if (component.calculationNote != null) ...[
//                             const SizedBox(height: 2),
//                             Text(
//                               component.calculationNote!,
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 color: Colors.grey[500],
//                                 fontStyle: FontStyle.italic,
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Text(
//                       currencyFormat.format(component.amount),
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDeductions(Payroll payroll) {
//     final deductions =
//         payroll.components?.where((c) => c.type == "isDeduction").toList() ??
//         [];

//     if (deductions.isEmpty) return const SizedBox();

//     final currencyFormat = NumberFormat.currency(
//       locale: 'id_ID',
//       symbol: 'Rp ',
//       decimalDigits: 0,
//     );

//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.remove_circle, color: Colors.red[700], size: 20),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'Potongan',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const Divider(height: 24),
//             ...deductions.map(
//               (component) => Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             component.componentName,
//                             style: const TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                           if (component.description != null) ...[
//                             const SizedBox(height: 4),
//                             Text(
//                               component.description!,
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                           if (component.calculationNote != null) ...[
//                             const SizedBox(height: 2),
//                             Text(
//                               component.calculationNote!,
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 color: Colors.grey[500],
//                                 fontStyle: FontStyle.italic,
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Text(
//                       currencyFormat.format(component.amount),
//                       style: const TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.red,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummary(Payroll payroll) {
//     final currencyFormat = NumberFormat.currency(
//       locale: 'id_ID',
//       symbol: 'Rp ',
//       decimalDigits: 0,
//     );

//     return Card(
//       margin: const EdgeInsets.all(16),
//       color: Colors.blue[50],
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             _buildSummaryRow(
//               'Total Penghasilan',
//               currencyFormat.format(payroll.grossSalary),
//               isSubtotal: true,
//             ),
//             const SizedBox(height: 8),
//             _buildSummaryRow(
//               'Total Potongan',
//               currencyFormat.format(payroll.totalDeductions),
//               isSubtotal: true,
//               isDeduction: true,
//             ),
//             const Divider(height: 24),
//             _buildSummaryRow(
//               'GAJI BERSIH',
//               currencyFormat.format(payroll.netSalary),
//               isTotal: true,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryRow(
//     String label,
//     String value, {
//     bool isSubtotal = false,
//     bool isTotal = false,
//     bool isDeduction = false,
//   }) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: isTotal ? 16 : 14,
//             fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: isTotal ? 20 : 14,
//             fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
//             color:
//                 isTotal
//                     ? Colors.green[700]
//                     : isDeduction
//                     ? Colors.red
//                     : Colors.black,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActions(Payroll payroll) {
//     return FutureBuilder(
//       future: MainServices().getUser(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const SizedBox();

//         final user = snapshot.data!;

//         // ========== CHECK: Apakah ini payroll sendiri? ==========
//         final isOwnPayroll = payroll.userId == user.id;

//         return Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // ========== KARYAWAN BIASA ==========
//               if (user.role == 'cashier' ||
//                   user.role == "kasir" ||
//                   user.role == 'employee') ...[
//                 // Cuma bisa view slip
//                 OutlinedButton.icon(
//                   onPressed: _viewSlip,
//                   icon: const Icon(Icons.picture_as_pdf),
//                   label: const Text('View Slip Gaji'),
//                 ),
//               ],

//               // ========== MANAGER/SUPERVISOR ==========
//               if (user.role == 'manager' || user.role == 'supervisor') ...[
//                 // Approve button (HANYA jika BUKAN payroll sendiri)
//                 if (payroll.status == 'calculated' && !isOwnPayroll) ...[
//                   // Check apakah target user adalah bawahan (bukan manager/owner)
//                   if (_isSubordinate(payroll.user?.role)) ...[
//                     ElevatedButton.icon(
//                       onPressed: () => _approvePayroll(payroll.id),
//                       icon: const Icon(Icons.check_circle),
//                       label: const Text('Approve Payroll'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                   ] else ...[
//                     // Jika target adalah manager/finance, tampilkan info
//                     Card(
//                       color: Colors.orange[50],
//                       child: Padding(
//                         padding: const EdgeInsets.all(12),
//                         child: Row(
//                           children: [
//                             Icon(Icons.info_outline, color: Colors.orange[700]),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Text(
//                                 'Payroll ini perlu di-approve oleh Owner/Finance',
//                                 style: TextStyle(
//                                   fontSize: 13,
//                                   color: Colors.orange[900],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                   ],
//                 ],

//                 // Jika ini payroll sendiri dan status calculated
//                 if (isOwnPayroll && payroll.status == 'calculated') ...[
//                   Card(
//                     color: Colors.blue[50],
//                     child: Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: Row(
//                         children: [
//                           Icon(Icons.schedule, color: Colors.blue[700]),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Menunggu approval dari Owner/Finance',
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.blue[900],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                 ],

//                 // View slip
//                 OutlinedButton.icon(
//                   onPressed: _viewSlip,
//                   icon: const Icon(Icons.picture_as_pdf),
//                   label: const Text('View Slip Gaji'),
//                 ),
//               ],

//               // ========== FINANCE/OWNER ==========
//               if (user.role == 'finance' || user.role == 'owner') ...[
//                 // Approve (jika calculated dan BUKAN payroll sendiri)
//                 if (payroll.status == 'calculated' && !isOwnPayroll) ...[
//                   ElevatedButton.icon(
//                     onPressed: () => _approvePayroll(payroll.id),
//                     icon: const Icon(Icons.check_circle),
//                     label: const Text('Approve Payroll'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                 ],

//                 // Jika ini payroll sendiri dan status calculated
//                 if (isOwnPayroll && payroll.status == 'calculated') ...[
//                   Card(
//                     color: Colors.amber[50],
//                     child: Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: Row(
//                         children: [
//                           Icon(Icons.warning_amber, color: Colors.amber[700]),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Payroll Anda perlu di-approve oleh Finance/Owner lain',
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.amber[900],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                 ],

//                 // Mark as Paid (jika approved)
//                 if (payroll.status == 'approved') ...[
//                   ElevatedButton.icon(
//                     onPressed: () => _markAsPaid(payroll.id),
//                     icon: const Icon(Icons.payments),
//                     label: const Text('Mark as Paid'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.blue,
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                 ],

//                 // View slip
//                 OutlinedButton.icon(
//                   onPressed: _viewSlip,
//                   icon: const Icon(Icons.picture_as_pdf),
//                   label: const Text('View Slip Gaji'),
//                 ),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Future<void> _approvePayroll(int id) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('Approve Payroll'),
//             content: const Text('Apakah Anda yakin ingin approve payroll ini?'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text('Batal'),
//               ),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: const Text('Approve'),
//               ),
//             ],
//           ),
//     );

//     if (confirm != true) return;

//     final controller = Provider.of<PayrollController>(context, listen: false);
//     final success = await controller.approvePayroll(id);

//     if (mounted) {
//       if (success) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Payroll berhasil di-approve'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(controller.error ?? 'Gagal approve payroll'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _markAsPaid(int id) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('Mark as Paid'),
//             content: const Text('Apakah Anda yakin gaji ini sudah dibayarkan?'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text('Batal'),
//               ),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 child: const Text('Ya, Sudah Dibayar'),
//               ),
//             ],
//           ),
//     );

//     if (confirm != true) return;

//     final controller = Provider.of<PayrollController>(context, listen: false);
//     final success = await controller.markAsPaid(id);

//     if (mounted) {
//       if (success) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Payroll berhasil ditandai sebagai paid'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(controller.error ?? 'Gagal mark as paid'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   // Helper function untuk cek apakah target user adalah bawahan
//   bool _isSubordinate(String? role) {
//     if (role == null) return false;
//     return role == 'cashier' || role == 'employee' || role == 'supervisor';
//   }

//   void _viewSlip() {
//     final controller = Provider.of<PayrollController>(context, listen: false);
//     final payroll = controller.selectedPayroll;

//     if (payroll != null) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => PayrollSlipPage(payrollId: payroll.id),
//         ),
//       );
//     }
//   }
// }
