// import 'dart:typed_data';
// import 'package:drift/drift.dart';
// import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
// import 'package:intl/intl.dart';
// import 'package:pos/models/CashierSessionReport.dart';
// import 'package:pos/models/Outlet.dart';
// import 'package:pos/models/ShiftTransactionItem.dart';
// import 'package:pos/services/sales_report_services.dart';
// import 'package:pos/utils/capitalize.dart';
// import 'package:pos/utils/print/escpos_formatter.dart';
// import 'package:pos/utils/print/receipt_layout_config.dart';
// import 'package:pos/database/local_database.dart';
// import 'package:pos/controller/sales_report_controller.dart';
// import 'package:http/http.dart' as http;
// import 'package:image/image.dart' as img;

// final db = localDb;

// final SalesReportService salesReportService = SalesReportService();

// Future<List<int>> generateShiftManagementReceiptBytes(
//   CashierSessionDetail detail,
//   Outlet outlet,
//   int printerWidth,
//   SalesReportController salesController,
//   int cashierSessionId,
//   String? cashierSessionLocalId,
// ) async {
//   final profile = await CapabilityProfile.load();
//   final layout = ReceiptLayoutConfig.fromPrinter(printerWidth);
//   final generator = Generator(
//     printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
//     profile,
//   );
//   final f = EscPosFormatter(layout);

//   List<int> bytes = [];
//   bytes += generator.reset();

//   // ===== LOGO SECTION =====
//   try {
//     final localOutlet =
//         await (db.select(db.outletsLocal)
//           ..where((t) => t.id.equals(outlet.id))).getSingleOrNull();

//     Uint8List? logoBytes = localOutlet?.logoBytes;

//     if (logoBytes == null && localOutlet?.image != null) {
//       try {
//         final response = await http
//             .get(Uri.parse(localOutlet!.image!))
//             .timeout(const Duration(seconds: 3));
//         if (response.statusCode == 200) {
//           logoBytes = response.bodyBytes;
//         }
//       } catch (e) {
//         print('Fallback download logo failed: $e');
//       }
//     }

//     if (logoBytes != null) {
//       final img.Image? decodedImage = img.decodeImage(logoBytes);
//       if (decodedImage != null) {
//         final img.Image noAlpha = removeTransparency(decodedImage);
//         final resizedImage = img.copyResize(
//           noAlpha,
//           width: layout.imageMaxWidth,
//         );
//         bytes += generator.imageRaster(resizedImage, align: PosAlign.center);
//         bytes += generator.emptyLines(1);
//       }
//     }
//   } catch (e) {
//     print('Error printing logo: $e');
//   }

//   // ===== HEADER SECTION =====
//   bytes += generator.text(
//     outlet.outletName.toUpperCase(),
//     styles: layout.header,
//   );

//   if (outlet.streetAddress != null && outlet.streetAddress!.isNotEmpty) {
//     bytes += generator.text(outlet.streetAddress!, styles: layout.centerNormal);
//   }

//   if (outlet.noHp != null && outlet.noHp!.isNotEmpty) {
//     bytes += generator.text('Tel: ${outlet.noHp}', styles: layout.centerNormal);
//   }

//   bytes += generator.text(layout.divider());

//   // ===== SHIFT PRINT TITLE =====
//   bytes += generator.text('SHIFT PRINT', styles: layout.header);

//   bytes += generator.text(layout.divider());

//   // ===== CASHIER INFO =====
//   bytes += generator.text('Name: ${detail.cashier.name}', styles: layout.bold);
//   bytes += generator.text(
//     'Start Date: ${DateFormat('dd MMM yyyy \'at\' HH:mm').format(DateTime.parse(detail.shiftInfo.startTime))}',
//     styles: layout.normal,
//   );

//   if (detail.shiftInfo.endTime != null) {
//     bytes += generator.text(
//       'End Date: ${DateFormat('dd MMM yyyy \'at\' HH:mm').format(DateTime.parse(detail.shiftInfo.endTime!))}',
//       styles: layout.normal,
//     );
//   }

//   // Calculate sold and refunded items from transactions
//   int soldItems = detail.salesSummary.totalTransactions;
//   int refundedItems = 0; // Update if you have refund data

//   bytes += generator.text('Sold Items: $soldItems', styles: layout.normal);
//   bytes += generator.text(
//     'Refunded Items: $refundedItems',
//     styles: layout.normal,
//   );

//   bytes += generator.text(layout.divider());

//   // ===== CASH MANAGEMENT SECTION =====
//   bytes += generator.text('CASH MANAGEMENT', styles: layout.bold);
//   bytes += generator.emptyLines(1);

//   final cashSummary = detail.cashSummary;

