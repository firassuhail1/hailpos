import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/SalesReport.dart'; // TransactionDetail
import 'package:pos/models/Outlet.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/utils/print/escpos_formatter.dart';
import 'package:pos/utils/print/receipt_layout_config.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

Future<List<int>> generateTransactionReceiptBytes(
  TransactionDetail transaction,
  Outlet outlet,
  int printerWidth, {
  dynamic receivableData, // Tambahkan parameter opsional untuk data piutang
  bool isCreditTransaction = false,
  required String orderType, // dine_in, take_away, dll
  List<dynamic>? freeItems, // List item gratis jika ada
}) async {
  final profile = await CapabilityProfile.load();
  final layout = ReceiptLayoutConfig.fromPrinter(printerWidth);
  final generator = Generator(
    printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
    profile,
  );
  final f = EscPosFormatter(layout);

  List<int> bytes = [];

  // ============================================================
  // LOGO
  // ============================================================
  try {
    if (outlet.image != null && outlet.image!.isNotEmpty) {
      final response = await http.get(Uri.parse(outlet.image!));
      if (response.statusCode == 200) {
        final img.Image? decodedImage = img.decodeImage(response.bodyBytes);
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
    }
  } catch (e) {
    print('Error loading outlet logo: $e');
  }

  // ============================================================
  // HEADER OUTLET
  // ============================================================
  bytes += generator.text(
    outlet.outletName.toUpperCase(),
    styles: layout.header,
  );

  if (outlet.streetAddress != null) {
    bytes += generator.text(outlet.streetAddress!, styles: layout.centerNormal);
  }

  bytes += generator.text(
    'Tel: ${outlet.noHp ?? ""}',
    styles: layout.centerNormal,
  );
  bytes += generator.text('--------------------------------');

  // ============================================================
  // ORDER TYPE & QUEUE
  // ============================================================
  bytes += generator.text(
    orderType == 'dine_in'
        ? 'DINE IN'
        : orderType == 'take_away'
        ? 'TAKE AWAY'
        : 'NONE',
    styles: layout.header,
  );
  bytes += generator.text('--------------------------------');

  // Queue Number (Jika ada di model transaction)
  // bytes += generator.text("Queue No : ${transaction.queueNumber ?? '-'}", styles: layout.header);
  // bytes += generator.text('--------------------------------');

  // ============================================================
  // CREDIT HEADER
  // ============================================================
  if (isCreditTransaction) {
    bytes += generator.text(
      '** DOWN PAYMENT RECEIPT **',
      styles: layout.header,
    );
    bytes += generator.text('** UNPAID **', styles: layout.header);
    bytes += generator.text('--------------------------------');
  }

  // ============================================================
  // TRANSACTION INFO
  // ============================================================
  bytes += generator.text(
    'Date: ${DateFormat('dd/MM/yyyy HH:mm').format(transaction.createdAt)}',
  );
  bytes += generator.text('Code: ${transaction.transactionCode}');

  if (isCreditTransaction && receivableData != null) {
    bytes += generator.text(
      'Invoice: ${receivableData['receivable']['invoice_number'] ?? '-'}',
    );
  }

  bytes += generator.text(
    'Payment: ${_getPaymentMethodLabel(transaction.paymentMethod)}',
  );

  if (isCreditTransaction && receivableData != null) {
    bytes += generator.text(layout.divider());
    bytes += generator.text(
      'Customer: ${receivableData['receivable']['customer_name'] ?? '-'}',
      styles: layout.bold,
    );
    if (receivableData['receivable']['customer_contact'] != null) {
      bytes += generator.text(
        'Phone: ${receivableData['receivable']['customer_contact']}',
      );
    }
  }

  bytes += generator.text(layout.divider());

  // ============================================================
  // ITEMS
  // ============================================================
  // double itemPromoTierTotal = 0;

  for (var item in transaction.items) {
    // 1️⃣ Nama Produk
    String name = item.productName;
    if (item.variantName != null) name += " - ${item.variantName}";

    for (var line in f.wrap(name)) {
      bytes += generator.text(line, styles: layout.bold);
    }

    // 2️⃣ Qty x Harga | Subtotal
    final String qtyPrice =
        '${_formatQuantity(item.quantity)} ${item.unitOfMeasure} x ${formatter(item.sellingPrice)}';
    final String subtotalRow = formatter(item.sellingPrice * item.quantity);

    bytes += generator.text(
      f.row(qtyPrice, subtotalRow),
      styles: layout.normal,
    );

    // 3️⃣ Promo & Tier Discount (Sesuai struktur target)
    if (item.promoDiscountAmount > 0) {
      bytes += generator.text(
        '  * Promo Discount',
        styles: const PosStyles(align: PosAlign.left),
      );
    }

    // Asumsi: Jika ada tier discount, simpan selisihnya
    // if (item.hasTierDiscount) { ... }
  }

  // ============================================================
  // FREE ITEMS
  // ============================================================
  if (freeItems != null && freeItems.isNotEmpty) {
    bytes += generator.text('--------------------------------');
    bytes += generator.text('* Get Free Items : ');
    for (var item in freeItems) {
      for (var line in f.wrap(item.displayName ?? "")) {
        bytes += generator.text(line, styles: const PosStyles(bold: true));
      }
    }
  }
  bytes += generator.text('--------------------------------');

  // ============================================================
  // SUMMARY / TOTALS
  // ============================================================
  bytes += generator.text(f.row('Subtotal', formatter(transaction.subtotal)));

  if (transaction.discount > 0) {
    // Menampilkan diskon (bisa dipisah antara Tier atau Cart discount)
    bytes += generator.text(f.row('Discount', formatter(transaction.discount)));
  }

  bytes += generator.text(layout.divider());
  bytes += generator.text(
    f.row('TOTAL', formatter(transaction.totalAmount)),
    styles: layout.total,
  );
  bytes += generator.text(layout.divider());

  // ============================================================
  // PAYMENT SECTION
  // ============================================================
  if (transaction.paymentMethod == "open_nota") {
    bytes += generator.text(
      f.row('Down Payment', formatter(_toDouble(transaction.amountPaid))),
      styles: layout.bold,
    );
    // bytes += generator.text(
    //   f.row('Outstanding', formatter(_toDouble(transaction['outstanding_amount']))),
    //   styles: layout.bold,
    // );

    bytes += generator.emptyLines(1);
  }

  if (isCreditTransaction && receivableData != null) {
    final res = receivableData['receivable'];
    bytes += generator.text(
      f.row('Down Payment', formatter(_toDouble(res['received_amount']))),
      styles: layout.bold,
    );
    bytes += generator.text(
      f.row('Outstanding', formatter(_toDouble(res['outstanding_amount']))),
      styles: layout.bold,
    );

    bytes += generator.emptyLines(1);
    if (res['due_date'] != null) {
      DateTime dueDate = DateTime.parse(res['due_date'].toString());
      bytes += generator.text('Due Date:', styles: layout.bold);
      bytes += generator.text(
        DateFormat('dd MMMM yyyy').format(dueDate),
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
    }

    bytes += generator.emptyLines(1);
    bytes += generator.text(
      '** UNPAID **',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
  } else {
    bytes += generator.text(f.row('Cash', formatter(transaction.amountPaid)));
    bytes += generator.text(
      f.row('Change', formatter(transaction.changeAmount)),
    );
  }

  // bytes += generator.emptyLines(1);
  bytes += generator.text('--------------------------------');

  // ============================================================
  // FOOTER NOTES
  // ============================================================
  if (outlet.note1 != null) {
    bytes += generator.text(
      outlet.note1!,
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
  }
  if (outlet.note2 != null) {
    bytes += generator.emptyLines(1);
    bytes += generator.text(
      outlet.note2!,
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
  }
  if (outlet.note3 != null) {
    bytes += generator.emptyLines(1);
    bytes += generator.text(
      outlet.note3!,
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
  }

  bytes += generator.emptyLines(1);
  bytes += generator.text(
    'Thank You for Your Visit!',
    styles: const PosStyles(align: PosAlign.center, bold: true),
  );

  bytes += generator.emptyLines(3);
  bytes += generator.cut();

  return bytes;
}

// ============================================================
// HELPERS
// ============================================================

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0.0;
}

String _formatQuantity(double quantity) {
  if (quantity == quantity.truncateToDouble()) {
    return quantity.toInt().toString();
  }
  return quantity.toStringAsFixed(2);
}

String _getPaymentMethodLabel(String method) {
  switch (method.toLowerCase()) {
    case 'cash':
      return 'Cash';
    case 'bank_transfer':
      return 'Bank Transfer';
    case 'e_wallet':
      return 'E-Wallet';
    case 'qris':
    case 'qris_static':
    case 'qris_dynamic':
      return 'QRIS';
    case 'credit':
      return 'Credit';
    case 'open_nota':
      return 'Open Nota/Bill';
    default:
      return method;
  }
}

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
