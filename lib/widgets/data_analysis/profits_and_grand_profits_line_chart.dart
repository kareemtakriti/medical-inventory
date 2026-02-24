import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/database/data_analysis_controller.dart';
import 'package:medical_inventory/widgets/transformation_buttons.dart';

class ProfitsAndGrandProfitsLineChart extends StatefulWidget {
  const ProfitsAndGrandProfitsLineChart({super.key});

  @override
  State<ProfitsAndGrandProfitsLineChart> createState() => _ProfitsAndGrandProfitsLineChartState();
}

class _ProfitsAndGrandProfitsLineChartState extends State<ProfitsAndGrandProfitsLineChart> {
  late TransformationController _transformationController;
  final NumberFormat _formater = NumberFormat("###,###.0#", "en_US");
  @override
  void initState() {
    _transformationController = TransformationController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    const leftReservedSize = 52.0;
    return Column(
      spacing: 16,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return width >= 380
                ? Row(
                  children: [
                    const SizedBox(width: leftReservedSize),
                    const SizedBox(height: 14),
                    Text(
                      'سجل المبيعات و الارباح',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    Center(child: TransformationButtons(controller: _transformationController)),
                  ],
                )
                : Column(
                  children: [
                    const Text(
                      'سجل المبيعات و الارباح',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TransformationButtons(controller: _transformationController),
                  ],
                );
          },
        ),
        AspectRatio(
          aspectRatio: 3,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: FutureBuilder<List<Map<DateTime, double>>>(
              initialData: [
                {DateTime.now(): 1000},
                {DateTime.now(): 1000},
              ],
              future: DataAnalysisController().getProfitsAndGrandProfitsLog(),
              builder: (context, snapshot) {
                return LineChart(
                  transformationConfig: FlTransformationConfig(
                    scaleAxis: FlScaleAxis.horizontal,
                    minScale: 1.0,
                    maxScale: 25.0,
                    panEnabled: true,
                    scaleEnabled: true,
                    transformationController: _transformationController,
                  ),
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(snapshot.data![0].length, (index) {
                          return FlSpot(index.toDouble(), snapshot.data![0].values.toList()[index]);
                        }),
                        dotData: const FlDotData(show: false),
                        color: Colors.blue,
                        barWidth: 1,
                        shadow: const Shadow(color: Colors.green, blurRadius: 2),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [Colors.blue.withAlpha(50), Colors.blue.withAlpha(0)],
                            stops: const [0.5, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      LineChartBarData(
                        spots: List.generate(snapshot.data![1].length, (index) {
                          return FlSpot(index.toDouble(), snapshot.data![1].values.toList()[index]);
                        }),
                        dotData: const FlDotData(show: false),
                        color: Colors.green,
                        barWidth: 1,
                        shadow: const Shadow(color: Colors.blue, blurRadius: 2),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [Colors.green.withAlpha(50), Colors.green.withAlpha(0)],
                            stops: const [0.5, 1.0],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                    
                    lineTouchData: LineTouchData(
                      touchSpotThreshold: 5,
                      getTouchLineStart: (_, __) => -double.infinity,
                      getTouchLineEnd: (_, __) => double.infinity,
                      getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                        return spotIndexes.map((spotIndex) {
                          return TouchedSpotIndicatorData(
                            const FlLine(color: Colors.red, strokeWidth: 1.5, dashArray: [8, 2]),
                            FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 6,
                                  color: Colors.deepOrange  ,
                                  strokeWidth: 0,
                                  strokeColor: Colors.deepPurple,
                                );
                              },
                            ),
                          );
                        }).toList();
                      },
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                          return touchedBarSpots.map((barSpot) {
                            final double price = barSpot.y;
                            final DateTime date =
                                snapshot.data![0].keys.toList()[barSpot.x.toInt()];
                            List<TextSpan>? children = [];
                            if (barSpot.barIndex == 0) {
                              children.addAll([
                                TextSpan(
                                  text: '${date.year}/${date.month}/${date.day}',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                TextSpan(
                                  text: '\n${_formater.format(price)}',
                                  style: const TextStyle(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ]);
                            } else {
                              children.add(
                                TextSpan(
                                  text: '\n${_formater.format(price)}',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              );
                            }
                            return LineTooltipItem(
                              '',
                              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                              children: children,
                            );
                          }).toList();
                        },
                        getTooltipColor: (LineBarSpot barSpot) => Colors.white.withAlpha(200),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      show: true,
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(
                        drawBelowEverything: true,
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: leftReservedSize,
                          maxIncluded: false,
                          minIncluded: false,
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 38,
                          maxIncluded: false,
                          getTitlesWidget: (double value, TitleMeta meta) {
                            final date = snapshot.data![0].keys.toList()[value.toInt()];
                            return SideTitleWidget(
                              meta: meta,
                              child: Transform.rotate(
                                angle: -45 * 3.14 / 180,
                                child: Text(
                                  '${date.month}/${date.day}',
                                  style: const TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  duration: Duration.zero,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }
}
