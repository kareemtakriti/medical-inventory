import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';

class WarehouseContainer extends StatelessWidget {
  const WarehouseContainer({
    super.key,
    required this.future,
    required this.icon,
    required this.textColor,
    required this.iconColor,
    required this.title,
  });
  final Future<double>? future;
  final IconData icon;
  final Color textColor;
  final Color iconColor;
  final String title;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10),
      height: 200,
      width: 200,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(100), blurRadius: 6)],
        color: Color(0xFFF8FAFC),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: iconColor),
          SizedBox(height: 10),
          FutureBuilder<double>(
            initialData: 0,
            future: future,
            builder: (context, snapshot) {
              return Directionality(
                textDirection: TextDirection.ltr,
                child: AnimatedDigitWidget(
                  duration: Duration(milliseconds: 500),
                  enableSeparator: true,
                  value: snapshot.data,
                  textStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor),
                ),
              );
            },
          ),
          SizedBox(height: 10),
          Text(title),
        ],
      ),
    );
  }
}