//   bytes += generator.text(
//     f.row('Starting Cash Drawer', _formatCurrency(cashSummary.startingCash)),
//     styles: layout.normal,
//   );

//   bytes += generator.text(
//     f.row('Cash Payment', _formatCurrency(detail.salesSummary.cash)),
//     styles: layout.normal,
//   );

//   bytes += generator.emptyLines(1);

//   // ===== EXPENSE SECTION =====
//   final expenses = detail.cashMovements.where((m) => m.type == 'out').toList();
//   final totalExpense = expenses.fold<double>(0, (sum, m) => sum + m.amount);

//   if (totalExpense > 0) {
//     bytes += generator.text(
//       f.row('EXPENSE', "(${_formatCurrency(totalExpense)})"),
//       styles: layout.bold,
//     );

//     for (var movement in expenses) {
//       bytes += generator.text(
//         '  ${movement.description}',
//         styles: layout.normal,
//       );
//       bytes += generator.text(
//         f.row('', _formatCurrency(movement.amount)),
//         styles: layout.normal,
//       );
//     }

//     bytes += generator.emptyLines(1);
//   }

//   // ===== EXPECTED VS ACTUAL CASH =====
//   bytes += generator.text(
//     f.row(
//       'Expected Ending Cash',
//       _formatCurrency(cashSummary.endingCashExpected),
//     ),
//     styles: layout.bold,
//   );

//   bytes += generator.text(
//     f.row('Actual Ending Cash', _formatCurrency(cashSummary.endingCashActual)),
//     styles: layout.bold,
//   );

//   if (cashSummary.cashDifference != 0) {
//     bytes += generator.text(
//       f.row('Cash Difference', _formatCurrency(cashSummary.cashDifference)),
//       styles: const PosStyles(bold: true),
//     );
//   }

//   bytes += generator.text(layout.divider());

//   // ===== ORDER DETAILS SECTION =====
//   bytes += generator.text('ORDER DETAILS', styles: layout.bold);
//   bytes += generator.emptyLines(1);

//   bytes += generator.text('SOLD ITEMS', styles: layout.bold);

//   // ========== OFFLINE-FIRST: Fetch transaction list ==========
//   try {
//     // 📦 Map untuk menggabungkan produk yang sama
//     Map<String, AggregatedItem> aggregatedItems = {};

//     // 🔄 Prioritas 1: CEK LOCAL DULU
//     final bool hasLocalData =
//         cashierSessionLocalId != null && cashierSessionLocalId.isNotEmpty;

//     if (hasLocalData) {
//       // ========== JALUR OFFLINE ==========
//       print("📱 OFFLINE-FIRST: Using local data for shift print");

//       await _aggregateItemsFromLocal(
//         cashierSessionLocalId: cashierSessionLocalId,
//         aggregatedItems: aggregatedItems,
//       );
//     } else {
//       // ========== JALUR ONLINE (Fallback) ==========
//       print("🌐 ONLINE FALLBACK: Using server data for shift print");

//       await _aggregateItemsFromOnline(
//         cashierSessionId: cashierSessionId,
//         aggregatedItems: aggregatedItems,
//       );
//     }

//     // 📄 Print agregasi produk (sorted by name)
//     if (aggregatedItems.isEmpty) {
//       bytes += generator.text(
//         'No transactions found',
//         styles: const PosStyles(align: PosAlign.center),
//       );
//     } else {
//       final sortedItems =
//           aggregatedItems.values.toList()
//             ..sort((a, b) => a.displayName.compareTo(b.displayName));

//       for (var item in sortedItems) {
//         bytes += generator.text(
//           item.displayName.capitalize(),
//           styles: layout.normal,
//         );

//         bytes += generator.text(
//           f.row('  ${item.quantity}x', _formatCurrency(item.totalPrice)),
//           styles: layout.normal,
//         );
//         bytes += generator.emptyLines(1);
//       }
//     }
//   } catch (e) {
//     print('Error loading transaction list: $e');
//     bytes += generator.text(
//       'Error loading transactions',
//       styles: const PosStyles(align: PosAlign.center),
//     );
//   }

//   bytes += generator.text(layout.divider());

//   // ===== PAYMENT METHOD BREAKDOWN =====
//   bytes += generator.text('PAYMENT METHOD BREAKDOWN', styles: layout.bold);
//   bytes += generator.emptyLines(1);

//   final salesSummary = detail.salesSummary;

//   if (salesSummary.cash > 0) {
//     bytes += generator.text(
//       f.row('Cash', _formatCurrency(salesSummary.cash)),
//       styles: layout.normal,
//     );
//   }

