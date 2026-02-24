import 'package:animated_digit/animated_digit.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'dart:ui' as ui;

class ForInventoryLoan extends StatefulWidget {
  const ForInventoryLoan({super.key});

  @override
  State<ForInventoryLoan> createState() => _ForInventoryLoanState();
}

class _ForInventoryLoanState extends State<ForInventoryLoan> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  final NumberFormat _formater = NumberFormat("###,###.0#", "en_US");
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 30),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Column(
              children: [
                SizedBox(
                  height: 50,
                  width: 50,
                  child: SvgPicture.asset(
                    "assets/svg/money_get.svg",
                    colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcATop),
                  ),
                ),
                SizedBox(height: 20),
                FutureBuilder<double>(
                  initialData: 0.0,
                  future: _moneyLogContoller.getForInventoryLoan(),
                  builder: (context, snapshot) {
                    return Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: AnimatedDigitWidget(
                        duration: Duration(seconds: 1),
                        enableSeparator: true,
                        value: snapshot.data,
                        textStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    );
                  },
                ),
                Text("مجموع الديون للمستودع"),
              ],
            ),
            FutureBuilder<Map<String, double>>(
              initialData: {"pharmaciesLoan": 50000, "doctorsLoan": 50000},
              future: _moneyLogContoller.getForInventoryLoanDetails(),
              builder: (context, snapshot) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      height: 100,
                      width: 100,
                      child: PieChart(
                        curve: Curves.easeIn,
                        duration: Duration(seconds: 1),
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 50,
                          sections: [
                            PieChartSectionData(
                              value: snapshot.data!['pharmaciesLoan'],
                              radius: 20,
                              color: Colors.blue,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: snapshot.data!['doctorsLoan'],
                              color: Colors.green,
                              radius: 20,
                              showTitle: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 25),
                    Row(
                      children: [
                        Container(
                          height: 10,
                          width: 10,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green),
                        ),
                        Text(
                          "  ديون من الأطباء ${_formater.format(snapshot.data!['doctorsLoan'])}",
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          height: 10,
                          width: 10,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.blue),
                        ),
                        Text(
                          " ديون من الصيديلات ${_formater.format(snapshot.data!['pharmaciesLoan'])}",
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
