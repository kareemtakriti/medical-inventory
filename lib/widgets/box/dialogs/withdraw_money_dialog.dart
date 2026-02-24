import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class WithdrawMoneyDialog extends StatefulWidget {
  const WithdrawMoneyDialog({super.key});

  @override
  State<WithdrawMoneyDialog> createState() => _WithdrawMoneyDialogState();
}

class _WithdrawMoneyDialogState extends State<WithdrawMoneyDialog> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  Set<int> _isFromBebefits = {1};
  Set<int> _isInventoryCosts = {9};
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  NumberFormat formater = NumberFormat("###,###.0#", "en_US");

  String? _amountError;
  String? _noteError;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(30),
          width: 400,
          child: Column(
            children: [
              Row(
                children: [
                  Text("سحب مبلغ من المستودع", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              SizedBox(height: 30),
              FutureBuilder<MoneyTransaction>(
                initialData: MoneyTransaction(
                  amount: 0,
                  currentBenefits: 0,
                  currentCaputal: 0,
                  date: DateTime.now(),
                  isFromBenfits: false,
                  transactionType: 0,
                ),
                future: _moneyLogContoller.getLast(),
                builder: (context, snapshot) {
                  return Column(
                    children: [
                      Row(children: [Text("مصدر السحب")]),
                      SizedBox(height: 20),
                      SizedBox(
                        width: 320,
                        child: SegmentedButton<int>(
                          style: ButtonStyle(
                            backgroundColor: WidgetStateMapper({
                              WidgetState.selected: Colors.blueAccent.withAlpha(200),
                              WidgetState.any: Colors.white,
                            }),
                          ),
                          showSelectedIcon: false,
                          onSelectionChanged: (p0) {
                            setState(() {
                              _isFromBebefits = p0;
                              if (p0.first == 1) {
                                if (_amountController.text.isNotEmpty &&
                                    double.parse(_amountController.text) >
                                        snapshot.data!.currentBenefits) {
                                  _amountController.text =
                                      snapshot.data!.currentBenefits.toString();
                                }
                              } else {
                                if (_amountController.text.isNotEmpty &&
                                    double.parse(_amountController.text) >
                                        snapshot.data!.currentCaputal) {
                                  _amountController.text = snapshot.data!.currentCaputal.toString();
                                }
                              }
                              setState(() {});
                            });
                          },
                          segments: [
                            ButtonSegment(
                              value: 1,
                              label: Text(
                                'من الصندوق',
                                style: TextStyle(
                                  color:
                                      _isFromBebefits.first == 1 ? Colors.white : Colors.blueGrey,
                                ),
                              ),
                            ),
                            ButtonSegment(
                              value: 0,
                              label: Text(
                                'من راس المال الكاش',
                                style: TextStyle(
                                  color:
                                      _isFromBebefits.first == 0 ? Colors.white : Colors.blueGrey,
                                ),
                              ),
                            ),
                          ],
                          multiSelectionEnabled: false,
                          selected: _isFromBebefits,
                        ),
                      ),
                      SizedBox(height: 20),
                      Row(children: [Text("نوع السحب")]),
                      SizedBox(height: 20),
                      SizedBox(
                        width: 320,
                        child: SegmentedButton<int>(
                          expandedInsets: EdgeInsets.symmetric(horizontal: 0),
                          style: ButtonStyle(
                            backgroundColor: WidgetStateMapper({
                              WidgetState.selected: Colors.green.withAlpha(200),
                              WidgetState.any: Colors.white,
                            }),
                          ),
                          showSelectedIcon: false,
                          onSelectionChanged: (p0) {
                            setState(() {
                              _isInventoryCosts = p0;
                              _noteError = null;
                              setState(() {});
                            });
                          },
                          segments: [
                            ButtonSegment(
                              value: 9,
                              label: Text(
                                'مصاريف مستودع',
                                style: TextStyle(
                                  color:
                                      _isInventoryCosts.first == 9 ? Colors.white : Colors.blueGrey,
                                ),
                              ),
                            ),
                            ButtonSegment(
                              value: 5,
                              label: Text(
                                'سحب أرباح',
                                style: TextStyle(
                                  color:
                                      _isInventoryCosts.first == 5 ? Colors.white : Colors.blueGrey,
                                ),
                              ),
                            ),
                          ],
                          multiSelectionEnabled: false,
                          selected: _isInventoryCosts,
                        ),
                      ),
                      SizedBox(height: 30),
                      TextField(
                        controller: _amountController,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'المبلغ',
                          errorText: _amountError,
                          helperText:
                              _isFromBebefits.first == 1
                                  ? "الصندوق الحالي : ${snapshot.data!.currentBenefits}"
                                  : "رأس المال الحالي : ${snapshot.data!.currentCaputal}",
                        ),
                        onChanged: (value) {
                          if (value.isEmpty) {
                            _amountController.text = "0";
                          }
                          if (_isFromBebefits.first == 1) {
                            if (double.parse(_amountController.text) >
                                snapshot.data!.currentBenefits) {
                              _amountController.text = snapshot.data!.currentBenefits.toString();
                            }
                          } else {
                            if (double.parse(_amountController.text) >
                                snapshot.data!.currentCaputal) {
                              _amountController.text = snapshot.data!.currentCaputal.toString();
                            }
                          }
                        },
                      ),
                      SizedBox(height: 30),
                      TextField(
                        controller: _noteController,
                        decoration: InputDecoration(
                          errorText: _noteError,
                          labelText: 'ملاحظة',
                          helperText:
                              _isInventoryCosts.first == 9 ? "يجب ذكر في الملاحظة سبب السحب" : "",
                        ),
                      ),
                      SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CustomButtom(
                            bottomColor: Colors.transparent,
                            hoverColor: const Color.fromARGB(30, 33, 149, 243),
                            title: "إلغاء",
                            onTap: () {
                              Navigator.pop(context);
                            },
                            contentColor: Colors.blue,
                            contentHoverColor: Colors.blue,
                          ),
                          SizedBox(width: 10),
                          CustomButtom(
                            bottomColor: Colors.blue,
                            hoverColor: const Color.fromARGB(255, 84, 172, 243),
                            onTap: _withdrawMoney,
                            title: "سحب",
                            contentColor: Colors.white,
                            contentHoverColor: Colors.white,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _withdrawMoney() async {
    int errors = 0;
    if (_amountController.text.isEmpty || double.parse(_amountController.text.toString()) <= 0) {
      _amountError = "لا يمكن ان يكون فارغ";
      errors++;
    }
    if (_isInventoryCosts.first == 9 && _noteController.text.isEmpty) {
      _noteError = "يجب ذكر في الملاحظة سبب السحب";
      errors++;
    }
    if (errors < 1) {
      await BlocProvider.of<BoxCubit>(context).withdrawMoney(
        amount: double.parse(_amountController.text),
        isFromCapital: _isFromBebefits.first == 1 ? false : true,
        type: _isInventoryCosts.first,
        note: _noteController.text,
      );
      Navigator.pop(context);
    } else {
      setState(() {});
    }
  }
}