//   if (salesSummary.qris > 0) {
//     bytes += generator.text(
//       f.row('QRIS', _formatCurrency(salesSummary.qris)),
//       styles: layout.normal,
//     );
//   }

//   if (salesSummary.transferBank > 0) {
//     bytes += generator.text(
//       f.row('Transfer Bank', _formatCurrency(salesSummary.transferBank)),
//       styles: layout.normal,
//     );
//   }

//   if (salesSummary.eWallet > 0) {
//     bytes += generator.text(
//       f.row('E-Wallet', _formatCurrency(salesSummary.eWallet)),
//       styles: layout.normal,
//     );
//   }

//   if (salesSummary.gerai > 0) {
//     bytes += generator.text(
//       f.row('Gerai', _formatCurrency(salesSummary.gerai)),
//       styles: layout.normal,
//     );
//   }

//   bytes += generator.text(layout.divider());

//   bytes += generator.text(
//     f.row('TOTAL SALES', _formatCurrency(salesSummary.totalSales)),
//     styles: layout.total,
//   );

//   bytes += generator.text(layout.divider());

//   // ===== FOOTER =====
//   bytes += generator.emptyLines(1);
//   bytes += generator.text(
//     'Thank You!',
//     styles: const PosStyles(align: PosAlign.center, bold: true),
//   );

//   bytes += generator.emptyLines(2);
//   bytes += generator.cut();

//   return bytes;
// }

// // ========== HELPER: AGGREGATE FROM LOCAL (OFFLINE) ==========
// Future<void> _aggregateItemsFromLocal({
//   required String cashierSessionLocalId,
//   required Map<String, AggregatedItem> aggregatedItems,
// }) async {
//   // Query LANGSUNG ke Drift - ambil semua transaksi completed untuk sesi ini
//   final transactions =
//       await (db.select(db.transactionsLocal)..where((t) {
//         var expression = t.cashierSessionLocalId.equals(cashierSessionLocalId);
//         expression = expression & t.status.equals('completed');
//         return expression;
//       })).get();

//   print("📱 Found ${transactions.length} local transactions");

//   for (var trx in transactions) {
//     // Ambil items untuk transaksi ini
//     final items =
//         await (db.select(
//           db.transactionItemsLocal,
//         )..where((it) => it.transactionCode.equals(trx.transactionCode))).get();

//     for (var item in items) {
//       // Build display name
//       final displayName =
//           item.variantName != null && item.variantName!.isNotEmpty
//               ? '${item.productName} - ${item.variantName}'
//               : item.productName;

//       final itemKey = displayName.toLowerCase().trim();

//       if (aggregatedItems.containsKey(itemKey)) {
//         aggregatedItems[itemKey]!.quantity += item.quantity;
//         aggregatedItems[itemKey]!.totalPrice += item.subtotal;
//       } else {
//         aggregatedItems[itemKey] = AggregatedItem(
//           displayName: displayName,
//           quantity: item.quantity,
//           totalPrice: item.subtotal,
//         );
//       }
//     }
//   }
// }

// // ========== HELPER: AGGREGATE FROM ONLINE (FALLBACK) ==========
// Future<void> _aggregateItemsFromOnline({
//   required int cashierSessionId,
//   required Map<String, AggregatedItem> aggregatedItems,
// }) async {
//   int currentPage = 1;
//   bool hasMorePages = true;

//   // Loop untuk mengambil SEMUA halaman dari server
//   while (hasMorePages) {
//     final transactionList = await salesReportService.getCashierTransactionList(
//       cashierSessionId: cashierSessionId,
//       status: 'completed',
//       page: currentPage,
//       perPage: 20,
//       type: 'cashier_session_transactions',
//     );

//     if (transactionList.data.isEmpty) break;

//     print(
//       "🌐 Processing page $currentPage with ${transactionList.data.length} transactions",
//     );

//     // Process semua transaksi di halaman ini
//     for (var transaction in transactionList.data) {
//       // Panggil service langsung untuk detail
//       final transactionDetail = await salesReportService.getTransactionDetail(
//         transaction.id,
//         transactionCode: transaction.transactionCode,
//       );

//       for (var item in transactionDetail.items) {
//         final shiftItem = ShiftTransactionItem.fromTransactionDetailItem(item);
//         final itemKey = shiftItem.displayName.toLowerCase().trim();

//         if (aggregatedItems.containsKey(itemKey)) {
//           aggregatedItems[itemKey]!.quantity += shiftItem.quantity;
//           aggregatedItems[itemKey]!.totalPrice += shiftItem.totalPrice;
//         } else {
//           aggregatedItems[itemKey] = AggregatedItem(
//             displayName: shiftItem.displayName,
//             quantity: shiftItem.quantity,
//             totalPrice: shiftItem.totalPrice,
//           );
//         }
//       }
//     }

