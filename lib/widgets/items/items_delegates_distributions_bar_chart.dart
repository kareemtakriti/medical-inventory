import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/items_controller.dart';

class ItemsDelegatesDistributionsBarChart extends StatefulWidget {
  const ItemsDelegatesDistributionsBarChart({super.key, required this.itemId});
  final int itemId;
  @override
  State<ItemsDelegatesDistributionsBarChart> createState() =>
      _ItemsDelegatesDistributionsBarChartState();
}

class _ItemsDelegatesDistributionsBarChartState extends State<ItemsDelegatesDistributionsBarChart> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, double>>(
      initialData: {"": 1000},
      future: ItemsController().getItemDelegatesDistributions(widget.itemId),
      builder: (context, snapshot) {
        List<double> temp = snapshot.data!.values.toList();
        temp.sort();
        double max = temp.isEmpty ? 0 : temp.last;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: getChartWidth(snapshot.data!.length),
            child: Stack(
              children: [
                BarChart(
                  duration: Duration(milliseconds: 500),
                  BarChartData(
                    barTouchData: barTouchData,
                    titlesData: _gettitlesData(snapshot.data!.keys.toList()),
                    borderData: borderData,
                    barGroups: _getBatChartGropData(snapshot.data!.values.toList()),
                    gridData: const FlGridData(show: false),
                    alignment: BarChartAlignment.center,
                    groupsSpace: 60,
                    maxY: max + 10,
                  ),
                ),
                snapshot.data!.isEmpty
                    ? Center(child: Text("سيتم إظهار المندوبين الذي سبق و ان باعوا من هذا الصنف هنا"))
                    : SizedBox(),
              ],
            ),
          ),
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
    return SideTitleWidget(
      meta: meta,
      space: 4,
      child: Text(text.substring(0, text.length > 10 ? 10 : text.length), style: style),
    );
  }

  FlTitlesData _gettitlesData(List<String> data) {
    return FlTitlesData(
      show: true,
      bottomTitles: AxisTitles(
        axisNameWidget: Text(
          "المنودبين",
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
          "كمية البيع",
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
    if (MediaQuery.of(context).size.width - 282 > (550 + (62 * length))) {
      return MediaQuery.of(context).size.width - 282;
    }
    return (550 + (62 * length)).toDouble();
  }
}
