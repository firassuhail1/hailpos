import 'package:flutter/material.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/services/promotion_services.dart';

class PromotionController with ChangeNotifier {
  final PromotionServices _promotionServices = PromotionServices();

  // ==================== STATE VARIABLES ====================

  // Active promotions for POS
  List<Promotion> _activePromotions = [];
  List<Promotion> get activePromotions => _activePromotions;

  // Manual promo codes entered by user
  List<String> _manualPromoCodes = [];
  List<String> get manualPromoCodes => _manualPromoCodes;

  // Applied promotions result
  CartPromotionResult? _cartPromotionResult;
  CartPromotionResult? get cartPromotionResult => _cartPromotionResult;

  // Loading states
  bool _isLoadingPromotions = false;
  bool get isLoadingPromotions => _isLoadingPromotions;

  bool _isApplyingPromo = false;
  bool get isApplyingPromo => _isApplyingPromo;

  // Messages
  String? _message;
  String? get message => _message;

  String? _messageType; // 'success', 'error', 'info'
  String? get messageType => _messageType;

  // ==================== FETCH ACTIVE PROMOTIONS ====================

  Future<void> fetchActivePromotions() async {
    _isLoadingPromotions = true;
    notifyListeners();

    try {
      _activePromotions = await _promotionServices.getActivePromotions();
      debugPrint('✅ Loaded ${_activePromotions.length} active promotions');
    } catch (e) {
      debugPrint('❌ Error fetching active promotions: $e');
      _setError('Gagal memuat promo: $e');
    } finally {
      _isLoadingPromotions = false;
      notifyListeners();
    }
  }

  // ==================== GET PRODUCT PROMOTIONS ====================

  List<Promotion> getProductPromotions(int productId, {int? variantId}) {
    return _activePromotions.where((promo) {
      // Skip cart-level promotions
      if (promo.promotionType == 'cart') return false;

      // Check product-level promotions
      if (promo.promotionType == 'product') {
        if (promo.promotionProducts != null) {
          return promo.promotionProducts!.any((pp) {
            if (pp.productId != productId) return false;

            // If variant specified, check variant match
            if (variantId != null) {
              return pp.productVariantId == null ||
                  pp.productVariantId == variantId;
            }

            return true;
          });
        }
      }

      // Category-level promotions will be checked by backend
      return promo.promotionType == 'category';
    }).toList();
  }

  // ==================== VALIDATE PROMO CODE ====================

  Future<Map<String, dynamic>> validatePromoCode(
    String promoCode, {
    int? customerId,
  }) async {
    if (promoCode.isEmpty) {
      return {'success': false, 'message': 'Kode promo tidak boleh kosong'};
    }

    try {
      final result = await _promotionServices.validatePromoCode(
        promoCode.toUpperCase(),
        customerId: customerId,
      );

      if (result['success']) {
        _setSuccess(result['message']);
      } else {
        _setError(result['message']);
      }

      return result;
    } catch (e) {
      _setError('Gagal validasi kode promo: $e');
      return {'success': false, 'message': 'Terjadi kesalahan'};
    }
  }

  // ==================== ADD MANUAL PROMO CODE ====================

  Future<bool> addManualPromoCode(String promoCode, {int? customerId}) async {
    // Validate first
    final validation = await validatePromoCode(
      promoCode,
      customerId: customerId,
    );

    if (validation['success']) {
      final code = promoCode.toUpperCase();

      // Check if already added
      if (_manualPromoCodes.contains(code)) {
        _setInfo('Kode promo sudah ditambahkan');
        return false;
      }

      _manualPromoCodes.add(code);
      _setSuccess('Kode promo berhasil ditambahkan');
      notifyListeners();
      return true;
    }

    return false;
  }

  // ==================== REMOVE MANUAL PROMO CODE ====================

  void removeManualPromoCode(String promoCode) {
    _manualPromoCodes.remove(promoCode.toUpperCase());
    _setInfo('Kode promo dihapus');
    notifyListeners();
  }

  // ==================== CLEAR MANUAL PROMO CODES ====================

  void clearManualPromoCodes() {
    _manualPromoCodes.clear();
    notifyListeners();
  }

  // ==================== APPLY PROMOTIONS TO CART ====================

  Future<CartPromotionResult?> applyPromotionsToCart({
    required List<Map<String, dynamic>> cartItems,
    int? customerId,
  }) async {
    print('kesinil');
    if (cartItems.isEmpty) {
      _cartPromotionResult = null;
      return null;
    }

    _isApplyingPromo = true;
    notifyListeners();

    try {
      final result = await _promotionServices.applyPromotionsToCart(
        cartItems: cartItems,
        customerId: customerId,
        promoCodes: _manualPromoCodes.isNotEmpty ? _manualPromoCodes : null,
      );

      _cartPromotionResult = result;

      if (result != null && result.totalDiscount > 0) {
        debugPrint('✅ Promo applied: Rp ${result.totalDiscount}');
      }

      return result;
    } catch (e) {
      debugPrint('❌ Errorr applying promotions: $e');
      _setError('Gagal menerapkan promo: $e');
      return null;
    } finally {
      _isApplyingPromo = false;
      notifyListeners();
    }
  }

  // ==================== GET BEST PROMOTION FOR PRODUCT ====================

  Promotion? getBestPromotionForProduct(
    int productId, {
    int? variantId,
    double? price,
  }) {
    final productPromos = getProductPromotions(productId, variantId: variantId);

    if (productPromos.isEmpty) return null;

    // Sort by discount value (highest first)
    productPromos.sort((a, b) {
      if (a.discountType == 'percentage' && b.discountType == 'percentage') {
        return b.discountValue.compareTo(a.discountValue);
      }
      if (a.discountType == 'fixed_amount' &&
          b.discountType == 'fixed_amount') {
        return b.discountValue.compareTo(a.discountValue);
      }
      // Percentage usually better
      if (a.discountType == 'percentage') return -1;
      if (b.discountType == 'percentage') return 1;
      return 0;
    });

    return productPromos.first;
  }

  // ==================== CALCULATE ITEM DISCOUNT ====================

  double calculateItemDiscount(Promotion promo, double price, double quantity) {
    final total = price * quantity;

    // Check minimum purchase
    if (promo.minimumPurchase != null && total < promo.minimumPurchase!) {
      return 0;
    }

    if (promo.discountType == 'percentage') {
      double discount = (total * promo.discountValue) / 100;

      // Apply maximum discount if set
      if (promo.maximumDiscount != null && discount > promo.maximumDiscount!) {
        discount = promo.maximumDiscount!;
      }

      return discount;
    }

    if (promo.discountType == 'fixed_amount') {
      return promo.discountValue.clamp(0.0, total);
    }

    return 0;
  }

  // ==================== HELPER METHODS ====================

  void _setSuccess(String msg) {
    _message = msg;
    _messageType = 'success';
    notifyListeners();
  }

  void _setError(String msg) {
    _message = msg;
    _messageType = 'error';
    notifyListeners();
  }

  void _setInfo(String msg) {
    _message = msg;
    _messageType = 'info';
    notifyListeners();
  }

  void resetMessage() {
    _message = null;
    _messageType = null;
    notifyListeners();
  }

  void reset() {
    _activePromotions = [];
    _manualPromoCodes = [];
    _cartPromotionResult = null;
    _message = null;
    _messageType = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
