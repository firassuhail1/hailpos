import 'dart:typed_data';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/database/local_database.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/OpenNota.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/sync_services.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/utils/print/escpos_formatter.dart';
import 'package:pos/utils/print/receipt_layout_config.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

final db = localDb;

Future<List<int>> generateReceiptBytes(
  BuildContext context,
  transactionData,
  List<CartItems> cartItems,
  Outlet outlet,
  receivableData,
  bool isCreditTransaction,
) async {
  final transaction = transactionData['transaction'];
  final posController = Provider.of<PosController>(context, listen: false);
  final freeItems = posController.getFreeItems();

  DateTime transactionDate;
  try {
    transactionDate = DateTime.parse(
      _toString(
        DateTime.now().toIso8601String(),
        defaultValue: DateTime.now().toIso8601String(),
      ),
    );
  } catch (e) {
    transactionDate = DateTime.now();
  }

  double totalDiscount = 0;

  for (var item in cartItems) {
    if (item.appliedTier != null) {
      double tierDiscount =
          (item.getBasePrice() - item.appliedTier!.price) * item.quantity;
      totalDiscount += tierDiscount;
    }

    if (item.promoDiscountAmount != null && item.promoDiscountAmount! > 0) {
      totalDiscount += item.promoDiscountAmount!;
    }
  }

  final widthStr = await storage.read(key: 'printer_width');
  final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

  final profile = await CapabilityProfile.load();

  final layout = ReceiptLayoutConfig.fromPrinter(printerWidth);

  final generator = Generator(
    printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
    profile,
  );

  final f = EscPosFormatter(layout);

  List<int> bytes = [];

  bytes += generator.reset();

  // ✅ IMPLEMENTASI PRINT LOGO OFFLINE-READY
  try {
    // 1. Ambil data outlet dari database lokal Drift
    final localOutlet =
        await (db.select(db.outletsLocal)
          ..where((t) => t.id.equals(outlet.id))).getSingleOrNull();

    Uint8List? logoBytes = localOutlet?.logoBytes;

    // 2. FALLBACK: Jika di lokal kosong (mungkin sync gagal sebelumnya) & sedang online
    if (logoBytes == null && localOutlet?.image != null) {
      try {
        final response = await http
            .get(Uri.parse(localOutlet!.image!))
            .timeout(const Duration(seconds: 3));
        if (response.statusCode == 200) {
          logoBytes = response.bodyBytes;
          // Opsional: Simpan ke lokal sekalian agar print berikutnya tidak download lagi
          SyncServices().syncOutletLogoToLocal(localOutlet as Outlet);
        }
      } catch (e) {
        print('Fallback download logo failed: $e');
      }
    }

    // 3. PROSES PRINT (Jika bytes tersedia dari lokal maupun fallback)
    if (logoBytes != null) {
      final img.Image? decodedImage = img.decodeImage(logoBytes);

      if (decodedImage != null) {
        // Hilangkan transparansi (penting agar background tidak hitam)
        final img.Image noAlpha = removeTransparency(decodedImage);

        // Resize sesuai layout printer
        final resizedImage = img.copyResize(
          noAlpha,
          width: layout.imageMaxWidth,
        );

        bytes += generator.imageRaster(resizedImage, align: PosAlign.center);
        bytes += generator.emptyLines(1);
      }
    } else {
      print('Logo tidak tersedia di lokal maupun server.');
    }
  } catch (e) {
    print('Error fatal pada proses logo printing: $e');
  }

  // Alamat
  // bytes += generator.text(
  //   'Jl. Sunan Kudus No.29, Pekojan,',
  //   styles: const PosStyles(align: PosAlign.center),
  // );
  // bytes += generator.text(
  //   'Kab. Kudus, Jawa Tengah 59313',
  //   styles: const PosStyles(align: PosAlign.center),
  // );

  bytes += generator.text(
    outlet.outletName.toUpperCase(),
    styles: layout.header,
  );

  bytes += generator.text(
    outlet.streetAddress ?? "",
    styles: layout.centerNormal,
  );

  bytes += generator.text(
    'Tel: ${outlet.noHp ?? ""}',
    styles: layout.centerNormal,
  );

  bytes += generator.text('--------------------------------');

  // Dine In / Take Away
  bytes += generator.text(
    posController.orderType.value == 'dine_in'
        ? 'DINE IN'
        : posController.orderType.value == 'take_away'
        ? 'TAKE AWAY'
        : 'NONE',
    styles: layout.header,
  );

  bytes += generator.text('--------------------------------');

  if (outlet.showQueueOnReceipt == true) {
    bytes += generator.text(
      "Queue No : ${transaction['queue_number']}",
      styles: layout.header,
    );

    bytes += generator.text('--------------------------------');
  }

  // NEW: Credit header jika receivable
  if (isCreditTransaction) {
    bytes += generator.text(
      '** DOWN PAYMENT RECEIPT **',
      styles: layout.header,
    );
    bytes += generator.text('** UNPAID **', styles: layout.header);
    bytes += generator.text('--------------------------------');
  }

  // Transaction Info
  bytes += generator.text(
    'Date: ${DateFormat('dd/MM/yyyy HH:mm').format(transactionDate)}',
  );
  bytes += generator.text(
    'Code: ${_toString(transaction['transaction_code'])}',
  );

  // NEW: Invoice number untuk credit
  if (isCreditTransaction) {
    bytes += generator.text(
      'Invoice: ${_toString(receivableData!['receivable']['invoice_number'])}',
    );
  }

  bytes += generator.text(
    'Payment: ${_getPaymentMethodLabel(_toString((transaction['payment_method'] == "qris_static" || transaction['payment_method'] == "qris_dynamic" ? 'QRIS' : transaction['payment_method']), defaultValue: 'cash'))}',
  );

  if (!isCreditTransaction) {
    bytes += generator.text('Customer: ${transaction['customer_name']}');
  }

  // NEW: Customer info untuk credit
  if (isCreditTransaction) {
    bytes += generator.text(layout.divider());

    bytes += generator.text(
      'Customer: ${_toString(receivableData!['receivable']['customer_name'])}',
      styles: layout.bold,
    );

    if (receivableData!['receivable']['customer_contact'] != null) {
      bytes += generator.text(
        'Phone: ${_toString(receivableData!['receivable']['customer_contact'])}',
      );
    }
  }

  bytes += generator.text(layout.divider());

  // // Headers untuk items
  // bytes += generator.text(
  //   escposformatter.header('Item', 'Subtotal'),
  //   styles: const PosStyles(bold: true),
  // );
  // bytes += generator.text(escposformatter.divider());

  double itemPromo = 0;
  double itemPromoTier = 0;
  // Items
  for (var item in cartItems) {
    /// 1️⃣ Nama item (auto wrap, LEFT, BOLD)
    for (var line in f.wrap(item.getDisplayName())) {
      bytes += generator.text(line, styles: layout.bold);
    }

    /// 2️⃣ Qty x harga  |  subtotal
    final String qtyPrice =
        '${item.quantity.toStringAsFixed(item.quantity.truncateToDouble() == item.quantity ? 0 : 2)} x ${formatter(item.getEffectivePrice())}';

    final String subtotal = formatter(
      item.appliedTier != null
          ? item.appliedTier!.price * item.quantity
          : item.totalHarga ?? 0,
    );

    bytes += generator.text(f.row(qtyPrice, subtotal), styles: layout.normal);

    /// 3️⃣ Promo discount (indent, normal)
    if ((item.promoDiscountAmount ?? 0) > 0) {
      bytes += generator.text(
        '  * Promo Discount',
        styles: const PosStyles(align: PosAlign.left),
      );
    }

    /// 4️⃣ Tier discount
    if (item.appliedTier != null) {
      bytes += generator.text(
        '  * Tier Discount',
        styles: const PosStyles(align: PosAlign.left),
      );

      itemPromoTier +=
          ((item.product.inventory?.sellingPrice ?? 0) -
              (item.appliedTier?.price ?? 0)) *
          item.quantity;
    }
  }

  if (freeItems.isNotEmpty) {
    bytes += generator.text('--------------------------------');
    bytes += generator.text('* Get Free Items : ');
    for (var item in freeItems) {
      // 🔹 Nama item (auto wrap)
      for (var line in f.wrap(item.displayName)) {
        bytes += generator.text(line, styles: const PosStyles(bold: true));
      }
    }
  }
  bytes += generator.text('--------------------------------');

  // Totals
  bytes += generator.text(
    f.row('Subtotal', formatter(_toDouble(transaction['subtotal']))),
  );

  double discountAmount = _toDouble(transaction['discount']);
  if (itemPromo > 0) {
    bytes += generator.text(f.row('Item Discount', formatter(itemPromo)));
  }

  if (itemPromoTier > 0 || totalDiscount > 0) {
    bytes += generator.text(
      f.row(
        'Tier Discount',
        formatter(itemPromoTier > 0 ? itemPromoTier : totalDiscount),
      ),
    );
  }

  if (discountAmount > 0 || totalDiscount > 0) {
    bytes += generator.text(
      f.row('Cart Discount', formatter(posController.cartLevelPromoDiscount)),
    );
  }

  if (posController.totalTaxAmount > 0)
    bytes += generator.text(
      f.row('Pajak', formatter(posController.totalTaxAmount)),
    );

  bytes += generator.text(layout.divider());

  bytes += generator.text(
    f.row('TOTAL', formatter(_toDouble(transaction['total_amount']))),
    styles: layout.total,
  );

  bytes += generator.text(layout.divider());

  if (transaction['payment_method'] == 'open_nota') {
    bytes += generator.text(
      f.row('Down Payment', formatter(_toDouble(transaction['down_payment']))),
      styles: const PosStyles(bold: true),
    );

    bytes += generator.text(
      f.row(
        'Outstanding',
        formatter(_toDouble(transaction['remaining_payment'])),
      ),
      styles: const PosStyles(bold: true),
    );

    bytes += generator.emptyLines(1);
  }

  // Payment section - different for credit vs cash
  if (isCreditTransaction) {
    final receivable = receivableData!['receivable'];

    bytes += generator.text(
      f.row(
        'Down Payment',
        formatter(_toDouble(receivable['received_amount'])),
      ),
      styles: const PosStyles(bold: true),
    );

    bytes += generator.text(
      f.row(
        'Outstanding',
        formatter(_toDouble(receivable['outstanding_amount'])),
      ),
      styles: const PosStyles(bold: true),
    );

    bytes += generator.emptyLines(1);

    // Due date
    DateTime dueDate = DateTime.parse(_toString(receivable['due_date']));
    bytes += generator.text('Due Date:', styles: const PosStyles(bold: true));
    bytes += generator.text(
      DateFormat('dd MMMM yyyy').format(dueDate),
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size1,
        width: PosTextSize.size1,
      ),
    );

    bytes += generator.emptyLines(1);
    bytes += generator.text(
      '** UNPAID **',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
  } else {
    // Normal cash payment
    bytes += generator.text(
      f.row('Cash', formatter(_toDouble(transaction['amount_paid']))),
    );

    // if (_toDouble(transaction['change_amount']) > 0) {
    bytes += generator.text(
      f.row('Change', formatter(_toDouble(transaction['change_amount'] ?? 0))),
    );

    // }
  }

  bytes += generator.text('--------------------------------');

  bytes += generator.emptyLines(1);

  if (outlet.note1 != null) {
    if (outlet.note1 != "") {
      bytes += generator.text(
        outlet.note1 ?? "",
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
    }
  }

  if (outlet.note2 != null) {
    if (outlet.note2 != "") {
      bytes += generator.emptyLines(1);
      bytes += generator.text(
        outlet.note2 ?? "",
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
    }
  }

  if (outlet.note3 != null) {
    if (outlet.note3 != "") {
      bytes += generator.emptyLines(1);
      bytes += generator.text(
        outlet.note3 ?? "",
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
    }
  }

  bytes += generator.emptyLines(1);

  bytes += generator.text(
    'Thank You for Your Visit!',
    styles: const PosStyles(align: PosAlign.center, bold: true),
  );

  bytes += generator.emptyLines(1);
  bytes += generator.cut();

  return bytes;
}

Future<List<int>> generateOpenNotaReceiptBytes({
  required Outlet outlet,
  required OpenNota nota,
  required OpenNotaPayment latestPayment,
}) async {
  // ── Setup printer ────────────────────────────────────────────────────────
  final widthStr = await storage.read(key: 'printer_width');
  final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

  final profile = await CapabilityProfile.load();
  final layout = ReceiptLayoutConfig.fromPrinter(printerWidth);
  final generator = Generator(
    printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
    profile,
  );
  final f = EscPosFormatter(layout);

  List<int> bytes = [];
  bytes += generator.reset();

  // ── Logo (offline-ready, sama persis logikanya dengan asli) ─────────────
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
          SyncServices().syncOutletLogoToLocal(localOutlet as Outlet);
        }
      } catch (_) {}
    }

    if (logoBytes != null) {
      final decoded = img.decodeImage(logoBytes);
      if (decoded != null) {
        final noAlpha = removeTransparency(decoded);
        final resized = img.copyResize(noAlpha, width: layout.imageMaxWidth);
        bytes += generator.imageRaster(resized, align: PosAlign.center);
        bytes += generator.emptyLines(1);
      }
    }
  } catch (_) {}

  // ── Header outlet ────────────────────────────────────────────────────────
  bytes += generator.text(
    outlet.outletName.toUpperCase(),
    styles: layout.header,
  );
  bytes += generator.text(
    outlet.streetAddress ?? '',
    styles: layout.centerNormal,
  );
  bytes += generator.text(
    'Tel: ${outlet.noHp ?? ''}',
    styles: layout.centerNormal,
  );
  bytes += generator.text(layout.divider());

  // ── Judul struk ──────────────────────────────────────────────────────────
  bytes += generator.text('OPEN NOTA', styles: layout.header);
  bytes += generator.text(
    _paymentTypeLabel(latestPayment.paymentType).toUpperCase(),
    styles: layout.header,
  );
  bytes += generator.text(layout.divider());

  // ── Info transaksi ───────────────────────────────────────────────────────
  bytes += generator.text(
    'Date  : ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
  );
  bytes += generator.text('Code  : ${nota.transactionCode}');
  if (nota.customerName != null && nota.customerName!.isNotEmpty) {
    bytes += generator.text('Cust  : ${nota.customerName}');
  }
  if (nota.tableNumber != null && nota.tableNumber!.isNotEmpty) {
    bytes += generator.text('Meja  : ${nota.tableNumber}');
  }
  bytes += generator.text(
    'Metode: ${_paymentMethodLabel(latestPayment.paymentMethod, latestPayment.bank, latestPayment.ewalletType)}',
  );
  bytes += generator.text(layout.divider());

  // ── Detail item ──────────────────────────────────────────────────────────
  for (var item in nota.items) {
    final name = item.getDisplayName();
    final qty = item.quantity;
    final price = item.totalHarga ?? item.subtotal ?? 0;
    final unitPrice = qty > 0 ? price / qty : 0;

    for (var line in f.wrap(name)) {
      bytes += generator.text(line, styles: layout.bold);
    }

    final qtyPrice =
        '${qty.toStringAsFixed(qty % 1 == 0 ? 0 : 2)} x ${formatter(unitPrice)}';
    bytes += generator.text(
      f.row(qtyPrice, formatter(price)),
      styles: layout.normal,
    );
  }

  bytes += generator.text(layout.divider());

  // ── Subtotal breakdown ───────────────────────────────────────────────────
  bytes += generator.text(f.row('Subtotal', formatter(nota.subtotal)));
  if (nota.discount > 0) {
    bytes += generator.text(f.row('Diskon', '- ${formatter(nota.discount)}'));
  }
  if (nota.taxAmount > 0) {
    bytes += generator.text(f.row('Pajak', formatter(nota.taxAmount)));
  }
  if (nota.serviceChargeAmount > 0) {
    bytes += generator.text(
      f.row('Service Charge', formatter(nota.serviceChargeAmount)),
    );
  }

  bytes += generator.text(layout.divider());

  bytes += generator.text(
    f.row('TOTAL', formatter(nota.totalAmount)),
    styles: layout.total,
  );

  bytes += generator.text(layout.divider());

  // ── Ringkasan pembayaran ─────────────────────────────────────────────────
  final paidBefore = nota.amountPaid - latestPayment.amount;
  if (paidBefore > 0) {
    bytes += generator.text(f.row('Dibayar Sebelumnya', formatter(paidBefore)));
  }

  bytes += generator.text(
    f.row(
      _paymentTypeLabel(latestPayment.paymentType), // DP / Cicilan / Pelunasan
      formatter(latestPayment.amount),
    ),
    styles: const PosStyles(bold: true),
  );

  bytes += generator.text(layout.divider());

  bytes += generator.text(
    f.row('Total Terbayar', formatter(nota.amountPaid)),
    styles: const PosStyles(bold: true),
  );

  if (nota.remainingPayment > 0) {
    bytes += generator.text(
      f.row('Sisa Tagihan', formatter(nota.remainingPayment)),
      styles: const PosStyles(bold: true),
    );
  }

  bytes += generator.text(layout.divider());

  // ── Progress bar teks ────────────────────────────────────────────────────
  final progress = nota.paymentProgress.clamp(0.0, 100.0);
  final barWidth = printerWidth == 80 ? 32 : 20;
  final filled = (progress / 100 * barWidth).round();
  final empty = barWidth - filled;
  final bar = '[' + ('=' * filled) + (' ' * empty) + ']';
  bytes += generator.text(
    '${progress.toStringAsFixed(1)}% $bar',
    styles: const PosStyles(align: PosAlign.center),
  );

  // ── Status ───────────────────────────────────────────────────────────────
  bytes += generator.emptyLines(1);
  bytes += generator.text(
    nota.remainingPayment <= 0 ? '*** LUNAS ***' : '*** BELUM LUNAS ***',
    styles: const PosStyles(align: PosAlign.center, bold: true),
  );
  bytes += generator.emptyLines(1);

  // ── Catatan outlet ───────────────────────────────────────────────────────
  for (final note in [outlet.note1, outlet.note2, outlet.note3]) {
    if (note != null && note.isNotEmpty) {
      bytes += generator.text(
        note,
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
      bytes += generator.emptyLines(1);
    }
  }

  bytes += generator.text(
    'Thank You for Your Visit!',
    styles: const PosStyles(align: PosAlign.center, bold: true),
  );

  bytes += generator.emptyLines(1);
  bytes += generator.cut();

  return bytes;
}

