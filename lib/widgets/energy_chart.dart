import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/energy_provider.dart';

class EnergyChart extends StatefulWidget {
  const EnergyChart({super.key});

  @override
  State<EnergyChart> createState() => _EnergyChartState();
}

class _EnergyChartState extends State<EnergyChart>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.blue[700],
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: Colors.blue[700],
              indicatorWeight: 3,
              tabs: const [
                Tab(text: 'Voltage'),
                Tab(text: 'Current'),
                Tab(text: 'Power'),
              ],
            ),
          ),
          SizedBox(
            height: 250,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildChart(ChartType.voltage),
                _buildChart(ChartType.current),
                _buildChart(ChartType.power),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ChartType type) {
    return Consumer<EnergyProvider>(
      builder: (context, provider, child) {
        List<ChartDataPoint> data;
        String unit;
        Color lineColor;

        switch (type) {
          case ChartType.voltage:
            data = provider.voltageHistory;
            unit = 'V';
            lineColor = Colors.blue;
            break;
          case ChartType.current:
            data = provider.currentHistory;
            unit = 'A';
            lineColor = Colors.green;
            break;
          case ChartType.power:
            data = provider.powerHistory;
            unit = 'W';
            lineColor = Colors.orange;
            break;
        }

        if (data.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.show_chart,
                  size: 48,
                  color: Colors.grey,
                ),
                SizedBox(height: 8),
                Text(
                  'No data available',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        // Find min and max values for Y-axis
        final values = data.map((point) => point.value).toList();
        final minY = values.reduce((a, b) => a < b ? a : b);
        final maxY = values.reduce((a, b) => a > b ? a : b);
        final range = maxY - minY;
        final paddedMinY = minY - (range * 0.1);
        final paddedMaxY = maxY + (range * 0.1);

        // Convert data points to FlSpot
        final spots = data.asMap().entries.map((entry) {
          return FlSpot(entry.key.toDouble(), entry.value.value);
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: range > 0 ? range / 5 : 1,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey[300],
                    strokeWidth: 1,
                  );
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
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: data.length > 10 ? data.length / 5 : 1,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() >= 0 && value.toInt() < data.length) {
                        final point = data[value.toInt()];
                        final timeStr =
                            '${point.time.hour.toString().padLeft(2, '0')}:'
                            '${point.time.minute.toString().padLeft(2, '0')}';
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          child: Text(
                            timeStr,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 10,
                            ),
                          ),
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: range > 0 ? range / 4 : 1,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        '${value.toStringAsFixed(1)}$unit',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey[300]!, width: 1),
              ),
              minX: 0,
              maxX: data.length > 1 ? data.length.toDouble() - 1 : 1,
              minY: paddedMinY,
              maxY: paddedMaxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: lineColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: data.length <= 10,
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 4,
                        color: lineColor,
                        strokeWidth: 2,
                        strokeColor: Colors.white,
                      );
                    },
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: lineColor.withOpacity(0.1),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                enabled: true,
                touchTooltipData: LineTouchTooltipData(
                  tooltipBgColor: Colors.black87,
                  tooltipRoundedRadius: 8,
                  getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                    return touchedBarSpots.map((barSpot) {
                      final pointIndex = barSpot.x.toInt();
                      if (pointIndex >= 0 && pointIndex < data.length) {
                        final point = data[pointIndex];
                        final timeStr =
                            '${point.time.hour.toString().padLeft(2, '0')}:'
                            '${point.time.minute.toString().padLeft(2, '0')}:'
                            '${point.time.second.toString().padLeft(2, '0')}';
                        return LineTooltipItem(
                          '$timeStr\n${point.value.toStringAsFixed(2)} $unit',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        );
                      }
                      return null;
                    }).toList();
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

enum ChartType {
  voltage,
  current,
  power,
}
