import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/AccountReceivable.dart';
import 'package:pos/models/AccountReceivablePayment.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/utils/platform_helper.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:saver_gallery/saver_gallery.dart';

// Conditional import untuk web
// ignore: deprecated_member_use
// import 'dart:html' as html show AnchorElement, Blob, Url;

class ReceivablePaymentSuccessPage extends StatefulWidget {
  final AccountReceivablePayment payment;
  final AccountReceivable receivable;
  final Outlet outlet;

  const ReceivablePaymentSuccessPage({
    Key? key,
    required this.payment,
    required this.receivable,
    required this.outlet,
  }) : super(key: key);

  @override
  State<ReceivablePaymentSuccessPage> createState() =>
      _ReceivablePaymentSuccessPageState();
}

class _ReceivablePaymentSuccessPageState
    extends State<ReceivablePaymentSuccessPage> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _isPrinting = false;
  bool _isDownloading = false;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool get _isFullyPaid => widget.receivable.status == 'paid';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          _isFullyPaid ? 'Pelunasan Berhasil' : 'Pembayaran Angsuran Berhasil',
        ),
        backgroundColor: _isFullyPaid ? Colors.green : Colors.blue,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: Center(),
    );
  }

  Widget _buildPaymentSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isFullyPaid ? Colors.green.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _isFullyPaid ? Colors.green.shade200 : Colors.blue.shade200,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.person_outline,
                color:
                    _isFullyPaid ? Colors.green.shade700 : Colors.blue.shade700,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      widget.receivable.customerName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color:
                            _isFullyPaid
                                ? Colors.green.shade900
                                : Colors.blue.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(
            height: 20,
            color: _isFullyPaid ? Colors.green.shade200 : Colors.blue.shade200,
          ),
          _buildSummaryRow(
            'Pembayaran Pokok',
            widget.payment.paymentAmount,
            isHighlight: true,
          ),
          if (widget.payment.lateFeeAmount > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Denda Keterlambatan (${widget.payment.daysOverdue} hari)',
              widget.payment.lateFeeAmount,
              isLateFee: true,
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Total Dibayar',
              widget.payment.totalPaid,
              isBold: true,
            ),
          ],
          Divider(
            height: 20,
            color: _isFullyPaid ? Colors.green.shade200 : Colors.blue.shade200,
          ),
          _buildSummaryRow(
            _isFullyPaid ? 'Status' : 'Sisa Hutang',
            _isFullyPaid ? 0 : widget.receivable.outstandingAmount,
            isOutstanding: !_isFullyPaid,
          ),
          if (_isFullyPaid) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green.shade700,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LUNAS',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isHighlight = false,
    bool isLateFee = false,
    bool isOutstanding = false,
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
            fontWeight:
                isHighlight || isBold ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          _currencyFormat.format(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight:
                isBold || isHighlight ? FontWeight.bold : FontWeight.w600,
            color:
                isLateFee
                    ? Colors.red.shade700
                    : (isHighlight
                        ? Colors.green.shade700
                        : (isOutstanding
                            ? Colors.orange.shade700
                            : Colors.grey[800])),
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptPreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOutletHeader(),
          const Divider(height: 32),
          Center(
            child: Text(
              _isFullyPaid
                  ? 'BUKTI PELUNASAN PIUTANG'
                  : 'BUKTI PEMBAYARAN ANGSURAN',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color:
                    _isFullyPaid ? Colors.green.shade700 : Colors.blue.shade700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            'Tanggal Bayar',
            DateFormat('dd/MM/yyyy HH:mm').format(widget.payment.createdAt),
          ),
          _buildInfoRow('No. Kuitansi', widget.payment.receiptNumber),
          _buildInfoRow('Kode Pembayaran', widget.payment.paymentCode),
          _buildInfoRow('No. Invoice', widget.receivable.invoiceNumber),
          _buildInfoRow('Metode Bayar', widget.payment.getPaymentMethodName()),
          const Divider(height: 32),
          const Text(
            'Informasi Customer',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _buildInfoRow('Nama', widget.receivable.customerName),
          if (widget.receivable.customerContact != null)
            _buildInfoRow('Kontak', widget.receivable.customerContact!),
          const Divider(height: 32),
          const Text(
            'Detail Pembayaran',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildTotalRow('Total Piutang', widget.receivable.totalAmount),
          _buildTotalRow('Total Terbayar', widget.receivable.receivedAmount),
          _buildTotalRow(
            'Sisa Hutang Sebelumnya',
            widget.receivable.outstandingAmount + widget.payment.paymentAmount,
            isGrey: true,
          ),
          const Divider(height: 24),
          _buildTotalRow('Pembayaran Pokok', widget.payment.paymentAmount),
          if (widget.payment.lateFeeAmount > 0) ...[
            const SizedBox(height: 8),
            _buildTotalRow(
              'Denda (${widget.payment.daysOverdue} hari terlambat)',
              widget.payment.lateFeeAmount,
              isLateFee: true,
            ),
            const SizedBox(height: 8),
            _buildTotalRow(
              'Total Dibayar Hari Ini',
              widget.payment.totalPaid,
              isBold: true,
            ),
          ],
          const Divider(height: 24),
          _buildTotalRow(
            'Sisa Hutang',
            widget.receivable.outstandingAmount,
            isBold: true,
            isOutstanding: true,
          ),
          if (widget.payment.notes != null &&
              widget.payment.notes!.isNotEmpty) ...[
            const Divider(height: 24),
            const Text(
              'Catatan',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.payment.notes!,
              style: TextStyle(fontSize: 13, color: Colors.grey[700]),
            ),
          ],
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color:
                    _isFullyPaid
                        ? Colors.green.shade100
                        : Colors.orange.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      _isFullyPaid
                          ? Colors.green.shade300
                          : Colors.orange.shade300,
                ),
              ),
              child: Text(
                _isFullyPaid ? '✓ LUNAS' : 'BELUM LUNAS',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color:
                      _isFullyPaid
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Terima Kasih',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutletHeader() {
    return Column(
      children: [
        if (widget.outlet.image != null && widget.outlet.image!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                widget.outlet.image!,
                height: 60,
                width: 60,
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ),
        Text(
          widget.outlet.outletName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        if (widget.outlet.streetAddress != null &&
            widget.outlet.streetAddress!.isNotEmpty)
          Text(
            widget.outlet.streetAddress!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        if (widget.outlet.noHp != null && widget.outlet.noHp!.isNotEmpty)
          Text(
            widget.outlet.noHp!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    double amount, {
    bool isBold = false,
    bool isLateFee = false,
    bool isOutstanding = false,
    bool isGrey = false,
  }) {
    Color textColor = Colors.black;
    if (isLateFee) textColor = Colors.red.shade700;
    if (isOutstanding)
      textColor = _isFullyPaid ? Colors.green.shade700 : Colors.orange.shade700;
    if (isGrey) textColor = Colors.grey.shade600;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: textColor,
            ),
          ),
          Text(
            _currencyFormat.format(amount),
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Print Button - Hidden di web
            if (PlatformHelper.isMobileNative) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPrinting ? null : _printReceipt,
                  icon:
                      _isPrinting
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.print),
                  label: Text(_isPrinting ? 'Mencetak...' : 'Cetak'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.blue.shade600),
                    foregroundColor: Colors.blue.shade600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],

            // Download Button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isDownloading ? null : _downloadReceipt,
                icon:
                    _isDownloading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.download),
                label: Text(_isDownloading ? 'Mengunduh...' : 'Unduh'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Color(0xFF10B981)),
                  foregroundColor: Color(0xFF10B981),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Done Button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _finishPayment,
                icon: const Icon(Icons.check),
                label: const Text('Selesai'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _printReceipt() async {
    if (!PlatformHelper.isMobileNative) {
      _showMessage(
        'Fitur cetak hanya tersedia di aplikasi mobile',
        isError: true,
      );
      return;
    }

    setState(() => _isPrinting = true);

    try {
      final bool isConnected = await PrintBluetoothThermal.connectionStatus;

      if (!isConnected) {
        _showMessage(
          'Printer tidak terhubung. Silakan hubungkan printer terlebih dahulu.',
          isError: true,
        );
        setState(() => _isPrinting = false);
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
        return;
      }

      List<int> bytes = await _generateReceiptBytes();
      final result = await PrintBluetoothThermal.writeBytes(bytes);

      if (result) {
        _showMessage('Kuitansi berhasil dicetak');
      } else {
        _showMessage('Gagal mencetak kuitansi', isError: true);
      }
    } catch (e) {
      _showMessage('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isPrinting = false);
    }
  }

  Future<List<int>> _generateReceiptBytes() async {
    final profile = await CapabilityProfile.load();
    final generator = Generator(PaperSize.mm58, profile);
    List<int> bytes = [];

    bytes += generator.text(
      widget.outlet.outletName.toUpperCase(),
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    );

    if (widget.outlet.streetAddress != null &&
        widget.outlet.streetAddress!.isNotEmpty) {
      bytes += generator.text(
        widget.outlet.streetAddress!,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    if (widget.outlet.noHp != null && widget.outlet.noHp!.isNotEmpty) {
      bytes += generator.text(
        widget.outlet.noHp!,
        styles: const PosStyles(align: PosAlign.center),
      );
    }

    bytes += generator.text('--------------------------------');
    bytes += generator.text(
      _isFullyPaid ? '** BUKTI PELUNASAN **' : '** BUKTI PEMBAYARAN **',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    );
    bytes += generator.text('--------------------------------');

    bytes += generator.text(
      'Tanggal: ${DateFormat('dd/MM/yyyy HH:mm').format(widget.payment.createdAt)}',
    );
    bytes += generator.text('No. Kuitansi: ${widget.payment.receiptNumber}');
    bytes += generator.text('Kode Bayar: ${widget.payment.paymentCode}');
    bytes += generator.text('No. Invoice: ${widget.receivable.invoiceNumber}');
    bytes += generator.text('Metode: ${widget.payment.getPaymentMethodName()}');

    bytes += generator.text('--------------------------------');

    bytes += generator.text(
      'Customer: ${widget.receivable.customerName}',
      styles: const PosStyles(bold: true),
    );
    if (widget.receivable.customerContact != null) {
      bytes += generator.text('HP: ${widget.receivable.customerContact}');
    }

    bytes += generator.text('--------------------------------');

    bytes += generator.row([
      PosColumn(text: 'Total Piutang : ', width: 6),
      PosColumn(
        text: _currencyFormat.format(widget.receivable.totalAmount),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    bytes += generator.row([
      PosColumn(text: 'Terbayar : ', width: 6),
      PosColumn(
        text: _currencyFormat.format(widget.receivable.receivedAmount),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    bytes += generator.text('--------------------------------');

    bytes += generator.row([
      PosColumn(text: 'Bayar Pokok : ', width: 6),
      PosColumn(
        text: _currencyFormat.format(widget.payment.paymentAmount),
        width: 6,
        styles: const PosStyles(align: PosAlign.right),
      ),
    ]);

    if (widget.payment.lateFeeAmount > 0) {
      bytes += generator.row([
        PosColumn(text: 'Denda (${widget.payment.daysOverdue}h) : ', width: 6),
        PosColumn(
          text: _currencyFormat.format(widget.payment.lateFeeAmount),
          width: 6,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]);

      bytes += generator.row([
        PosColumn(
          text: 'Total Dibayar : ',
          width: 6,
          styles: const PosStyles(bold: true),
        ),
        PosColumn(
          text: _currencyFormat.format(widget.payment.totalPaid),
          width: 6,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]);
    }

    bytes += generator.text('--------------------------------');

    bytes += generator.row([
      PosColumn(
        text: 'Sisa Hutang : ',
        width: 6,
        styles: const PosStyles(bold: true),
      ),
      PosColumn(
        text: _currencyFormat.format(widget.receivable.outstandingAmount),
        width: 6,
        styles: const PosStyles(align: PosAlign.right, bold: true),
      ),
    ]);

    bytes += generator.emptyLines(1);

    if (_isFullyPaid) {
      bytes += generator.text(
        '** LUNAS **',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      );
    } else {
      bytes += generator.text(
        '** BELUM LUNAS **',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
    }

    bytes += generator.emptyLines(1);
    bytes += generator.text(
      'Terima Kasih',
      styles: const PosStyles(align: PosAlign.center),
    );

    bytes += generator.emptyLines(3);
    bytes += generator.cut();

    return bytes;
  }

  Future<void> _downloadReceipt() async {
    setState(() => _isDownloading = true);

    try {
      if (_receiptKey.currentContext == null) {
        _showMessage('Gagal mengambil context kuitansi', isError: true);
        setState(() => _isDownloading = false);
        return;
      }

      final boundary =
          _receiptKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        _showMessage('Gagal mengambil render object', isError: true);
        setState(() => _isDownloading = false);
        return;
      }

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        _showMessage('Gagal konversi image ke bytes', isError: true);
        setState(() => _isDownloading = false);
        return;
      }

      Uint8List pngBytes = byteData.buffer.asUint8List();
      String fileName = "kuitansi_${widget.payment.receiptNumber}.png";

      // Platform-specific download
      if (PlatformHelper.isWeb) {
        // await _downloadForWeb(pngBytes, fileName);
      } else {
        await _downloadForMobile(pngBytes, fileName);
      }

      _showMessage('Kuitansi berhasil disimpan');
    } catch (e) {
      _showMessage('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isDownloading = false);
    }
  }

  /// Download untuk Web
  // Future<void> _downloadForWeb(Uint8List bytes, String fileName) async {
  //   final blob = html.Blob([bytes]);
  //   final url = html.Url.createObjectUrlFromBlob(blob);

  //   html.AnchorElement(href: url)
  //     ..setAttribute('download', fileName)
  //     ..click();
  //   html.Url.revokeObjectUrl(url);
  // }

  /// Download untuk Mobile
  Future<void> _downloadForMobile(Uint8List bytes, String fileName) async {
    if (await Permission.storage.request().isGranted ||
        await Permission.photos.request().isGranted ||
        await Permission.mediaLibrary.request().isGranted) {
      await SaverGallery.saveImage(
        bytes,
        fileName: fileName,
        skipIfExists: false,
        androidRelativePath: "Pictures/Hailpos",
      );
    } else {
      throw Exception('Izin penyimpanan ditolak');
    }
  }

  void _finishPayment() {
    Navigator.of(context).pop();
    Navigator.of(context).pop(true);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
