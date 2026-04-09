import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/activity_model.dart';
import 'dart:math' as math;

class CategoryPieChart extends StatelessWidget {
  final Map<String, Duration> categoryData;

  const CategoryPieChart({super.key, required this.categoryData});

  @override
  Widget build(BuildContext context) {
    if (categoryData.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text("No data available")),
        ),
      );
    }

    final totalSeconds = categoryData.values.fold(0, (sum, d) => sum + d.inSeconds);

    return AspectRatio(
      aspectRatio: 1.3,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.withOpacity(0.1))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text("Category Distribution", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Expanded(
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: _buildSections(context, totalSeconds),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _buildLegend(context),
            ],
          ),
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildSections(BuildContext context, int totalSeconds) {
    final List<Color> colors = [
      Theme.of(context).primaryColor,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];

    int index = 0;
    return categoryData.entries.map((entry) {
      final color = colors[index % colors.length];
      final percentage = (entry.value.inSeconds / totalSeconds) * 100;
      index++;

      return PieChartSectionData(
        color: color,
        value: entry.value.inSeconds.toDouble(),
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  Widget _buildLegend(BuildContext context) {
    final List<Color> colors = [
      Theme.of(context).primaryColor,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];

    int index = 0;
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: categoryData.keys.map((category) {
        final color = colors[index % colors.length];
        index++;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(category, style: const TextStyle(fontSize: 12)),
          ],
        );
      }).toList(),
    );
  }
}

class WeeklyBarChart extends StatelessWidget {
  final Map<int, Duration> weeklyData; // 1 (Mon) to 7 (Sun)

  const WeeklyBarChart({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.7,
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.withOpacity(0.1))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text("Weekly Activity (Hours)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              Expanded(
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: _getMaxY(),
                    barTouchData: BarTouchData(enabled: true),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(days[value.toInt() % 7], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            );
                          },
                        ),
                      ),
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barGroups: _buildBarGroups(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getMaxY() {
    double maxHours = 0;
    for (var d in weeklyData.values) {
      if (d.inMinutes / 60 > maxHours) maxHours = d.inMinutes / 60;
    }
    return math.max(maxHours * 1.2, 1.0);
  }

  List<BarChartGroupData> _buildBarGroups(BuildContext context) {
    return List.generate(7, (index) {
      final day = index + 1;
      final duration = weeklyData[day] ?? Duration.zero;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: duration.inMinutes / 60,
            color: Theme.of(context).primaryColor,
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });
  }
}