//     // Check apakah ada halaman berikutnya
//     if (transactionList.pagination.currentPage >=
//         transactionList.pagination.lastPage) {
//       hasMorePages = false;
//     } else {
//       currentPage++;
//     }
//   }
// }

// // Helper function to remove image transparency
// img.Image removeTransparency(img.Image src) {
//   final img.Image dst = img.Image(width: src.width, height: src.height);

//   for (int y = 0; y < src.height; y++) {
//     for (int x = 0; x < src.width; x++) {
//       final pixel = src.getPixel(x, y);

//       if (pixel.a < 255) {
//         dst.setPixelRgba(x, y, 255, 255, 255, 255);
//       } else {
//         dst.setPixel(x, y, pixel);
//       }
//     }
//   }

//   return dst;
// }

// // Helper function to format currency
// String _formatCurrency(double amount) {
//   return NumberFormat.currency(
//     locale: 'id_ID',
//     symbol: '',
//     decimalDigits: 0,
//   ).format(amount);
// }

// // 📦 Helper class untuk agregasi item
// class AggregatedItem {
//   final String displayName;
//   double quantity;
//   double totalPrice;

//   AggregatedItem({
//     required this.displayName,
//     required this.quantity,
//     required this.totalPrice,
//   });
// }

import 'dart:convert';
import 'dart:typed_data';
import 'package:drift/drift.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/ShiftTransactionItem.dart';
import 'package:pos/services/sales_report_services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/print/escpos_formatter.dart';
import 'package:pos/utils/print/receipt_layout_config.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

final db = localDb;
final SalesReportService salesReportService = SalesReportService();

