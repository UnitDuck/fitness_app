import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class BodyweightChart extends StatelessWidget {
  final Map<DateTime, double> timelineData;
  final int activeDaysWindow;

  const BodyweightChart({
    super.key,
    required this.timelineData,
    required this.activeDaysWindow,
  });

  @override
  Widget build(BuildContext context) {
    if (timelineData.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'No weight records found for this period.',
            style: TextStyle(color: Colors.white38, fontSize: 14),
          ),
        ),
      );
    }

    final sortedDates = timelineData.keys.toList()..sort();
    final bool isSinglePoint = sortedDates.length == 1;

    // 1. Calculate base bounds with range enforcement
    double dataMin = timelineData.values.reduce((a, b) => a < b ? a : b);
    double dataMax = timelineData.values.reduce((a, b) => a > b ? a : b);

    // Force range to be at least 15 units for clear 4-grid visibility
    double range = (dataMax - dataMin);
    if (range < 15) {
      double mid = (dataMax + dataMin) / 2;
      dataMin = mid - 2.5;
      dataMax = mid + 2.5;
    }

    // 2. Snap bounds to multiples of 5
    double minY = ((dataMin - 3) / 5).floor() * 5;
    double maxY = ((dataMax + 3) / 5).ceil() * 5;

    const double yInterval = 5;

    final List<FlSpot> spots = [];
    for (int i = 0; i < sortedDates.length; i++) {
      spots.add(FlSpot(i.toDouble(), timelineData[sortedDates[i]]!));
    }

    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.only(right: 8.0, left: 0.0),
        child: LineChart(
          LineChartData(
            minY: minY,
            maxY: maxY,
            minX: 0,
            maxX: isSinglePoint ? 1 : (sortedDates.length - 1).toDouble(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: true,
              drawHorizontalLine: true,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (value) => const FlLine(color: Colors.white10, strokeWidth: 1),
              getDrawingVerticalLine: (value) => const FlLine(color: Colors.white10, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36, // Increased to move values left
                  interval: yInterval,
                  getTitlesWidget: (value, meta) {
                    return SideTitleWidget(
                      meta: meta,
                      space: 16, // Pushes text left without moving graph
                      child: Text(
                        value.toInt().toString(),
                        style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36, // Expanded to prevent overflow for stacked dates
                  interval: isSinglePoint ? 1.0 : _calculateLabelInterval(sortedDates.length),
                  getTitlesWidget: (value, meta) {
                    int idx = value.toInt();
                    if (idx < 0 || idx >= sortedDates.length) return const SizedBox.shrink();
                    DateTime date = sortedDates[idx];
                    
                    return SideTitleWidget(
                      meta: meta,
                      space: 10,
                      child: activeDaysWindow == 30 
                        ? Column( // Stacked DD MMM for 1 Month view
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(DateFormat('dd').format(date), style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold)),
                              Text(DateFormat('MMM').format(date).toUpperCase(), style: const TextStyle(color: Colors.white38, fontSize: 8, fontWeight: FontWeight.bold)),
                            ],
                          )
                        : Text( // Single Month name for other views
                            DateFormat('MMM').format(date).toUpperCase(),
                            style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                    );
                  },
                ),
              ),
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => const Color(0xff2b333d),
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) => LineTooltipItem(
                    '${spot.y.toInt()} kg',
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  )).toList();
                },
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: !isSinglePoint,
                color: Colors.white,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                    radius: isSinglePoint ? 5 : 2,
                    color: Colors.white,
                    strokeWidth: 0,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: !isSinglePoint,
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.2),
                      Colors.transparent,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateLabelInterval(int totalPoints) {
    if (activeDaysWindow == 30) return (totalPoints / 4).clamp(1, totalPoints).toDouble();
    if (activeDaysWindow == 90) return (totalPoints / 3).clamp(1, totalPoints).toDouble();
    return (totalPoints / 4).clamp(1, totalPoints).toDouble();
  }
}