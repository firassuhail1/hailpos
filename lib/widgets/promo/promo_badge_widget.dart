import 'package:flutter/material.dart';
import 'package:pos/models/Promotion.dart';

/// Badge untuk menampilkan promo di product card
class PromoBadge extends StatelessWidget {
  final Promotion promotion;
  final bool isSmall;

  const PromoBadge({Key? key, required this.promotion, this.isSmall = false})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 6 : 8,
        vertical: isSmall ? 3 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _getGradientColors(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isSmall ? 4 : 6),
        boxShadow: [
          BoxShadow(
            color: _getGradientColors().first.withOpacity(0.4),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getIcon(), color: Colors.white, size: isSmall ? 10 : 12),
          SizedBox(width: isSmall ? 3 : 4),
          Text(
            promotion.getLabel(),
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 9 : 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getGradientColors() {
    if (promotion.eventType == 'flash_sale') {
      return [Colors.red.shade600, Colors.orange.shade600];
    }
    if (promotion.discountType == 'percentage') {
      return [Colors.purple.shade600, Colors.pink.shade600];
    }
    if (promotion.discountType == 'fixed_amount') {
      return [Colors.blue.shade600, Colors.cyan.shade600];
    }
    return [Color(0xFF10B981), Colors.teal.shade600];
  }

  IconData _getIcon() {
    if (promotion.eventType == 'flash_sale') {
      return Icons.flash_on;
    }
    if (promotion.discountType == 'buy_x_get_y') {
      return Icons.card_giftcard;
    }
    return Icons.local_offer;
  }
}

/// Flash sale countdown timer
class FlashSaleTimer extends StatefulWidget {
  final Promotion promotion;

  const FlashSaleTimer({Key? key, required this.promotion}) : super(key: key);

  @override
  State<FlashSaleTimer> createState() => _FlashSaleTimerState();
}

class _FlashSaleTimerState extends State<FlashSaleTimer> {
  Duration? _remainingTime;

  @override
  void initState() {
    super.initState();
    _updateTimer();
    // Update every second
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        _updateTimer();
        return true;
      }
      return false;
    });
  }

  void _updateTimer() {
    if (mounted) {
      setState(() {
        _remainingTime = widget.promotion.getRemainingTime();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_remainingTime == null) {
      return const SizedBox.shrink();
    }

    final hours = _remainingTime!.inHours;
    final minutes = _remainingTime!.inMinutes.remainder(60);
    final seconds = _remainingTime!.inSeconds.remainder(60);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.shade600,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, color: Colors.white, size: 12),
          const SizedBox(width: 4),
          Text(
            '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Promo label untuk product info (harga coret + harga diskon)
class PromoPrice extends StatelessWidget {
  final double originalPrice;
  final double discountedPrice;
  final String? promoLabel;

  const PromoPrice({
    Key? key,
    required this.originalPrice,
    required this.discountedPrice,
    this.promoLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Original price (crossed out)
        Text(
          'Rp${_formatPrice(originalPrice)}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        const SizedBox(height: 2),
        // Discounted price
        Row(
          children: [
            Text(
              'Rp${_formatPrice(discountedPrice)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade600,
              ),
            ),
            if (promoLabel != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  promoLabel!,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  String _formatPrice(double price) {
    return price
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }
}