Future<List<int>> generateShiftManagementReceiptBytes(
  CashierSessionDetail detail,
  Outlet outlet,
  int printerWidth,
  SalesReportController salesController,
  int cashierSessionId,
  String? cashierSessionLocalId,
) async {
  final profile = await CapabilityProfile.load();
  final layout = ReceiptLayoutConfig.fromPrinter(printerWidth);
  final generator = Generator(
    printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
    profile,
  );
  final f = EscPosFormatter(layout);

  List<int> bytes = [];
  bytes += generator.reset();

  // ===== LOGO SECTION =====
  try {
    final localOutlet =
        await (db.select(db.outletsLocal)
          ..where((t) => t.id.equals(outlet.id))).getSingleOrNull();

    Uint8List? logoBytes = localOutlet?.logoBytes;

    if (logoBytes == null && localOutlet?.image != null) {
      try {
        final response = await http
            .get(Uri.parse(localOutlet!.image!))
            .timeout(const Duration(seconds: 3));
        if (response.statusCode == 200) {
          logoBytes = response.bodyBytes;
        }
      } catch (e) {
        print('Fallback download logo failed: $e');
      }
    }

    if (logoBytes != null) {
      final img.Image? decodedImage = img.decodeImage(logoBytes);
      if (decodedImage != null) {
        final img.Image noAlpha = removeTransparency(decodedImage);
        final resizedImage = img.copyResize(
          noAlpha,
          width: layout.imageMaxWidth,
        );
        bytes += generator.imageRaster(resizedImage, align: PosAlign.center);
        bytes += generator.emptyLines(1);
      }
    }
  } catch (e) {
    print('Error printing logo: $e');
  }

  // ===== HEADER =====
  bytes += generator.text(
    outlet.outletName.toUpperCase(),
    styles: layout.header,
  );

  if (outlet.streetAddress != null && outlet.streetAddress!.isNotEmpty) {
    bytes += generator.text(outlet.streetAddress!, styles: layout.centerNormal);
  }

  if (outlet.noHp != null && outlet.noHp!.isNotEmpty) {
    bytes += generator.text('Tel: ${outlet.noHp}', styles: layout.centerNormal);
  }

  bytes += generator.text(layout.divider());

  // ===== SHIFT PRINT TITLE =====
  bytes += generator.text('SHIFT PRINT', styles: layout.header);
  bytes += generator.text(layout.divider());

  // ===== CASHIER INFO =====
  bytes += generator.text('Name: ${detail.cashier.name}', styles: layout.bold);
  bytes += generator.text(
    'Start Date: ${DateFormat('dd MMM yyyy \'at\' HH:mm').format(DateTime.parse(detail.shiftInfo.startTime))}',
    styles: layout.normal,
  );

  if (detail.shiftInfo.endTime != null) {
    bytes += generator.text(
      'End Date: ${DateFormat('dd MMM yyyy \'at\' HH:mm').format(DateTime.parse(detail.shiftInfo.endTime!))}',
      styles: layout.normal,
    );
  }

  bytes += generator.text(
    'Sold Items: ${detail.salesSummary.totalTransactions}',
    styles: layout.normal,
  );

  bytes += generator.text(layout.divider());

  // ===== CASH MANAGEMENT =====
  bytes += generator.text('CASH MANAGEMENT', styles: layout.bold);
  bytes += generator.emptyLines(1);

  final cashSummary = detail.cashSummary;

  bytes += generator.text(
    f.row('Starting Cash Drawer', _formatCurrency(cashSummary.startingCash)),
    styles: layout.normal,
  );
  bytes += generator.text(
    f.row('Cash Payment', _formatCurrency(detail.salesSummary.cash)),
    styles: layout.normal,
  );
  bytes += generator.emptyLines(1);

  // ===== EXPENSE =====
  final expenses = detail.cashMovements.where((m) => m.type == 'out').toList();
  final totalExpense = expenses.fold<double>(0, (sum, m) => sum + m.amount);

  if (totalExpense > 0) {
    bytes += generator.text(
      f.row('EXPENSE', '(${_formatCurrency(totalExpense)})'),
      styles: layout.bold,
    );
    for (var movement in expenses) {
      bytes += generator.text(
        '  ${movement.description}',
        styles: layout.normal,
      );
      bytes += generator.text(
        f.row('', _formatCurrency(movement.amount)),
        styles: layout.normal,
      );
    }
    bytes += generator.emptyLines(1);
  }

  // ===== EXPECTED VS ACTUAL CASH =====
  bytes += generator.text(
    f.row(
      'Expected Ending Cash',
      _formatCurrency(cashSummary.endingCashExpected),
    ),
    styles: layout.bold,
  );
  bytes += generator.text(
    f.row('Actual Ending Cash', _formatCurrency(cashSummary.endingCashActual)),
    styles: layout.bold,
  );

  if (cashSummary.cashDifference != 0) {
    bytes += generator.text(
      f.row('Cash Difference', _formatCurrency(cashSummary.cashDifference)),
      styles: const PosStyles(bold: true),
    );
  }

  bytes += generator.text(layout.divider());

  // ===== ORDER DETAILS =====
  bytes += generator.text('ORDER DETAILS', styles: layout.bold);
  bytes += generator.emptyLines(1);
  bytes += generator.text('SOLD ITEMS', styles: layout.bold);

  try {
    final Map<String, AggregatedItem> aggregatedItems = {};
    final Set<String> processedCodes = {};
    bool onlineFetchFailed = false;

    // STEP 1: Ambil dari local dulu (transaksi yang dibuat di tablet ini)
    if (cashierSessionLocalId != null && cashierSessionLocalId.isNotEmpty) {
      print("📱 Fetching local transactions...");
      await _aggregateItemsFromLocal(
        cashierSessionLocalId: cashierSessionLocalId,
        aggregatedItems: aggregatedItems,
        processedCodes: processedCodes,
      );
      print(
        "📱 Local done: ${processedCodes.length} trx, ${aggregatedItems.length} unique items",
      );
    }

    // STEP 2: Ambil dari online SELALU — untuk dapat transaksi dari tablet lain
    // Transaksi yang sudah ada di local (processedCodes) akan di-skip agar tidak double count
    try {
      print("🌐 Fetching online transactions (skip already-local)...");
      await _aggregateItemsFromOnline(
        cashierSessionId: cashierSessionId,
        cashierSessionLocalId: cashierSessionLocalId,
        aggregatedItems: aggregatedItems,
        skipCodes: processedCodes,
      );
      print("🌐 After merge: ${aggregatedItems.length} unique items");
    } catch (e) {
      print("⚠️ Online fetch failed: $e");
      onlineFetchFailed = true;
    }

    // Kalau online gagal DAN local juga kosong → tidak ada data sama sekali
    if (onlineFetchFailed && aggregatedItems.isEmpty) {
      bytes += generator.text(
        '! DATA TIDAK DAPAT DIMUAT',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
      bytes += generator.text(
        'Pastikan koneksi internet tersedia',
        styles: const PosStyles(align: PosAlign.center),
      );
      bytes += generator.text(
        'untuk shift yang dibuka di beberapa perangkat.',
        styles: const PosStyles(align: PosAlign.center),
      );
    } else {
      // Kalau online gagal tapi masih ada data local → tampilkan warning
      if (onlineFetchFailed && aggregatedItems.isNotEmpty) {
        bytes += generator.text(
          '! DATA MUNGKIN TIDAK LENGKAP',
          styles: const PosStyles(align: PosAlign.center, bold: true),
        );
        bytes += generator.text(
          '(Gagal terhubung ke server)',
          styles: const PosStyles(align: PosAlign.center),
        );
        bytes += generator.text(layout.divider());
      }

      if (aggregatedItems.isEmpty) {
        bytes += generator.text(
          'No transactions found',
          styles: const PosStyles(align: PosAlign.center),
        );
      } else {
        final sortedItems =
            aggregatedItems.values.toList()
              ..sort((a, b) => a.displayName.compareTo(b.displayName));

        for (var item in sortedItems) {
          final netQuantity = item.quantity - item.refundedQuantity;
          final netTotalPrice = item.totalPrice - item.refundedAmount;

          // Skip jika semua sudah di-refund
          if (netQuantity <= 0) continue;

          bytes += generator.text(
            item.displayName.capitalize(),
            styles: layout.normal,
          );
          bytes += generator.text(
            f.row(
              '  ${netQuantity.toStringAsFixed(netQuantity % 1 == 0 ? 0 : 1)}x',
              _formatCurrency(netTotalPrice),
            ),
            styles: layout.normal,
          );

          // Tampilkan baris refund jika ada sebagian yang di-refund
          if (item.refundedQuantity > 0) {
            bytes += generator.text(
              f.row(
                '  Refund: ${item.refundedQuantity.toStringAsFixed(item.refundedQuantity % 1 == 0 ? 0 : 1)}x',
                '(${_formatCurrency(item.refundedAmount)})',
              ),
              styles: layout.normal,
            );
          }

          bytes += generator.emptyLines(1);
        }
      }
    }
  } catch (e) {
    print('Error loading transaction list: $e');
    bytes += generator.text(
      'Error loading transactions',
      styles: const PosStyles(align: PosAlign.center),
    );
  }

  bytes += generator.text(layout.divider());

  // ===== PAYMENT METHOD BREAKDOWN =====
  bytes += generator.text('PAYMENT METHOD BREAKDOWN', styles: layout.bold);
  bytes += generator.emptyLines(1);

  final salesSummary = detail.salesSummary;

  if (salesSummary.cash > 0) {
    bytes += generator.text(
      f.row('Cash', _formatCurrency(salesSummary.cash)),
      styles: layout.normal,
    );
  }
  if (salesSummary.qris > 0) {
    bytes += generator.text(
      f.row('QRIS', _formatCurrency(salesSummary.qris)),
      styles: layout.normal,
    );
  }
  if (salesSummary.transferBank > 0) {
    bytes += generator.text(
      f.row('Transfer Bank', _formatCurrency(salesSummary.transferBank)),
      styles: layout.normal,
    );
  }
  if (salesSummary.eWallet > 0) {
    bytes += generator.text(
      f.row('E-Wallet', _formatCurrency(salesSummary.eWallet)),
      styles: layout.normal,
    );
  }
  if (salesSummary.gerai > 0) {
    bytes += generator.text(
      f.row('Gerai', _formatCurrency(salesSummary.gerai)),
      styles: layout.normal,
    );
  }

  bytes += generator.text(layout.divider());
  bytes += generator.text(
    f.row('TOTAL SALES', _formatCurrency(salesSummary.totalSales)),
    styles: layout.total,
  );
  bytes += generator.text(layout.divider());

  // ===== FOOTER =====
  bytes += generator.emptyLines(1);
  bytes += generator.text(
    'Thank You!',
    styles: const PosStyles(align: PosAlign.center, bold: true),
  );
  bytes += generator.emptyLines(2);
  bytes += generator.cut();

  return bytes;
}

