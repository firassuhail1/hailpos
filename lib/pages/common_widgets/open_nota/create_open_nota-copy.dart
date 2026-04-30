// import 'package:flutter/material.dart';
// import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
// import 'package:intl/intl.dart';
// import 'package:pos/models/CartItems.dart';
// import 'package:pos/services/open_nota_services.dart';
// import 'package:pos/utils/formatter.dart';

// class CreateOpenNotaPage extends StatefulWidget {
//   final List<CartItems> cartItems;
//   final int paymentMethodId;
//   final String paymentMethod;

//   const CreateOpenNotaPage({
//     Key? key,
//     required this.cartItems,
//     required this.paymentMethodId,
//     required this.paymentMethod,
//   }) : super(key: key);

//   @override
//   State<CreateOpenNotaPage> createState() => _CreateOpenNotaPageState();
// }

// class _CreateOpenNotaPageState extends State<CreateOpenNotaPage> {
//   final OpenNotaService openNotaService = OpenNotaService();

//   final _formKey = GlobalKey<FormState>();
//   final _customerNameController = TextEditingController();
//   final _tableNumberController = TextEditingController();
//   final _downPaymentController = TextEditingController();
//   final _notesController = TextEditingController();

//   String _paymentMethod = 'cash';
//   String? _bank;
//   String? _ewalletType;
//   final _refController = TextEditingController();
//   bool _isLoading = false;

//   // Color scheme - konsisten dengan halaman lain
//   static const Color primaryCyan = Color(0xFF00BCD4);

//   double get _total => widget.cartItems.fold(
//     0.0,
//     (total, item) => total + (item.totalHarga ?? 0),
//   );

//   double get _downPayment =>
//       double.tryParse(_downPaymentController.text.replaceAll('.', '')) ?? 0;

//   double get _remaining => _total - _downPayment;

//   Future<void> _createOpenNota() async {
//     if (!_formKey.currentState!.validate()) return;

