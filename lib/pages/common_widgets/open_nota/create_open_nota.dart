import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/pages/common_widgets/pos/widgets/payment_success_widget.dart';
import 'package:pos/services/open_nota_services.dart';
import 'package:pos/services/payment_method_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/utils/print/receipt_layout_config.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';

class CreateOpenNotaPage extends StatefulWidget {
  final List<CartItems> cartItems;
  final List<FreeItem>? freeItems;
  final int paymentMethodId;
  final String paymentMethod;

  const CreateOpenNotaPage({
    Key? key,
    required this.cartItems,
    this.freeItems,
    required this.paymentMethodId,
    required this.paymentMethod,
  }) : super(key: key);

  @override
  State<CreateOpenNotaPage> createState() => _CreateOpenNotaPageState();
}

class _CreateOpenNotaPageState extends State<CreateOpenNotaPage> {
  final OpenNotaService openNotaService = OpenNotaService();
  final PaymentMethodService _paymentMethodService = PaymentMethodService();
  final MainServices services = MainServices();

  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _tableNumberController = TextEditingController();
  final _downPaymentController = TextEditingController();
  final _notesController = TextEditingController();

  List<PaymentMethod> _availablePaymentMethods = [];
  PaymentMethod? _selectedDpPaymentMethod;
  bool _loadingMethods = false;
  bool _isLoading = false;
  double promoItem = 0;
  double promoCart = 0;
  double totalAmount = 0;

  // Color scheme
  static const Color primaryCyan = Color(0xFF00BCD4);

  double get _downPayment =>
      double.tryParse(_downPaymentController.text.replaceAll('.', '')) ?? 0;

  double get _remaining => totalAmount - _downPayment;

  double itemPromoDiscountTier = 0;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();

    final posController = Provider.of<PosController>(context, listen: false);

    totalAmount = posController.grandTotal;
    promoItem = posController.totalItemPromo;
    promoCart = posController.cartLevelPromoDiscount ?? 0;

    double total = widget.cartItems.fold<double>(
      0,
      (sum, item) => sum + ((item.appliedTier?.price ?? 0) * item.quantity),
    );

    final double subtotal = (posController.subTotal);
    final double safeTotal = total;

    itemPromoDiscountTier = -(subtotal - safeTotal);