// =============================================================
// HELPER: AGGREGATE FROM LOCAL (OFFLINE)
// =============================================================
Future<void> _aggregateItemsFromLocal({
  required String cashierSessionLocalId,
  required Map<String, AggregatedItem> aggregatedItems,
  required Set<String> processedCodes,
}) async {
  final transactions =
      await (db.select(db.transactionsLocal)..where((t) {
        return t.cashierSessionLocalId.equals(cashierSessionLocalId) &
            t.status.equals('completed');
      })).get();

  print("📱 Found ${transactions.length} local transactions");

  for (var trx in transactions) {
    processedCodes.add(trx.transactionCode);

    // ✅ Coba dari transactionItemsLocal dulu
    final itemsFromTable =
        await (db.select(
          db.transactionItemsLocal,
        )..where((it) => it.transactionCode.equals(trx.transactionCode))).get();

    print(
      "📱 Transaksi ${trx.transactionCode}: "
      "${itemsFromTable.length} items dari tabel, "
      "itemsJson length: ${(jsonDecode(trx.itemsJson) as List).length}",
    );

    if (itemsFromTable.isNotEmpty) {
      // ✅ Jalur 1: Dari tabel transactionItemsLocal
      for (var item in itemsFromTable) {
        final displayName =
            item.variantName != null && item.variantName!.isNotEmpty
                ? '${item.productName} - ${item.variantName}'
                : item.productName;

        final itemKey = displayName.toLowerCase().trim();

        if (aggregatedItems.containsKey(itemKey)) {
          aggregatedItems[itemKey]!.quantity += item.quantity;
          aggregatedItems[itemKey]!.totalPrice += item.subtotal;
        } else {
          aggregatedItems[itemKey] = AggregatedItem(
            displayName: displayName,
            quantity: item.quantity,
            totalPrice: item.subtotal,
          );
        }

        // Hitung refund dari tabel lokal
        try {
          final refundRows =
              await (db.select(db.refundItemsLocal).join([
                innerJoin(
                  db.refundsLocal,
                  db.refundsLocal.id.equalsExp(
                    db.refundItemsLocal.refundLocalId,
                  ),
                ),
              ])..where(
                db.refundItemsLocal.transactionCode.equals(
                      trx.transactionCode,
                    ) &
                    db.refundItemsLocal.productName.equals(item.productName) &
                    (item.variantName != null && item.variantName!.isNotEmpty
                        ? db.refundItemsLocal.variantName.equals(
                          item.variantName!,
                        )
                        : db.refundItemsLocal.variantName.isNull()) &
                    db.refundsLocal.status.isIn(['approved', 'completed']),
              )).get();

          for (var row in refundRows) {
            final ri = row.readTable(db.refundItemsLocal);
            aggregatedItems[itemKey]!.refundedQuantity += ri.refundQuantity;
            aggregatedItems[itemKey]!.refundedAmount += ri.subtotal;
          }

          if (refundRows.isNotEmpty) {
            print(
              "♻️ Refund ditemukan untuk '${item.productName}': "
              "${aggregatedItems[itemKey]!.refundedQuantity}x "
              "= ${_formatCurrency(aggregatedItems[itemKey]!.refundedAmount)}",
            );
          }
        } catch (e) {
          print('⚠️ Error fetching local refund for ${item.productName}: $e');
        }
      }
    } else {
      // ✅ Jalur 2: Fallback dari itemsJson di transactionsLocal
      print("⚠️ Fallback ke itemsJson untuk transaksi ${trx.transactionCode}");

      try {
        final List<dynamic> itemsJson = jsonDecode(trx.itemsJson);

        if (itemsJson.isEmpty) {
          print(
            "⚠️ itemsJson juga kosong untuk transaksi ${trx.transactionCode}",
          );
          continue;
        }

        for (var item in itemsJson) {
          final productName =
              item['product_name']?.toString() ??
              item['nama_product']?.toString() ??
              '';
          final variantName = item['variant_name']?.toString();

          final displayName =
              variantName != null && variantName.isNotEmpty
                  ? '$productName - $variantName'
                  : productName;

          if (displayName.trim().isEmpty) continue;

          final itemKey = displayName.toLowerCase().trim();
          final qty = double.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
          final subtotal =
              double.tryParse(item['subtotal']?.toString() ?? '0') ?? 0;

          if (aggregatedItems.containsKey(itemKey)) {
            aggregatedItems[itemKey]!.quantity += qty;
            aggregatedItems[itemKey]!.totalPrice += subtotal;
          } else {
            aggregatedItems[itemKey] = AggregatedItem(
              displayName: displayName,
              quantity: qty,
              totalPrice: subtotal,
            );
          }

          // Coba hitung refund dari itemsJson juga
          try {
            final refundRows =
                await (db.select(db.refundItemsLocal).join([
                  innerJoin(
                    db.refundsLocal,
                    db.refundsLocal.id.equalsExp(
                      db.refundItemsLocal.refundLocalId,
                    ),
                  ),
                ])..where(
                  db.refundItemsLocal.transactionCode.equals(
                        trx.transactionCode,
                      ) &
                      db.refundItemsLocal.productName.equals(productName) &
                      (variantName != null && variantName.isNotEmpty
                          ? db.refundItemsLocal.variantName.equals(variantName)
                          : db.refundItemsLocal.variantName.isNull()) &
                      db.refundsLocal.status.isIn(['approved', 'completed']),
                )).get();

            for (var row in refundRows) {
              final ri = row.readTable(db.refundItemsLocal);
              aggregatedItems[itemKey]!.refundedQuantity += ri.refundQuantity;
              aggregatedItems[itemKey]!.refundedAmount += ri.subtotal;
            }

            if (refundRows.isNotEmpty) {
              print(
                "♻️ Refund (fallback) ditemukan untuk '$productName': "
                "${aggregatedItems[itemKey]!.refundedQuantity}x "
                "= ${_formatCurrency(aggregatedItems[itemKey]!.refundedAmount)}",
              );
            }
          } catch (e) {
            print('⚠️ Error fetching refund (fallback) for $productName: $e');
          }
        }
      } catch (e) {
        print("⚠️ Error parsing itemsJson untuk ${trx.transactionCode}: $e");
      }
    }
  }
}

