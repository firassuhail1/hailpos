import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/models/Promotion.dart';
import 'package:intl/intl.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/widgets/buy1get1_widget.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/widgets/category_picker_widget.dart';
import 'package:pos/pages/common_widgets/manajemen_promotion/widgets/product_picker_widget.dart';
import 'package:pos/services/promotion_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/formatter.dart';

class PromotionFormPage extends StatefulWidget {
  final Promotion? promotion;

  const PromotionFormPage({Key? key, this.promotion}) : super(key: key);

  @override
  State<PromotionFormPage> createState() => _PromotionFormPageState();
}

class _PromotionFormPageState extends State<PromotionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final PromotionServices _promotionServices = PromotionServices();

  // Controllers
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _discountValueController = TextEditingController();
  final _minPurchaseController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  final _usageLimitController = TextEditingController();
  final _usagePerCustomerController = TextEditingController();
  final _eventNameController = TextEditingController();
  final _priorityController = TextEditingController();

  // Form Values
  String _promotionType = 'product';
  String _discountType = 'percentage';
  String _eventType = 'general';
  DateTime? _startDate;
  DateTime? _endDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  List<int> _applicableDays = [];
  bool _canStack = false;
  bool _showOnPos = true;
  bool _isActive = true;

  // RECURRING FIELDS
  bool _isRecurring = false;
  String _recurringType = 'weekly';
  List<int> _recurringWeekDays = [];
  List<int> _recurringMonthDates = [];
  List<Map<String, dynamic>> _recurringNthPatterns = [];
  List<Map<String, dynamic>> _recurringYearlyDates = [];

  // Product & Category Selection
  List<Map<String, dynamic>> _selectedProducts = [];
  List<int> _selectedCategories = [];

  bool _isLoading = false;
  bool _isLoadingDetail = false;
  bool get _isEdit => widget.promotion != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _loadPromotionDetail();
    }
  }

  Future<void> _loadPromotionDetail() async {
    setState(() => _isLoadingDetail = true);

    try {
      final result = await _promotionServices.getPromotionDetail(
        widget.promotion!.id,
      );

      if (result['success']) {
        final Promotion data = result['data'];
        _loadPromotionData(data);
      } else {
        _showError('Gagal memuat detail promo');
      }
    } catch (e) {
      _showError('Terjadi kesalahannn: $e');
    } finally {
      setState(() => _isLoadingDetail = false);
    }
  }

  void _loadPromotionData(Promotion data) {
    setState(() {
      _codeController.text = data.promotionCode;
      _nameController.text = data.promotionName;
      _descriptionController.text = data.description ?? '';
      _promotionType = data.promotionType;
      _discountType = data.discountType;
      _discountValueController.text = formatNumber(data.discountValue);
      _minPurchaseController.text = formatNumber(data.minimumPurchase);
      _maxDiscountController.text = formatNumber(data.maximumDiscount);
      _usageLimitController.text = data.usageLimit?.toString() ?? '';
      _usagePerCustomerController.text =
          data.usagePerCustomer?.toString() ?? '';

      try {
        String dateStr = data.startDate.toString().split(' ')[0];
        _startDate = DateTime.parse(dateStr);
      } catch (e) {
        _startDate = data.startDate.toLocal();
      }

      try {
        String dateStr = data.endDate.toString().split(' ')[0];
        _endDate = DateTime.parse(dateStr);
      } catch (e) {
        _endDate = data.endDate.toLocal();
      }

      if (data.applicableDays != null) {
        _applicableDays = List<int>.from(data.applicableDays as List<int>);
      }

      if (data.applicableStartTime != null) {
        final parts = data.applicableStartTime?.split(':');
        _startTime = TimeOfDay(
          hour: int.parse(parts![0]),
          minute: int.parse(parts[1]),
        );
      }

      if (data.applicableEndTime != null) {
        final parts = data.applicableEndTime?.split(':');
        _endTime = TimeOfDay(
          hour: int.parse(parts![0]),
          minute: int.parse(parts[1]),
        );
      }

      _eventType = data.eventType;
      _eventNameController.text = data.eventName ?? '';
      _priorityController.text = data.priority.toString();
      _canStack = data.canStack == 1 || data.canStack == true;
      _showOnPos = data.showOnPos == 1 || data.showOnPos == true;
      _isActive = data.isActive == 1 || data.isActive == true;

      _isRecurring = data.isRecurring == 1 || data.isRecurring == true;
      if (_isRecurring && data.recurrencePattern != null) {
        final pattern = data.recurrencePattern;
        final type = pattern?['type'] ?? 'weekly';
        _recurringType = type;

        switch (type) {
          case 'weekly':
            _recurringWeekDays = List<int>.from(pattern?['days'] ?? []);
            break;
          case 'monthly_dates':
            _recurringMonthDates = List<int>.from(pattern?['dates'] ?? []);
            break;
          case 'monthly_nth_weekday':
            _recurringNthPatterns = List<Map<String, dynamic>>.from(
              pattern?['patterns'] ?? [],
            );
            break;
          case 'yearly':
            _recurringYearlyDates = List<Map<String, dynamic>>.from(
              pattern?['dates'] ?? [],
            );
            break;
        }
      }

      if (data.promotionProducts != null &&
          (data.promotionProducts as List).isNotEmpty) {
        _selectedProducts =
            (data.promotionProducts ?? []).map((product) {
              final productMap = product;
              return {
                'product_id': productMap.product?.id,
                'product_name': productMap.product?.namaProduct,
                'variant_id': productMap.productVariantId,
                'variant_name': productMap.variant?.variantName,
                'image': productMap.product?.image,
                'price': productMap.product?.defaultSellingPrice ?? 0,
                if (_discountType == 'buy_x_get_y') ...{
                  'buy_quantity': productMap.buyQuantity,
                  'get_quantity': productMap.getQuantity,
                  'free_product_id': productMap.freeProductId,
                  'free_product_name': productMap.freeProductId,
                  'free_variant_id': productMap.freeVariantId,
                  'free_variant_name': productMap.freeVariantId,
                },
              };
            }).toList();
      }

      if (data.promotionCategories != null &&
          (data.promotionCategories ?? []).isNotEmpty) {
        _selectedCategories =
            (data.promotionCategories ?? []).map((cat) => cat.id).toList();
      }
    });
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _discountValueController.dispose();
    _minPurchaseController.dispose();
    _maxDiscountController.dispose();
    _usageLimitController.dispose();
    _usagePerCustomerController.dispose();
    _eventNameController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _endDate == null) {
      _showError('Tanggal mulai dan selesai harus diisi');
      return;
    }

    if (_isRecurring) {
      if (_recurringType == 'weekly' && _recurringWeekDays.isEmpty) {
        _showError('Pilih minimal 1 hari untuk recurring mingguan');
        return;
      }
      if (_recurringType == 'monthly_dates' && _recurringMonthDates.isEmpty) {
        _showError('Pilih minimal 1 tanggal untuk recurring bulanan');
        return;
      }
      if (_recurringType == 'monthly_nth_weekday' &&
          _recurringNthPatterns.isEmpty) {
        _showError('Tambah minimal 1 pattern untuk recurring bulanan');
        return;
      }
      if (_recurringType == 'yearly' && _recurringYearlyDates.isEmpty) {
        _showError('Tambah minimal 1 tanggal untuk recurring tahunan');
        return;
      }
    }

    // Validasi untuk tipe product dan bundle
    if (_promotionType == 'product' || _promotionType == 'bundle') {
      if (_selectedProducts.isEmpty) {
        _showError('Pilih minimal 1 produk untuk promo ini');
        return;
      }

      if (_discountType == 'buy_x_get_y') {
        for (var product in _selectedProducts) {
          if (product['buy_quantity'] == null ||
              product['get_quantity'] == null) {
            _showError('Lengkapi konfigurasi Buy X Get Y untuk semua produk');
            return;
          }
          if (product['free_product_id'] == null) {
            _showError('Pilih produk gratis untuk konfigurasi Buy X Get Y');
            return;
          }
        }
      }
    }
    // Validasi untuk tipe category
    else if (_promotionType == 'category') {
      if (_selectedCategories.isEmpty) {
        _showError('Pilih minimal 1 kategori untuk promo ini');
        return;
      }
    }
    // Untuk tipe cart, tidak perlu validasi produk/kategori
    // Cart type = promo berlaku untuk total belanja apapun

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic>? recurrencePattern;
      if (_isRecurring) {
        switch (_recurringType) {
          case 'daily':
            recurrencePattern = {'type': 'daily'};
            break;
          case 'weekly':
            recurrencePattern = {'type': 'weekly', 'days': _recurringWeekDays};
            break;
          case 'monthly_dates':
            recurrencePattern = {
              'type': 'monthly_dates',
              'dates': _recurringMonthDates,
            };
            break;
          case 'monthly_nth_weekday':
            recurrencePattern = {
              'type': 'monthly_nth_weekday',
              'patterns': _recurringNthPatterns,
            };
            break;
          case 'yearly':
            recurrencePattern = {
              'type': 'yearly',
              'dates': _recurringYearlyDates,
            };
            break;
        }
      }

      final outlet = await MainServices().getOutlet();

      final data = {
        'outlet_id': outlet?.id,
        'promotion_code': _codeController.text.toUpperCase(),
        'promotion_name': _nameController.text,
        'description':
            _descriptionController.text.isEmpty
                ? null
                : _descriptionController.text,
        'promotion_type': _promotionType,
        'discount_type': _discountType,

        // Discount value (null untuk buy_x_get_y karena dikonfigurasikan per produk)
        'discount_value':
            _discountType == 'buy_x_get_y'
                ? '0'
                : double.parse(
                  _discountValueController.text.replaceAll('.', ''),
                ).toInt().toString(),

        'minimum_purchase':
            _minPurchaseController.text.isEmpty
                ? null
                : double.parse(
                  _minPurchaseController.text.replaceAll('.', ''),
                ).toInt().toString(),

        'maximum_discount':
            _maxDiscountController.text.isEmpty
                ? null
                : double.parse(
                  _maxDiscountController.text.replaceAll('.', ''),
                ).toInt().toString(),

        'usage_limit':
            _usageLimitController.text.isEmpty
                ? null
                : int.parse(_usageLimitController.text),

        'usage_per_customer':
            _usagePerCustomerController.text.isEmpty
                ? null
                : int.parse(_usagePerCustomerController.text),

        'start_date': DateFormat('yyyy-MM-dd').format(_startDate!),
        'end_date': DateFormat('yyyy-MM-dd').format(_endDate!),
        'applicable_days': _applicableDays.isEmpty ? null : _applicableDays,

        'applicable_start_time':
            _startTime != null
                ? '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}'
                : null,

        'applicable_end_time':
            _endTime != null
                ? '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}'
                : null,

        'event_type': _eventType,
        'event_name':
            _eventNameController.text.isEmpty
                ? null
                : _eventNameController.text,

        'priority':
            _priorityController.text.isEmpty
                ? 0
                : int.parse(_priorityController.text),

        'can_stack': _canStack,
        'show_on_pos': _showOnPos,
        'is_active': _isActive,
        'is_recurring': _isRecurring,
        'recurrence_pattern': recurrencePattern,

        // Product IDs (null untuk cart type)
        'product_ids':
            _promotionType == 'cart'
                ? null
                : _selectedProducts.isEmpty
                ? []
                : _selectedProducts.map((product) {
                  Map<String, dynamic> productData = {
                    'product_id': product['product_id'],
                    'variant_id': product['variant_id'],
                  };

                  if (_discountType == 'buy_x_get_y') {
                    productData.addAll({
                      'buy_quantity': product['buy_quantity'],
                      'get_quantity': product['get_quantity'],
                      'free_product_id': product['free_product_id'],
                      'free_variant_id': product['free_variant_id'],
                    });
                  }

                  return productData;
                }).toList(),

        // Category IDs (null untuk cart type)
        'category_ids':
            _promotionType == 'cart'
                ? null
                : _selectedCategories.isEmpty
                ? null
                : _selectedCategories,
      };

      final result =
          _isEdit
              ? await _promotionServices.updatePromotion(
                widget.promotion!.id,
                data,
              )
              : await _promotionServices.createPromotion(data);

      setState(() => _isLoading = false);

      if (result['success']) {
        _showSuccess(result['message']);
        Navigator.pop(context, true);
      } else {
        _showError(result['message']);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Terjadi kesalahan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body:
          _isLoadingDetail
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF00BCD4)),
              )
              : _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        _isEdit ? 'Edit Promo' : 'Buat Promo Baru',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          )
        else
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: _submit,
          ),
      ],
    );
  }

  Widget _buildBody() {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildBasicInfoSection(),
          const SizedBox(height: 16),
          _buildPromotionTypeSection(),
          const SizedBox(height: 16),
          _buildDiscountSection(),
          const SizedBox(height: 16),
          _buildRecurringSection(),
          const SizedBox(height: 16),
          _buildDateTimeSection(),
          const SizedBox(height: 16),
          _buildLimitSection(),
          const SizedBox(height: 16),
          _buildEventSection(),
          const SizedBox(height: 16),
          _buildSettingsSection(),
          const SizedBox(height: 16),
          _buildApplicableItemsSection(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildBasicInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.info_outline, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Informasi Dasar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _codeController,
            decoration: InputDecoration(
              labelText: 'Kode Promo *',
              hintText: 'PROMO25',
              prefixIcon: const Icon(Icons.code, color: Color(0xFF00BCD4)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            textCapitalization: TextCapitalization.characters,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Kode promo harus diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: 'Nama Promo *',
              hintText: 'Diskon 25% untuk semua produk',
              prefixIcon: const Icon(Icons.label, color: Color(0xFF00BCD4)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Nama promo harus diisi';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            decoration: InputDecoration(
              labelText: 'Deskripsi',
              hintText: 'Deskripsi detail promo...',
              prefixIcon: const Icon(
                Icons.description,
                color: Color(0xFF00BCD4),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionTypeSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.category, color: Color(0xFF8B5CF6), size: 20),
              SizedBox(width: 8),
              Text(
                'Tipe Promo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _promotionType,
            decoration: InputDecoration(
              labelText: 'Tipe Promo *',
              prefixIcon: const Icon(Icons.list_alt, color: Color(0xFF8B5CF6)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: 'product',
                child: Text('Produk Tertentu'),
              ),
              DropdownMenuItem(value: 'category', child: Text('Kategori')),
              DropdownMenuItem(value: 'cart', child: Text('Total Belanja')),
              DropdownMenuItem(
                value: 'bundle',
                child: Text('Bundle (Buy X Get Y)'),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _promotionType = value!;

                // AUTO SET discount type untuk bundle
                if (_promotionType == 'bundle') {
                  _discountType = 'buy_x_get_y';
                } else if (_discountType == 'buy_x_get_y') {
                  // Reset ke percentage jika bukan bundle
                  _discountType = 'percentage';
                }
              });
            },
          ),

          // INFO CARD untuk Cart Type
          if (_promotionType == 'cart') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF3B82F6).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Color(0xFF3B82F6), size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Promo akan berlaku untuk total belanja tanpa memilih produk/kategori spesifik',
                      style: TextStyle(
                        color: Color(0xFF1E40AF),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // INFO CARD untuk Bundle Type
          if (_promotionType == 'bundle') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: const [
                  Icon(Icons.card_giftcard, color: Color(0xFFF59E0B), size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pilih produk, lalu konfigurasikan: beli berapa dapat berapa dan produk gratis apa',
                      style: TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 12,
                        height: 1.4,
                      ),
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

  Widget _buildDiscountSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.discount, color: Color(0xFFF59E0B), size: 20),
              SizedBox(width: 8),
              Text(
                'Pengaturan Diskon',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dropdown Discount Type (disabled untuk bundle)
          DropdownButtonFormField<String>(
            value: _discountType,
            decoration: InputDecoration(
              labelText: 'Tipe Diskon *',
              prefixIcon: const Icon(
                Icons.local_offer,
                color: Color(0xFFF59E0B),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
              // Disable jika bundle
              filled: _promotionType == 'bundle',
              fillColor: _promotionType == 'bundle' ? Colors.grey[100] : null,
            ),
            items: const [
              DropdownMenuItem(
                value: 'percentage',
                child: Text('Persentase (%)'),
              ),
              DropdownMenuItem(
                value: 'fixed_amount',
                child: Text('Nominal (Rp)'),
              ),
              DropdownMenuItem(
                value: 'buy_x_get_y',
                child: Text('Buy X Get Y'),
              ),
            ],
            onChanged:
                _promotionType == 'bundle'
                    ? null // Disabled untuk bundle
                    : (value) => setState(() => _discountType = value!),
          ),

          // Info untuk Buy X Get Y
          if (_discountType == 'buy_x_get_y') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Color(0xFFF59E0B), size: 18),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Nilai diskon tidak diperlukan untuk tipe Buy X Get Y. '
                      'Konfigurasikan di bagian produk.',
                      style: TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Input Discount Value (hide untuk buy_x_get_y)
          if (_discountType != 'buy_x_get_y') ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _discountValueController,
              decoration: InputDecoration(
                labelText:
                    _discountType == 'percentage'
                        ? 'Nilai Diskon (%) *'
                        : 'Nilai Diskon (Rp) *',
                hintText: _discountType == 'percentage' ? '25' : '50000',
                prefixIcon: const Icon(
                  Icons.monetization_on,
                  color: Color(0xFFF59E0B),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFF00BCD4),
                    width: 2,
                  ),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nilai diskon harus diisi';
                }
                return null;
              },
              inputFormatters: [
                CurrencyInputFormatter(
                  thousandSeparator: ThousandSeparator.Period,
                  mantissaLength: 0,
                ),
              ],
            ),
          ],

          // Max Discount (hanya untuk percentage)
          if (_discountType == 'percentage') ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _maxDiscountController,
              decoration: InputDecoration(
                labelText: 'Maksimal Diskon (Rp)',
                hintText: '100000',
                prefixIcon: const Icon(
                  Icons.money_off,
                  color: Color(0xFFF59E0B),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFF00BCD4),
                    width: 2,
                  ),
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                CurrencyInputFormatter(
                  thousandSeparator: ThousandSeparator.Period,
                  mantissaLength: 0,
                ),
              ],
            ),
          ],

          // Min Purchase (untuk semua type kecuali buy_x_get_y mungkin optional)
          if (_discountType != 'buy_x_get_y') ...[
            const SizedBox(height: 16),
            TextFormField(
              controller: _minPurchaseController,
              decoration: InputDecoration(
                labelText: 'Minimal Pembelian (Rp)',
                hintText: '50000',
                prefixIcon: const Icon(
                  Icons.shopping_basket,
                  color: Color(0xFFF59E0B),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFF00BCD4),
                    width: 2,
                  ),
                ),
              ),
              inputFormatters: [
                CurrencyInputFormatter(
                  thousandSeparator: ThousandSeparator.Period,
                  mantissaLength: 0,
                ),
              ],
              keyboardType: TextInputType.number,
            ),
          ],
        ],
      ),
    );
  }

  // 🆕 RECURRING SECTION
  Widget _buildRecurringSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.repeat, color: Color(0xFFEC4899), size: 20),
              SizedBox(width: 8),
              Text(
                'Promo Berulang (Recurring)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Aktifkan Promo Berulang'),
            subtitle: Text(
              _isRecurring
                  ? 'Promo akan berulang sesuai pola yang ditentukan'
                  : 'Promo hanya berlaku sekali dalam periode yang ditentukan',
              style: const TextStyle(fontSize: 12),
            ),
            value: _isRecurring,
            activeColor: const Color(0xFF00BCD4),
            onChanged: (value) => setState(() => _isRecurring = value),
            contentPadding: EdgeInsets.zero,
          ),
          if (_isRecurring) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _recurringType,
              decoration: InputDecoration(
                labelText: 'Pola Pengulangan *',
                prefixIcon: const Icon(Icons.sync, color: Color(0xFFEC4899)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xFF00BCD4),
                    width: 2,
                  ),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'daily', child: Text('Harian')),
                DropdownMenuItem(value: 'weekly', child: Text('Mingguan')),
                DropdownMenuItem(
                  value: 'monthly_dates',
                  child: Text('Bulanan (Tanggal Tertentu)'),
                ),
                DropdownMenuItem(
                  value: 'monthly_nth_weekday',
                  child: Text('Bulanan (Minggu Ke-N)'),
                ),
                DropdownMenuItem(value: 'yearly', child: Text('Tahunan')),
              ],
              onChanged: (value) {
                setState(() {
                  _recurringType = value!;
                  // Reset values when type changes
                  _recurringWeekDays = [];
                  _recurringMonthDates = [];
                  _recurringNthPatterns = [];
                  _recurringYearlyDates = [];
                });
              },
            ),
            const SizedBox(height: 16),
            _buildRecurringConfig(),
          ],
        ],
      ),
    );
  }

  Widget _buildRecurringConfig() {
    switch (_recurringType) {
      case 'daily':
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0FDF4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
          ),
          child: Row(
            children: const [
              Icon(Icons.check_circle, color: Color(0xFF10B981)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Promo akan aktif setiap hari dalam periode yang ditentukan',
                  style: TextStyle(color: Color(0xFF065F46), fontSize: 13),
                ),
              ),
            ],
          ),
        );

      case 'weekly':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Hari:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildRecurringDayChip('Min', 0),
                _buildRecurringDayChip('Sen', 1),
                _buildRecurringDayChip('Sel', 2),
                _buildRecurringDayChip('Rab', 3),
                _buildRecurringDayChip('Kam', 4),
                _buildRecurringDayChip('Jum', 5),
                _buildRecurringDayChip('Sab', 6),
              ],
            ),
          ],
        );

      case 'monthly_dates':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Tanggal (1-31):',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: List.generate(31, (index) {
                final date = index + 1;
                return _buildDateChip(date);
              }),
            ),
          ],
        );

      case 'monthly_nth_weekday':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pattern (contoh: First Friday):',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            ..._recurringNthPatterns.asMap().entries.map((entry) {
              final index = entry.key;
              final pattern = entry.value;
              return _buildNthPatternItem(index, pattern);
            }).toList(),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _addNthPattern,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Pattern'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEC4899),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        );

      case 'yearly':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tanggal Tahunan:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: Color(0xFF1A202C),
              ),
            ),
            const SizedBox(height: 12),
            ..._recurringYearlyDates.asMap().entries.map((entry) {
              final index = entry.key;
              final dateData = entry.value;
              return _buildYearlyDateItem(index, dateData);
            }).toList(),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _addYearlyDate,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah Tanggal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEC4899),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildRecurringDayChip(String label, int day) {
    final isSelected = _recurringWeekDays.contains(day);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFFEC4899),
      backgroundColor: const Color(0xFFFCE7F3),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFFBE185D),
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _recurringWeekDays.add(day);
          } else {
            _recurringWeekDays.remove(day);
          }
          _recurringWeekDays.sort();
        });
      },
    );
  }

  Widget _buildDateChip(int date) {
    final isSelected = _recurringMonthDates.contains(date);
    return InkWell(
      onTap: () {
        setState(() {
          if (isSelected) {
            _recurringMonthDates.remove(date);
          } else {
            _recurringMonthDates.add(date);
          }
          _recurringMonthDates.sort();
        });
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEC4899) : const Color(0xFFFCE7F3),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color:
                isSelected
                    ? const Color(0xFFEC4899)
                    : const Color(0xFFBE185D).withOpacity(0.3),
          ),
        ),
        child: Center(
          child: Text(
            date.toString(),
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFFBE185D),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNthPatternItem(int index, Map<String, dynamic> pattern) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE7F3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEC4899).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: pattern['nth'],
              decoration: InputDecoration(
                labelText: 'Ke-',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'first', child: Text('Pertama')),
                DropdownMenuItem(value: 'second', child: Text('Kedua')),
                DropdownMenuItem(value: 'third', child: Text('Ketiga')),
                DropdownMenuItem(value: 'fourth', child: Text('Keempat')),
                DropdownMenuItem(value: 'last', child: Text('Terakhir')),
              ],
              onChanged: (value) {
                setState(() {
                  _recurringNthPatterns[index]['nth'] = value;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<int>(
              value: pattern['day'],
              decoration: InputDecoration(
                labelText: 'Hari',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Minggu')),
                DropdownMenuItem(value: 1, child: Text('Senin')),
                DropdownMenuItem(value: 2, child: Text('Selasa')),
                DropdownMenuItem(value: 3, child: Text('Rabu')),
                DropdownMenuItem(value: 4, child: Text('Kamis')),
                DropdownMenuItem(value: 5, child: Text('Jumat')),
                DropdownMenuItem(value: 6, child: Text('Sabtu')),
              ],
              onChanged: (value) {
                setState(() {
                  _recurringNthPatterns[index]['day'] = value;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () {
              setState(() {
                _recurringNthPatterns.removeAt(index);
              });
            },
          ),
        ],
      ),
    );
  }

  void _addNthPattern() {
    setState(() {
      _recurringNthPatterns.add({
        'nth': 'first',
        'day': 1, // Monday
      });
    });
  }

  Widget _buildYearlyDateItem(int index, Map<String, dynamic> dateData) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE7F3),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEC4899).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<int>(
              value: dateData['month'],
              decoration: InputDecoration(
                labelText: 'Bulan',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 1, child: Text('Januari')),
                DropdownMenuItem(value: 2, child: Text('Februari')),
                DropdownMenuItem(value: 3, child: Text('Maret')),
                DropdownMenuItem(value: 4, child: Text('April')),
                DropdownMenuItem(value: 5, child: Text('Mei')),
                DropdownMenuItem(value: 6, child: Text('Juni')),
                DropdownMenuItem(value: 7, child: Text('Juli')),
                DropdownMenuItem(value: 8, child: Text('Agustus')),
                DropdownMenuItem(value: 9, child: Text('September')),
                DropdownMenuItem(value: 10, child: Text('Oktober')),
                DropdownMenuItem(value: 11, child: Text('November')),
                DropdownMenuItem(value: 12, child: Text('Desember')),
              ],
              onChanged: (value) {
                setState(() {
                  _recurringYearlyDates[index]['month'] = value;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<int>(
              value: dateData['day'],
              decoration: InputDecoration(
                labelText: 'Tanggal',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              items: List.generate(
                31,
                (index) => DropdownMenuItem(
                  value: index + 1,
                  child: Text((index + 1).toString()),
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _recurringYearlyDates[index]['day'] = value;
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () {
              setState(() {
                _recurringYearlyDates.removeAt(index);
              });
            },
          ),
        ],
      ),
    );
  }

  void _addYearlyDate() {
    setState(() {
      _recurringYearlyDates.add({
        'month': 1, // January
        'day': 1,
      });
    });
  }

  String _buildWarningMessage() {
    final days = _applicableDays
        .map((day) {
          const dayNames = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
          return dayNames[day];
        })
        .join(', ');

    if (_recurringType == 'monthly_dates') {
      final dates = _recurringMonthDates.join(', ');
      return 'Promo hanya akan aktif jika tanggal $dates jatuh di hari: $days. '
          'Contoh: Jika tanggal 18 jatuh di hari Kamis, tapi filter hanya Rabu, '
          'maka promo TIDAK akan aktif di tanggal 18 tersebut.';
    } else if (_recurringType == 'monthly_nth_weekday') {
      return 'Promo hanya akan aktif jika pattern yang dipilih (misal: First Friday) '
          'jatuh di hari: $days.';
    } else if (_recurringType == 'yearly') {
      return 'Promo hanya akan aktif jika tanggal tahunan yang dipilih '
          'jatuh di hari: $days.';
    }
    return '';
  }

  Widget _buildDateTimeSection() {
    final dateFormat = DateFormat('dd MMM yyyy');
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                color: Color(0xFF3B82F6),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isRecurring ? 'Periode Aktif Recurring' : 'Periode Promo',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          if (_isRecurring) ...[
            const SizedBox(height: 8),
            Text(
              'Tentukan periode dimana promo recurring akan aktif',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
          const SizedBox(height: 16),
          InkWell(
            onTap: () async {
              final now = DateTime.now();
              final initialDate =
                  _startDate != null && _startDate!.isBefore(now)
                      ? now
                      : (_startDate ?? now);

              final date = await showDatePicker(
                context: context,
                initialDate: initialDate, // ✅ sudah di-clamp
                firstDate: now,
                lastDate: now.add(const Duration(days: 365 * 3)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF00BCD4),
                        onPrimary: Colors.white,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                setState(() => _startDate = date);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event, color: Color(0xFF3B82F6)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Mulai *',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _startDate != null
                              ? dateFormat.format(_startDate!)
                              : 'Pilih tanggal',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () async {
              final now = DateTime.now();
              final firstDate =
                  _startDate != null && _startDate!.isBefore(now)
                      ? now
                      : (_startDate ?? now);

              final initialDate =
                  _endDate != null && _endDate!.isBefore(firstDate)
                      ? firstDate
                      : (_endDate ?? firstDate);

              final date = await showDatePicker(
                context: context,
                initialDate: initialDate, // ✅ sudah di-clamp
                firstDate: firstDate, // ✅ sudah di-clamp
                lastDate: now.add(const Duration(days: 365 * 3)),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF00BCD4),
                        onPrimary: Colors.white,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                setState(() => _endDate = date);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_available, color: Color(0xFF3B82F6)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal Selesai *',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _endDate != null
                              ? dateFormat.format(_endDate!)
                              : 'Pilih tanggal',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1A202C),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Color(0xFF6B7280),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Filter Hari (Opsional)',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _isRecurring
                ? 'Filter tambahan untuk membatasi hari dalam recurring'
                : 'Batasi promo hanya pada hari tertentu',
            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildDayChip('Min', 0),
              _buildDayChip('Sen', 1),
              _buildDayChip('Sel', 2),
              _buildDayChip('Rab', 3),
              _buildDayChip('Kam', 4),
              _buildDayChip('Jum', 5),
              _buildDayChip('Sab', 6),
            ],
          ),
          // 🆕 WARNING untuk kombinasi recurring + filter hari
          if (_isRecurring &&
              _applicableDays.isNotEmpty &&
              (_recurringType == 'monthly_dates' ||
                  _recurringType == 'monthly_nth_weekday' ||
                  _recurringType == 'yearly')) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange[700],
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Perhatian: Kombinasi Filter',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[900],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _buildWarningMessage(),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.orange[800],
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          const Text(
            'Jam Berlaku (Opsional)',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF1A202C),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _startTime ?? TimeOfDay.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: Color(0xFF00BCD4),
                              onPrimary: Colors.white,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setState(() => _startTime = time);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Color(0xFF3B82F6),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jam Mulai',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _startTime?.format(context) ?? 'Pilih jam',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1A202C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: _endTime ?? TimeOfDay.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: Color(0xFF00BCD4),
                              onPrimary: Colors.white,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (time != null) {
                      setState(() => _endTime = time);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time_filled,
                          color: Color(0xFF3B82F6),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Jam Selesai',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _endTime?.format(context) ?? 'Pilih jam',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1A202C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDayChip(String label, int day) {
    final isSelected = _applicableDays.contains(day);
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
        setState(() {
          if (selected) {
            _applicableDays.add(day);
          } else {
            _applicableDays.remove(day);
          }
          _applicableDays.sort();
        });
      },
    );
  }

  Widget _buildLimitSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(
                Icons.confirmation_number,
                color: Color(0xFF10B981),
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Batasan Penggunaan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _usageLimitController,
            decoration: InputDecoration(
              labelText: 'Total Limit Penggunaan',
              hintText: '100 (kosongkan jika unlimited)',
              prefixIcon: const Icon(
                Icons.confirmation_number,
                color: Color(0xFF10B981),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _usagePerCustomerController,
            decoration: InputDecoration(
              labelText: 'Limit per Customer',
              hintText: '1 (kosongkan jika unlimited)',
              prefixIcon: const Icon(Icons.person, color: Color(0xFF10B981)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildEventSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.event_note, color: Color(0xFF8B5CF6), size: 20),
              SizedBox(width: 8),
              Text(
                'Event & Prioritas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _priorityController,
            decoration: InputDecoration(
              labelText: 'Prioritas',
              hintText: '0 (semakin tinggi, semakin prioritas)',
              prefixIcon: const Icon(
                Icons.priority_high,
                color: Color(0xFF8B5CF6),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xFF00BCD4),
                  width: 2,
                ),
              ),
            ),
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.settings, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Pengaturan Lainnya',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Bisa Digabung dengan Promo Lain'),
            subtitle: const Text(
              'Izinkan promo ini digunakan bersamaan dengan promo lain',
              style: TextStyle(fontSize: 12),
            ),
            value: _canStack,
            activeColor: const Color(0xFF00BCD4),
            onChanged: (value) => setState(() => _canStack = value),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Tampilkan di POS'),
            subtitle: const Text(
              'Promo akan muncul di aplikasi kasir',
              style: TextStyle(fontSize: 12),
            ),
            value: _showOnPos,
            activeColor: const Color(0xFF00BCD4),
            onChanged: (value) => setState(() => _showOnPos = value),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Status Aktif'),
            subtitle: const Text(
              'Aktifkan promo ini',
              style: TextStyle(fontSize: 12),
            ),
            value: _isActive,
            activeColor: const Color(0xFF00BCD4),
            onChanged: (value) => setState(() => _isActive = value),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildApplicableItemsSection() {
    // Jangan tampilkan section ini untuk cart type
    if (_promotionType == 'cart') {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: const [
              Icon(Icons.inventory_2, color: Color(0xFF3B82F6), size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Produk & Kategori yang Berlaku',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih produk atau kategori yang berlaku untuk promo ini',
            style: TextStyle(color: Colors.grey[600], fontSize: 12),
          ),
          const SizedBox(height: 16),

          // Product Selection (untuk product dan bundle type)
          if (_promotionType == 'product' || _promotionType == 'bundle') ...[
            if (_discountType == 'buy_x_get_y')
              Column(
                children: [
                  ..._selectedProducts.map((productData) {
                    return BuyXGetYConfigWidget(
                      productData: productData,
                      onConfigUpdated: (updatedData) {
                        setState(() {
                          final index = _selectedProducts.indexWhere(
                            (p) =>
                                p['product_id'] == updatedData['product_id'] &&
                                p['variant_id'] == updatedData['variant_id'],
                          );
                          if (index >= 0) {
                            _selectedProducts[index] = updatedData;
                          }
                        });
                      },
                    );
                  }).toList(),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _openProductPicker,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Produk Buy X Get Y'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      backgroundColor: const Color(0xFF00BCD4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  if (_selectedProducts.isNotEmpty) ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _selectedProducts.length,
                      itemBuilder: (context, index) {
                        final product = _selectedProducts[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child:
                                  product['image'] != null
                                      ? Image.network(
                                        product['image'],
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (_, __, ___) => Container(
                                              width: 50,
                                              height: 50,
                                              color: Colors.grey[300],
                                              child: const Icon(
                                                Icons.inventory_2,
                                              ),
                                            ),
                                      )
                                      : Container(
                                        width: 50,
                                        height: 50,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.inventory_2),
                                      ),
                            ),
                            title: Text(
                              product['product_name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle:
                                product['variant_name'] != null
                                    ? Text(
                                      product['variant_name'],
                                      style: const TextStyle(fontSize: 12),
                                    )
                                    : null,
                            trailing: IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () {
                                setState(() {
                                  _selectedProducts.removeAt(index);
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  ElevatedButton.icon(
                    onPressed: _openProductPicker,
                    icon: const Icon(Icons.add),
                    label: Text('Pilih Produk (${_selectedProducts.length})'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      backgroundColor: const Color(0xFF00BCD4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
          ],

          // Category Selection (untuk category type)
          if (_promotionType == 'category') ...[
            if (_selectedCategories.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF10B981)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${_selectedCategories.length} kategori dipilih',
                        style: const TextStyle(
                          color: Color(0xFF065F46),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton.icon(
              onPressed: _openCategoryPicker,
              icon: const Icon(Icons.add),
              label: Text('Pilih Kategori (${_selectedCategories.length})'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: const Color(0xFF00BCD4),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openProductPicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pilih Produk',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A202C),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Selesai',
                              style: TextStyle(color: Color(0xFF00BCD4)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ProductPickerWidget(
                    promotionType: _promotionType,
                    discountType: _discountType,
                    initialSelectedProducts: _selectedProducts,
                    onProductsSelected: (products) {
                      setState(() {
                        _selectedProducts = products;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  void _openCategoryPicker() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Pilih Kategori',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A202C),
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              'Selesai',
                              style: TextStyle(color: Color(0xFF00BCD4)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: CategoryPickerWidget(
                      initialSelectedCategories: _selectedCategories,
                      onCategoriesSelected: (categories) {
                        setState(() {
                          _selectedCategories = categories;
                        });
                      },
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
