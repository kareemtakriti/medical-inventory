import 'package:flutter/material.dart';

class TableContainer extends StatelessWidget {
  const TableContainer({super.key, required this.child , this.flex = 2});
  final Widget child;
  final int flex;
  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
        child: Center(child: child),
      ),
    );
  }
}