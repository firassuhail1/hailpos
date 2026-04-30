import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/OpenNota.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/utils/platform_helper.dart';
import 'package:pos/utils/print/generate_receipt_payment_bytes.dart'; // sesuaikan / ganti dengan generator open nota
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:saver_gallery/saver_gallery.dart';

/// Tipe pembayaran yang baru saja dilakukan
enum OpenNotaPaymentType {
  addPayment, // Bayar sebagian
  closeNota, // Pelunasan / tutup nota
}

class OpenNotaPaymentSuccessPage extends StatefulWidget {
  /// Nota setelah pembayaran (sudah di-reload dari server)
  final OpenNota nota;

  /// Outlet untuk header struk
  final Outlet outlet;

  /// Pembayaran yang baru saja dilakukan
  final OpenNotaPayment latestPayment;

  /// Jenis operasi
  final OpenNotaPaymentType paymentType;

  const OpenNotaPaymentSuccessPage({
    Key? key,
    required this.nota,
    required this.outlet,
    required this.latestPayment,
    required this.paymentType,
  }) : super(key: key);

  @override
  State<OpenNotaPaymentSuccessPage> createState() =>
      _OpenNotaPaymentSuccessPageState();
}

class _OpenNotaPaymentSuccessPageState
    extends State<OpenNotaPaymentSuccessPage> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _isPrinting = false;
  bool _isDownloading = false;

  final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

  bool get _isClosed => widget.paymentType == OpenNotaPaymentType.closeNota;

  Color get _primaryColor =>
      _isClosed ? const Color(0xFF10B981) : const Color(0xFF00BCD4);

  Color get _progressColor {
    final p = widget.nota.paymentProgress;
    if (p >= 100) return const Color(0xFF10B981);
    if (p >= 60) return const Color(0xFFF59E0B);
    return Colors.red;
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _done();
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(_isClosed ? 'Nota Ditutup' : 'Pembayaran Berhasil'),
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildSuccessHeader(),
                    const SizedBox(height: 16),
                    RepaintBoundary(key: _receiptKey, child: _buildReceipt()),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
            _buildActionBar(),
          ],
        ),
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildSuccessHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _isClosed ? Icons.check_circle_rounded : Icons.payments_rounded,
              color: _primaryColor,
              size: 56,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isClosed ? 'Open Nota Ditutup!' : 'Pembayaran Diterima!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: _primaryColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.nota.transactionCode,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          // Jumlah yang baru dibayar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _primaryColor.withOpacity(0.25)),
            ),
            child: Column(
              children: [
                Text(
                  widget.latestPayment.paymentTypeLabel,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Text(
                  _currency.format(widget.latestPayment.amount),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.latestPayment.paymentMethodLabel,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          // Jika masih ada sisa (bukan tutup nota)
          if (!_isClosed && widget.nota.remainingPayment > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.amber[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber[200]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.pending_actions,
                    size: 16,
                    color: Colors.amber[700],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sisa: ${_currency.format(widget.nota.remainingPayment)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber[800],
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

  // ─── Receipt ──────────────────────────────────────────────────────────────

  Widget _buildReceipt() {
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

          // Info transaksi
          _buildInfoRow('Tanggal', _dateFormat.format(DateTime.now())),
          _buildInfoRow('No. Transaksi', widget.nota.transactionCode),
          if (widget.nota.customerName != null)
            _buildInfoRow('Customer', widget.nota.customerName!),
          if (widget.nota.tableNumber != null)
            _buildInfoRow('Meja', widget.nota.tableNumber!),
          _buildInfoRow(
            'Jenis Pembayaran',
            widget.latestPayment.paymentTypeLabel,
          ),
          _buildInfoRow('Metode', widget.latestPayment.paymentMethodLabel),

          const Divider(height: 32),

          // Items
          const Text(
            'Detail Pesanan',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...widget.nota.items.map((item) => _buildItemRow(item)),

          const Divider(height: 32),

          // ── Subtotal breakdown ─────────────────────────────────────────────
          _buildTotalRow('Subtotal', widget.nota.subtotal),
          if (widget.nota.discount > 0)
            _buildTotalRow('Diskon', -widget.nota.discount, isDiscount: true),
          if (widget.nota.taxAmount > 0)
            _buildTotalRow('Pajak', widget.nota.taxAmount),
          if (widget.nota.serviceChargeAmount > 0)
            _buildTotalRow('Service Charge', widget.nota.serviceChargeAmount),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1),
          const SizedBox(height: 8),

          // ── Total tagihan (prominent) ──────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Tagihan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              Text(
                _currency.format(widget.nota.totalAmount),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Ringkasan pembayaran — card terpisah ───────────────────────────
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              children: [
                // Header card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Ringkasan Pembayaran',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[600],
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                // Baris: DP / cicilan sebelumnya (amountPaid - latestPayment)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: _buildPaymentSummaryRow(
                    icon: Icons.history_rounded,
                    iconColor: Colors.blueGrey,
                    label: 'Dibayar Sebelumnya',
                    value: widget.nota.amountPaid - widget.latestPayment.amount,
                    valueColor: Colors.blueGrey[700]!,
                  ),
                ),

                // Divider tipis
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Divider(height: 1, color: Colors.grey[300]),
                ),

                // Baris: Pembayaran ini — highlight utama
                Container(
                  margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _primaryColor.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.payments_rounded,
                        size: 18,
                        color: _primaryColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pembayaran Ini'
                              ' (${widget.latestPayment.paymentTypeLabel})',
                              style: TextStyle(
                                fontSize: 11,
                                color: _primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              widget.latestPayment.paymentMethodLabel,
                              style: TextStyle(
                                fontSize: 10,
                                color: _primaryColor.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _currency.format(widget.latestPayment.amount),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: _primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Baris: Total sudah terbayar
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: _buildPaymentSummaryRow(
                    icon: Icons.check_circle_rounded,
                    iconColor: const Color(0xFF10B981),
                    label: 'Total Sudah Terbayar',
                    value: widget.nota.amountPaid,
                    valueColor: const Color(0xFF10B981),
                    isBold: true,
                  ),
                ),

                // Sisa tagihan — hanya tampil jika belum lunas
                if (widget.nota.remainingPayment > 0) ...[
                  Divider(
                    height: 1,
                    color: Colors.red[100],
                    indent: 14,
                    endIndent: 14,
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.pending_actions_rounded,
                          size: 18,
                          color: Colors.red[700],
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Sisa Tagihan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[700],
                            ),
                          ),
                        ),
                        Text(
                          _currency.format(widget.nota.remainingPayment),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Progress bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${widget.nota.paymentProgress.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _progressColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (widget.nota.paymentProgress / 100).clamp(
                            0.0,
                            1.0,
                          ),
                          minHeight: 8,
                          backgroundColor: Colors.grey[200],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _progressColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Status badge ───────────────────────────────────────────────────
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: BoxDecoration(
                color:
                    _isClosed
                        ? const Color(0xFF10B981).withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      _isClosed
                          ? const Color(0xFF10B981).withOpacity(0.5)
                          : Colors.orange.withOpacity(0.5),
                ),
              ),
              child: Text(
                _isClosed ? '✓ LUNAS' : '⏳ BELUM LUNAS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color:
                      _isClosed ? const Color(0xFF10B981) : Colors.orange[800],
                  letterSpacing: 1,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          Center(
            child: Text(
              'Terima Kasih',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[500],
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
            margin: const EdgeInsets.only(bottom: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                widget.outlet.image!,
                height: 56,
                width: 56,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        Text(
          widget.outlet.outletName,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        if (widget.outlet.streetAddress?.isNotEmpty == true) ...[
          const SizedBox(height: 2),
          Text(
            widget.outlet.streetAddress!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
        if (widget.outlet.noHp?.isNotEmpty == true) ...[
          const SizedBox(height: 2),
          Text(
            widget.outlet.noHp!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(dynamic item) {
    // item adalah CartItems dari OpenNota.items
    final name = item.getDisplayName?.call() ?? item.toString();
    final qty = item.quantity ?? 0;
    final price = item.totalHarga ?? item.subtotal ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${qty.toStringAsFixed(qty % 1 == 0 ? 0 : 2)}x',
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          Text(
            _currency.format(price),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    double value, {
    bool isBold = false,
    bool isDiscount = false,
    Color? color,
  }) {
    final textColor =
        color ?? (isDiscount ? const Color(0xFF10B981) : Colors.black87);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 14 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: textColor,
            ),
          ),
          Text(
            _currency.format(value.abs()),
            style: TextStyle(
              fontSize: isBold ? 14 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummaryRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required double value,
    required Color valueColor,
    bool isBold = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          _currency.format(value),
          style: TextStyle(
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  // ─── Action Bar ───────────────────────────────────────────────────────────

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (PlatformHelper.isMobileNative)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPrinting ? null : _printReceipt,
                  icon:
                      _isPrinting
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.print_rounded),
                  label: Text(_isPrinting ? 'Mencetak...' : 'Print'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: _primaryColor),
                    foregroundColor: _primaryColor,
                  ),
                ),
              ),
            if (PlatformHelper.isMobileNative) const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isDownloading ? null : _downloadReceipt,
                icon:
                    _isDownloading
                        ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.download_rounded),
                label: Text(_isDownloading ? 'Menyimpan...' : 'Download'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF10B981)),
                  foregroundColor: const Color(0xFF10B981),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _done,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Selesai'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Actions ──────────────────────────────────────────────────────────────

  void _done() {
    // Kembali ke halaman list open nota atau halaman sebelumnya
    // pop 2x: menutup halaman ini + OpenNotaDetailPage
    Navigator.of(context).pop(true);
    Navigator.of(context).pop(true);
  }

  Future<void> _printReceipt() async {
    setState(() => _isPrinting = true);
    try {
      final isConnected = await PrintBluetoothThermal.connectionStatus;
      if (!isConnected) {
        _showMessage('Printer tidak terhubung.', isError: true);
        if (mounted) {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
        }
        return;
      }

      // ── Gunakan generator khusus open nota ──────────────────────────────
      final bytes = await generateOpenNotaReceiptBytes(
        outlet: widget.outlet,
        nota: widget.nota,
        latestPayment: widget.latestPayment,
      );

      final result = await PrintBluetoothThermal.writeBytes(bytes);
      _showMessage(
        result ? 'Struk berhasil dicetak' : 'Gagal mencetak struk',
        isError: !result,
      );
    } catch (e) {
      _showMessage('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  Future<void> _downloadReceipt() async {
    setState(() => _isDownloading = true);
    try {
      final boundary =
          _receiptKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        _showMessage('Gagal mengambil struk', isError: true);
        return;
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        _showMessage('Gagal mengkonversi struk', isError: true);
        return;
      }

      final bytes = byteData.buffer.asUint8List();
      final fileName =
          'receipt_open_nota_${widget.nota.transactionCode}_${DateTime.now().millisecondsSinceEpoch}.png';

      if (!PlatformHelper.isWeb) {
        if (await Permission.storage.request().isGranted ||
            await Permission.photos.request().isGranted ||
            await Permission.mediaLibrary.request().isGranted) {
          await SaverGallery.saveImage(
            bytes,
            fileName: fileName,
            skipIfExists: false,
            androidRelativePath: 'Pictures/Hailpos',
          );
          _showMessage('Struk berhasil disimpan');
        } else {
          throw Exception('Izin penyimpanan ditolak');
        }
      }
    } catch (e) {
      _showMessage('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  void _showMessage(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
