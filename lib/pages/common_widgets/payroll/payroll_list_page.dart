// import 'package:flutter/material.dart';
// import 'package:pos/controller/payroll_controller.dart';
// import 'package:pos/pages/common_widgets/payroll/generate_payroll_page.dart';
// import 'package:pos/pages/common_widgets/payroll/payroll_detail_page.dart';
// import 'package:pos/services/services.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';
// import 'package:pos/models/payroll.dart';

// class PayrollListPage extends StatefulWidget {
//   const PayrollListPage({super.key});

//   @override
//   State<PayrollListPage> createState() => _PayrollListPageState();
// }

// class _PayrollListPageState extends State<PayrollListPage> {
//   final MainServices _mainServices = MainServices();
//   String _selectedStatus = 'all';

//   @override
//   void initState() {
//     super.initState();
//     _loadPayrolls();
//   }

//   Future<void> _loadPayrolls() async {
//     final user = await _mainServices.getUser();
//     final outlet = await _mainServices.getOutlet();

//     if (user != null) {
//       final controller = Provider.of<PayrollController>(context, listen: false);

//       // ========== ROLE-BASED FILTER ==========

//       if (user.role == 'cashier' ||
//           user.role == "kasir" ||
//           user.role == 'employee') {
//         // Karyawan: cuma lihat payroll sendiri
//         await controller.loadPayrolls(
//           userId: user.id,
//           status: _selectedStatus == 'all' ? null : _selectedStatus,
//         );
//       } else if (user.role == 'manager' || user.role == 'supervisor') {
//         // Manager: lihat semua payroll di outlet nya (termasuk payroll sendiri)
//         await controller.loadPayrolls(
//           outletId: outlet?.id,
//           status: _selectedStatus == 'all' ? null : _selectedStatus,
//         );
//       } else if (user.role == 'finance' || user.role == 'owner') {
//         // Finance/Owner: lihat semua payroll (semua outlet)
//         await controller.loadPayrolls(
//           status: _selectedStatus == 'all' ? null : _selectedStatus,
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Payroll'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.filter_list),
//             onPressed: _showFilterDialog,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           _buildStatusTabs(),
//           Expanded(
//             child: Consumer<PayrollController>(
//               builder: (context, controller, child) {
//                 if (controller.isLoading) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 if (controller.error != null) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(
//                           Icons.error_outline,
//                           size: 48,
//                           color: Colors.red,
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           controller.error!,
//                           textAlign: TextAlign.center,
//                           style: const TextStyle(color: Colors.red),
//                         ),
//                         const SizedBox(height: 16),
//                         ElevatedButton(
//                           onPressed: _loadPayrolls,
//                           child: const Text('Retry'),
//                         ),
//                       ],
//                     ),
//                   );
//                 }

//                 if (controller.payrolls.isEmpty) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
//                         const SizedBox(height: 16),
//                         Text(
//                           'Belum ada payroll',
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }

//                 return RefreshIndicator(
//                   onRefresh: _loadPayrolls,
//                   child: ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: controller.payrolls.length,
//                     itemBuilder: (context, index) {
//                       final payroll = controller.payrolls[index];
//                       return _buildPayrollCard(payroll);
//                     },
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => const GeneratePayrollPage(),
//             ),
//           ).then((_) => _loadPayrolls());
//         },
//         icon: const Icon(Icons.add),
//         label: const Text('Generate Payroll'),
//       ),
//     );
//   }

//   Widget _buildStatusTabs() {
//     return Container(
//       color: Colors.white,
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         child: Row(
//           children: [
//             _buildStatusChip('all', 'Semua'),
//             _buildStatusChip('draft', 'Draft'),
//             _buildStatusChip('calculated', 'Calculated'),
//             _buildStatusChip('approved', 'Approved'),
//             _buildStatusChip('paid', 'Paid'),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusChip(String value, String label) {
//     final isSelected = _selectedStatus == value;
//     return Padding(
//       padding: const EdgeInsets.only(right: 8),
//       child: FilterChip(
//         selected: isSelected,
//         label: Text(label),
//         onSelected: (selected) {
//           setState(() {
//             _selectedStatus = value;
//           });
//           _loadPayrolls();
//         },
//         backgroundColor: Colors.grey[200],
//         selectedColor: Colors.blue[100],
//         checkmarkColor: Colors.blue,
//       ),
//     );
//   }

//   Widget _buildPayrollCard(Payroll payroll) {
//     final currencyFormat = NumberFormat.currency(
//       locale: 'id_ID',
//       symbol: 'Rp ',
//       decimalDigits: 0,
//     );
//     final dateFormat = DateFormat('dd MMM yyyy');

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: InkWell(
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => PayrollDetailPage(payrollId: payroll.id),
//             ),
//           ).then((_) => _loadPayrolls());
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           payroll.user?.name ?? 'Unknown',
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           payroll.payrollNumber,
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   _buildStatusBadge(payroll.status),
//                 ],
//               ),
//               const Divider(height: 24),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Periode',
//                         style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         '${dateFormat.format(payroll.periodStart)} - ${dateFormat.format(payroll.periodEnd)}',
//                         style: const TextStyle(
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         'Gaji Bersih',
//                         style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         currencyFormat.format(payroll.netSalary),
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.green,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               if (payroll.totalWorkingDays != null) ...[
//                 const SizedBox(height: 12),
//                 Row(
//                   children: [
//                     _buildInfoChip(
//                       Icons.calendar_today,
//                       '${payroll.totalPresentDays}/${payroll.totalWorkingDays} hari',
//                       Colors.blue,
//                     ),
//                     const SizedBox(width: 8),
//                     if (payroll.totalLateDays != null &&
//                         payroll.totalLateDays! > 0)
//                       _buildInfoChip(
//                         Icons.schedule,
//                         '${payroll.totalLateDays} telat',
//                         Colors.orange,
//                       ),
//                     const SizedBox(width: 8),
//                     if (payroll.totalOvertimeHours != null &&
//                         payroll.totalOvertimeHours! > 0)
//                       _buildInfoChip(
//                         Icons.timer,
//                         '${payroll.totalOvertimeHours} jam lembur',
//                         Colors.purple,
//                       ),
//                   ],
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusBadge(String status) {
//     Color color;
//     switch (status) {
//       case 'draft':
//         color = Colors.grey;
//         break;
//       case 'calculated':
//         color = Colors.blue;
//         break;
//       case 'approved':
//         color = Colors.orange;
//         break;
//       case 'paid':
//         color = Colors.green;
//         break;
//       case 'cancelled':
//         color = Colors.red;
//         break;
//       default:
//         color = Colors.grey;
//     }

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color),
//       ),
//       child: Text(
//         status.toUpperCase(),
//         style: TextStyle(
//           color: color,
//           fontSize: 11,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoChip(IconData icon, String label, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11,
//               color: color,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showFilterDialog() {
//     // TODO: Implement filter dialog
//     showDialog(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             title: const Text('Filter Payroll'),
//             content: const Text('Filter options coming soon...'),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text('Close'),
//               ),
//             ],
//           ),
//     );
//   }
// }
