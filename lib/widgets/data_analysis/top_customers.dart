import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/database/data_analysis_controller.dart';
import 'package:medical_inventory/widgets/horizental_bar.dart';

class TopCustomers extends StatelessWidget {
  const TopCustomers({super.key});
  

  @override
  Widget build(BuildContext context) {
    final NumberFormat formater = NumberFormat("###,###.0#", "en_US");
    return FutureBuilder<Map<String, double>>(
      initialData: {},
      future: DataAnalysisController().getTopCustomers(),
      builder: (context, snapshot) {
        if (snapshot.data!.isNotEmpty) {
          return Column(
            spacing: 40,
            children: [
              Row(
                children: [Text("أفضل العملاء للمستودع" , style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),)],
              ),
              ...List.generate(snapshot.data!.length, (index) {
                return Row(
                  children: [
                    SizedBox(width: 100, child: Text(snapshot.data!.keys.toList()[index])),
                    Expanded(
                      child: HorizentalBar(
                        max: snapshot.data!.values.toList().first,
                        value: snapshot.data!.values.toList()[index],
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(width: 20),
                    SizedBox(
                      width: 100,
                      child: Text(
                        formater.format(snapshot.data!.values.toList()[index]),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ],
          );
        } else {
          return Center(child: Text("سيتم إظهار افضل العملاء لدى المستودع هنا "));
        }
      },
    );
  }
}
