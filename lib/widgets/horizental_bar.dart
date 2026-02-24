import 'package:flutter/material.dart';

class HorizentalBar extends StatelessWidget {
  const HorizentalBar({super.key, required this.max, required this.value, required this.color});
  final double max;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    double flex = (value * 100) / max;
    return Stack(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.grey[350],
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              flex: flex.round(),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            Expanded(
              flex: 100 - flex.round(),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
