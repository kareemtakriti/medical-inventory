import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/data_analysis_controller.dart';

class TotalProfits extends StatelessWidget {
  const TotalProfits({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 6)],
          color: Color(0xFFF8FAFC),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.line_axis , size: 30,), 
            SizedBox(height: 10,),
            FutureBuilder<double>(
              initialData: 0,
              future: DataAnalysisController().getProfits(),
              builder: (context, snapshot) {
                return Directionality(
                  textDirection: TextDirection.ltr,
                  child: AnimatedDigitWidget(
                    duration: Duration(seconds: 2 , milliseconds: 500),
                    enableSeparator: true,
                    value: snapshot.data,
                    textStyle: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue, 
                    ),
                  ),
                );
              },
            ),
            SizedBox(height: 10,),
            Text("مجموع المبيعات"),
          ],
        ),
      ),
    );
  }
}