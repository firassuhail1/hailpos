import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;

/// Professional Chart Card using FL Chart
class ChartCard extends StatefulWidget {
  final List<String> labels;
  final List<double> values;
  final List<Color>? colors;
  final ChartType type;
  final bool showLegend;
  final bool showValues;
  final bool animate;
  final String? title;
  final EdgeInsets? padding;

  const ChartCard({
    Key? key,
    required this.labels,
    required this.values,
    this.colors,
    this.type = ChartType.bar,
    this.showLegend = true,
    this.showValues = true,
    this.animate = true,
    this.title,
    this.padding,
  }) : super(key: key);

  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  int? _hoveredIndex;

  static const _defaultColors = [
    Color(0xFF6366F1), // Indigo
    Color(0xFF8B5CF6), // Purple
    Color(0xFFEC4899), // Pink
    Color(0xFFF59E0B), // Amber
    Color(0xFF10B981), // Emerald
    Color(0xFF3B82F6), // Blue
    Color(0xFFEF4444), // Red
    Color(0xFF14B8A6), // Teal
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    if (widget.animate) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Color> get _colors =>
      widget.colors ?? _defaultColors.take(widget.values.length).toList();

  // Helper method untuk mendapatkan interval yang aman
  double _getSafeInterval(double maxValue) {
    if (maxValue <= 0) return 1; // Default interval jika nilai 0 atau negatif
    final interval = maxValue * 0.2;
    return interval > 0 ? interval : 1; // Pastikan interval tidak 0
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.title != null) ...[
            Text(
              widget.title!,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 20),
          ],
          Flexible(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SizedBox(
                  height: math.min(constraints.maxHeight, 400),
                  child: _buildChart(),
                );
              },
            ),
          ),
          if (widget.showLegend) ...[
            const SizedBox(height: 20),
            _buildLegend(),
          ],
        ],
      ),
    );
  }

  Widget _buildChart() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        switch (widget.type) {
          case ChartType.bar:
            return _buildBarChart();
          case ChartType.pie:
            return _buildPieChart();
          case ChartType.line:
            return _buildLineChart();
          case ChartType.donut:
            return _buildDonutChart();
        }
      },
    );
  }

  Widget _buildBarChart() {
    // Cek jika data kosong atau semua nilai 0
    if (widget.values.isEmpty || widget.values.every((v) => v == 0)) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    final maxValue = widget.values.reduce(math.max);
    final maxY =
        maxValue > 0 ? maxValue * 1.2 : 10; // Default 10 jika maxValue = 0

    return Padding(
      padding: const EdgeInsets.only(right: 16, top: 16, bottom: 8),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY.toDouble(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.black87,
              tooltipPadding: const EdgeInsets.all(8),
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${widget.labels[groupIndex]}\n',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  children: [
                    TextSpan(
                      text: formatValue(rod.toY),
                      style: TextStyle(
                        color: _colors[groupIndex].withOpacity(0.8),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                );
              },
            ),
            touchCallback: (event, response) {
              setState(() {
                if (response != null &&
                    response.spot != null &&
                    event is FlTapUpEvent) {
                  _hoveredIndex = response.spot!.touchedBarGroupIndex;
                } else if (event is FlPanEndEvent ||
                    event is FlTapCancelEvent) {
                  _hoveredIndex = null;
                }
              });
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= widget.labels.length)
                    return const SizedBox();
                  final isHovered = _hoveredIndex == value.toInt();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.labels[value.toInt()],
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                            isHovered ? FontWeight.w600 : FontWeight.w500,
                        color:
                            isHovered
                                ? _colors[value.toInt()]
                                : Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    formatValue(value),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _getSafeInterval(maxValue),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withOpacity(0.1),
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(widget.values.length, (i) {
            final isHovered = _hoveredIndex == i;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: widget.values[i] * _animation.value,
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [_colors[i], _colors[i].withOpacity(0.7)],
                  ),
                  width: isHovered ? 28 : 24,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY.toDouble(),
                    color: Colors.grey.withOpacity(0.05),
                  ),
                ),
              ],
            );
          }),
        ),
        swapAnimationDuration: const Duration(milliseconds: 300),
        swapAnimationCurve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildPieChart() {
    if (widget.values.isEmpty || widget.values.every((v) => v == 0)) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    final total = widget.values.reduce((a, b) => a + b);
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 0,
        startDegreeOffset: -90,
        pieTouchData: PieTouchData(
          touchCallback: (event, response) {
            setState(() {
              if (response != null &&
                  response.touchedSection != null &&
                  event is FlTapUpEvent) {
                _hoveredIndex = response.touchedSection!.touchedSectionIndex;
              } else if (event is FlPanEndEvent || event is FlTapCancelEvent) {
                _hoveredIndex = null;
              }
            });
          },
        ),
        sections: List.generate(widget.values.length, (i) {
          final isHovered = _hoveredIndex == i;
          final percentage = (widget.values[i] / total * 100);
          return PieChartSectionData(
            color: _colors[i],
            value: widget.values[i] * _animation.value,
            title: widget.showValues ? '${percentage.toStringAsFixed(1)}%' : '',
            radius: isHovered ? 130 : 120,
            titleStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [Shadow(color: Colors.black26, blurRadius: 4)],
            ),
            titlePositionPercentageOffset: 0.6,
            badgeWidget:
                isHovered
                    ? Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: _colors[i].withOpacity(0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Text(
                        formatValue(widget.values[i]),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: _colors[i],
                        ),
                      ),
                    )
                    : null,
            badgePositionPercentageOffset: 1.3,
          );
        }),
      ),
      swapAnimationDuration: const Duration(milliseconds: 300),
      swapAnimationCurve: Curves.easeOutCubic,
    );
  }

  Widget _buildDonutChart() {
    if (widget.values.isEmpty || widget.values.every((v) => v == 0)) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    final total = widget.values.reduce((a, b) => a + b);
    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 80,
            startDegreeOffset: -90,
            pieTouchData: PieTouchData(
              touchCallback: (event, response) {
                setState(() {
                  if (response != null &&
                      response.touchedSection != null &&
                      event is FlTapUpEvent) {
                    _hoveredIndex =
                        response.touchedSection!.touchedSectionIndex;
                  } else if (event is FlPanEndEvent ||
                      event is FlTapCancelEvent) {
                    _hoveredIndex = null;
                  }
                });
              },
            ),
            sections: List.generate(widget.values.length, (i) {
              final isHovered = _hoveredIndex == i;
              final percentage = (widget.values[i] / total * 100);
              return PieChartSectionData(
                color: _colors[i],
                value: widget.values[i] * _animation.value,
                title:
                    widget.showValues
                        ? '${percentage.toStringAsFixed(1)}%'
                        : '',
                radius: isHovered ? 65 : 60,
                titleStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(color: Colors.black26, blurRadius: 4)],
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_colors[i].withOpacity(0.8), _colors[i]],
                ),
              );
            }),
          ),
          swapAnimationDuration: const Duration(milliseconds: 300),
          swapAnimationCurve: Curves.easeOutCubic,
        ),
        if (widget.showValues && _animation.value > 0.7)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formatValue(total * _animation.value),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Total',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildLineChart() {
    if (widget.values.isEmpty || widget.values.every((v) => v == 0)) {
      return Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    final maxValue = widget.values.reduce(math.max);
    final maxY = maxValue > 0 ? maxValue * 1.2 : 10;

    return Padding(
      padding: const EdgeInsets.only(right: 16, top: 16, bottom: 8),
      child: LineChart(
        LineChartData(
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (spot) => Colors.black87,
              tooltipPadding: const EdgeInsets.all(8),
              getTooltipItems: (spots) {
                return spots.map((spot) {
                  return LineTooltipItem(
                    '${widget.labels[spot.x.toInt()]}\n',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    children: [
                      TextSpan(
                        text: formatValue(spot.y),
                        style: TextStyle(
                          color: _colors.first.withOpacity(0.8),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
            touchCallback: (event, response) {
              setState(() {
                if (response != null &&
                    response.lineBarSpots != null &&
                    response.lineBarSpots!.isNotEmpty) {
                  _hoveredIndex = response.lineBarSpots!.first.x.toInt();
                } else if (event is FlPanEndEvent ||
                    event is FlTapCancelEvent) {
                  _hoveredIndex = null;
                }
              });
            },
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _getSafeInterval(maxValue),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: Colors.grey.withOpacity(0.1),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= widget.labels.length)
                    return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      widget.labels[value.toInt()],
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    formatValue(value),
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (widget.values.length - 1).toDouble(),
          minY: 0,
          maxY: maxY.toDouble(),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                widget.values.length,
                (i) =>
                    FlSpot(i.toDouble(), widget.values[i] * _animation.value),
              ),
              isCurved: true,
              gradient: LinearGradient(colors: [_colors.first, _colors.first]),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final isHovered = _hoveredIndex == index;
                  return FlDotCirclePainter(
                    radius: isHovered ? 6 : 4,
                    color: _colors.first,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _colors.first.withOpacity(0.2),
                    _colors.first.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildLegend() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(widget.labels.length, (i) {
          final isHovered = _hoveredIndex == i;
          return Padding(
            padding: const EdgeInsets.only(right: 20),
            child: MouseRegion(
              onEnter: (_) => setState(() => _hoveredIndex = i),
              onExit: (_) => setState(() => _hoveredIndex = null),
              cursor: SystemMouseCursors.click,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _hoveredIndex == null || isHovered ? 1.0 : 0.5,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _colors[i],
                        borderRadius: BorderRadius.circular(3),
                        boxShadow:
                            isHovered
                                ? [
                                  BoxShadow(
                                    color: _colors[i].withOpacity(0.4),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                                : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.labels[i],
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isHovered ? FontWeight.w600 : FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    if (widget.showValues) ...[
                      const SizedBox(width: 6),
                      Text(
                        formatValue(widget.values[i]),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  static String formatValue(double value) {
    if (value >= 1e9) return '${(value / 1e9).toStringAsFixed(1)}B';
    if (value >= 1e6) return '${(value / 1e6).toStringAsFixed(1)}M';
    if (value >= 1e3) return '${(value / 1e3).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }
}

enum ChartType { bar, pie, line, donut }
