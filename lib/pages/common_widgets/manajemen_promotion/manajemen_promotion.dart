import 'package:flutter/material.dart';
import 'package:pos/models/Promotion.dart';
import 'package:intl/intl.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/detail_promotion.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/promotion_form.dart';
import 'package:pos/services/promotion_services.dart';

class PromotionListPage extends StatefulWidget {
  const PromotionListPage({Key? key}) : super(key: key);

  @override
  State<PromotionListPage> createState() => _PromotionListPageState();
}

class _PromotionListPageState extends State<PromotionListPage> {
  final PromotionServices _promotionServices = PromotionServices();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Promotion> _promotions = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;

  bool _hasError = false;
  String _errorMessage = '';

  // Filters
  bool? _filterActive;
  String? _filterType;

  @override
  void initState() {
    super.initState();
    _loadPromotions();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      if (!_isLoading && _hasMore) {
        _loadMore();
      }
    }
  }

  Future<void> _loadPromotions({bool refresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _hasError = false;
      if (refresh) {
        _promotions = [];
        _currentPage = 1;
        _hasMore = true;
      }
    });

    try {
      final result = await _promotionServices.getAllPromotions(
        page: _currentPage,
        search:
            _searchController.text.isNotEmpty ? _searchController.text : null,
        isActive: _filterActive,
        promotionType: _filterType,
      );

      if (result['success']) {
        final data = result['data'];
        final List<dynamic> promotionsJson = data['data'];

        setState(() {
          if (refresh) {
            _promotions =
                promotionsJson.map((json) => Promotion.fromJson(json)).toList();
          } else {
            _promotions.addAll(
              promotionsJson.map((json) => Promotion.fromJson(json)),
            );
          }
          _hasMore = data['current_page'] < data['last_page'];
          _isLoading = false;
        });
      } else {
        // ✅ result['success'] == false juga harus set error
        setState(() {
          _isLoading = false;
          if (_promotions.isEmpty) {
            _hasError = true;
            _errorMessage = result['message'] ?? '';
          }
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        if (_promotions.isEmpty) {
          _hasError = true;
          _errorMessage = e.toString();
        } else {
          // Data lama masih ada, cukup snackbar
          _showError(e.toString());
        }
      });
    }
  }

  Future<void> _loadMore() async {
    _currentPage++;
    await _loadPromotions();
  }

  Future<void> _toggleStatus(Promotion promotion) async {
    try {
      final result = await _promotionServices.togglePromotionStatus(
        promotion.id,
      );

      if (result['success']) {
        setState(() {
          promotion.isActive = !promotion.isActive;
        });
        _showSuccess(result['message']);
      } else {
        _showError(result['message']);
      }
    } catch (e) {
      _showError('Gagal mengubah status');
    }
  }

  Future<void> _deletePromotion(Promotion promotion) async {
    final confirm = await _showConfirmDialog(
      'Hapus Promo',
      'Apakah Anda yakin ingin menghapus promo "${promotion.promotionName}"?',
    );

    if (confirm == true) {
      try {
        final result = await _promotionServices.deletePromotion(promotion.id);

        if (result['success']) {
          _showSuccess(result['message']);
          _loadPromotions(refresh: true);
        } else {
          _showError(result['message']);
        }
      } catch (e) {
        _showError('Gagal menghapus promo');
      }
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setDialogState) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  title: Row(
                    children: const [
                      Icon(
                        Icons.filter_list,
                        color: Color(0xFF00BCD4),
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Text('Filter Promo'),
                    ],
                  ),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildStatusChip('Semua', null, setDialogState),
                            _buildStatusChip('Aktif', true, setDialogState),
                            _buildStatusChip('Nonaktif', false, setDialogState),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Tipe Promo',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildTypeChip('Semua', null, setDialogState),
                            _buildTypeChip('Produk', 'product', setDialogState),
                            _buildTypeChip(
                              'Kategori',
                              'category',
                              setDialogState,
                            ),
                            _buildTypeChip('Keranjang', 'cart', setDialogState),
                            _buildTypeChip('Bundle', 'bundle', setDialogState),
                          ],
                        ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _filterActive = null;
                          _filterType = null;
                        });
                        Navigator.pop(context);
                        _loadPromotions(refresh: true);
                      },
                      child: const Text('Reset'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _loadPromotions(refresh: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00BCD4),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Terapkan'),
                    ),
                  ],
                ),
          ),
    );
  }

  Widget _buildStatusChip(
    String label,
    bool? value,
    StateSetter setDialogState,
  ) {
    final isSelected = _filterActive == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF00BCD4),
      backgroundColor: const Color(0xFFE0F2F1),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF00838F),
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (selected) {
        setDialogState(() => _filterActive = selected ? value : null);
      },
    );
  }

  Widget _buildTypeChip(
    String label,
    String? value,
    StateSetter setDialogState,
  ) {
    final isSelected = _filterType == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF00BCD4),
      backgroundColor: const Color(0xFFE0F2F1),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF00838F),
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (selected) {
        setDialogState(() => _filterType = selected ? value : null);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: CommonDrawer(currentRoute: 'promotion'),
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: const Color(0xFF00BCD4),
        onRefresh: () => _loadPromotions(refresh: true),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Search Bar
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(horizontal: 16),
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
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari kode atau nama promo...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xFF00BCD4),
                    ),
                    suffixIcon:
                        _searchController.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(
                                Icons.clear,
                                color: Color(0xFF6B7280),
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _loadPromotions(refresh: true);
                              },
                            )
                            : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onSubmitted: (_) => _loadPromotions(refresh: true),
                ),
              ),
            ),

            // Content
            if (_promotions.isEmpty && _isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
                ),
              )
            else if (_hasError && _promotions.isEmpty) // ✅ tambah kondisi ini
              SliverFillRemaining(child: _buildErrorState())
            else if (_promotions.isEmpty)
              SliverFillRemaining(child: _buildEmptyState())
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index == _promotions.length) {
                      if (!_hasMore) return const SizedBox.shrink();
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: CircularProgressIndicator(
                            color: Color(0xFF00BCD4),
                          ),
                        ),
                      );
                    }
                    return _buildPromotionCard(_promotions[index]);
                  }, childCount: _promotions.length + 1),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => PromotionFormPage()));
          if (result == true) {
            _loadPromotions(refresh: true);
          }
        },
        backgroundColor: const Color(0xFF00BCD4),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Buat Promo', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Manajemen Promo',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: Badge(
            isLabelVisible: _filterActive != null || _filterType != null,
            backgroundColor: Colors.red,
            child: const Icon(Icons.filter_list, color: Colors.white),
          ),
          onPressed: _showFilterDialog,
        ),
      ],
    );
  }

  Widget _buildPromotionCard(Promotion promotion) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final now = DateTime.now();
    final isActive =
        promotion.isActive &&
        now.isAfter(promotion.startDate) &&
        now.isBefore(promotion.endDate);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: InkWell(
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PromotionDetailPage(promotion: promotion),
            ),
          );
          if (result == true) {
            _loadPromotions(refresh: true);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getTypeColor(promotion.promotionType),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                promotion.promotionCode,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isActive
                                        ? const Color(0xFF10B981)
                                        : Colors.grey[400],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isActive
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isActive ? 'AKTIF' : 'NONAKTIF',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          promotion.promotionName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                        if (promotion.description != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            promotion.description!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert, color: Color(0xFF6B7280)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    itemBuilder:
                        (context) => [
                          PopupMenuItem(
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.edit,
                                  color: Color(0xFF00BCD4),
                                  size: 20,
                                ),
                                SizedBox(width: 12),
                                Text('Edit'),
                              ],
                            ),
                            onTap: () async {
                              await Future.delayed(Duration.zero);
                              final result = await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder:
                                      (_) => PromotionFormPage(
                                        promotion: promotion,
                                      ),
                                ),
                              );
                              if (result == true) {
                                _loadPromotions(refresh: true);
                              }
                            },
                          ),
                          PopupMenuItem(
                            child: Row(
                              children: [
                                Icon(
                                  promotion.isActive
                                      ? Icons.toggle_on
                                      : Icons.toggle_off,
                                  color: const Color(0xFF00BCD4),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  promotion.isActive
                                      ? 'Nonaktifkan'
                                      : 'Aktifkan',
                                ),
                              ],
                            ),
                            onTap: () => _toggleStatus(promotion),
                          ),
                          PopupMenuItem(
                            child: const Row(
                              children: [
                                Icon(Icons.delete, color: Colors.red, size: 20),
                                SizedBox(width: 12),
                                Text(
                                  'Hapus',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ],
                            ),
                            onTap: () => _deletePromotion(promotion),
                          ),
                        ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildInfoItem(
                            Icons.discount,
                            _getDiscountText(promotion),
                            const Color(0xFFF59E0B),
                          ),
                        ),
                        Expanded(
                          child: _buildInfoItem(
                            Icons.category,
                            _getTypeText(promotion.promotionType),
                            const Color(0xFF8B5CF6),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoItem(
                      Icons.calendar_today,
                      '${dateFormat.format(promotion.startDate)} - ${dateFormat.format(promotion.endDate)}',
                      const Color(0xFF3B82F6),
                    ),
                    if (promotion.usageLimit != null) ...[
                      const SizedBox(height: 12),
                      _buildInfoItem(
                        Icons.people,
                        'Digunakan: ${promotion.usageCount}/${promotion.usageLimit}',
                        const Color(0xFF10B981),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value:
                              promotion.usageLimit! > 0
                                  ? promotion.usageCount / promotion.usageLimit!
                                  : 0,
                          minHeight: 8,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            promotion.usageCount >= promotion.usageLimit!
                                ? Colors.red
                                : const Color(0xFF00BCD4),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF1A202C),
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.discount_outlined,
              size: 64,
              color: Color(0xFF00BCD4),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Belum ada promo',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap tombol "Buat Promo" untuk membuat promo baru',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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

  String _getDiscountText(Promotion promotion) {
    if (promotion.discountType == 'percentage') {
      return '${promotion.discountValue.toStringAsFixed(0)}% OFF';
    } else if (promotion.discountType == 'fixed_amount') {
      return 'Rp ${NumberFormat('#,###').format(promotion.discountValue)}';
    } else {
      return 'Buy X Get Y';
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
                Text('Hapus Promo'),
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

  Widget _buildErrorState() {
    final bool isOffline =
        _errorMessage.contains('SocketException') ||
        _errorMessage.contains('Failed host lookup') ||
        _errorMessage.contains('ClientException');

    final bool isTimeout =
        _errorMessage.contains('timeout') ||
        _errorMessage.contains('TimeoutException');

    final String title;
    final String message;
    final IconData icon;
    final Color iconColor;
    final Color bgColor;

    if (isOffline) {
      title = 'Tidak Ada Koneksi Internet';
      message = 'Periksa koneksi Wi-Fi atau data seluler Anda, lalu coba lagi.';
      icon = Icons.wifi_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else if (isTimeout) {
      title = 'Koneksi Timeout';
      message = 'Server terlalu lama merespons. Coba lagi beberapa saat.';
      icon = Icons.timer_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else {
      title = 'Gagal Memuat Data';
      message = 'Terjadi kesalahan pada server. Silakan coba lagi.';
      icon = Icons.cloud_off_rounded;
      iconColor = Colors.red[400]!;
      bgColor = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: bgColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: iconColor),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _loadPromotions(refresh: true),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BCD4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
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

  String _getFriendlyError(String error) {
    if (error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
    }
    if (error.contains('timeout') || error.contains('TimeoutException')) {
      return 'Koneksi timeout. Coba lagi beberapa saat.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  void _showError(String message) {
    final friendly = _getFriendlyError(message);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(child: Text(friendly)),
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        action: SnackBarAction(
          label: 'Coba Lagi',
          textColor: Colors.white,
          onPressed: () => _loadPromotions(refresh: true),
        ),
      ),
    );
  }
}
