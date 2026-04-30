import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/utils/formatter.dart';

class HourlySalesTrendWidget extends StatefulWidget {
  final List<HourlySales> hourlyData;

  const HourlySalesTrendWidget({Key? key, required this.hourlyData})
    : super(key: key);

  @override
  State<HourlySalesTrendWidget> createState() => _HourlySalesTrendWidgetState();
}

class _HourlySalesTrendWidgetState extends State<HourlySalesTrendWidget> {
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  bool _showSales = true; // true = sales, false = transactions
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.hourlyData.isEmpty) return const SizedBox.shrink();

    // Calculate statistics
    final totalSales = widget.hourlyData.fold<double>(
      0,
      (sum, item) => sum + item.totalSales,
    );
    final totalTransactions = widget.hourlyData.fold<int>(
      0,
      (sum, item) => sum + item.totalTransactions,
    );
    final avgSalesPerHour = totalSales / widget.hourlyData.length;

    // Find peak hour
    final peakHour = widget.hourlyData.reduce(
      (a, b) => a.totalSales > b.totalSales ? a : b,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00ACC1).withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with toggle
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00ACC1).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.schedule,
                  color: Color(0xFF00ACC1),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Tren Penjualan per Jam',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF263238),
                  ),
                ),
              ),
              // Toggle Switch
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F9FA),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildToggleButton(
                      'Sales',
                      Icons.monetization_on_outlined,
                      _showSales,
                      () => setState(() => _showSales = true),
                    ),
                    _buildToggleButton(
                      'Trx',
                      Icons.receipt_long_outlined,
                      !_showSales,
                      () => setState(() => _showSales = false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total',
                  _showSales
                      ? shortFormatter(totalSales)
                      : '$totalTransactions trx',
                  Icons.analytics_outlined,
                  const Color(0xFF00ACC1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Rata-rata/Jam',
                  _showSales
                      ? shortFormatter(avgSalesPerHour)
                      : '${(totalTransactions / widget.hourlyData.length).toStringAsFixed(1)} trx',
                  Icons.trending_up,
                  const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Peak Hour',
                  peakHour.timeLabel,
                  Icons.whatshot,
                  const Color(0xFFFF9800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Chart
          SizedBox(height: 220, child: _buildChart()),

          const SizedBox(height: 16),

          // Legend
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildToggleButton(
    String label,
    IconData icon,
    bool isActive,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFF00ACC1) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 14,
                color: isActive ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildChart() {
    final maxValue =
        _showSales
            ? widget.hourlyData
                .map((e) => e.totalSales)
                .reduce((a, b) => a > b ? a : b)
            : widget.hourlyData
                .map((e) => e.totalTransactions.toDouble())
                .reduce((a, b) => a > b ? a : b)
                .toDouble();

    return BarChart(
      BarChartData(
        maxY: maxValue * 1.2,
        minY: 0,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            // tooltipBgColor: const Color(0xFF263238),
            // tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final data = widget.hourlyData[group.x.toInt()];
              return BarTooltipItem(
                '${data.timeLabel}\n',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                children: [
                  TextSpan(
                    text:
                        _showSales
                            ? _currencyFormat.format(data.totalSales)
                            : '${data.totalTransactions} transaksi',
                    style: const TextStyle(
                      color: Color(0xFF00ACC1),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              );
            },
          ),
          touchCallback: (FlTouchEvent event, barTouchResponse) {
            setState(() {
              if (!event.isInterestedForInteractions ||
                  barTouchResponse == null ||
                  barTouchResponse.spot == null) {
                _touchedIndex = null;
                return;
              }
              _touchedIndex = barTouchResponse.spot!.touchedBarGroupIndex;
            });
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    _showSales
                        ? _formatCompactCurrency(value)
                        : value.toInt().toString(),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= widget.hourlyData.length) {
                  return const SizedBox.shrink();
                }
                final hour = widget.hourlyData[value.toInt()].hour;
                // Show every 3 hours or if data is sparse
                if (widget.hourlyData.length <= 8 || hour % 3 == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${hour.toString().padLeft(2, '0')}:00',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxValue / 4,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey[300],
              strokeWidth: 1,
              dashArray: [5, 5],
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: _buildBarGroups(),
        alignment: BarChartAlignment.spaceAround,
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups() {
    return widget.hourlyData.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      final isTouched = index == _touchedIndex;

      final value =
          _showSales ? data.totalSales : data.totalTransactions.toDouble();

      // Find if this is peak hour
      final maxValue =
          _showSales
              ? widget.hourlyData
                  .map((e) => e.totalSales)
                  .reduce((a, b) => a > b ? a : b)
              : widget.hourlyData
                  .map((e) => e.totalTransactions.toDouble())
                  .reduce((a, b) => a > b ? a : b);

      final isPeak = value == maxValue;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: value,
            color:
                isPeak
                    ? const Color(0xFFFF9800)
                    : isTouched
                    ? const Color(0xFF00ACC1)
                    : const Color(0xFF00ACC1).withOpacity(0.7),
            width: isTouched ? 14 : 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: value,
              color:
                  isPeak
                      ? const Color(0xFFFF9800).withOpacity(0.1)
                      : const Color(0xFF00ACC1).withOpacity(0.1),
            ),
          ),
        ],
      );
    }).toList();
  }

  String _formatCompactCurrency(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem('Normal', const Color(0xFF00ACC1)),
        const SizedBox(width: 20),
        _buildLegendItem('Peak Hour', const Color(0xFFFF9800)),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[700],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
