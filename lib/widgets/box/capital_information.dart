import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/widgets/box/dialogs/add_money_to_capital.dart';
import 'dart:ui' as ui;

class CapitalInformation extends StatefulWidget {
  const CapitalInformation({super.key});

  @override
  State<CapitalInformation> createState() => _CapitalInformationState();
}

class _CapitalInformationState extends State<CapitalInformation> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("رأس مال المستودع", style: TextStyle(fontWeight: FontWeight.bold)),
            IconButton(
              tooltip: "إضافة مبلغ الى راس المال",
              style: ButtonStyle(
                iconColor: WidgetStatePropertyAll(Colors.green),
                side: WidgetStatePropertyAll(BorderSide(color: Colors.green)),
              ),
              onPressed: _showAddMoneyToCapitalDialog,
              icon: Icon(Icons.add),
            ),
          ],
        ),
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
                    "assets/svg/medicine-health-medical-drug-pharmacy-pill-capsule-svgrepo-com.svg",
                    colorFilter: ColorFilter.mode(Colors.blue, BlendMode.srcATop),
                  ),
                ),
                SizedBox(height: 20),
                FutureBuilder<double>(
                  initialData: 0.0,
                  future: _moneyLogContoller.getallItemsCapital(),
                  builder: (context, snapshot) {
                    return Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: AnimatedDigitWidget(
                        duration: Duration(milliseconds: 500),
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
                SizedBox(height: 20),
                Text("قيمة الادوية في المستودع"),
              ],
            ),
            Column(
              children: [
                SizedBox(height: 50, width: 50, child: SvgPicture.asset("assets/svg/cash.svg")),
                SizedBox(height: 20),
                BlocBuilder<BoxCubit, BoxState>(
                  buildWhen: (previous, current) {
                    return current is ChangeCapitalState;
                  },
                  builder: (context, state) {
                    return FutureBuilder<MoneyTransaction>(
                      initialData: MoneyTransaction(
                        amount: 0,
                        currentBenefits: 0,
                        currentCaputal: 0.0,
                        date: DateTime.now(),
                        isFromBenfits: true,
                        transactionType: 0,
                      ),
                      future: _moneyLogContoller.getLast(),
                      builder: (context, snapshot) {
                        return Directionality(
                          textDirection: ui.TextDirection.ltr,
                          child: AnimatedDigitWidget(
                            duration: Duration(milliseconds: 500),
                            enableSeparator: true,
                            value: snapshot.data!.currentCaputal,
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
                Text("قيمة رأس المال الكاش"),
              ],
            ),
          ],
        ),
      ],
    );
  }

  void _showAddMoneyToCapitalDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AddMoneyToCapital();
      },
    );
  }
}
