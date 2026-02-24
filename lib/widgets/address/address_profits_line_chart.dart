import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/widgets/transformation_buttons.dart';

class AddressProfitsLineChart extends StatefulWidget {
  const AddressProfitsLineChart({super.key, required this.addressId});
  final int addressId;
  @override
  State<AddressProfitsLineChart> createState() => _AddressProfitsLineChartState();
}

class _AddressProfitsLineChartState extends State<AddressProfitsLineChart> {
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
                      'سجل المبيعات في المنطقة',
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
                      'سجل المبيعات في المنطقة',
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
            child: FutureBuilder<Map<DateTime, double>>(
              initialData: {DateTime.now(): 1000},
              future: AddressController().getAdressProfitsLog(widget.addressId),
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
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(snapshot.data!.length, (index) {
                          return FlSpot(index.toDouble(), snapshot.data!.values.toList()[index]);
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
                                  color: Colors.blue,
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
                            final price = barSpot.y;
                            final date = snapshot.data!.keys.toList()[barSpot.x.toInt()];
                            return LineTooltipItem(
                              '',
                              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                              children: [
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
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            );
                          }).toList();
                        },
                        getTooltipColor: (LineBarSpot barSpot) => Colors.white.withAlpha(150),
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
                            final date = snapshot.data!.keys.toList()[value.toInt()];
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
                  duration: Duration(milliseconds: 500),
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
