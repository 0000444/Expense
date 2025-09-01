import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class DailyLineChart extends StatelessWidget {
  final Map<int, double> dailyTotals;

  const DailyLineChart({super.key, required this.dailyTotals});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    // Fill missing days with 0
    final fullData = {
      for (int i = 1; i <= daysInMonth; i++) i: dailyTotals[i] ?? 0.0,
    };  

    /// Chart width -> scrollable
    final chartWidth = daysInMonth * 25.0; // bigger spacing per day

    return SizedBox(
      height: 320,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.only(top:10,left:15,right:15),
          child: SizedBox(
            width: chartWidth,
            child: LineChart(
              LineChartData(
                minX: 1,
                maxX: daysInMonth.toDouble(),
                minY: 0,
                maxY: (fullData.values.isNotEmpty)
                    ? (fullData.values.reduce((a, b) => a > b ? a : b) + 15)
                    : 10,

                /// Smooth touch with tooltip
                lineTouchData: LineTouchData(
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        return LineTooltipItem(
                          "Day ${spot.x.toInt()}\n₹${spot.y.toStringAsFixed(2)}",
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),

                //  Clean grid + border
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),

                /// X-axis titles (ALL DAYS)
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1, //  Show all days
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value % 1 == 0 &&
                            value >= 1 &&
                            value <= daysInMonth) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              value.toInt().toString(),
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  leftTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),

                /// Line chart style
                lineBarsData: [
                  LineChartBarData(
                    spots: fullData.entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                    isCurved: true,
                    barWidth: 2.5,
                    color: Colors.indigo,

                    ///Gradient area under line
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          Colors.indigo.withOpacity(0.3),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),

                    /// Show dots only if value > 0
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        if (spot.y > 0) {
                          return FlDotCirclePainter(
                            radius: 3.5,
                            color: Colors.red,
                            strokeWidth: 1,
                            strokeColor: Colors.white,
                          );
                        }
                        return FlDotCirclePainter(
                          radius: 0,
                          color: Colors.transparent,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
