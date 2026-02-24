import 'package:animated_digit/animated_digit.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'dart:ui' as ui;

class OnInventoryLoan extends StatefulWidget {
  const OnInventoryLoan({super.key});

  @override
  State<OnInventoryLoan> createState() => _OnInventoryLoanState();
}

class _OnInventoryLoanState extends State<OnInventoryLoan> {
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
                    "assets/svg/give-or-receive-money-svgrepo-com.svg",
                    colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcATop),
                  ),
                ),
                SizedBox(height: 20),
                FutureBuilder<double>(
                  initialData: 0.0,
                  future: _moneyLogContoller.getOnInventoryLoan(),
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
                          color: const Color.fromARGB(255, 255, 139, 7),
                        ),
                      ),
                    );
                  },
                ),
                Text("مجموع الديون على المستودع"),
              ],
            ),
            FutureBuilder<Map<String, double>>(
              initialData: {"delegatesLoan": 50000, "suppliersLoan": 50000},
              future: _moneyLogContoller.getOnInventoryLoanDetails(),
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
                              value: snapshot.data!['delegatesLoan'],
                              radius: 20,
                              color: Colors.deepOrange,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: snapshot.data!['suppliersLoan'],
                              color: Colors.orange,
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
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.orange),
                        ),
                        Text(
                          "  ديون للموردين ${_formater.format(snapshot.data!['suppliersLoan'])}",
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          height: 10,
                          width: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.deepOrange,
                          ),
                        ),
                        Text(
                          " ديون للمندوبين ${_formater.format(snapshot.data!['delegatesLoan'])}",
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
