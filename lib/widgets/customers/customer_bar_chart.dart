import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/customer_controller.dart';

class CustomerBarChart extends StatefulWidget {
  const CustomerBarChart({super.key, required this.customerID});
  final int customerID;
  @override
  State<CustomerBarChart> createState() => _CustomerBarChartState();
}

class _CustomerBarChartState extends State<CustomerBarChart> {
  late TransformationController _transformationController;
  @override
  void initState() {
    _transformationController = TransformationController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, double>>(
      initialData: {"": 1000},
      future: CustomersController().getTotalCustomersItems(widget.customerID),
      builder: (context, snapshot) {
        List<double> temp = snapshot.data!.values.toList();
        temp.sort();
        double max = temp.isEmpty ? 0 : temp.last;
        return Stack(
          children: [
            BarChart(
              transformationConfig: FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                minScale: 1.0,
                maxScale: 25.0,
                panEnabled: true,
                scaleEnabled: true,
                transformationController: _transformationController,
              ),
              duration: Duration(milliseconds: 500),
              BarChartData(
                barTouchData: barTouchData,
                titlesData: _gettitlesData(snapshot.data!.keys.toList()),
                borderData: borderData,
                barGroups: _getBatChartGropData(snapshot.data!.values.toList()),
                gridData: const FlGridData(show: false),
                alignment: BarChartAlignment.spaceAround,
                groupsSpace: 80,
                maxY: max + 10,
              ),
            ),
            if (snapshot.data!.isEmpty)
              Center(child: Text("سيتم إظهار الاصناف التي اشرتاها العميل هنا ")),
          ],
        );
      },
    );
  }

  BarTouchData get barTouchData => BarTouchData(
    enabled: true,
    touchTooltipData: BarTouchTooltipData(
      getTooltipColor: (group) => Colors.transparent,
      tooltipPadding: EdgeInsets.zero,
      tooltipMargin: 8,
      getTooltipItem: (BarChartGroupData group, int groupIndex, BarChartRodData rod, int rodIndex) {
        return BarTooltipItem(
          rod.toY.round().toString(),
          const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
        );
      },
    ),
  );

  Widget getTitles(double value, TitleMeta meta, List<String> data) {
    final style = TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12);
    String text = data[value.toInt()];
    return SideTitleWidget(meta: meta, space: 4, child: Text(text, style: style));
  }

  FlTitlesData _gettitlesData(List<String> data) {
    return FlTitlesData(
      show: true,
      bottomTitles: AxisTitles(
        axisNameWidget: Text(
          "الأصناف",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 18),
        ),
        axisNameSize: 40,
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 30,
          getTitlesWidget: (value, meta) {
            return getTitles(value, meta, data);
          },
        ),
      ),
      rightTitles: AxisTitles(
        axisNameSize: 40,
        axisNameWidget: Text(
          "الكمية",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 18),
        ),
        sideTitles: SideTitles(showTitles: false),
      ),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    );
  }

  FlBorderData get borderData => FlBorderData(show: false);

  LinearGradient get _barsGradient => LinearGradient(
    colors: [Colors.blueAccent, Colors.lightBlue],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  List<BarChartGroupData> _getBatChartGropData(List<double> data) {
    return List.generate(data.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [BarChartRodData(toY: data[index], gradient: _barsGradient, width: 25)],
        showingTooltipIndicators: [0],
      );
    });
  }

  double getChartWidth(int length) {
    if (MediaQuery.of(context).size.width - 282 > (550 + (82 * length))) {
      return MediaQuery.of(context).size.width - 282;
    }
    return (550 + (82 * length)).toDouble();
  }
}
