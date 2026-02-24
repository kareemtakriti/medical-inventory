import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_popup/flutter_popup.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/widgets/invoices/invoice_page_filter_selector.dart';
import 'package:medical_inventory/widgets/invoices/invoices_page_date_selector.dart';
import 'package:medical_inventory/widgets/invoices/invoices_page_pay_state_selector.dart';

class InvoicePageFilter extends StatefulWidget {
  const InvoicePageFilter({super.key});

  @override
  State<InvoicePageFilter> createState() => _InvoicePageFilterState();
}

class _InvoicePageFilterState extends State<InvoicePageFilter> {
  final _popupDateKey = GlobalKey<CustomPopupState>();
  final _popupFilterKey = GlobalKey<CustomPopupState>();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomPopup(
          key: _popupFilterKey,
          content: InvoicePageFilterSelector(),
          child: BlocBuilder<InvoicesCubit, InvoicesState>(
            builder: (context, state) {
              Color contanerColor = const Color.fromARGB(255, 201, 200, 200);
              if (BlocProvider.of<InvoicesCubit>(context).customer != null ||
                  BlocProvider.of<InvoicesCubit>(context).delegate != null) {
                contanerColor = const Color.fromARGB(255, 153, 180, 226);
              }
              return AnimatedContainer(
                duration: Duration(milliseconds: 300),
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: contanerColor, blurRadius: 10)],
                ),
                child: Row(
                  children: [
                    Text("تصفية"),
                    SizedBox(width: 20,),
                    Icon(Icons.filter_list_rounded)
                  ],
                ),
              );
            },
          ),
        ),
        Row(
          children: [
            CustomPopup(
              key: _popupDateKey,
              content: InvoicesPageDateSelector(),
              child: BlocBuilder<InvoicesCubit, InvoicesState>(
                buildWhen: (previous, current) {
                  return current is ChangeDateState;
                },
                builder: (context, state) {
                  Color contanerColor = const Color.fromARGB(255, 201, 200, 200);
                  if (BlocProvider.of<InvoicesCubit>(context).before != null ||
                      BlocProvider.of<InvoicesCubit>(context).after != null) {
                    contanerColor = const Color.fromARGB(255, 153, 180, 226);
                  }
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: contanerColor, blurRadius: 10)],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.date_range_rounded),
                        SizedBox(width: 10),
                        Text("التاريخ"),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: 20),
            InvoicesPagePayStateSelector(),
          ],
        ),
      ],
    );
  }
}
