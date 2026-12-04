import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:leg_miserables/historyitem.dart';

// Bar graph of steps per day. It only DISPLAYS the history it's given;
// HistoryPageScreen loads the data once and passes it in, so the graph and
// the list always show the same days.
class HistoryGraph extends StatelessWidget {
  const HistoryGraph({super.key, required this.history});

  final List<HistoryItem> history;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (history.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No steps recorded yet')),
      );
    }

    final chart = BarChart(
      BarChartData(
        barGroups: history.asMap().entries.map((entry) {
          final index = entry.key;
          final day = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: day.steps.toDouble(),
                width: 20,
                // Days where the goal was reached stand out.
                color: day.wasGoalReached() ? colors.primary : colors.outline,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          // Show each bar's date (e.g. 12/3) under it.
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= history.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    history[index].getDate(),
                    style: const TextStyle(fontSize: 12),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    // Fixed height so the graph can sit inside the page's Column.
    // (The old version returned a whole Scaffold here, which can't be
    // placed inside a Column and kept the page from drawing.)
    return SizedBox(height: 200, child: chart);
  }
}