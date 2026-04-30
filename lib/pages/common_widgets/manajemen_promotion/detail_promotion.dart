import 'package:flutter/material.dart';
import 'package:pos/models/Promotion.dart';
import 'package:intl/intl.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/promotion_form.dart';
import 'package:pos/services/promotion_services.dart';
import 'package:pos/utils/capitalize.dart';

class PromotionDetailPage extends StatefulWidget {
  final Promotion promotion;

  const PromotionDetailPage({Key? key, required this.promotion})
    : super(key: key);

  @override
  State<PromotionDetailPage> createState() => _PromotionDetailPageState();
}

class _PromotionDetailPageState extends State<PromotionDetailPage> {
  final PromotionServices _promotionServices = PromotionServices();
  late Promotion _promotion;
  bool _isLoading = true;
  Promotion? _promotionDetail;

  @override
  void initState() {
    super.initState();
    _promotion = widget.promotion;
    _loadPromotionDetail();
  }

  Future<void> _loadPromotionDetail() async {
    setState(() => _isLoading = true);

    try {
      final result = await _promotionServices.getPromotionDetail(_promotion.id);

      if (result['success']) {
        setState(() {
          _promotionDetail = result['data'];
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      setState(() => _isLoading = false);
      _showError('Gagal memuat detail promo');
    }
  }

  Future<void> _toggleStatus() async {
    try {
      final result = await _promotionServices.togglePromotionStatus(
        _promotion.id,
      );

      if (result['success']) {
        setState(() {
          _promotion.isActive = !_promotion.isActive;
        });
        _showSuccess(result['message']);
      } else {
        _showError(result['message']);
      }
    } catch (e) {
      _showError('Gagal mengubah status');
    }
  }

  Future<void> _deletePromotion() async {
    final confirm = await _showConfirmDialog(
      'Hapus Promo',
      'Apakah Anda yakin ingin menghapus promo "${_promotion.promotionName}"?',
    );

    if (confirm == true) {
      try {
        final result = await _promotionServices.deletePromotion(_promotion.id);

        if (result['success']) {
          _showSuccess(result['message']);
          Navigator.pop(context, true);
        } else {
          _showError(result['message']);
        }
      } catch (e) {
        _showError('Gagal menghapus promo');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isActive =
        _promotion.isActive &&
        now.isAfter(_promotion.startDate) &&
        now.isBefore(_promotion.endDate);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Detail Promo',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF00BCD4),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            itemBuilder:
                (context) => [
                  PopupMenuItem(
                    child: Row(
                      children: const [
                        Icon(Icons.edit, color: Color(0xFF00BCD4), size: 20),
                        SizedBox(width: 12),
                        Text('Edit'),
                      ],
                    ),
                    onTap: () async {
                      await Future.delayed(Duration.zero);
                      final result = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (_) => PromotionFormPage(promotion: _promotion),
                        ),
                      );
                      if (result == true) {
                        _loadPromotionDetail();
                      }
                    },
                  ),
                  PopupMenuItem(
                    child: Row(
                      children: [
                        Icon(
                          _promotion.isActive
                              ? Icons.toggle_on
                              : Icons.toggle_off,
                          color: const Color(0xFF00BCD4),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(_promotion.isActive ? 'Nonaktifkan' : 'Aktifkan'),
                      ],
                    ),
                    onTap: () => _toggleStatus(),
                  ),
                  PopupMenuItem(
                    child: Row(
                      children: const [
                        Icon(Icons.delete, color: Colors.red, size: 20),
                        SizedBox(width: 12),
                        Text('Hapus', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                    onTap: () => _deletePromotion(),
                  ),
                ],
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
              )
              : RefreshIndicator(
                color: const Color(0xFF00BCD4),
                onRefresh: _loadPromotionDetail,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildHeader(isActive),
                      _buildBasicInfo(),
                      _buildDiscountInfo(),
                      _buildDateTimeInfo(),
                      _buildUsageInfo(),
                      _buildApplicableItems(),
                      _buildEventInfo(),
                      _buildAdditionalSettings(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildHeader(bool isActive) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF00BCD4), Color(0xFF00ACC1)],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.discount,
              size: 48,
              color: _getTypeColor(_promotion.promotionType),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _promotion.promotionCode,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              _promotion.promotionName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF10B981) : Colors.grey[400],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isActive ? Icons.check_circle : Icons.cancel,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  isActive ? 'AKTIF' : 'NONAKTIF',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildBasicInfo() {
    return _buildSection(
      title: 'Informasi Dasar',
      icon: Icons.info_outline,
      child: Column(
        children: [
          _buildDetailRow('Kode Promo', _promotion.promotionCode),
          _buildDetailRow('Nama Promo', _promotion.promotionName),
          if (_promotion.description != null)
            _buildDetailRow('Deskripsi', _promotion.description!),
          _buildDetailRow(
            'Tipe Promo',
            _getTypeText(_promotion.promotionType),
            valueColor: _getTypeColor(_promotion.promotionType),
          ),
          _buildDetailRow(
            'Status',
            _promotion.isActive ? 'Aktif' : 'Nonaktif',
            valueColor:
                _promotion.isActive ? const Color(0xFF10B981) : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountInfo() {
    return _buildSection(
      title: 'Informasi Diskon',
      icon: Icons.local_offer,
      child: Column(
        children: [
          _buildDetailRow('Tipe Diskon', _getDiscountTypeText()),
          _buildDetailRow(
            'Nilai Diskon',
            _getDiscountText(),
            valueColor: const Color(0xFFF59E0B),
            isBold: true,
          ),
          if (_promotion.minimumPurchase != null)
            _buildDetailRow(
              'Minimal Belanja',
              'Rp ${NumberFormat('#,###').format(_promotion.minimumPurchase)}',
            ),
          if (_promotion.maximumDiscount != null)
            _buildDetailRow(
              'Maksimal Diskon',
              'Rp ${NumberFormat('#,###').format(_promotion.maximumDiscount)}',
            ),
        ],
      ),
    );
  }

  Widget _buildDateTimeInfo() {
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm');

    return _buildSection(
      title: 'Periode & Jadwal',
      icon: Icons.calendar_month,
      child: Column(
        children: [
          _buildDetailRow(
            'Tanggal Mulai',
            dateFormat.format(_promotion.startDate),
          ),
          _buildDetailRow(
            'Tanggal Selesai',
            dateFormat.format(_promotion.endDate),
          ),
          if (_promotionDetail?.applicableDays != null)
            _buildDetailRow(
              'Hari Berlaku',
              _getApplicableDaysText(_promotionDetail!.applicableDays ?? [0]),
            ),
          if (_promotionDetail?.applicableStartTime != null)
            _buildDetailRow(
              'Jam Berlaku',
              '${_promotionDetail!.applicableStartTime} - ${_promotionDetail!.applicableEndTime}',
            ),
        ],
      ),
    );
  }

  Widget _buildUsageInfo() {
    final usagePercentage =
        _promotion.usageLimit != null
            ? (_promotion.usageCount / _promotion.usageLimit!) * 100
            : 0.0;

    return _buildSection(
      title: 'Informasi Penggunaan',
      icon: Icons.analytics_outlined,
      child: Column(
        children: [
          if (_promotion.usageLimit != null) ...[
            _buildDetailRow(
              'Total Penggunaan',
              '${_promotion.usageCount} / ${_promotion.usageLimit}',
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Progress',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${usagePercentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 14,
                        color:
                            usagePercentage >= 100
                                ? Colors.red
                                : const Color(0xFF00BCD4),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: usagePercentage / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      usagePercentage >= 100
                          ? Colors.red
                          : const Color(0xFF00BCD4),
                    ),
                  ),
                ),
              ],
            ),
          ] else
            _buildDetailRow('Total Penggunaan', '${_promotion.usageCount}'),
          if (_promotionDetail?.usagePerCustomer != null)
            _buildDetailRow(
              'Limit per Pelanggan',
              '${_promotionDetail!.usagePerCustomer} kali',
            ),
        ],
      ),
    );
  }

  Widget _buildApplicableItems() {
    if (_promotionDetail == null) return const SizedBox.shrink();

    List<PromotionProduct>? products = _promotionDetail!.promotionProducts;
    final categories = _promotionDetail!.promotionCategories as List?;

    if ((products == null || products.isEmpty) &&
        (categories == null || categories.isEmpty)) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Produk/Kategori yang Berlaku',
      icon: Icons.shopping_bag_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (categories != null && categories.isNotEmpty) ...[
            const Text(
              'Kategori:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  categories.map((category) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF8B5CF6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF8B5CF6).withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        category['name_category'] ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF8B5CF6),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
          if (categories != null &&
              categories.isNotEmpty &&
              products != null &&
              products.isNotEmpty)
            const SizedBox(height: 16),
          if (products != null && products.isNotEmpty) ...[
            const Text(
              'Produk:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 8),
            ...products.map((product) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF3B82F6).withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        size: 20,
                        color: Color(0xFF3B82F6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${product.product?.namaProduct} ${product.variant != null ? product.variant?.variantName : ""}",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1A202C),
                            ),
                          ),
                          if (product.variant?.variantName != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              product.variant?.variantName ?? "",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                          if (product.buyQuantity != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Beli ${product.buyQuantity} Gratis ${product.getQuantity} ${product.freeProduct?.namaProduct.capitalize()} ${product.freeVariant?.variantName.capitalize() ?? ""}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFF59E0B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildEventInfo() {
    if (_promotionDetail == null) return const SizedBox.shrink();

    final eventType = _promotionDetail!.eventType;
    final eventName = _promotionDetail!.eventName;

    if (eventType == 'general' && eventName == null) {
      return const SizedBox.shrink();
    }

    return _buildSection(
      title: 'Informasi Event',
      icon: Icons.event,
      child: Column(
        children: [
          _buildDetailRow('Tipe Event', _getEventTypeText(eventType)),
          if (eventName != null) _buildDetailRow('Nama Event', eventName),
        ],
      ),
    );
  }

  Widget _buildAdditionalSettings() {
    if (_promotionDetail == null) return const SizedBox.shrink();

    return _buildSection(
      title: 'Pengaturan Tambahan',
      icon: Icons.settings_outlined,
      child: Column(
        children: [
          _buildDetailRow('Prioritas', '${_promotionDetail!.priority}'),
          _buildDetailRow(
            'Dapat Digabung',
            (_promotionDetail!.canStack) ? 'Ya' : 'Tidak',
            valueColor:
                (_promotionDetail!.canStack)
                    ? const Color(0xFF10B981)
                    : Colors.red,
          ),
          _buildDetailRow(
            'Tampil di POS',
            (_promotionDetail!.showOnPos) ? 'Ya' : 'Tidak',
            valueColor:
                (_promotionDetail!.showOnPos)
                    ? const Color(0xFF10B981)
                    : Colors.red,
          ),
          if (_promotionDetail!.createdBy != null)
            _buildDetailRow(
              'Dibuat oleh',
              _promotionDetail!.creator?.name.toString() ?? "-",
            ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00BCD4).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: const Color(0xFF00BCD4)),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: valueColor ?? const Color(0xFF1A202C),
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeText(String type) {
    switch (type) {
      case 'product':
        return 'Produk';
      case 'category':
        return 'Kategori';
      case 'cart':
        return 'Keranjang';
      case 'bundle':
        return 'Bundle';
      default:
        return type;
    }
  }

  String _getDiscountTypeText() {
    switch (_promotion.discountType) {
      case 'percentage':
        return 'Persentase';
      case 'fixed_amount':
        return 'Nominal Tetap';
      case 'buy_x_get_y':
        return 'Beli X Gratis Y';
      default:
        return _promotion.discountType;
    }
  }

  String _getDiscountText() {
    if (_promotion.discountType == 'percentage') {
      return '${_promotion.discountValue.toStringAsFixed(0)}%';
    } else if (_promotion.discountType == 'fixed_amount') {
      return 'Rp ${NumberFormat('#,###').format(_promotion.discountValue)}';
    } else {
      return 'Buy X Get Y';
    }
  }

  String _getEventTypeText(String? type) {
    switch (type) {
      case 'general':
        return 'Umum';
      case 'daily':
        return 'Harian';
      case 'weekly':
        return 'Mingguan';
      case 'monthly':
        return 'Bulanan';
      case 'event':
        return 'Event Khusus';
      case 'flash_sale':
        return 'Flash Sale';
      default:
        return type ?? 'Umum';
    }
  }

  String _getApplicableDaysText(List<int> days) {
    final dayNames = [
      'Minggu',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
    ];
    final selectedDays = days.map((day) => dayNames[day]).toList();

    if (selectedDays.length == 7) return 'Setiap Hari';
    return selectedDays.join(', ');
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'product':
        return const Color(0xFF3B82F6);
      case 'category':
        return const Color(0xFF8B5CF6);
      case 'cart':
        return const Color(0xFFF59E0B);
      case 'bundle':
        return const Color(0xFF10B981);
      default:
        return Colors.grey;
    }
  }

  Future<bool?> _showConfirmDialog(String title, String message) {
    return showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Row(
              children: const [
                Icon(Icons.warning, color: Colors.red, size: 24),
                SizedBox(width: 8),
                Text('Konfirmasi'),
              ],
            ),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