//     if (_customerNameController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               Icon(Icons.warning, color: Colors.white),
//               SizedBox(width: 12),
//               Expanded(child: Text('Nama customer harus diisi')),
//             ],
//           ),
//           backgroundColor: Colors.orange,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           margin: const EdgeInsets.all(16),
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     try {
//       await openNotaService.createOpenNota(
//         customerName: _customerNameController.text,
//         tableNumber:
//             _tableNumberController.text.isEmpty
//                 ? null
//                 : _tableNumberController.text,
//         items: widget.cartItems,
//         totalAmount: _total,
//         downPayment: _downPayment,
//         paymentMethodId: widget.paymentMethodId,
//         paymentMethod: widget.paymentMethod,
//         paymentMethodPayment: _paymentMethod,
//         bank: _bank,
//         ewalletType: _ewalletType,
//         referenceNumber:
//             _refController.text.isEmpty ? null : _refController.text,
//         notes: _notesController.text.isEmpty ? null : _notesController.text,
//       );

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               Icon(Icons.check_circle, color: Colors.white),
//               SizedBox(width: 12),
//               Expanded(child: Text('Open nota berhasil dibuat')),
//             ],
//           ),
//           backgroundColor: const Color(0xFF10B981),
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           margin: const EdgeInsets.all(16),
//         ),
//       );

//       // Triple pop untuk kembali ke halaman utama
//       Navigator.pop(context, true);
//       Navigator.pop(context, true);
//       Navigator.pop(context, true);
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               const Icon(Icons.error, color: Colors.white),
//               const SizedBox(width: 12),
//               Expanded(child: Text('Gagal membuat open nota: $e')),
//             ],
//           ),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           margin: const EdgeInsets.all(16),
//         ),
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currencyFormat = NumberFormat.currency(
//       locale: 'id_ID',
//       symbol: 'Rp ',
//       decimalDigits: 0,
//     );

//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         title: const Text(
//           'Buat Open Nota',
//           style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
//         ),
//         backgroundColor: primaryCyan,
//         elevation: 4,
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: Stack(
//         children: [
//           Form(
//             key: _formKey,
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 _buildItemsCard(currencyFormat),
//                 const SizedBox(height: 16),
//                 _buildCustomerInfoCard(),
//                 const SizedBox(height: 16),
//                 _buildPaymentInfoCard(currencyFormat),
//                 const SizedBox(height: 16),
//                 _buildNotesCard(),
//                 const SizedBox(height: 16),
//                 _buildSummaryCard(currencyFormat),
//                 const SizedBox(height: 100),
//               ],
//             ),
//           ),
//           if (_isLoading)
//             Container(
//               color: Colors.black26,
//               child: const Center(
//                 child: CircularProgressIndicator(
//                   color: primaryCyan,
//                   strokeWidth: 3,
//                 ),
//               ),
//             ),
//         ],
//       ),
//       bottomNavigationBar: _buildBottomButton(),
//     );
//   }

//   Widget _buildItemsCard(NumberFormat currencyFormat) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFF3B82F6).withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               children: [
//                 const Icon(
//                   Icons.shopping_bag_outlined,
//                   color: Color(0xFF3B82F6),
//                   size: 20,
//                 ),
//                 const SizedBox(width: 12),
//                 Text(
//                   'Items (${widget.cartItems.length})',
//                   style: const TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF3B82F6),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 ...widget.cartItems.map((item) {
//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: 10),
//                     child: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             color: primaryCyan.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           child: Text(
//                             '${item.quantity.toStringAsFixed(0)}x',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 12,
//                               color: primaryCyan,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Text(
//                             item.product.namaProduct,
//                             style: const TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                         Text(
//                           formatter(item.totalHarga ?? 0),
//                           style: const TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }).toList(),
//                 const SizedBox(height: 8),
//                 Divider(height: 1, color: Colors.grey[300]),
//                 const SizedBox(height: 12),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text(
//                       'Total',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     Text(
//                       formatter(_total),
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: primaryCyan,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomerInfoCard() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFF10B981).withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               children: const [
//                 Icon(Icons.person_outline, color: Color(0xFF10B981), size: 20),
//                 SizedBox(width: 12),
//                 Text(
//                   'Informasi Customer',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF10B981),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 TextFormField(
//                   controller: _customerNameController,
//                   decoration: const InputDecoration(
//                     labelText: 'Nama Customer *',
//                     prefixIcon: Icon(Icons.person_outline, color: primaryCyan),
//                     border: OutlineInputBorder(),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Nama customer harus diisi';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _tableNumberController,
//                   decoration: const InputDecoration(
//                     labelText: 'Nomor Meja (Opsional)',
//                     prefixIcon: Icon(
//                       Icons.table_restaurant_outlined,
//                       color: primaryCyan,
//                     ),
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPaymentInfoCard(NumberFormat currencyFormat) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF59E0B).withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               children: const [
//                 Icon(
//                   Icons.payments_outlined,
//                   color: Color(0xFFF59E0B),
//                   size: 20,
//                 ),
//                 SizedBox(width: 12),
//                 Text(
//                   'Informasi Pembayaran',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFFF59E0B),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 TextFormField(
//                   controller: _downPaymentController,
//                   keyboardType: TextInputType.number,
//                   inputFormatters: [
//                     CurrencyInputFormatter(
//                       thousandSeparator: ThousandSeparator.Period,
//                       mantissaLength: 0,
//                     ),
//                   ],
//                   decoration: InputDecoration(
//                     labelText: 'Down Payment (Opsional)',
//                     prefixText: 'Rp ',
//                     prefixIcon: const Icon(
//                       Icons.account_balance_wallet_outlined,
//                       color: primaryCyan,
//                     ),
//                     border: const OutlineInputBorder(),
//                     helperText: 'Maks: ${formatter(_total)}',
//                   ),
//                   onChanged: (value) => setState(() {}),
//                   validator: (value) {
//                     if (value != null && value.isNotEmpty) {
//                       final amount = double.tryParse(value.replaceAll('.', ''));
//                       if (amount == null || amount < 0) {
//                         return 'Jumlah tidak valid';
//                       }
//                       if (amount > _total) {
//                         return 'DP tidak boleh lebih dari total';
//                       }
//                     }
//                     return null;
//                   },
//                 ),
//                 if (_downPayment > 0) ...[
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: _paymentMethod,
//                     decoration: const InputDecoration(
//                       labelText: 'Metode Pembayaran DP',
//                       prefixIcon: Icon(
//                         Icons.payment_rounded,
//                         color: primaryCyan,
//                       ),
//                       border: OutlineInputBorder(),
//                     ),
//                     items: const [
//                       DropdownMenuItem(value: 'cash', child: Text('Cash')),
//                     ],
//                     onChanged:
//                         (value) => setState(() => _paymentMethod = value!),
//                   ),
//                   if (_paymentMethod == 'bank_transfer') ...[
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       decoration: const InputDecoration(
//                         labelText: 'Nama Bank',
//                         prefixIcon: Icon(
//                           Icons.account_balance_outlined,
//                           color: primaryCyan,
//                         ),
//                         border: OutlineInputBorder(),
//                       ),
//                       onChanged: (value) => _bank = value,
//                     ),
//                   ],
//                   if (_paymentMethod == 'e_wallet') ...[
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       decoration: const InputDecoration(
//                         labelText: 'Jenis E-Wallet',
//                         prefixIcon: Icon(
//                           Icons.account_balance_wallet_outlined,
//                           color: primaryCyan,
//                         ),
//                         border: OutlineInputBorder(),
//                       ),
//                       onChanged: (value) => _ewalletType = value,
//                     ),
//                   ],
//                   if (_paymentMethod != 'cash') ...[
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _refController,
//                       decoration: const InputDecoration(
//                         labelText: 'Nomor Referensi',
//                         prefixIcon: Icon(
//                           Icons.receipt_outlined,
//                           color: primaryCyan,
//                         ),
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ],
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildNotesCard() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.purple.withOpacity(0.1),
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               children: const [
//                 Icon(Icons.notes_outlined, color: Colors.purple, size: 20),
//                 SizedBox(width: 12),
//                 Text(
//                   'Catatan',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.purple,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: TextFormField(
//               controller: _notesController,
//               decoration: const InputDecoration(
//                 labelText: 'Catatan (Opsional)',
//                 prefixIcon: Icon(Icons.edit_note_outlined, color: primaryCyan),
//                 border: OutlineInputBorder(),
//                 hintText: 'Tambahkan catatan jika diperlukan...',
//               ),
//               maxLines: 3,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSummaryCard(NumberFormat currencyFormat) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: primaryCyan.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: primaryCyan.withOpacity(0.3), width: 2),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: const [
//               Icon(Icons.calculate_outlined, color: primaryCyan, size: 20),
//               SizedBox(width: 8),
//               Text(
//                 'Ringkasan',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: primaryCyan,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Total Tagihan',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               Text(
//                 formatter(_total),
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//           if (_downPayment > 0) ...[
//             const SizedBox(height: 12),
//             Divider(height: 1, color: Colors.grey[300]),
//             const SizedBox(height: 12),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text('Down Payment', style: TextStyle(fontSize: 14)),
//                 Text(
//                   formatter(_downPayment),
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF10B981),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Sisa Bayar',
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                 ),
//                 Text(
//                   formatter(_remaining),
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.red,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomButton() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: ElevatedButton.icon(
//           onPressed: _isLoading ? null : _createOpenNota,
//           icon: const Icon(Icons.check_circle_rounded, size: 20),
//           label: const Text(
//             'Buat Open Nota',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF10B981),
//             foregroundColor: Colors.white,
//             padding: const EdgeInsets.symmetric(vertical: 16),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _customerNameController.dispose();
//     _tableNumberController.dispose();
//     _downPaymentController.dispose();
//     _notesController.dispose();
//     _refController.dispose();
//     super.dispose();
//   }
// }
