// ============================================================
// FILE: cash_movement_sheet.dart
// Letakkan di: lib/pages/common_widgets/cashier_session_report/
// ============================================================
//
// CARA PAKAI — ganti _showCashMovementDialog di
// cashier_session_report_per_user.dart:
//
//   void _showCashMovementDialog(BuildContext context, String tipe) {
//     showCashMovementSheet(
//       context: context,
//       tipe: tipe,
//       attemptCashIn: widget.attemptCashIn,
//       attemptCashOut: widget.attemptCashOut,
//     );
//   }
//
// Lalu import file ini:
//   import 'cash_movement_sheet.dart';
//
// Hapus method _showCashMovementDialog lama beserta semua
// kode di dalamnya.
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:image_picker/image_picker.dart';

// ── Public entry point ─────────────────────────────────────────────────────

void showCashMovementSheet({
  required BuildContext context,
  required String tipe,
  required Future<void> Function(String?, String?, [File?]) attemptCashIn,
  required Future<void> Function(String?, String?, [File?, String?])
  attemptCashOut,
}) {
  // ✅ Satu bottom sheet untuk SEMUA kondisi: portrait, landscape, tablet.
  //
  // Kenapa tidak pakai Dialog untuk landscape?
  // Dialog tidak bisa keyboard-aware secara natural — butuh banyak patch.
  // Bottom sheet dengan isScrollControlled:true sudah handle semua kasus.
  //
  // Kenapa TIDAK ada Padding(viewInsets) di sini?
  // viewInsets ditangani di DALAM widget (_CashMovementSheet) via
  // MediaQuery, bukan di builder. Ini cara yang benar karena widget
  // bisa rebuild sendiri saat keyboard naik/turun.
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // ✅ wajib agar sheet bisa full height
    useRootNavigator: true, // ✅ muncul di atas BottomNav/AppBar
    backgroundColor: Colors.transparent,
    builder:
        (_) => _CashMovementSheet(
          tipe: tipe,
          attemptCashIn: attemptCashIn,
          attemptCashOut: attemptCashOut,
        ),
  );
}

// ── Shared state & logic (mixin) ───────────────────────────────────────────

