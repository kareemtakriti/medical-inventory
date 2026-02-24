import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/pay_invoice_dialog.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/custom_table_row.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/table_container.dart';

class InvoicePaymentsList extends StatefulWidget {
  const InvoicePaymentsList({super.key, required this.data});
  final Invoice data;
  @override
  State<InvoicePaymentsList> createState() => _InvoicePaymentsListState();
}

class _InvoicePaymentsListState extends State<InvoicePaymentsList> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  final InvoicesController _invoicesController = InvoicesController();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("سجل المدفوعات", style: TextStyle(fontWeight: FontWeight.bold)),
            BlocBuilder<InvoicesCubit, InvoicesState>(
              builder: (context, state) {
                return FutureBuilder(
                  initialData: widget.data,
                  future: _invoicesController.get(widget.data.id!),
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
        Container(
          margin: EdgeInsets.symmetric(vertical: 20),
          padding: EdgeInsets.all(20),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 0.5),
            borderRadius: BorderRadius.circular(16),
          ),

          child: BlocBuilder<InvoicesCubit, InvoicesState>(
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
                  FutureBuilder(
                    future: _moneyLogContoller.getInvoicePaymentsLog(widget.data),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        if (snapshot.data!.isNotEmpty) {
                          return SingleChildScrollView(
                            child: Column(
                              children: List.generate(snapshot.data!.length, (index) {
                                return CustomTableRow(
                                  rowItems: [
                                    Text(snapshot.data![index].amount.toString()),
                                    Text(DateFormat('d/M/yyyy').format(snapshot.data![index].date)),
                                    Text(snapshot.data![index].note ?? "-"),
                                    Text(
                                      snapshot.data![index].isFromBenfits
                                          ? "الارباح"
                                          : "راس المال الكاش",
                                    ),
                                    Text(
                                      _getTransactionType(snapshot.data![index].transactionType),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        snapshot.data![index].transactionType == 2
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
                            child: Center(child: Text("لايوجد سجل مدفوعات لهذه الفاتورة")),
                          );
                        }
                      } else {
                        return Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                  SizedBox(height: 50),
                  Divider(),
                  BlocBuilder<InvoicesCubit, InvoicesState>(
                    builder: (context, state) {
                      return FutureBuilder(
                        initialData: widget.data,
                        future: _invoicesController.get(widget.data.id!),
                        builder: (context, snapshot) {
                          return SizedBox(
                            width: double.infinity,
                            child: Center(child: Text("الديون المتبقية: ${snapshot.data!.loan}")),
                          );
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _showPayDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return PayInvoiceDialog(
          data: widget.data,
        );
      },
    );
  }

  String _getTransactionType(int type) {
    if (type == 1) {
      return "دفعة من العميل للمستودع";
    }
    if (type == 2) {
      return "إعادة دفعة للعميل من المستودع";
    }
    return "";
  }

  List<PopupMenuEntry> _popupMenuList({
    required BuildContext context,
    required MoneyTransaction transactionData,
  }) {
    List<PopupMenuEntry> result = [];
    if (transactionData.transactionType == 1) {
      result.add(
        _menuItem(
          title: "اعادة الدفعة",
          icon: Icons.request_quote_outlined,
          onTap: () async {
            await BlocProvider.of<InvoicesCubit>(context).reternInvoicePayment(transactionData);  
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
