import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class DemoLineChart extends StatelessWidget {
  final List<double> points;
  const DemoLineChart({super.key, required this.points});
  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), points[i]));
    }
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: spots,
              barWidth: 3,
              color: Colors.teal,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: true, color: Colors.teal.withValues(alpha: 0.2)),
            ),
          ],
        ),
      ),
    );
  }
}

class DemoPieChart extends StatelessWidget {
  final List<double> values;
  const DemoPieChart({super.key, required this.values});
  @override
  Widget build(BuildContext context) {
    final total = values.fold<double>(0, (a, b) => a + b);
    return SizedBox(
      height: 180,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 30,
          sections: List.generate(values.length, (i) {
            final v = values[i];
            final pct = total == 0 ? 0 : (v / total) * 100;
            final color = [
              Colors.teal,
              Colors.cyan,
              Colors.indigo,
              Colors.orange,
              Colors.pink,
            ][i % 5];
            return PieChartSectionData(
              color: color,
              value: v,
              title: '${pct.toStringAsFixed(0)}%',
              titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
              radius: 46,
            );
          }),
        ),
      ),
    );
  }
}

class DemoDonutChart extends StatelessWidget {
  final double value;
  final double total;
  final List<Color> colors;
  const DemoDonutChart({super.key, required this.value, required this.total, this.colors = const [Colors.deepPurple, Colors.orange, Colors.amber]});
  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0, total);
    final remainder = (total - v).clamp(0, total);
    final data = [v, remainder];
    final sections = [
      PieChartSectionData(value: data[0].toDouble(), color: colors.first, radius: 40, title: ''),
      PieChartSectionData(value: data[1].toDouble(), color: Colors.grey.shade200, radius: 40, title: ''),
    ];
    return SizedBox(
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(PieChartData(sections: sections, centerSpaceRadius: 55, sectionsSpace: 0)),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value.toStringAsFixed(0), style: Theme.of(context).textTheme.titleLarge),
              const Text('Total application'),
            ],
          ),
        ],
      ),
    );
  }
}

class DemoBarChart extends StatelessWidget {
  final List<List<double>> groups;
  final List<Color> palette;
  const DemoBarChart({super.key, required this.groups, this.palette = const [Colors.red, Colors.amber, Colors.deepPurple]});
  @override
  Widget build(BuildContext context) {
    final barGroups = <BarChartGroupData>[];
    for (var i = 0; i < groups.length; i++) {
      final bars = <BarChartRodData>[];
      for (var j = 0; j < groups[i].length; j++) {
        bars.add(BarChartRodData(toY: groups[i][j], width: 10, borderRadius: BorderRadius.circular(2), color: palette[j % palette.length]));
      }
      barGroups.add(BarChartGroupData(x: i, barRods: bars, barsSpace: 6));
    }
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: barGroups,
        ),
      ),
    );
  }
}

class DemoAreaChart extends StatelessWidget {
  final List<double> points;
  const DemoAreaChart({super.key, required this.points});
  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[];
    for (var i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), points[i]));
    }
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: spots,
              barWidth: 3,
              color: Colors.deepPurple,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(colors: [Colors.deepPurple.withValues(alpha: 0.4), Colors.deepPurple.withValues(alpha: 0.05)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
