import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/widgets/delegates/dialogs/pay_delegate_dialog.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/custom_table_row.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/table_container.dart';
import 'package:medical_inventory/widgets/statistics_container.dart';

class DelegatePaymentsListDialog extends StatefulWidget {
  const DelegatePaymentsListDialog({super.key, required this.data});
  final Delegate data;
  @override
  State<DelegatePaymentsListDialog> createState() => _DelegatePaymentsListDialogState();
}

class _DelegatePaymentsListDialogState extends State<DelegatePaymentsListDialog> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  final DelegatesController _delegatesController = DelegatesController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  height: 30,
                  width: 30,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.close),
                      iconSize: 16,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateMapper({
                          WidgetState.hovered: Colors.transparent,
                          WidgetState.any: Colors.redAccent,
                        }),
                        iconColor: WidgetStateMapper({
                          WidgetState.hovered: Colors.redAccent,
                          WidgetState.any: Colors.white,
                        }),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Center(
              child: Text(
                "سجل المفوعات للمندوب ${widget.data.name}",
                style: TextStyle(fontSize: 16),
              ),
            ),
            SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: BlocBuilder<DelegatesCubit, DelegatesState>(
                    builder: (context, state) {
                      return FutureBuilder(
                        initialData: widget.data,
                        future: _delegatesController.get(widget.data.id!),
                        builder: (context, snapshot) {
                          return StatisticsContainer(
                            icon: SizedBox(
                              height: 40,
                              width: 40,
                              child: SvgPicture.asset(
                                "assets/svg/money-tick.svg",
                                colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcATop),
                              ),
                            ),
                            title: "الديون المتبقية",
                            value: snapshot.data!.loan,
                            valueColor: snapshot.data!.loan > 0 ? Colors.red : Colors.green,
                          );
                        },
                      );
                    },
                  ),
                ),
                Expanded(
                  child: StatisticsContainer(
                    icon: SizedBox(
                      height: 40,
                      width: 40,
                      child: SvgPicture.asset("assets/svg/profits-dollar-svgrepo-com.svg"),
                    ),
                    title: "مجموع الارباح",
                    value: widget.data.totalProfit,
                  ),
                ),
                Expanded(
                  child: StatisticsContainer(
                    icon: SizedBox(
                      height: 40,
                      width: 40,
                      child: SvgPicture.asset("assets/svg/invoice-bill-svgrepo-com.svg"),
                    ),
                    title: "مجموع الفواتير",
                    value: widget.data.totalInvoice,
                  ),
                ),
              ],
            ),
            SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("سجل المدفوعات", style: TextStyle(fontWeight: FontWeight.bold)),
                BlocBuilder<DelegatesCubit, DelegatesState>(
                  builder: (context, state) {
                    return FutureBuilder(
                      initialData: widget.data,
                      future: _delegatesController.get(widget.data.id!),
                      builder: (context, snapshot) {
                        return snapshot.data!.loan > 0
                            ? IconButton(
                              tooltip: "إضافة دفعة",
                              style: ButtonStyle(
                                backgroundColor: WidgetStateMapper({WidgetState.any: Colors.blue}),
                              ),
                              onPressed: _showPayDialog,
                              icon: Icon(Icons.payments_outlined, color: Colors.white),
                            )
                            : SizedBox();
                      },
                    );
                  },
                ),
              ],
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 20),
                padding: EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(width: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: BlocBuilder<DelegatesCubit, DelegatesState>(
                  buildWhen: (previous, current) {
                    return current is PaymentChangeState;
                  },
                  builder: (context, state) {
                    return Column(
                      children: [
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
                              TableContainer(child: Text("ملاحظات")),
                              TableContainer(child: Text("المصدر")),
                              TableContainer(child: Text("نوع الدفعة")),
                              TableContainer(flex: 1, child: SizedBox()),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Expanded(
                          child: FutureBuilder(
                            future: _moneyLogContoller.getDelegatePaymentsLog(widget.data),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                if (snapshot.data!.isNotEmpty) {
                                  return SingleChildScrollView(
                                    child: Column(
                                      children: List.generate(snapshot.data!.length, (index) {
                                        return CustomTableRow(
                                          rowItems: [
                                            Text(snapshot.data![index].amount.toString()),
                                            Text(
                                              DateFormat('d/M/yyyy').format(snapshot.data![index].date),
                                            ),
                                            Text(snapshot.data![index].note ?? "-"),
                                            Text(
                                              snapshot.data![index].isFromBenfits
                                                  ? "الارباح"
                                                  : "راس المال الكاش",
                                            ),
                                            Text(
                                              _getTransactionType(
                                                snapshot.data![index].transactionType,
                                              ),
                                            ),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                snapshot.data![index].transactionType == 6
                                                    ? Icon(Icons.arrow_downward, color: Colors.red)
                                                    : Icon(Icons.arrow_upward, color: Colors.green),
                                                SizedBox(
                                                  child: PopupMenuButton(
                                                    tooltip: 'خيارات',
                                                    iconSize: 15,
                                                    itemBuilder: (context) {
                                                      return _popupMenuList(
                                                        context: context,
                                                        transactionData: snapshot.data![index],
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                          isLastIndex: index == (snapshot.data!.length - 1),
                                        );
                                      }),
                                    ),
                                  );
                                } else {
                                  return SizedBox(
                                    height: 100,
                                    child: Center(child: Text("لايوجد سجل مدفوعات للمندوب")),
                                  );
                                }
                              } else {
                                return Center(child: CircularProgressIndicator());
                              }
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPayDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return PayDelegateDialog(delegate: widget.data);
      },
    );
  }

  String _getTransactionType(int type) {
    if (type == 6) {
      return "دفعة من المستودع للمندوب";
    }
    if (type == 8) {
      return "إعادة الدفعة من المندوب للمستودع";
    }
    return "";
  }

  List<PopupMenuEntry> _popupMenuList({
    required BuildContext context,
    required MoneyTransaction transactionData,
  }) {
    List<PopupMenuEntry> result = [];
    if (transactionData.transactionType == 6) {
      result.add(
        _menuItem(
          title: "اعادة الدفعة",
          icon: Icons.request_quote_outlined,
          onTap: () async {
            await BlocProvider.of<DelegatesCubit>(context).reternPayment(transactionData);
          },
        ),
      );
    }
    return result;
  }

  PopupMenuItem<dynamic> _menuItem({
    required String title,
    required IconData icon,
    required void Function()? onTap,
    Color? iconColor,
  }) {
    return PopupMenuItem(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 18, color: iconColor),
          Text(title, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
