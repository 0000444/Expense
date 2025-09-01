import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';


class MyBarGraph1 extends StatelessWidget{
  final int displayYear;
  final Map<int, double> monthlySummary;
  final int startMonth;
  final void Function(int month) onBarTap;

  const MyBarGraph1({
    Key? key,
    required this.monthlySummary,
    required this.startMonth,
    required this.onBarTap,
    required this.displayYear
  }):super(key: key);


  @override
  Widget build(BuildContext context) {

    final int currentMonth = DateTime.now().month;
    final int currentYear = DateTime.now().year;

    /* Bar Data Creation */
    List<BarChartGroupData> barGroups = List.generate(12, (index) {
      int month = index + 1;
      double value = monthlySummary[month] ?? 0.0;

      // Highlight only if displayed year is current year and month matches current month
      final bool isCurrentMonthAndYear = (displayYear == currentYear && month == currentMonth);

      /* Define Each Bar */
      return BarChartGroupData(
        x: month,
        barRods: [
          BarChartRodData(
            toY: value,
            width: MediaQuery.of(context).size.width / 40,
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              colors: isCurrentMonthAndYear
                  ? [Colors.redAccent, Colors.deepOrange]
                  : [Colors.blueAccent, Colors.lightBlueAccent],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: _getMaxY(monthlySummary),
              color: Colors.grey[200],
            ),
          ),
        ],
      );
    });

    /*   Container Styling */
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(5.0),
          child: AspectRatio(
            aspectRatio: 1.8,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceEvenly,
                barGroups: barGroups,
                maxY: _getMaxY(monthlySummary),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),

                  /* Axis Titles*/
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        const months = [
                          '', 'J', 'F', 'M', 'A', 'M', 'J',
                          'J', 'A', 'S', 'O', 'N', 'D'
                        ];
                        final int monthIndex = value.toInt();
                        String label = (value >= 1 && value <= 12)
                            ? months[monthIndex]
                            : '';
                        return Padding(
                          padding: const EdgeInsets.only(top: 10.0 ),
                          child: Text(
                            label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              //   color: value == currentMonth
                              //       ? Colors.redAccent
                              //       : Colors.black87,
                              // ),
                              color: (monthIndex == currentMonth && displayYear == currentYear)
                                  ? Colors.redAccent
                                  : Colors.black87,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipPadding: const EdgeInsets.all(6),
                    tooltipMargin: 10,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '₹ ${rod.toY.toStringAsFixed(0)}',
                        const TextStyle(
                          color: Colors.black87,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  touchCallback: (FlTouchEvent event, BarTouchResponse? response) {
                    if (event is FlTapUpEvent &&
                        response != null &&
                        response.spot != null) {
                      final month = response.spot!.touchedBarGroup.x;
                      onBarTap(month);
                    }
                  },
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
              ),
              swapAnimationDuration: const Duration(milliseconds: 800),
              swapAnimationCurve: Curves.easeOut,
            ),
          ),
        ),
      ),
    );
  }

  double _getMaxY(Map<int, double> data) {
    if (data.isEmpty) return 100;
    final max = data.values.reduce((a, b) => a > b ? a : b);
    return (max * 1.2).ceilToDouble();
  }
}