mixin _CashMovementMixin<T extends StatefulWidget> on State<T> {
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();
  final amountFocus = FocusNode();
  final descFocus = FocusNode();
  final selectedImageNotifier = ValueNotifier<File?>(null);
  final selectedCategoryNotifier = ValueNotifier<String>('expense');
  bool isLoading = false;
  bool _isSubmitting = false;

  static const primaryColor = Color(0xFF06B6D4);
  static const lightCyan = Color(0xFFE0F2FE);
  static const darkCyan = Color(0xFF0891B2);

  final cashOutCategories = const [
    {
      'value': 'expense',
      'label': 'Pengeluaran Operasional',
      'icon': Icons.shopping_cart,
    },
    {
      'value': 'owner_withdrawal',
      'label': 'Penarikan Owner',
      'icon': Icons.account_balance_wallet,
    },
    {'value': 'other', 'label': 'Lainnya', 'icon': Icons.more_horiz},
  ];

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    amountFocus.dispose();
    descFocus.dispose();
    selectedImageNotifier.dispose();
    selectedCategoryNotifier.dispose();
    super.dispose();
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (file != null) selectedImageNotifier.value = File(file.path);
    } catch (_) {}
  }

  void showImageSourcePicker(BuildContext ctx) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Future.delayed(const Duration(milliseconds: 150));

    if (!mounted) return;

    showModalBottomSheet(
      context: ctx,
      useRootNavigator: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Pilih Sumber Gambar',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkCyan,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: lightCyan,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.camera_alt, color: primaryColor),
                    ),
                    title: const Text('Kamera'),
                    onTap: () {
                      Navigator.pop(ctx);
                      pickImage(ImageSource.camera);
                    },
                  ),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: lightCyan,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.photo_library,
                        color: primaryColor,
                      ),
                    ),
                    title: const Text('Galeri'),
                    onTap: () {
                      Navigator.pop(ctx);
                      pickImage(ImageSource.gallery);
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
    );
  }

  Future<void> onSimpan({
    required String tipe,
    required Future<void> Function(String?, String?, [File?]) attemptCashIn,
    required Future<void> Function(String?, String?, [File?, String?])
    attemptCashOut,
    required VoidCallback onSuccess,
  }) async {
    if (_isSubmitting) return;

    final cleanedAmount = amountController.text.replaceAll('.', '');
    if (cleanedAmount.isEmpty || cleanedAmount == '0') {
      return;
    }

    _isSubmitting = true;
    setState(() => isLoading = true);
    FocusScope.of(context).unfocus();

    try {
      if (tipe == 'in') {
        await attemptCashIn(
          cleanedAmount,
          descriptionController.text,
          selectedImageNotifier.value,
        );
      } else {
        await attemptCashOut(
          cleanedAmount,
          descriptionController.text,
          selectedImageNotifier.value,
          selectedCategoryNotifier.value,
        );
      }
      if (mounted) onSuccess();
    } catch (_) {
      if (mounted) setState(() => isLoading = false);
    } finally {
      _isSubmitting = false;
    }
  }

  // ── Shared UI pieces ──────────────────────────────────────

  Widget buildAmountField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Nominal'),
        const SizedBox(height: 8),
        TextField(
          controller: amountController,
          focusNode: amountFocus,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => FocusScope.of(context).requestFocus(descFocus),
          enabled: !isLoading,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          inputFormatters: [
            CurrencyInputFormatter(
              thousandSeparator: ThousandSeparator.Period,
              mantissaLength: 0,
            ),
          ],
          decoration: _inputDecoration(hint: '0', prefix: 'Rp '),
        ),
      ],
    );
  }

  Widget buildDescField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Keterangan'),
        const SizedBox(height: 8),
        TextField(
          controller: descriptionController,
          focusNode: descFocus,
          maxLines: 3,
          enabled: !isLoading,
          textInputAction: TextInputAction.done,
          style: const TextStyle(fontSize: 14),
          decoration: _inputDecoration(hint: 'Tambahkan keterangan (opsional)'),
        ),
      ],
    );
  }

  Widget buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Kategori'),
        const SizedBox(height: 8),
        ValueListenableBuilder<String>(
          valueListenable: selectedCategoryNotifier,
          builder: (_, selected, __) {
            return Container(
              decoration: BoxDecoration(
                color: lightCyan.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                children:
                    cashOutCategories.map((cat) {
                      final isSelected = selected == cat['value'];
                      final isLast = cat == cashOutCategories.last;
                      return InkWell(
                        onTap:
                            isLoading
                                ? null
                                : () =>
                                    selectedCategoryNotifier.value =
                                        cat['value'] as String,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? primaryColor.withOpacity(0.1)
                                    : Colors.transparent,
                            border: Border(
                              bottom:
                                  isLast
                                      ? BorderSide.none
                                      : BorderSide(
                                        color: Colors.grey[200]!,
                                        width: 0.5,
                                      ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                cat['icon'] as IconData,
                                color:
                                    isSelected
                                        ? primaryColor
                                        : Colors.grey[600],
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  cat['label'] as String,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                    color:
                                        isSelected
                                            ? primaryColor
                                            : Colors.grey[700],
                                  ),
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle,
                                  color: primaryColor,
                                  size: 22,
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget buildImagePicker(BuildContext ctx) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Bukti Foto Struk (Opsional)'),
        const SizedBox(height: 8),
        ValueListenableBuilder<File?>(
          valueListenable: selectedImageNotifier,
          builder: (_, image, __) {
            if (image == null) {
              return InkWell(
                onTap: isLoading ? null : () => showImageSourcePicker(ctx),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: lightCyan.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo,
                          color: primaryColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tambah Foto Bukti',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ketuk untuk memilih foto',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    image,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Row(
                    children: [
                      _imageActionButton(
                        icon: Icons.edit,
                        color: primaryColor,
                        onTap: () => showImageSourcePicker(ctx),
                      ),
                      const SizedBox(width: 8),
                      _imageActionButton(
                        icon: Icons.close,
                        color: Colors.red,
                        onTap: () => selectedImageNotifier.value = null,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget buildActionRow({
    required String tipe,
    required BuildContext ctx,
    required Future<void> Function(String?, String?, [File?]) attemptCashIn,
    required Future<void> Function(String?, String?, [File?, String?])
    attemptCashOut,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextButton(
            onPressed: isLoading ? null : () => Navigator.pop(ctx),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey[300]!, width: 1.5),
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
          flex: 2,
          child: ElevatedButton(
            onPressed:
                isLoading
                    ? null
                    : () => onSimpan(
                      tipe: tipe,
                      attemptCashIn: attemptCashIn,
                      attemptCashOut: attemptCashOut,
                      onSuccess: () => Navigator.pop(ctx),
                    ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: Colors.grey[300],
            ),
            child:
                isLoading
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                    : const Text(
                      'Simpan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
          ),
        ),
      ],
    );
  }

  // ── Private helpers ───────────────────────────────────────

  Widget _label(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: Colors.grey[700],
    ),
  );

  InputDecoration _inputDecoration({required String hint, String? prefix}) {
    return InputDecoration(
      prefixText: prefix,
      prefixStyle: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: darkCyan,
      ),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400]),
      filled: true,
      fillColor: lightCyan.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[200]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _imageActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, size: 20),
        color: color,
        onPressed: isLoading ? null : onTap,
      ),
    );
  }

  Widget buildHeader(bool isCashIn) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      decoration: const BoxDecoration(
        color: lightCyan,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
              isCashIn
                  ? Icons.arrow_downward_rounded
                  : Icons.arrow_upward_rounded,
              color: primaryColor,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Uang ${isCashIn ? 'Masuk' : 'Keluar'}',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: darkCyan,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Masukkan detail transaksi',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// LAYOUT A — Portrait Mobile: Bottom Sheet
// ═══════════════════════════════════════════════════════════════════════════

class _CashMovementSheet extends StatefulWidget {
  final String tipe;
  final Future<void> Function(String?, String?, [File?]) attemptCashIn;
  final Future<void> Function(String?, String?, [File?, String?])
  attemptCashOut;

  const _CashMovementSheet({
    required this.tipe,
    required this.attemptCashIn,
    required this.attemptCashOut,
  });

  @override
  State<_CashMovementSheet> createState() => _CashMovementSheetState();
}

class _CashMovementSheetState extends State<_CashMovementSheet>
    with _CashMovementMixin {
  // Apakah saat ini sedang focus di field input (amount/desc)
  bool _isInputFocused = false;
  bool _isDescFocused = false; // untuk sembunyikan amount saat desc aktif

  @override
  void initState() {
    super.initState();
    amountFocus.addListener(_onFocusChange);
    descFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    final focused = amountFocus.hasFocus || descFocus.hasFocus;
    final descFocused = descFocus.hasFocus;
    if (focused != _isInputFocused || descFocused != _isDescFocused) {
      setState(() {
        _isInputFocused = focused;
        _isDescFocused = descFocused;
      });
    }
  }

  @override
  void dispose() {
    amountFocus.removeListener(_onFocusChange);
    descFocus.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCashIn = widget.tipe == 'in';
    final mq = MediaQuery.of(context);
    final keyboardHeight = mq.viewInsets.bottom;
    final screenSize = mq.size;
    final isKeyboardVisible = keyboardHeight > 100;
    final isLandscape = screenSize.width > screenSize.height;
    final availableHeight =
        screenSize.height - keyboardHeight - mq.padding.top - mq.padding.bottom;
    final showHeader =
        !isKeyboardVisible && !isLandscape && availableHeight > 320;

    // Kolom kiri disembunyikan saat: landscape + keyboard muncul + field aktif
    // Ini yang membuat field input selalu visible — kolom kanan dapat full width
    final hideLeftColumn = isLandscape && isKeyboardVisible && _isInputFocused;

    return Container(
      constraints: BoxConstraints(maxHeight: screenSize.height * 0.92),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle ────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 2),
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // ── Header besar: hanya portrait + keyboard tidak muncul ───
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            child: showHeader ? buildHeader(isCashIn) : const SizedBox.shrink(),
          ),

          // ── Mini-title: tampil saat header collapse ─────────────────
          if (!showHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  // Tombol "← kembali" ke grid — hanya di landscape
                  // saat kolom kiri sedang tersembunyi
                  if (hideLeftColumn) ...[
                    InkWell(
                      onTap: () => FocusScope.of(context).unfocus(),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _CashMovementMixin.lightCyan,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_ios_rounded,
                              size: 12,
                              color: _CashMovementMixin.primaryColor,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Kembali',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _CashMovementMixin.primaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _CashMovementMixin.lightCyan,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isCashIn
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: _CashMovementMixin.primaryColor,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Uang ${isCashIn ? 'Masuk' : 'Keluar'}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _CashMovementMixin.darkCyan,
                    ),
                  ),
                ],
              ),
            ),

          // ── Body ───────────────────────────────────────────────────
          Flexible(
            child:
                isLandscape
                    ? _buildLandscapeGrid(
                      isCashIn,
                      hideLeftColumn,
                      isKeyboardVisible && _isDescFocused,
                    )
                    : _buildPortraitScroll(isCashIn),
          ),

          // ── Sticky footer ───────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(16, 12, 16, mq.padding.bottom + 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: buildActionRow(
              tipe: widget.tipe,
              ctx: context,
              attemptCashIn: widget.attemptCashIn,
              attemptCashOut: widget.attemptCashOut,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitScroll(bool isCashIn) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isCashIn) ...[
            buildCategorySelector(),
            const SizedBox(height: 16),
          ],
          buildAmountField(),
          const SizedBox(height: 16),
          buildDescField(),
          const SizedBox(height: 16),
          buildImagePicker(context),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildLandscapeGrid(
    bool isCashIn,
    bool hideLeftColumn,
    bool hideAmountField,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Kolom kiri: collapse saat field input aktif + keyboard ────
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width:
              hideLeftColumn ? 0 : (MediaQuery.of(context).size.width / 2) - 24,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            color: _CashMovementMixin.lightCyan.withOpacity(0.18),
            border:
                hideLeftColumn
                    ? null
                    : Border(right: BorderSide(color: Colors.grey[200]!)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isCashIn) ...[
                  buildCategorySelector(),
                  const SizedBox(height: 16),
                ],
                buildImagePicker(context),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),

        // ── Kolom kanan ───────────────────────────────────────────────
        // Saat desc fokus: amount disembunyikan → desc naik ke atas,
        // tidak perlu scroll, pasti visible
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Amount: disembunyikan saat desc aktif + keyboard
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child:
                      hideAmountField
                          ? const SizedBox.shrink()
                          : buildAmountField(),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  child:
                      hideAmountField
                          ? const SizedBox.shrink()
                          : const SizedBox(height: 16),
                ),
                buildDescField(),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
