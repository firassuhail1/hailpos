// ============================================================
// FILE: koreksi_kas_bottom_sheet.dart
// Letakkan file ini di folder yang sama dengan
// cashier_session_report_detail_page.dart
// atau di: lib/pages/common_widgets/cashier_session_report/
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/cashier_session_report_controller.dart';
import 'package:pos/models/CashierSessionReport.dart';

// ============================================================
// CARA PAKAI (di cashier_session_report_detail_page.dart):
//
// 1. Import file ini:
//    import 'koreksi_kas_bottom_sheet.dart';
//
// 2. Ganti method _showAdjustDialog(detail) yang lama
//    dengan method baru ini (tempel di dalam class _CashierSessionReportDetailPageState):
//
//    void _showAdjustSheet(CashierSessionDetail detail) {
//      showKoreksiKasSheet(
//        context: context,
//        detail: detail,
//        sessionId: widget.sessionId,
//      );
//    }
//
// 3. Di _buildAdjustButton, ganti:
//    onPressed: () => _showAdjustDialog(detail),
//    menjadi:
//    onPressed: () => _showAdjustSheet(detail),
//
// 4. Hapus atau komentari method _showAdjustDialog yang lama.
// ============================================================

/// Fungsi publik yang dipanggil dari luar.
/// Menggantikan showDialog lama.
void showKoreksiKasSheet({
  required BuildContext context,
  required CashierSessionDetail detail,
  required int sessionId,
}) {
  showModalBottomSheet(
    context: context,
    // ✅ KUNCI UTAMA: agar sheet bisa full-height & keyboard tidak menutupi
    isScrollControlled: true,
    // ✅ Gunakan root navigator agar sheet muncul di atas AppBar/BottomNav
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    // ✅ Animasi keyboard yang smooth
    builder:
        (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: _KoreksiKasSheet(detail: detail, sessionId: sessionId),
        ),
  );
}

// ============================================================
// Widget utama bottom sheet — dipisah agar:
// 1. Bisa punya State sendiri (untuk loading, focus, dll.)
// 2. Reusable & testable
// 3. Tidak inline di builder (praktik terbaik Flutter)
// ============================================================
class _KoreksiKasSheet extends StatefulWidget {
  final CashierSessionDetail detail;
  final int sessionId;

  const _KoreksiKasSheet({required this.detail, required this.sessionId});

  @override
  State<_KoreksiKasSheet> createState() => _KoreksiKasSheetState();
}

class _KoreksiKasSheetState extends State<_KoreksiKasSheet> {
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _amountFocus = FocusNode();
  final _reasonFocus = FocusNode();
  bool _isLoading = false;

  late final NumberFormat _currencyFormat;
  late final double _difference;
  late final bool _isNegative;

  @override
  void initState() {
    super.initState();
    _difference = widget.detail.cashSummary.cashDifference;
    _isNegative = _difference < 0;
    _currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    _amountFocus.dispose();
    _reasonFocus.dispose();
    super.dispose();
  }

  // ── Simpan ─────────────────────────────────────────────────
  Future<void> _onSimpan() async {
    // Validasi kosong
    if (_amountController.text.trim().isEmpty ||
        _reasonController.text.trim().isEmpty) {
      _showSnackBar(
        message: 'Semua field harus diisi',
        icon: Icons.warning_amber_rounded,
        color: Colors.orange[700]!,
      );
      return;
    }

    // Parse angka (hapus separator titik ribuan)
    final rawAmount = _amountController.text
        .replaceAll('.', '')
        .replaceAll(',', '');
    final amount = double.tryParse(rawAmount);

    if (amount == null) {
      _showSnackBar(
        message: 'Jumlah tidak valid',
        icon: Icons.error_outline,
        color: Colors.red[600]!,
      );
      return;
    }

    setState(() => _isLoading = true);

    // Tutup keyboard sebelum proses
    FocusScope.of(context).unfocus();

    final controller = context.read<CashierSessionReportController>();
    final success = await controller.adjustCashDifference(
      sessionId: widget.sessionId,
      correctEndingAmount: amount,
      adjustmentReason: _reasonController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    // Tutup sheet
    Navigator.pop(context);

    // Tampilkan hasil
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_outline : Icons.error_outline,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                success
                    ? 'Selisih kas berhasil dikoreksi'
                    : controller.errorMessage ?? 'Gagal melakukan koreksi',
              ),
            ),
          ],
        ),
        backgroundColor: success ? Colors.green[600] : Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSnackBar({
    required String message,
    required IconData icon,
    required Color color,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Text(message),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // ✅ Maksimal 90% layar — cukup untuk konten + tidak full screen
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildDragHandle(),
          _buildHeader(),
          // ✅ Scrollable body — aman untuk layar kecil
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                // ✅ Extra padding bawah agar tombol tidak tertutup gesture bar
                bottom: MediaQuery.of(context).padding.bottom + 24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputJumlah(),
                  const SizedBox(height: 16),
                  _buildInputAlasan(),
                  const SizedBox(height: 24),
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Drag handle ────────────────────────────────────────────
  Widget _buildDragHandle() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  // ── Header gradient ────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange[700]!, Colors.deepOrange[500]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Koreksi Selisih Kas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Chip selisih
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isNegative
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded,
                  color: Colors.white,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Text(
                  'Selisih: ${_currencyFormat.format(_difference)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Input jumlah ───────────────────────────────────────────
  Widget _buildInputJumlah() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Jumlah Kas Akhir yang Benar',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _amountController,
            focusNode: _amountFocus,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onSubmitted:
                (_) => FocusScope.of(context).requestFocus(_reasonFocus),
            inputFormatters: [
              CurrencyInputFormatter(
                thousandSeparator: ThousandSeparator.Period,
                mantissaLength: 0,
              ),
            ],
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(color: Colors.grey[400]),
              prefixIcon: Container(
                margin: const EdgeInsets.all(10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Rp',
                  style: TextStyle(
                    color: Colors.orange[700],
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Input alasan ───────────────────────────────────────────
  Widget _buildInputAlasan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Alasan Koreksi',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _reasonController,
            focusNode: _reasonFocus,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _onSimpan(),
            style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
            decoration: InputDecoration(
              hintText: 'Contoh: Ada uang yang tertinggal di laci...',
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
        ),
      ],
    );
  }

  // ── Tombol aksi ────────────────────────────────────────────
  Widget _buildActionButtons() {
    return Row(
      children: [
        // Batal
        Expanded(
          child: TextButton(
            onPressed: _isLoading ? null : () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: const Text(
              'Batal',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Simpan
        Expanded(
          flex: 2,
          child:
              _isLoading
                  ? Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.orange[700]!, Colors.deepOrange[500]!],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  )
                  : ElevatedButton(
                    onPressed: _onSimpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.orange[700]!,
                            Colors.deepOrange[500]!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        alignment: Alignment.center,
                        child: const Text(
                          'Simpan Koreksi',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
        ),
      ],
    );
  }
}
