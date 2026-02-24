import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'dart:ui' as ui;

class ProfitsInformation extends StatefulWidget {
  const ProfitsInformation({super.key});

  @override
  State<ProfitsInformation> createState() => _ProfitsInformationState();
}

class _ProfitsInformationState extends State<ProfitsInformation> {
  NumberFormat formater = NumberFormat("###,###.0#", "en_US");
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(children: [Text("الصندوق", style: TextStyle(fontWeight: FontWeight.bold))]),
        SizedBox(height: 30),
        Icon(Icons.inbox, size: 50, color: Colors.blue),
        SizedBox(height: 20),
        BlocBuilder<BoxCubit, BoxState>(
          buildWhen: (previous, current) {
            return current is ChangeProfitsState;
          },
          builder: (context, state) {
            return FutureBuilder<MoneyTransaction>(
              initialData: MoneyTransaction(
                amount: 0,
                currentBenefits: 0,
                currentCaputal: 0,
                date: DateTime.now(),
                isFromBenfits: true,
                transactionType: 0,
              ),
              future: MoneyLogContoller().getLast(),
              builder: (context, snapshot) {
                return Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: AnimatedDigitWidget(
                    duration: Duration(milliseconds: 500),
                    enableSeparator: true,
                    value: snapshot.data!.currentBenefits,
                    textStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                );
              },
            );
          },
        ),
        SizedBox(height: 20),
        Text("قيمة المبلغ في الصندوق"),
      ],
    );
  }
}
