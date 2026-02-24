import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';

class StatisticsContainer extends StatelessWidget {
  const StatisticsContainer({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });
  final Widget icon;
  final String title;
  final num value;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.all(30),
      margin: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color.fromARGB(255, 194, 194, 194), width: 0.5),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color.fromARGB(255, 194, 194, 194), blurRadius: 10)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          SizedBox(height: 5),
          Directionality(
            textDirection: TextDirection.ltr,
            child: AnimatedDigitWidget(
              duration: Duration(milliseconds: 500),
              enableSeparator: true,
              value: value,
              textStyle: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: const Color.fromARGB(255, 142, 141, 141),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