img.Image removeTransparency(img.Image src) {
  final img.Image dst = img.Image(width: src.width, height: src.height);

  for (int y = 0; y < src.height; y++) {
    for (int x = 0; x < src.width; x++) {
      final pixel = src.getPixel(x, y);

      // Jika transparan → putih
      if (pixel.a < 255) {
        dst.setPixelRgba(x, y, 255, 255, 255, 255);
      } else {
        dst.setPixel(x, y, pixel);
      }
    }
  }

  return dst;
}

String _paymentTypeLabel(String type) {
  switch (type) {
    case 'down_payment':
      return 'Down Payment (DP)';
    case 'installment':
      return 'Cicilan';
    case 'final_payment':
      return 'Pelunasan';
    default:
      return type;
  }
}

String _paymentMethodLabel(String method, String? bank, String? ewallet) {
  switch (method) {
    case 'cash':
      return 'Cash';
    case 'bank_transfer':
      return 'Transfer Bank ${bank ?? ''}'.trim();
    case 'e_wallet':
      return 'E-Wallet ${ewallet ?? ''}'.trim();
    case 'qris_static':
    case 'qris_dynamic':
      return 'QRIS';
    default:
      return method;
  }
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
      return 'QRIS';
    case 'credit':
      return 'Credit';
    case 'open_nota':
      return 'Open Nota/Bill';
    default:
      return method;
  }
}

double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

String _toString(dynamic value, {String defaultValue = '-'}) {
  if (value == null) return defaultValue;
  if (value is String) return value.isEmpty ? defaultValue : value;
  return value.toString();
}
