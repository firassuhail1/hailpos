import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/pages/common_widgets/cashier_session_report/cashier_session_report_per_user.dart';
import 'package:pos/pages/common_widgets/open_nota/open_nota_list_page.dart';
import 'package:pos/pages/common_widgets/orders/orders_page.dart';
import 'package:pos/pages/common_widgets/receivables/receivable_page.dart';

class DrawerWidget extends StatefulWidget {
  final PosController controller;
  final bool isShiftOn;
  final Future<void> Function(String?) attemptEndingCashier;
  // Update signature untuk attemptCashIn - gunakan optional positional
  final Future<void> Function(String?, String?, [File?]) attemptCashIn;

  // Update signature untuk attemptCashOut - gunakan optional positional
  final Future<void> Function(String?, String?, [File?, String?])
  attemptCashOut;

  const DrawerWidget({
    super.key,
    required this.controller,
    required this.isShiftOn,
    required this.attemptEndingCashier,
    required this.attemptCashIn,
    required this.attemptCashOut,
  });

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          const SizedBox(height: 36),
          Container(
            margin: const EdgeInsets.only(
              left: 16,
              top: 16,
              bottom: 16,
              right: 20,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.cyan),
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Status Shift',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 4),
                Wrap(
                  children: [
                    Text(
                      widget.isShiftOn ? 'Buka' : 'Tutup',
                      style: TextStyle(
                        color: Colors.cyan[400],
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Menu Kasir',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.equalizer_outlined, color: Colors.cyan),
            title: const Text(
              'Orders',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => OrdersPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.equalizer_outlined, color: Colors.cyan),
            title: const Text(
              'Open Nota',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => OpenNotaListPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.equalizer_outlined, color: Colors.cyan),
            title: const Text(
              'Piutang',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            onTap: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => ReceivablesPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.equalizer_outlined, color: Colors.cyan),
            title: const Text(
              'Info Shift',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => CashierSessionReportPerUser(
                        attemptCashIn: widget.attemptCashIn,
                        attemptCashOut: widget.attemptCashOut,
                      ),
                ),
              );
            },
          ),
          // ListTile(
          //   leading: const Icon(Icons.equalizer_outlined, color: Colors.cyan),
          //   title: const Text(
          //     'Uang Masuk',
          //     style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
          //   ),
          //   onTap: () {
          //     Navigator.pop(context);
          //     _showCashMovementDialog(context, 'in');
          //   },
          // ),
          // ListTile(
          //   leading: const Icon(Icons.equalizer_outlined, color: Colors.cyan),
          //   title: const Text(
          //     'Uang Keluar',
          //     style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
          //   ),
          //   onTap: () {
          //     Navigator.pop(context);
          //     _showCashMovementDialog(context, 'out');
          //   },
          // ),
          ListTile(
            leading: const Icon(Icons.timer_off_rounded, color: Colors.cyan),
            title: const Text(
              'Tutup Shift',
              style: TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            onTap: () {
              Navigator.pop(context);
              _showCloseCashierDialog(context);
            },
          ),
        ],
      ),
    );
  }

  void _showCloseCashierDialog(BuildContext context) {
    TextEditingController endingCashController = TextEditingController();

    final primaryColor = const Color(0xFF06B6D4);
    final lightCyan = const Color(0xFFE0F2FE);
    final darkCyan = const Color(0xFF0891B2);

    showDialog(
      context: context,
      barrierDismissible: true, // ✅ FIXED: Allow dismissing
      builder: (BuildContext dialogContext) {
        bool isProcessing = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return PopScope(
              canPop:
                  !isProcessing, // ✅ FIXED: Only prevent pop when processing
              child: Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 0,
                backgroundColor: Colors.transparent,
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: lightCyan,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(20),
                                topRight: Radius.circular(20),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryColor.withOpacity(0.2),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.lock_clock_rounded,
                                    color: primaryColor,
                                    size: 28,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tutup Shift',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: darkCyan,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Masukkan uang tutup kasir',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Content - Scrollable
                          Flexible(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Info Box
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.amber[50],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.amber[200]!,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline_rounded,
                                          color: Colors.amber[700],
                                          size: 20,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            'Hitung uang fisik di kasir dan masukkan jumlahnya',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: Colors.amber[900],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 20),

                                  // Amount Field
                                  Text(
                                    'Uang Tutup Kasir',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: endingCashController,
                                    keyboardType:
                                        TextInputType.numberWithOptions(
                                          signed: true,
                                          decimal: false,
                                        ),
                                    autofocus: true,
                                    enabled: !isProcessing,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onChanged: (value) {
                                      // Format otomatis saat user mengetik
                                      String cleaned = value.replaceAll(
                                        RegExp(r'[^0-9-]'),
                                        '',
                                      );

                                      // Pastikan minus hanya di awal
                                      if (cleaned.contains('-')) {
                                        cleaned = cleaned.replaceAll('-', '');
                                        if (value.startsWith('-')) {
                                          cleaned = '-$cleaned';
                                        }
                                      }

                                      // Format dengan pemisah ribuan
                                      if (cleaned.isNotEmpty &&
                                          cleaned != '-') {
                                        bool isNegative = cleaned.startsWith(
                                          '-',
                                        );
                                        String numbers = cleaned.replaceAll(
                                          '-',
                                          '',
                                        );

                                        if (numbers.isNotEmpty) {
                                          // Tambahkan pemisah ribuan
                                          final formatter = NumberFormat(
                                            '#,##0',
                                            'id_ID',
                                          );
                                          String formatted = formatter.format(
                                            int.parse(numbers),
                                          );
                                          formatted = formatted.replaceAll(
                                            ',',
                                            '.',
                                          );

                                          endingCashController
                                              .value = TextEditingValue(
                                            text:
                                                isNegative
                                                    ? '-$formatted'
                                                    : formatted,
                                            selection: TextSelection.collapsed(
                                              offset:
                                                  (isNegative
                                                          ? '-$formatted'
                                                          : formatted)
                                                      .length,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    decoration: InputDecoration(
                                      prefixText: 'Rp ',
                                      prefixStyle: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700],
                                      ),
                                      hintText: '0',
                                      helperText:
                                          'Gunakan minus (-) untuk nilai negatif',
                                      helperStyle: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                      ),
                                      filled: true,
                                      fillColor: lightCyan.withOpacity(0.3),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: Colors.grey[200]!,
                                          width: 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: primaryColor,
                                          width: 2,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 16,
                                          ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // Warning
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red[50],
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.red[200]!,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.warning_amber_rounded,
                                          color: Colors.red[700],
                                          size: 18,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            'Shift akan ditutup setelah konfirmasi',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.red[900],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Actions
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    onPressed:
                                        isProcessing
                                            ? null
                                            : () {
                                              Navigator.of(dialogContext).pop();
                                            },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        side: BorderSide(
                                          color: Colors.grey[300]!,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      'Batal',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed:
                                        isProcessing
                                            ? null
                                            : () async {
                                              String cleanedAmount =
                                                  endingCashController.text
                                                      .replaceAll('.', '');

                                              if (cleanedAmount.isEmpty) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Harap masukkan nominal uang tutup kasir',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                  ),
                                                );
                                                return;
                                              }

                                              // ✅ FIXED: Set processing state
                                              setDialogState(() {
                                                isProcessing = true;
                                              });

                                              try {
                                                await widget
                                                    .attemptEndingCashier(
                                                      cleanedAmount,
                                                    );

                                                // ✅ FIXED: Close dialog after success
                                                if (dialogContext.mounted) {
                                                  Navigator.of(
                                                    dialogContext,
                                                  ).pop();
                                                }

                                                // tutup drawer
                                                Navigator.of(context);
                                              } catch (e) {
                                                setDialogState(() {
                                                  isProcessing = false;
                                                });

                                                if (context.mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Terjadi kesalahan: $e',
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryColor,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      shadowColor: primaryColor.withOpacity(
                                        0.4,
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.lock_rounded, size: 18),
                                        SizedBox(width: 8),
                                        Text(
                                          'Tutup Shift',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