// =============================================================
// HELPER: AGGREGATE FROM ONLINE (FALLBACK)
// =============================================================
Future<void> _aggregateItemsFromOnline({
  required int cashierSessionId,
  required String? cashierSessionLocalId,
  required Map<String, AggregatedItem> aggregatedItems,
  Set<String>? skipCodes, // ← parameter baru
}) async {
  int currentPage = 1;
  bool hasMorePages = true;

  while (hasMorePages) {
    final transactionList = await salesReportService.getCashierTransactionList(
      cashierSessionId: cashierSessionId,
      cashierSessionLocalId: cashierSessionLocalId,
      status: 'completed',
      page: currentPage,
      perPage: 20,
      type: 'cashier_session_transactions',
    );

    if (transactionList.data.isEmpty) break;

    print(
      "🌐 Processing page $currentPage with ${transactionList.data.length} transactions",
    );

    for (var transaction in transactionList.data) {
      // ← SKIP jika sudah diproses dari local
      if (skipCodes != null &&
          skipCodes.contains(transaction.transactionCode)) {
        print(
          "⏭️ Skip ${transaction.transactionCode} — already processed from local",
        );
        continue;
      }

      final transactionDetail = await salesReportService.getTransactionDetail(
        transaction.id,
        transactionCode: transaction.transactionCode,
      );

      for (var item in transactionDetail.items) {
        final shiftItem = ShiftTransactionItem.fromTransactionDetailItem(item);
        final itemKey = shiftItem.displayName.toLowerCase().trim();

        if (aggregatedItems.containsKey(itemKey)) {
          aggregatedItems[itemKey]!.quantity += shiftItem.quantity;
          aggregatedItems[itemKey]!.totalPrice += shiftItem.totalPrice;
        } else {
          aggregatedItems[itemKey] = AggregatedItem(
            displayName: shiftItem.displayName,
            quantity: shiftItem.quantity,
            totalPrice: shiftItem.totalPrice,
          );
        }

        final rawRefundItems = item.refundItems;
        if (rawRefundItems != null && rawRefundItems.isNotEmpty) {
          for (var ri in rawRefundItems) {
            final refundStatus = ri.refund.status.toString();
            if (refundStatus == 'approved' || refundStatus == 'completed') {
              final refundedQty =
                  double.tryParse(ri.refundQuantity.toString()) ?? 0.0;
              final refundedPrice = refundedQty * shiftItem.price;
              aggregatedItems[itemKey]!.refundedQuantity += refundedQty;
              aggregatedItems[itemKey]!.refundedAmount += refundedPrice;
            }
          }
        }
      }
    }

    if (transactionList.pagination.currentPage >=
        transactionList.pagination.lastPage) {
      hasMorePages = false;
    } else {
      currentPage++;
    }
  }
}

