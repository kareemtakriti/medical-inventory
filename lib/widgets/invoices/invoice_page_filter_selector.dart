import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/widgets/invoices/invoices_page_delegate_selecter.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/select_customer_dialog.dart';

class InvoicePageFilterSelector extends StatefulWidget {
  const InvoicePageFilterSelector({super.key});

  @override
  State<InvoicePageFilterSelector> createState() => _InvoicePageFilterSelectorState();
}

class _InvoicePageFilterSelectorState extends State<InvoicePageFilterSelector> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10),
      width: 260,
      height: 150,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InvoicesPageDelegateSelecter(),
          SizedBox(height: 20,),
          SizedBox(width: 20),
          BlocBuilder<InvoicesCubit, InvoicesState>(
            builder: (context, state) {
              String customerName = "كل العملاء";
              if (BlocProvider.of<InvoicesCubit>(context).customer != null) {
                if (BlocProvider.of<InvoicesCubit>(context).customer!.rule == 1) {
                  customerName = BlocProvider.of<InvoicesCubit>(context).customer!.name!;
                } else {
                  customerName =
                      BlocProvider.of<InvoicesCubit>(context).customer!.doctorName ??
                      BlocProvider.of<InvoicesCubit>(context).customer!.name!;
                }
              }
              Color contanerColor = const Color.fromARGB(255, 201, 200, 200);
              if (BlocProvider.of<InvoicesCubit>(context).customer != null) {
                contanerColor = const Color.fromARGB(255, 153, 180, 226);
              }
              return InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: _showSelectCustomerDialog,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: contanerColor, blurRadius: 10)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.person, size: 14),
                      SizedBox(width: 10),
                      Text("العميل : $customerName"),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward_ios, size: 14),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showSelectCustomerDialog() {
    showDialog(context: context, builder: (context) {
      return SelectCustomerDialog(
        onSelect: (customerData) {
          BlocProvider.of<InvoicesCubit>(context).changeCustomerState(customerData);
          Navigator.pop(context);
        },
      );
    },);
  }
}
