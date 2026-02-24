import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/address_controller.dart';

class AddressBestItemsBarChart extends StatefulWidget {
  const AddressBestItemsBarChart({super.key, required this.addressId});
  final int addressId;
  @override
  State<AddressBestItemsBarChart> createState() => _AddressBestItemsBarChartState();
}

class _AddressBestItemsBarChartState extends State<AddressBestItemsBarChart> {
  late TransformationController _transformationController;
  @override
  void initState() {
    _transformationController = TransformationController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return width >= 380
                ? Row(
                  children: [
                    const SizedBox(width: 52.0),
                    const SizedBox(height: 14),
                    Text(
                      'أفضل 10 اصناف مبيعا في المنطقة',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    
                  ],
                )
                : Column(
                  children: [
                    const Text(
                      'أفضل 10 اصناف مبيعا في المنطقة',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                  ],
                );
          },
        ),
        SizedBox(height: 40,),
        Container(
          height: 500,
          padding: EdgeInsets.symmetric(horizontal: 20),
          margin: EdgeInsets.symmetric(horizontal: 30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.green),
            boxShadow: [BoxShadow(color: const Color.fromARGB(255, 136, 198, 248), blurRadius: 10)],
          ),
          child: AspectRatio(
            aspectRatio: 3,
            child: FutureBuilder<Map<String, double>>(
              initialData: {"": 1000},
              future: AddressController().getTopItemsInAddress(widget.addressId),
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
                        maxY: max + (max * 0.1),
                      ),
                    ),
                    snapshot.data!.isEmpty
                        ? Center(child: Text("سيتم إظهار الاصناف التي اشرتاها العملاء في هذه المنطقة "))
                        : SizedBox(),
                  ],
                );
              },
            ),
          ),
        ),
      ],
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
          const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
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
    colors: [Colors.green, Colors.lightGreen],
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
