// import 'package:flutter/material.dart';
// import 'package:pos/controller/payroll_controller.dart';
// import 'package:pos/pages/common_widgets/payroll/payroll_detail_page.dart';
// import 'package:pos/services/services.dart';
// import 'package:provider/provider.dart';
// import 'package:intl/intl.dart';

// class GeneratePayrollPage extends StatefulWidget {
//   const GeneratePayrollPage({super.key});

//   @override
//   State<GeneratePayrollPage> createState() => _GeneratePayrollPageState();
// }

// class _GeneratePayrollPageState extends State<GeneratePayrollPage> {
//   final MainServices _mainServices = MainServices();
//   final _formKey = GlobalKey<FormState>();

//   int? _selectedUserId;
//   DateTime? _periodStart;
//   DateTime? _periodEnd;
//   bool _isGenerating = false;
//   bool _isLoading = true;

//   bool _canGenerate = false;
//   String? _validationMessage;

//   @override
//   void initState() {
//     super.initState();
//     _initializeData();
//   }

//   Future<void> _initializeData() async {
//     setState(() => _isLoading = true);
//     await _initializeDefaultDates();
//     await _checkGenerateEligibility();
//     setState(() => _isLoading = false);
//   }

//   Future<void> _initializeDefaultDates() async {
//     try {
//       final now = DateTime.now();
//       final user = await _mainServices.getUser();

//       if (user == null) {
//         throw Exception('User data not found');
//       }

//       final int paymentDay = user.paymentDay.clamp(
//         1,
//         28,
//       ); // AMAN UNTUK SEMUA BULAN

//       DateTime periodEnd;
//       DateTime periodStart;

//       final thisMonthPayment = DateTime(now.year, now.month, paymentDay);

//       if (now.isBefore(thisMonthPayment)) {
//         // Pakai bulan lalu
//         final prevMonthDate = DateTime(now.year, now.month - 1, paymentDay);

//         periodEnd = DateTime(
//           prevMonthDate.year,
//           prevMonthDate.month,
//           paymentDay,
//         ).subtract(const Duration(days: 1));

//         periodStart = DateTime(
//           prevMonthDate.year,
//           prevMonthDate.month - 1,
//           paymentDay,
//         );
//       } else {
//         // Pakai bulan ini
//         periodEnd = DateTime(
//           now.year,
//           now.month,
//           paymentDay,
//         ).subtract(const Duration(days: 1));

//         periodStart = DateTime(periodEnd.year, periodEnd.month - 1, paymentDay);
//       }

//       _periodStart = DateTime(
//         periodStart.year,
//         periodStart.month,
//         periodStart.day,
//       );
//       _periodEnd = DateTime(periodEnd.year, periodEnd.month, periodEnd.day);
//     } catch (e) {
//       final now = DateTime.now();

//       _periodEnd = DateTime(
//         now.year,
//         now.month,
//         1,
//       ).subtract(const Duration(days: 1));
//       _periodStart = DateTime(_periodEnd!.year, _periodEnd!.month, 1);

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error loading dates: $e'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _checkGenerateEligibility() async {
//     if (_periodEnd == null) return;

//     final now = DateTime.now();
//     final minDate = DateTime(
//       _periodEnd!.year,
//       _periodEnd!.month,
//       _periodEnd!.day,
//     ).add(const Duration(days: 1));

//     setState(() {
//       _canGenerate = now.isAfter(minDate) || now.isAtSameMomentAs(minDate);