// =============================================================
// HELPER: Hapus transparansi pada logo
// =============================================================
img.Image removeTransparency(img.Image src) {
  final img.Image dst = img.Image(width: src.width, height: src.height);
  for (int y = 0; y < src.height; y++) {
    for (int x = 0; x < src.width; x++) {
      final pixel = src.getPixel(x, y);
      if (pixel.a < 255) {
        dst.setPixelRgba(x, y, 255, 255, 255, 255);
      } else {
        dst.setPixel(x, y, pixel);
      }
    }
  }
  return dst;
}

// =============================================================
// HELPER: Format currency
// =============================================================
String _formatCurrency(double amount) {
  return NumberFormat.currency(
    locale: 'id_ID',
    symbol: '',
    decimalDigits: 0,
  ).format(amount);
}

// =============================================================
// MODEL: AggregatedItem — dengan tracking refund
// =============================================================
class AggregatedItem {
  final String displayName;
  double quantity;
  double totalPrice;
  double refundedQuantity;
  double refundedAmount;

  AggregatedItem({
    required this.displayName,
    required this.quantity,
    required this.totalPrice,
    this.refundedQuantity = 0,
    this.refundedAmount = 0,
  });

  double get netQuantity => quantity - refundedQuantity;
  double get netAmount => totalPrice - refundedAmount;
}