    setState(() {
      _tableNumberController.text = posController.selectedTableNumber ?? "";
    });
  }

  Future<void> _loadPaymentMethods() async {
    setState(() => _loadingMethods = true);
    try {
      final methods = await _paymentMethodService.getActivePaymentMethods();
      setState(() {
        _availablePaymentMethods =
            methods
                .where((m) => m.type != 'open_nota' && m.type != 'credit')
                .toList();
        _selectedDpPaymentMethod = methods.isNotEmpty ? methods.first : null;
        _loadingMethods = false;
      });
    } catch (e) {
      setState(() => _loadingMethods = false);
      _showError('Gagal memuat metode pembayaran: $e');
    }
  }

  Future<void> _createOpenNota() async {
    if (!_formKey.currentState!.validate()) return;

    if (_customerNameController.text.isEmpty) {
      _showError('Nama customer harus diisi');
      return;
    }

    // Jika ada DP, validasi payment method
    if (_downPayment > 0) {
      if (_selectedDpPaymentMethod == null) {
        _showError('Pilih metode pembayaran DP');
        return;
      }

      // Handle QRIS Static - Show QR & Confirm
      if (_selectedDpPaymentMethod!.type == 'qris_static') {
        final confirmed = await _showQrisStaticDialog();
        if (confirmed != true) return;
      }

      // Handle Bank Transfer - Show Bank Info & Confirm
      if (_selectedDpPaymentMethod!.type == 'bank_transfer') {
        final confirmed = await _showBankTransferDialog();
        if (confirmed != true) return;
      }
    }

    setState(() => _isLoading = true);
    try {
      final posController = Provider.of<PosController>(context, listen: false);

      final result = await openNotaService.createOpenNota(
        customerName: _customerNameController.text,
        orderType: posController.orderType,
        tableNumber:
            _tableNumberController.text.isEmpty
                ? null
                : _tableNumberController.text,
        items: widget.cartItems,
        freeItems: widget.freeItems,
        totalAmount: totalAmount,
        downPayment: _downPayment,
        paymentMethodId: widget.paymentMethodId,
        paymentMethod: widget.paymentMethod,
        paymentMethodPayment: _selectedDpPaymentMethod?.type ?? 'cash',
        bank:
            _selectedDpPaymentMethod?.type == 'bank_transfer'
                ? _selectedDpPaymentMethod?.bankName?.toLowerCase()
                : null,
        ewalletType:
            _selectedDpPaymentMethod?.type == 'e_wallet'
                ? _selectedDpPaymentMethod?.name.toLowerCase()
                : null,
        referenceNumber: null,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        cartPromoDiscount: posController.cartLevelPromoDiscount ?? 0,
      );

      // _showSuccess('Open nota berhasil dibuat');

      // CEK mounted setelah await
      if (!mounted) return;

      // Triple pop untuk kembali ke halaman utama
      if (mounted) Navigator.pop(context, true);
      if (mounted) Navigator.pop(context, true);

      if (result['success'] == true) {
        // Ambil outlet sebelum Navigator menghancurkan context
        final outlet = await services.getOutlet();
        if (!mounted) return;

        // Print kitchen receipt (sama seperti metode pembayaran lain)
        // await _printKitchenReceipt(result['data']['transaction'], outlet);

        if (!mounted) return;

        // HAPUS atau KOMENTARI dulu Future.delayed untuk tes
        // await Future.delayed(const Duration(milliseconds: 500));

        print('DEBUG: Mengecek Mounted...');
        if (!mounted) {
          print('DEBUG: WIDGET SUDAH TIDAK MOUNTED! Ini penyebabnya.');
          return;
        }

        print('kesini ga');
        // Navigate ke PaymentSuccessPage, bersihkan stack sampai Dashboard
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder:
                (_) => PaymentSuccessPage(
                  transactionData: {
                    'transaction': result['data'],
                  }, // ← wrap di sini
                  cartItems: widget.cartItems,
                  outlet: outlet!,
                ),
          ),
        );
      }
    } catch (e) {
      _showError('$e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<bool?> _showQrisStaticDialog() async {
    final qrImage = _selectedDpPaymentMethod?.qrImage;

    if (qrImage == null || qrImage.isEmpty) {
      _showError('QR Code tidak tersedia');
      return false;
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('QRIS - DP Open Nota'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tunjukkan QR Code ini ke customer:'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.network(
                    qrImage,
                    width: 250,
                    height: 250,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Column(
                        children: [
                          const Icon(Icons.error, size: 100, color: Colors.red),
                          Text("${stackTrace.toString()} ${error.toString()}"),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Jumlah DP: ${currencyFormat.format(_downPayment)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Apakah customer sudah melakukan pembayaran?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  'Ya, Sudah Bayar',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  Future<bool?> _showBankTransferDialog() async {
    final method = _selectedDpPaymentMethod!;
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text('Transfer Bank - ${method.bankName}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Informasi Rekening:'),
                const SizedBox(height: 16),
                _buildBankInfoRow('Bank', method.bankName ?? '-'),
                _buildBankInfoRow(
                  'Nomor Rekening',
                  method.accountNumber ?? '-',
                ),
                _buildBankInfoRow('Atas Nama', method.accountName ?? '-'),
                const Divider(height: 24),
                _buildBankInfoRow(
                  'Total Transfer DP',
                  currencyFormat.format(_downPayment),
                  isTotal: true,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Apakah customer sudah melakukan transfer?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  'Ya, Sudah Transfer',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildBankInfoRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.green : Colors.black87,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // void _showSuccess(String message) {
  //   if (!mounted) return;
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Row(
  //         children: [
  //           const Icon(Icons.check_circle, color: Colors.white),
  //           const SizedBox(width: 12),
  //           Expanded(child: Text(message)),
  //         ],
  //       ),
  //       backgroundColor: const Color(0xFF10B981),
  //       behavior: SnackBarBehavior.floating,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  //       margin: const EdgeInsets.all(16),
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Buat Open Nota',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryCyan,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildItemsCard(currencyFormat),
                const SizedBox(height: 16),
                _buildCustomerInfoCard(),
                const SizedBox(height: 16),
                _buildPaymentInfoCard(currencyFormat),
                const SizedBox(height: 16),
                _buildNotesCard(),
                const SizedBox(height: 16),
                _buildSummaryCard(currencyFormat),
                const SizedBox(height: 100),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: CircularProgressIndicator(
                  color: primaryCyan,
                  strokeWidth: 3,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildItemsCard(NumberFormat currencyFormat) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  'Items (${widget.cartItems.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B82F6),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...widget.cartItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: primaryCyan.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.quantity.toStringAsFixed(0)}x',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: primaryCyan,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.product.namaProduct,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          formatter(item.subtotal ?? 0),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 8),
                Divider(height: 1, color: Colors.grey[300]),
                const SizedBox(height: 12),
                if (itemPromoDiscountTier > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Promo Item', style: TextStyle()),
                      Text(
                        "-Rp${formatter(itemPromoDiscountTier)}",
                        style: const TextStyle(
                          // fontSize: 18,
                          // fontWeight: FontWeight.bold,
                          color: Colors.deepPurpleAccent,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 8),
                if (promoItem > 0)
                  if (promoItem > 0)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Promo Item', style: TextStyle()),
                        Text(
                          "-Rp${formatter(promoItem)}",
                          style: const TextStyle(
                            // fontSize: 18,
                            // fontWeight: FontWeight.bold,
                            color: Colors.deepPurpleAccent,
                          ),
                        ),
                      ],
                    ),

                const SizedBox(height: 8),

                if (promoCart > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Promo Belanja', style: TextStyle()),
                      Text(
                        "-Rp${formatter(promoCart)}",
                        style: const TextStyle(
                          // fontSize: 18,
                          // fontWeight: FontWeight.bold,
                          color: Colors.deepPurpleAccent,
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Rp${formatter(totalAmount)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: primaryCyan,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerInfoCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: const [
                Icon(Icons.person_outline, color: Color(0xFF10B981), size: 20),
                SizedBox(width: 12),
                Text(
                  'Informasi Customer',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  controller: _customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Customer *',
                    prefixIcon: Icon(Icons.person_outline, color: primaryCyan),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama customer harus diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tableNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Meja (Opsional)',
                    prefixIcon: Icon(
                      Icons.table_restaurant_outlined,
                      color: primaryCyan,
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentInfoCard(NumberFormat currencyFormat) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.payments_outlined,
                  color: Color(0xFFF59E0B),
                  size: 20,
                ),
                SizedBox(width: 12),
                Text(
                  'Informasi Pembayaran DP',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  controller: _downPaymentController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Down Payment (Opsional)',
                    prefixText: 'Rp ',
                    prefixIcon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: primaryCyan,
                    ),
                    border: const OutlineInputBorder(),
                    helperText: 'Maks: ${formatter(totalAmount)}',
                  ),
                  onChanged: (value) => setState(() {}),
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final amount = double.tryParse(value.replaceAll('.', ''));
                      if (amount == null || amount < 0) {
                        return 'Jumlah tidak valid';
                      }
                      if (amount > totalAmount) {
                        return 'DP tidak boleh lebih dari total';
                      }
                    }
                    return null;
                  },
                ),
                if (_downPayment > 0) ...[
                  const SizedBox(height: 16),
                  if (_loadingMethods)
                    const Center(child: CircularProgressIndicator())
                  else if (_availablePaymentMethods.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tidak ada metode pembayaran aktif',
                              style: TextStyle(color: Colors.orange[900]),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<PaymentMethod>(
                      value: _selectedDpPaymentMethod,
                      decoration: const InputDecoration(
                        labelText: 'Metode Pembayaran DP',
                        prefixIcon: Icon(
                          Icons.payment_rounded,
                          color: primaryCyan,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      isExpanded: true,
                      items:
                          _availablePaymentMethods.map((method) {
                            return DropdownMenuItem(
                              value: method,
                              child: Row(
                                children: [
                                  Icon(_getIconForType(method.type), size: 20),
                                  const SizedBox(width: 12),
                                  Text(method.name),
                                ],
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedDpPaymentMethod = value);
                      },
                    ),
                    if (_selectedDpPaymentMethod != null) ...[
                      const SizedBox(height: 16),
                      _buildPaymentMethodInfo(_selectedDpPaymentMethod!),
                    ],
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodInfo(PaymentMethod method) {
    final color = _getColorForType(method.type);

    String infoText = '';
    IconData infoIcon = Icons.info_outline;

    switch (method.type) {
      case 'cash':
        infoText = 'Pembayaran tunai langsung';
        infoIcon = Icons.money;
        break;
      case 'bank_transfer':
        infoText =
            'Transfer ke ${method.bankName}\n${method.accountNumber}\na/n ${method.accountName}';
        infoIcon = Icons.account_balance;
        break;
      case 'qris_static':
        infoText = 'QR Code akan ditampilkan (konfirmasi manual)';
        infoIcon = Icons.qr_code_2;
        break;
      case 'qris_dynamic':
        infoText = 'QR Code via Midtrans (verifikasi otomatis)';
        infoIcon = Icons.qr_code_scanner;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(infoIcon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              infoText,
              style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'cash':
        return Icons.payments;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'qris_static':
        return Icons.qr_code_2;
      case 'qris_dynamic':
        return Icons.qr_code_scanner;
      default:
        return Icons.payment;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'cash':
        return Colors.green;
      case 'bank_transfer':
        return Colors.blue;
      case 'qris_static':
      case 'qris_dynamic':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  Widget _buildNotesCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: const [
                Icon(Icons.notes_outlined, color: Colors.purple, size: 20),
                SizedBox(width: 12),
                Text(
                  'Catatan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Catatan (Opsional)',
                prefixIcon: Icon(Icons.edit_note_outlined, color: primaryCyan),
                border: OutlineInputBorder(),
                hintText: 'Tambahkan catatan jika diperlukan...',
              ),
              maxLines: 3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(NumberFormat currencyFormat) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryCyan.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.calculate_outlined, color: primaryCyan, size: 20),
              SizedBox(width: 8),
              Text(
                'Ringkasan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: primaryCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Tagihan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                "Rp ${formatter(totalAmount)}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (_downPayment > 0) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Down Payment', style: TextStyle(fontSize: 14)),
                Text(
                  "Rp ${formatter(_downPayment)}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Sisa Bayar',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  "Rp ${formatter(_remaining)}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton.icon(
          onPressed: _isLoading ? null : _createOpenNota,
          icon: const Icon(Icons.check_circle_rounded, size: 20),
          label: const Text(
            'Buat Open Nota',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _tableNumberController.dispose();
    _downPaymentController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<bool> _printKitchenReceipt(
    Map<String, dynamic> transaction,
    Outlet? outlet,
  ) async {
    try {
      final bool isConnected = await PrintBluetoothThermal.connectionStatus;

      if (!isConnected) {
        print('Printer not connected for kitchen receipt');
        return false;
      }

      List<int> bytes = await _generateKitchenReceiptBytes(transaction);

      // final outlet = await services.getOutlet();

      dynamic result = false;
      if (outlet?.printKitchenReceipt == true) {
        int totalCopies = outlet?.kitchenReceiptCopies ?? 0;

        if (totalCopies == 0) result = true;

        for (var i = 0; i < totalCopies; i++) {
          // Jalankan perintah cetak
          result = await PrintBluetoothThermal.writeBytes(bytes);

          // Logika Feedback (Opsional)
          print(
            "Mencetak lembar ke-${i + 1} dari $totalCopies. Status: $result",
          );

          // Jangan beri delay pada cetakan TERAKHIR agar fungsi cepat selesai
          if (i < totalCopies - 1) {
            await Future.delayed(const Duration(seconds: 2));
          }
        }
      } else {
        // Jika memang tidak perlu cetak kitchen, kita set result true agar tidak dianggap error
        result = true;
      }

      if (result) {
        print('Kitchen receipt printed successfully');
        return true;
      } else {
        print('Failed to print kitchen receipt');
        return false;
      }
    } catch (e) {
      print('Error printing kitchen receipt: ${e.toString()}');
      return false;
    }
  }

  Future<List<int>> _generateKitchenReceiptBytes(
    Map<String, dynamic> transaction,
  ) async {
    final posController = Provider.of<PosController>(context, listen: false);
    final now = DateTime.now();

    final widthStr = await storage.read(key: 'printer_width');
    final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

    final profile = await CapabilityProfile.load();
    final config = ReceiptLayoutConfig.fromPrinter(printerWidth);

    final generator = Generator(
      config.printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );

    List<int> bytes = [];

    bytes += generator.reset();

    // ================= HEADER =================
    bytes += generator.text('** KITCHEN ORDER **', styles: config.header);

    bytes += generator.text('');

    // Order Type
    final orderTypeText =
        posController.orderType.value == 'dine_in'
            ? 'DINE IN'
            : posController.orderType.value == 'take_away'
            ? 'TAKE AWAY'
            : 'NONE';

    bytes += generator.text(
      orderTypeText,
      styles: config.centerNormal.copyWith(bold: true),
    );

    bytes += generator.text('');

    // Queue Number

    bytes += generator.text(
      'Queue No : ${transaction['queue_number'] ?? "-"}',
      styles: config.centerNormal.copyWith(bold: true),
    );

    bytes += generator.text('');

    // Order Ticket
    final orderTicket =
        posController.orderType.value == 'dine_in'
            ? 'D-${transaction['queue_number'] ?? "-"}'
            : posController.orderType.value == 'take_away'
            ? 'T-${transaction['queue_number'] ?? "-"}'
            : 'NONE';

    bytes += generator.text('Order Ticket : $orderTicket', styles: config.bold);

    // Time
    bytes += generator.text(
      'Time : ${DateFormat('dd/MM/yyyy HH:mm').format(now)}',
      styles: config.normal,
    );

    bytes += generator.text(config.divider());
    bytes += generator.emptyLines(1);

    // ================= ITEMS =================
    for (var item in widget.cartItems) {
      final qtyText = item.quantity.toStringAsFixed(
        item.quantity.truncateToDouble() == item.quantity ? 0 : 2,
      );

      bytes += generator.text(
        '$qtyText x ${item.getDisplayName()}',
        styles: config.bold,
      );

      // Notes (jika mau dipakai lagi)
      // if (item.notes != null && item.notes!.isNotEmpty) {
      //   bytes += generator.text(
      //     'Note: ${item.notes}',
      //     styles: config.normal,
      //   );
      // }

      bytes += generator.text(config.divider());
    }

    // ================= FREE ITEMS =================
    final freeItems = posController.getFreeItems();
    if (freeItems.isNotEmpty) {
      bytes += generator.emptyLines(1);

      bytes += generator.text(
        '** FREE ITEMS **',
        styles: config.centerNormal.copyWith(bold: true),
      );

      bytes += generator.text(config.divider());

      for (var item in freeItems) {
        bytes += generator.text(
          '${item.quantity} x ${item.displayName} (FREE)',
          styles: config.bold,
        );
      }
    }

    // ================= FOOTER =================
    bytes += generator.emptyLines(1);
    bytes += generator.cut();

    return bytes;
  }
}
