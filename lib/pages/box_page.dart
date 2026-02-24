import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/widgets/box/box_page_filter.dart';
import 'package:medical_inventory/widgets/box/box_page_navigation_bar.dart';
import 'package:medical_inventory/widgets/box/box_table_item.dart';
import 'package:medical_inventory/widgets/box/capital_information.dart';
import 'package:medical_inventory/widgets/box/dialogs/withdraw_money_dialog.dart';
import 'package:medical_inventory/widgets/box/for_inventory_loan.dart';
import 'package:medical_inventory/widgets/box/on_inventory_loan.dart';
import 'package:medical_inventory/widgets/box/profits_information.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/table_container.dart';

class BoxPage extends StatefulWidget {
  const BoxPage({super.key});

  @override
  State<BoxPage> createState() => _BoxPageState();
}

class _BoxPageState extends State<BoxPage> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("الصندوق", style: TextStyle(fontSize: 25)),
                ElevatedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateColor.fromMap({
                      WidgetState.hovered: const Color.fromARGB(255, 118, 169, 211),
                      WidgetState.any: Colors.blue,
                    }),
                  ),
                  onPressed: _showWithdarwMoneyDialog,
                  child: Text("سحب مبلغ", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
            SizedBox(height: 30),
            Row(
              children: [
                Expanded(flex: 7, child: _infoContainer(CapitalInformation())),
                Expanded(flex: 5, child: _infoContainer(ProfitsInformation())),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: _infoContainer(
                    Row(
                      children: [
                        Expanded(child: OnInventoryLoan()),
                        Expanded(child: ForInventoryLoan()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
            Row(children: [Text("السجل المالي", style: TextStyle(fontSize: 25))]),
            SizedBox(height: 20),
            Wrap(
              children: List.generate(10, (index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 15,
                        width: 15,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _getTransactionColor(index + 1),
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(_getTransactionName(index + 1)),
                    ],
                  ),
                );
              }),
            ),
            SizedBox(height: 20),
            Container(
              height: 931,
              margin: EdgeInsets.symmetric(vertical: 20),
              padding: EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  BoxPageFilter(),
                  SizedBox(height: 30),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 244, 244, 244),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        TableContainer(child: Text("قيمة الدفعة")),
                        TableContainer(child: Text("التاريخ")),
                        TableContainer(flex: 4, child: Text("ملاحظات")),
                        TableContainer(child: Text("المصدر")),
                        TableContainer(child: Text("نوع الدفعة")),
                        TableContainer(flex: 1, child: SizedBox()),
                      ],
                    ),
                  ),
                  SizedBox(height: 10),
                  BlocBuilder<BoxCubit, BoxState>(
                    builder: (context, state) {
                      List<int> transactionsTypes = BlocProvider.of<BoxCubit>(context).transactionsTypes;
                      DateTime? after =  BlocProvider.of<BoxCubit>(context).after;
                      DateTime? before =  BlocProvider.of<BoxCubit>(context).before; 
                      double? lessThan =  BlocProvider.of<BoxCubit>(context).lessThan; 
                      double? moreThan =  BlocProvider.of<BoxCubit>(context).moreThan; 
                      int offset =  BlocProvider.of<BoxCubit>(context).offset;
                      return FutureBuilder(
                        future: _moneyLogContoller.getAll(
                        transactionsTypes: transactionsTypes, 
                        after: after, 
                        before: before, 
                        lessThan: lessThan, 
                        moreThan: moreThan, 
                        offset: offset,
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            if (snapshot.data!.isNotEmpty) {
                              return Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return BoxTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                        transactionColor: _getTransactionColor(snapshot.data![index].transactionType),
                                        transactionTypeName: _getTransactionName(snapshot.data![index].transactionType),
                                      );
                                    }),
                                  ),
                                ),
                              );
                            } else {
                              return Expanded(child: Center(child: Text("لا يوجد عمليات لعرضها")));
                            }
                          } else {
                            return Expanded(child: Center(child: CircularProgressIndicator()));
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            BoxPageNavigationBar()
          ],
        ),
      ),
    );
  }

  Widget _infoContainer(Widget child) {
    return Container(
      height: 270,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color.fromARGB(255, 225, 224, 224), blurRadius: 10)],
      ),
      child: child,
    );
  }

  void _showWithdarwMoneyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return WithdrawMoneyDialog();
      },
    );
  }

  Color _getTransactionColor(int transactionType) {
    switch (transactionType) {
      case 1:
        return Color(0xff4CAF50);
      case 2:
        return Color(0xff81C784);
      case 3:
        return Color(0xff2196F3);
      case 4:
        return Color(0xffF44336);
      case 5:
        return Color(0xff64B5F6);
      case 6:
        return Color(0xffFF9800);
      case 7:
        return Color(0xffE57373);
      case 8:
        return Color(0xffFFB74D);
      case 9:
        return Color(0xff9C27B0);
      case 10:
        return Color(0xffBA68C8);
      default:
        return Colors.transparent;
    }
  }

  String _getTransactionName(int transactionType) {
    switch (transactionType) {
      case 1:
        return "العميل للمستودع";
      case 2:
        return "إعادة الدفعة للعميل من المستودع";
      case 3:
        return "المدير لراس المال الكاش";
      case 4:
        return "دفعة المستودع للمورد";
      case 5:
        return "سحب المدير من المستودع";
      case 6:
        return "المستودع للمندوب";
      case 7:
        return "إعادة الدفعة من المورد للمستودع";
      case 8:
        return "إعادة الدفعة من المندوب للمستودع";
      case 9:
        return "مصاريف المتسودع";
      case 10:
        return "إعادة دفعة المصاريف للمستودع";
      default:
        return "";
    }
  }
}
