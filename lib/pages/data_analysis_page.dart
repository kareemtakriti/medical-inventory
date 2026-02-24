import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/data_analysis/month_grand_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/month_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/month_sales.dart';
import 'package:medical_inventory/widgets/data_analysis/profits_and_grand_profits_line_chart.dart';
import 'package:medical_inventory/widgets/data_analysis/today_grand_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/today_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/today_sales.dart';
import 'package:medical_inventory/widgets/data_analysis/top_address.dart';
import 'package:medical_inventory/widgets/data_analysis/top_customers.dart';
import 'package:medical_inventory/widgets/data_analysis/total_grand_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/total_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/week_grand_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/week_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/week_sales.dart';
import 'package:medical_inventory/widgets/data_analysis/year_grand_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/year_profits.dart';
import 'package:medical_inventory/widgets/data_analysis/year_sales.dart';

class DataAnalysisPage extends StatelessWidget {
  const DataAnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Row(children: [Text("تحليل بيانات المستودع", style: TextStyle(fontSize: 25))]),
            SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: Column(
                spacing: 5,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      TodaySales(),
                      TodayProfits(),
                      TodayGrandProfits(),
                      WeekSales(),
                      WeekProfits(),
                      WeekGrandProfits(),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      MonthSales(),
                      MonthProfits(),
                      MonthGrandProfits(),
                      YearSales(),
                      YearProfits(),
                      YearGrandProfits(),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 30),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [TotalProfits(), TotalGrandProfits()]),
            ),
            SizedBox(height: 30),
            ProfitsAndGrandProfitsLineChart(),
            SizedBox(height: 100),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: TopCustomers()),
                SizedBox(width: 20),
                Expanded(child: TopAddress()),
              ],
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
