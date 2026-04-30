import 'package:flutter/material.dart';
import 'package:pos/models/ProductPricingTier.dart';
import 'package:pos/services/pricing_tiers_services.dart';

class PricingTierDisplayWidget extends StatefulWidget {
  final int productId;
  final int? variantId;
  final String? title;
  final VoidCallback? onTierDeleted; // Callback untuk refresh parent widget

  const PricingTierDisplayWidget({
    Key? key,
    required this.productId,
    this.variantId,
    this.title,
    this.onTierDeleted,
  }) : super(key: key);

  @override
  State<PricingTierDisplayWidget> createState() =>
      _PricingTierDisplayWidgetState();
}

class _PricingTierDisplayWidgetState extends State<PricingTierDisplayWidget> {
  final PricingTierServices _service = PricingTierServices();
  PricingTierResponse? _tierData;
  bool _isLoading = true;
  String? _errorMessage;
  Set<int> _deletingTierIds = {}; // Track tiers yang sedang dihapus

  @override
  void initState() {
    super.initState();
    _loadPricingTiers();
  }

  Future<void> _loadPricingTiers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await _service.fetchPricingTiers(
        productId: widget.productId,
        variantId: widget.variantId,
      );

      if (mounted) {
        setState(() {
          _tierData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteTier(ProductPricingTier tier) async {
    // Konfirmasi dialog
    bool? confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange),
                SizedBox(width: 8),
                Text('Konfirmasi Hapus'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Apakah Anda yakin ingin menghapus tier ini?'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Min. Quantity: ${tier.minQuantity} pcs',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Harga: ${_service.formatCurrency(tier.price)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tindakan ini tidak dapat dibatalkan.',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    // Mulai proses delete
    setState(() {
      _deletingTierIds.add(tier.id!);
    });

    try {
      bool success = await _service.deletePricingTier(
        tierId: tier.id!,
        productId: widget.productId,
        variantId: widget.variantId,
      );

      if (!mounted) return;

      if (success) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Text('Tier berhasil dihapus (Min. ${tier.minQuantity} pcs)'),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );

        // Reload data
        await _loadPricingTiers();

        // Callback ke parent widget jika ada
        widget.onTierDeleted?.call();
      } else {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.white),
                  SizedBox(width: 8),
                  Text('Gagal menghapus tier'),
                ],
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Error: ${e.toString()}')),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _deletingTierIds.remove(tier.id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.title ?? 'Harga Bertingkat',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (!_isLoading)
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: _loadPricingTiers,
                tooltip: 'Refresh',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
        const SizedBox(height: 16),

        if (_isLoading)
          _buildLoadingState()
        else if (_errorMessage != null)
          _buildErrorState()
        else if (_tierData == null || !_tierData!.hasTieredPricing)
          _buildNoTiersState()
        else
          _buildTiersContent(),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text(
              'Memuat harga bertingkat...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gagal memuat data',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                Text(
                  _errorMessage ?? 'Terjadi kesalahan',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _loadPricingTiers,
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildNoTiersState() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _tierData?.variantId != null
                  ? 'Varian "${_tierData!.variantName}" tidak memiliki harga bertingkat'
                  : 'Produk "${_tierData?.productName ?? ''}" tidak memiliki harga bertingkat',
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTiersContent() {
    if (_tierData == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Product/Variant Info
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.inventory_2, size: 16, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _tierData!.variantId != null
                          ? '${_tierData!.productName} - ${_tierData!.variantName}'
                          : _tierData!.productName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.attach_money, size: 16, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    'Harga Normal: ${_service.formatCurrency(_tierData!.defaultPrice)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.blue[900],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Daftar Harga Bertingkat:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            Text(
              '${_tierData!.pricingTiers.length} tier',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Tiers List with Delete Button
        ..._tierData!.pricingTiers.asMap().entries.map((entry) {
          int index = entry.key;
          ProductPricingTier tier = entry.value;
          bool isDeleting = _deletingTierIds.contains(tier.id);
          return _buildTierCard(tier, index, isDeleting);
        }),

        // Calculate Example
        const SizedBox(height: 16),
        _buildCalculateExample(),
      ],
    );
  }

  Widget _buildTierCard(ProductPricingTier tier, int index, bool isDeleting) {
    // Calculate discount percentage
    double discount = 0;
    if (_tierData != null && _tierData!.defaultPrice > 0) {
      discount =
          ((_tierData!.defaultPrice - tier.price) / _tierData!.defaultPrice) *
          100;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            isDeleting
                ? Colors.grey.withOpacity(0.1)
                : Colors.purple.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              isDeleting
                  ? Colors.grey.withOpacity(0.3)
                  : Colors.purple.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          // Tier Number Badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDeleting ? Colors.grey : Colors.purple,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child:
                  isDeleting
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
            ),
          ),
          const SizedBox(width: 12),

          // Tier Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.shopping_cart,
                      size: 14,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Min. ${tier.minQuantity} pcs',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _service.formatCurrency(tier.price),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDeleting ? Colors.grey : Colors.purple[800],
                  ),
                ),
              ],
            ),
          ),

          // Discount Badge
          if (discount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isDeleting ? Colors.grey : Colors.green,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '-${discount.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          const SizedBox(width: 8),

          // Delete Button
          IconButton(
            onPressed: isDeleting ? null : () => _deleteTier(tier),
            icon: Icon(
              Icons.delete_outline,
              color: isDeleting ? Colors.grey : Colors.red,
              size: 20,
            ),
            tooltip: 'Hapus tier ini',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculateExample() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate, color: Colors.amber[800], size: 18),
              const SizedBox(width: 8),
              Text(
                'Contoh Perhitungan:',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.amber[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...(_tierData?.pricingTiers ?? []).map((tier) {
            int exampleQty = tier.minQuantity;
            double totalPrice = tier.price * exampleQty;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '• Beli $exampleQty pcs = ${_service.formatCurrency(totalPrice)}',
                style: TextStyle(fontSize: 12, color: Colors.amber[900]),
              ),
            );
          }),
        ],
      ),
    );
  }
}
