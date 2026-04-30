import 'package:flutter/material.dart';

class SalesSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final double? growth;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const SalesSummaryCard({
    Key? key,
    required this.title,
    required this.value,
    this.growth,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 24,
                    ),
                  ),
                  if (growth != null) _buildGrowthIndicator(),
                ],
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Value
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[900],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              // Subtitle or Growth text
              if (subtitle != null || growth != null) ...[
                const SizedBox(height: 6),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  )
                else if (growth != null)
                  _buildGrowthText(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrowthIndicator() {
    final isPositive = growth! >= 0;
    final isZero = growth == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isZero
            ? Colors.grey[100]
            : isPositive
                ? Colors.green[50]
                : Colors.red[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isZero
                ? Icons.remove
                : isPositive
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
            size: 14,
            color: isZero
                ? Colors.grey[600]
                : isPositive
                    ? Colors.green[700]
                    : Colors.red[700],
          ),
          const SizedBox(width: 4),
          Text(
            '${growth!.abs().toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isZero
                  ? Colors.grey[600]
                  : isPositive
                      ? Colors.green[700]
                      : Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthText() {
    final isPositive = growth! >= 0;
    final isZero = growth == 0;

    return Row(
      children: [
        Icon(
          isZero
              ? Icons.remove
              : isPositive
                  ? Icons.trending_up
                  : Icons.trending_down,
          size: 14,
          color: isZero
              ? Colors.grey[500]
              : isPositive
                  ? Colors.green[600]
                  : Colors.red[600],
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            isZero
                ? 'Tidak ada perubahan'
                : '${isPositive ? '+' : ''}${growth!.toStringAsFixed(1)}% dari periode sebelumnya',
            style: TextStyle(
              fontSize: 11,
              color: isZero
                  ? Colors.grey[500]
                  : isPositive
                      ? Colors.green[600]
                      : Colors.red[600],
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// Variasi kedua - Compact Card (untuk layout yang lebih padat)
class CompactSalesSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final double? growth;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const CompactSalesSummaryCard({
    Key? key,
    required this.title,
    required this.value,
    this.growth,
    required this.icon,
    required this.color,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (growth != null) _buildCompactGrowthIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactGrowthIndicator() {
    final isPositive = growth! >= 0;
    final isZero = growth == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isZero
            ? Colors.grey[100]
            : isPositive
                ? Colors.green[50]
                : Colors.red[50],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isZero
                ? Icons.remove
                : isPositive
                    ? Icons.arrow_upward
                    : Icons.arrow_downward,
            size: 12,
            color: isZero
                ? Colors.grey[600]
                : isPositive
                    ? Colors.green[700]
                    : Colors.red[700],
          ),
          const SizedBox(width: 2),
          Text(
            '${growth!.abs().toStringAsFixed(1)}%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isZero
                  ? Colors.grey[600]
                  : isPositive
                      ? Colors.green[700]
                      : Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }
}

// Variasi ketiga - Horizontal Card (untuk list horizontal)
class HorizontalSalesSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final double? growth;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final double width;

  const HorizontalSalesSummaryCard({
    Key? key,
    required this.title,
    required this.value,
    this.growth,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
    this.width = 180,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border(
                top: BorderSide(
                  color: color,
                  width: 3,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      icon,
                      color: color,
                      size: 28,
                    ),
                    if (growth != null) _buildSmallGrowthBadge(),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[500],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallGrowthBadge() {
    final isPositive = growth! >= 0;
    final isZero = growth == 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: isZero
            ? Colors.grey[200]
            : isPositive
                ? Colors.green[100]
                : Colors.red[100],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '${isPositive && !isZero ? '+' : ''}${growth!.toStringAsFixed(1)}%',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isZero
              ? Colors.grey[700]
              : isPositive
                  ? Colors.green[800]
                  : Colors.red[800],
        ),
      ),
    );
  }
}
