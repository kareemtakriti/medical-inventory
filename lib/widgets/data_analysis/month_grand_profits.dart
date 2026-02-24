import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/data_analysis_controller.dart';

class MonthGrandProfits extends StatelessWidget {
  const MonthGrandProfits({super.key});

   @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      height: 150,
      width: 150,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 6)],
        color: Color(0xFFF8FAFC),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_view_month_rounded, size: 30 , color: Colors.blueGrey,),
          SizedBox(height: 10),
          FutureBuilder<double>(
            initialData: 0,
            future: DataAnalysisController().getMonthTotalCostsPayments(),
            builder: (context, snapshot) {
              return Directionality(
                textDirection: TextDirection.ltr,
                child: AnimatedDigitWidget(
                  duration: Duration(milliseconds: 500 , seconds: 1),
                  enableSeparator: true,
                  value: snapshot.data,
                  textStyle: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 10),
          Text("صافي أرباح الشهر"),
        ],
      ),
    );
  }
}