//       if (!_canGenerate) {
//         final daysLeft = minDate.difference(now).inDays + 1;
//         _validationMessage =
//             'Payroll dapat digenerate mulai ${DateFormat('dd MMM yyyy', 'id_ID').format(minDate)} ($daysLeft hari lagi)';
//       } else {
//         _validationMessage = null;
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         title: const Text(
//           'Generate Payroll',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: Colors.blue[700],
//         foregroundColor: Colors.white,
//         elevation: 0,
//         centerTitle: true,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body:
//           _isLoading
//               ? Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(color: Colors.blue[700]),
//                     const SizedBox(height: 16),
//                     Text(
//                       'Memuat data...',
//                       style: TextStyle(color: Colors.grey[600]),
//                     ),
//                   ],
//                 ),
//               )
//               : Form(
//                 key: _formKey,
//                 child: ListView(
//                   padding: const EdgeInsets.all(16),
//                   children: [
//                     _buildInfoCard(),
//                     const SizedBox(height: 16),

//                     // VALIDATION WARNING (jika belum waktunya)
//                     if (!_canGenerate && _validationMessage != null) ...[
//                       _buildValidationWarning(),
//                       const SizedBox(height: 16),
//                     ],

//                     _buildEmployeeSelector(),
//                     const SizedBox(height: 16),
//                     _buildPeriodSelector(),
//                     const SizedBox(height: 24),
//                     _buildSummaryCard(),
//                     const SizedBox(height: 24),
//                     _buildGenerateButton(),
//                   ],
//                 ),
//               ),
//     );
//   }

//   Widget _buildValidationWarning() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.orange[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.orange[200]!),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: Colors.orange[100],
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(
//               Icons.schedule_rounded,
//               color: Colors.orange[700],
//               size: 24,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Belum Waktunya Generate',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.orange[900],
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   _validationMessage!,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.orange[800],
//                     height: 1.4,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoCard() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.blue[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.blue[200]!),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(Icons.info_outline_rounded, color: Colors.blue[700]),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Payroll akan digenerate otomatis berdasarkan data kehadiran, lembur, dan komponen gaji karyawan.',
//               style: TextStyle(
//                 fontSize: 13,
//                 color: Colors.blue[900],
//                 height: 1.4,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmployeeSelector() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Pilih Karyawan',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             FutureBuilder(
//               future: _mainServices.getUser(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(
//                     child: Padding(
//                       padding: EdgeInsets.all(16),
//                       child: CircularProgressIndicator(),
//                     ),
//                   );
//                 }

//                 if (snapshot.hasError || !snapshot.hasData) {
//                   return Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.red[50],
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(Icons.error_outline, color: Colors.red[700]),
//                         const SizedBox(width: 12),
//                         const Expanded(child: Text('Error loading user data')),
//                       ],
//                     ),
//                   );
//                 }

//                 final user = snapshot.data!;
//                 _selectedUserId = user.id;

//                 return Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[100],
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.grey[300]!),
//                   ),
//                   child: Row(
//                     children: [
//                       CircleAvatar(
//                         radius: 24,
//                         backgroundColor: Colors.blue[700],
//                         child: Text(
//                           user.name.isNotEmpty
//                               ? user.name[0].toUpperCase()
//                               : '?',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               user.name,
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             const SizedBox(height: 4),
//                             Text(
//                               user.email ?? user.noHp ?? "-",
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Icon(
//                         Icons.check_circle_rounded,
//                         color: Colors.green[700],
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPeriodSelector() {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Periode Gaji',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: _buildDateField(
//                     label: 'Tanggal Mulai',
//                     value: _periodStart,
//                     onTap: () => _selectDate(context, true),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: _buildDateField(
//                     label: 'Tanggal Selesai',
//                     value: _periodEnd,
//                     onTap: () => _selectDate(context, false),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             if (_periodStart != null && _periodEnd != null)
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.blue[50],
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.blue[200]!),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(
//                       Icons.calendar_today_rounded,
//                       size: 16,
//                       color: Colors.blue[700],
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'Total: ${_periodEnd!.difference(_periodStart!).inDays + 1} hari',
//                       style: TextStyle(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.blue[900],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDateField({
//     required String label,
//     required DateTime? value,
//     required VoidCallback onTap,
//   }) {
//     final dateFormat = DateFormat('dd MMM yyyy', 'id_ID');

//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(8),
//       child: Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.grey[300]!),
//           borderRadius: BorderRadius.circular(8),
//           color: Colors.white,
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.grey[600],
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               children: [
//                 Icon(
//                   Icons.calendar_today_rounded,
//                   size: 16,
//                   color: Colors.grey[700],
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Text(
//                     value != null ? dateFormat.format(value) : 'Pilih tanggal',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: value != null ? Colors.black87 : Colors.grey[400],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryCard() {
//     if (_periodStart == null || _periodEnd == null) {
//       return const SizedBox();
//     }

//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: Colors.green[50],
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.checklist_rounded, color: Colors.green[700]),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'Yang Akan Dihitung',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             _buildSummaryItem(
//               Icons.calendar_today_rounded,
//               'Data kehadiran periode ini',
//             ),
//             _buildSummaryItem(
//               Icons.timer_rounded,
//               'Jam lembur yang sudah approved',
//             ),
//             _buildSummaryItem(
//               Icons.attach_money_rounded,
//               'Tunjangan tetap aktif',
//             ),
//             _buildSummaryItem(
//               Icons.trending_up_rounded,
//               'Bonus berdasarkan KPI',
//             ),
//             _buildSummaryItem(
//               Icons.remove_circle_outline_rounded,
//               'Potongan (BPJS, pajak, dll)',
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryItem(IconData icon, String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         children: [
//           Icon(icon, size: 16, color: Colors.green[700]),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               text,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: Colors.green[900],
//                 height: 1.3,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGenerateButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: _isGenerating || !_canGenerate ? null : _generatePayroll,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: _canGenerate ? Colors.blue[700] : Colors.grey[400],
//           foregroundColor: Colors.white,
//           disabledBackgroundColor: Colors.grey[300],
//           disabledForegroundColor: Colors.grey[600],
//           elevation: _canGenerate ? 2 : 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//         child:
//             _isGenerating
//                 ? const SizedBox(
//                   height: 20,
//                   width: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                   ),
//                 )
//                 : Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       _canGenerate
//                           ? Icons.play_arrow_rounded
//                           : Icons.lock_rounded,
//                       size: 20,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       _canGenerate
//                           ? 'Generate Payroll'
//                           : 'Belum Waktunya Generate',
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//       ),
//     );
//   }

//   Future<void> _selectDate(BuildContext context, bool isStartDate) async {
//     final initialDate =
//         isStartDate
//             ? (_periodStart ?? DateTime.now())
//             : (_periodEnd ?? DateTime.now());

//     final picked = await showDatePicker(
//       context: context,
//       initialDate: initialDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now(),
//       locale: const Locale('id', 'ID'),
//       builder: (context, child) {
//         return Theme(
//           data: Theme.of(context).copyWith(
//             colorScheme: ColorScheme.light(
//               primary: Colors.blue[700]!,
//               onPrimary: Colors.white,
//               surface: Colors.white,
//             ),
//           ),
//           child: child!,
//         );
//       },
//     );

//     if (picked != null) {
//       setState(() {
//         if (isStartDate) {
//           _periodStart = picked;
//           // Auto adjust end date if needed
//           if (_periodEnd != null && picked.isAfter(_periodEnd!)) {
//             _periodEnd = picked;
//           }
//         } else {
//           _periodEnd = picked;
//           // Auto adjust start date if needed
//           if (_periodStart != null && picked.isBefore(_periodStart!)) {
//             _periodStart = picked;
//           }
//         }
//       });

//       // Re-check eligibility setelah tanggal diubah
//       await _checkGenerateEligibility();
//     }
//   }

//   Future<void> _generatePayroll() async {
//     if (!_formKey.currentState!.validate()) return;

//     if (_selectedUserId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               Icon(Icons.error_outline, color: Colors.white),
//               SizedBox(width: 12),
//               Expanded(child: Text('Pilih karyawan terlebih dahulu')),
//             ],
//           ),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       );
//       return;
//     }

//     if (_periodStart == null || _periodEnd == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               Icon(Icons.error_outline, color: Colors.white),
//               SizedBox(width: 12),
//               Expanded(child: Text('Pilih periode gaji')),
//             ],
//           ),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       );
//       return;
//     }

//     // Validasi periode tidak boleh lebih dari 31 hari
//     final daysDiff = _periodEnd!.difference(_periodStart!).inDays + 1;
//     if (daysDiff > 31) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               Icon(Icons.error_outline, color: Colors.white),
//               SizedBox(width: 12),
//               Expanded(child: Text('Periode maksimal 31 hari')),
//             ],
//           ),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//         ),
//       );
//       return;
//     }

//     setState(() => _isGenerating = true);

//     try {
//       final controller = Provider.of<PayrollController>(context, listen: false);
//       final success = await controller.generatePayroll(
//         userId: _selectedUserId!,
//         periodStart: _periodStart!,
//         periodEnd: _periodEnd!,
//       );

//       if (!mounted) return;

//       if (success) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: const [
//                 Icon(Icons.check_circle, color: Colors.white),
//                 SizedBox(width: 12),
//                 Expanded(child: Text('Payroll berhasil digenerate!')),
//               ],
//             ),
//             backgroundColor: Colors.green,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//         );

//         // Navigate to detail
//         final payroll = controller.selectedPayroll;
//         if (payroll != null) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => PayrollDetailPage(payrollId: payroll.id),
//             ),
//           );
//         } else {
//           Navigator.pop(context);
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 const Icon(Icons.error_outline, color: Colors.white),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Text(controller.error ?? 'Gagal generate payroll'),
//                 ),
//               ],
//             ),
//             backgroundColor: Colors.red,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             duration: const Duration(seconds: 4),
//           ),
//         );
//       }
//     } catch (e) {
//       if (!mounted) return;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               const Icon(Icons.error_outline, color: Colors.white),
//               const SizedBox(width: 12),
//               Expanded(child: Text('Error: $e')),
//             ],
//           ),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(10),
//           ),
//           duration: const Duration(seconds: 4),
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isGenerating = false);
//       }
//     }
//   }
// }
