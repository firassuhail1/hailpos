import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/refund.dart';
import 'package:pos/services/cashier_session_services.dart';
import 'package:pos/services/refund_services.dart';
import 'package:pos/utils/flushbar.dart';

class CreateRefundPage extends StatefulWidget {
  final int transactionId;
  final String transactionCode;

  const CreateRefundPage({
    Key? key,
    required this.transactionId,
    required this.transactionCode,
  }) : super(key: key);

  @override
  State<CreateRefundPage> createState() => _CreateRefundPageState();
}

class _CreateRefundPageState extends State<CreateRefundPage> {
  final TextEditingController _reasonController = TextEditingController();
  final RefundService _refundService = RefundService();

  RefundableCheck? refundableCheck;
  Map<int, double> selectedQuantities = {};
  Map<int, bool> selectedItems = {};
  bool restockInventory = false;
  bool isLoading = true;
  bool isSubmitting = false;
  String? error;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadRefundableCheck();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadRefundableCheck() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    try {
      final response = await _refundService.checkRefundable(
        widget.transactionId,
      );

      if (response['success'] == true) {
        final data = response['data'];
        refundableCheck = RefundableCheck.fromJson(data);

        // Initialize all items as selected by default
        for (var item in refundableCheck!.items) {
          selectedItems[item.transactionItemId] = true;
          selectedQuantities[item.transactionItemId] = item.remainingQuantity;
        }

        setState(() {
          isLoading = false;
        });
      } else {
        throw Exception(response['message'] ?? 'Failed to check refundable');
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  double _calculateTotalRefund() {
    if (refundableCheck == null) return 0;

    double subtotal = 0;
    selectedItems.forEach((itemId, isSelected) {
      if (isSelected) {
        final item = refundableCheck!.items.firstWhere(
          (i) => i.transactionItemId == itemId,
        );
        final qty = selectedQuantities[itemId] ?? 0;
        subtotal += qty * item.pricePerUnit;
      }
    });

    return subtotal;
  }

  int _getSelectedItemCount() {
    return selectedItems.values.where((v) => v).length;
  }

  void _submitRefund() async {
    FocusScope.of(context).unfocus();

    // Validation
    if (_getSelectedItemCount() == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pilih minimal 1 item untuk di-refund'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (refundableCheck!.settings.requireRefundReason &&
        _reasonController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Alasan refund wajib diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Confirm dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Konfirmasi Refund'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Apakah Anda yakin ingin melakukan refund?'),
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Refund:'),
                          Text(
                            currencyFormatter.format(_calculateTotalRefund()),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.cyan[700],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Jumlah Item:'),
                          Text(
                            '${_getSelectedItemCount()} item',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      if (restockInventory) ...[
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.inventory,
                              size: 16,
                              color: Colors.green,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Item akan dikembalikan ke stok',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Refund akan dibayarkan sesuai metode pembayaran yg digunakan',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                child: Text(
                  'Ya, Refund',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    // Build items for API
    final items = <Map<String, dynamic>>[];
    selectedItems.forEach((itemId, isSelected) {
      if (isSelected) {
        items.add({
          'transaction_item_id': itemId,
          'refund_quantity': selectedQuantities[itemId],
        });
      }
    });

    setState(() => isSubmitting = true);

    try {
      // Get cashier session ID (sesuaikan dengan cara Anda mendapatkannya)
      final cashierSession = await CashierSessionServices().getCashierSession();

      if (cashierSession == null) {
        flushbarV2(
          context,
          "Tidak ada sesi kasir / shift aktif.",
          Colors.red,
          Icons.warning,
        );
      } else {
        final response = await _refundService.createRefund(
          transactionId: widget.transactionId,
          cashierSessionId: cashierSession.id,
          items: items,
          restockInventory: restockInventory,
          reason:
              _reasonController.text.trim().isNotEmpty
                  ? _reasonController.text.trim()
                  : null,
          transactionCode: widget.transactionCode,
          cashierSessionLocalId: cashierSession.localId,
        );

        if (response['success'] == true) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response['message'] ?? 'Refund berhasil dibuat'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context, true); // Return true to reload transaction
          }
        } else {
          throw Exception(response['message'] ?? 'Gagal membuat refund');
        }
      }
    } catch (e) {
      if (mounted) {
        // Timeout = data mungkin sudah masuk, jangan bilang "gagal"
        if (e is TimeoutException ||
            e.toString().contains('TimeoutException')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Koneksi timeout. Silakan cek apakah refund sudah berhasil sebelum mencoba ulang.',
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 5),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        title: Text('Buat Refund'),
        elevation: 0,
      ),
      body:
          isLoading
              ? Center(child: CircularProgressIndicator(color: Colors.cyan))
              : error != null
              ? _buildErrorState()
              : refundableCheck?.canRefund == false
              ? _buildCannotRefundState()
              : _buildRefundForm(),
      bottomNavigationBar:
          refundableCheck?.canRefund == true ? _buildBottomBar() : null,
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text('Gagal memuat data', style: TextStyle(color: Colors.red)),
          SizedBox(height: 8),
          ElevatedButton(
            onPressed: _loadRefundableCheck,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
            child: Text('Coba Lagi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildCannotRefundState() {
    return Padding(
      padding: EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.block, size: 80, color: Colors.red),
          SizedBox(height: 24),
          Text(
            'Transaksi Tidak Dapat Di-refund',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          ...refundableCheck!.errors.map(
            (error) => Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.close, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
              minimumSize: Size(double.infinity, 48),
            ),
            child: Text('Kembali'),
          ),
        ],
      ),
    );
  }

  Widget _buildRefundForm() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTransactionInfo(),
          SizedBox(height: 16),
          _buildItemsSection(),
          SizedBox(height: 16),
          _buildRestockCheckbox(),
          SizedBox(height: 16),
          _buildReasonField(),
          SizedBox(height: 80), // Space for bottom bar
        ],
      ),
    );
  }

  Widget _buildTransactionInfo() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Transaksi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.cyan[700],
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.receipt, size: 20, color: Colors.grey[600]),
              SizedBox(width: 8),
              Text(
                widget.transactionCode,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.timer, size: 20, color: Colors.grey[600]),
              SizedBox(width: 8),
              Text(
                'Batas Refund: ${DateFormat('dd MMM yyyy', 'id').format(refundableCheck!.refundDeadline)}',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.money, size: 20, color: Colors.grey[600]),
              SizedBox(width: 8),
              Text(
                'Sisa yang dapat di-refund: ${currencyFormatter.format(refundableCheck!.remainingRefundableAmount)}',
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemsSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pilih Item untuk Di-refund',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan[700],
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    final allSelected = selectedItems.values.every((v) => v);
                    selectedItems.updateAll((key, value) => !allSelected);
                  });
                },
                child: Text(
                  selectedItems.values.every((v) => v)
                      ? 'Batal Semua'
                      : 'Pilih Semua',
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...refundableCheck!.items.map((item) => _buildItemCard(item)),
        ],
      ),
    );
  }

  Widget _buildItemCard(RefundableItem item) {
    final isSelected = selectedItems[item.transactionItemId] ?? false;
    final quantity =
        selectedQuantities[item.transactionItemId] ?? item.remainingQuantity;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected ? Colors.cyan.withOpacity(0.05) : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? Colors.cyan : Colors.grey[200]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isSelected,
                onChanged: (value) {
                  setState(() {
                    selectedItems[item.transactionItemId] = value ?? false;
                  });
                },
                activeColor: Colors.cyan,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    if (item.variantName != null) ...[
                      SizedBox(height: 2),
                      Text(
                        item.variantName!,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Tersedia: ${item.remainingQuantity} ${item.unitOfMeasure}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          currencyFormatter.format(item.pricePerUnit),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                currencyFormatter.format(quantity * item.pricePerUnit),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan[700],
                ),
              ),
            ],
          ),
          if (isSelected) ...[
            SizedBox(height: 12),
            Row(
              children: [
                Text(
                  'Qty Refund:',
                  style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                ),
                Spacer(),
                IconButton(
                  icon: Icon(Icons.remove_circle_outline),
                  onPressed:
                      quantity > 0.25
                          ? () {
                            setState(() {
                              selectedQuantities[item
                                  .transactionItemId] = (quantity -
                                      (item.unitOfMeasure == 'pcs' ? 1 : 0.25))
                                  .clamp(0, item.remainingQuantity);
                            });
                          }
                          : null,
                  color: Colors.cyan,
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.cyan),
                  ),
                  child: Text(
                    '$quantity ${item.unitOfMeasure}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan[700],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.add_circle_outline),
                  onPressed:
                      quantity < item.remainingQuantity
                          ? () {
                            setState(() {
                              selectedQuantities[item
                                  .transactionItemId] = (quantity +
                                      (item.unitOfMeasure == 'pcs' ? 1 : 0.25))
                                  .clamp(0, item.remainingQuantity);
                            });
                          }
                          : null,
                  color: Colors.cyan,
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRestockCheckbox() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: restockInventory,
            onChanged: (value) {
              setState(() => restockInventory = value ?? false);
            },
            activeColor: Colors.cyan,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kembalikan ke Inventory',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Item yang di-refund akan ditambahkan kembali ke stok',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonField() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Alasan Refund',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
              if (refundableCheck!.settings.requireRefundReason) ...[
                SizedBox(width: 4),
                Text('*', style: TextStyle(color: Colors.red, fontSize: 16)),
              ],
            ],
          ),
          SizedBox(height: 8),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(
              hintText: 'Contoh: Produk rusak, salah pesan, dll.',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.cyan, width: 2),
              ),
              contentPadding: EdgeInsets.all(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Refund',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      currencyFormatter.format(_calculateTotalRefund()),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan[700],
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_getSelectedItemCount()} item dipilih',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: isSubmitting ? null : _submitRefund,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child:
                  isSubmitting
                      ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : Text(
                        'Buat Refund',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
