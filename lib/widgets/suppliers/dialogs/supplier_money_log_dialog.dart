import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/close_dialog_buttom.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/custom_table_row.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/table_container.dart';

class SupplierMoneyLogDialog extends StatefulWidget {
  const SupplierMoneyLogDialog({super.key, required this.data});
  final Supplier data;
  @override
  State<SupplierMoneyLogDialog> createState() => _SupplierMoneyLogDialogState();
}

class _SupplierMoneyLogDialogState extends State<SupplierMoneyLogDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: EdgeInsets.all(30),
        child: SingleChildScrollView(
          child: Column(
            children: [
              CloseDialogButtom(),
              SizedBox(height: 20),
              Center(child: Text("سجل المدفوعات للمورد ${widget.data.name}")),
              SizedBox(height: 30),
              Container(
                height: 800,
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
                      child: BlocBuilder<PurchasesCubit, PurchasesState>(
                        builder: (context, state) {
                          return FutureBuilder(
                            future: MoneyLogContoller().getSupplierMoneyLog(widget.data.id!),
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
                                                snapshot.data![index].transactionType == 4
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
                                    child: Center(child: Text("لايوجد سجل مدفوعات للمورد")),
                                  );
                                }
                              } else {
                                return Center(child: CircularProgressIndicator());
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTransactionType(int type) {
    if (type == 4) {
      return "دفعة من المستودع للمورد";
    }
    if (type == 7) {
      return "إعادة الدفعة المورد للمستودع";
    }
    return "";
  }

  List<PopupMenuEntry> _popupMenuList({
    required BuildContext context,
    required MoneyTransaction transactionData,
  }) {
    List<PopupMenuEntry> result = [];
    if (transactionData.transactionType == 4) {
      result.add(
        _menuItem(
          title: "اعادة الدفعة",
          icon: Icons.request_quote_outlined,
          onTap: () async {
            await BlocProvider.of<PurchasesCubit>(context).returnPaymentPurchase(transactionData);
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
