import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/widgets/invoices/invoice_table_navigation_buttom.dart';

class InvoiceTableNavigationBar extends StatefulWidget {
  const InvoiceTableNavigationBar({super.key});

  @override
  State<InvoiceTableNavigationBar> createState() => _InvoiceTableNavigationBarState();
}

class _InvoiceTableNavigationBarState extends State<InvoiceTableNavigationBar> {
  final InvoicesController _invoicesController = InvoicesController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<InvoicesCubit, InvoicesState>(
        builder: (context, state) {
          DateTime? after = BlocProvider.of<InvoicesCubit>(context).after;
          DateTime? before = BlocProvider.of<InvoicesCubit>(context).before;
          int payStatus = BlocProvider.of<InvoicesCubit>(context).isFullyPaid;
          Delegate? delegate = BlocProvider.of<InvoicesCubit>(context).delegate;
          Customer? cusstomer = BlocProvider.of<InvoicesCubit>(context).customer;
          int offset = BlocProvider.of<InvoicesCubit>(context).offset;
          return FutureBuilder(
            future: _invoicesController.getAllCount(
              after: after, 
              before: before, 
              customer: cusstomer, 
              delegate: delegate, 
              payStatus: payStatus
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    InvoiceTableNavigationButtom(index: 0, maxPage: pages, selectedIndex: offset),
                    InvoiceTableNavigationButtom(
                      icon: Icons.arrow_back_ios_new,
                      isIndex: false,
                      maxPage: pages,
                      isForward: false,
                      selectedIndex: offset,
                    ),
                    ..._pageNavigatorGenerate(offset, pages, pages),
                    InvoiceTableNavigationButtom(
                      icon: Icons.arrow_forward_ios,
                      isIndex: false,
                      maxPage: pages,
                      isForward: true,
                      selectedIndex: offset,
                    ),
                    InvoiceTableNavigationButtom(
                      index: pages - 1,
                      maxPage: pages,
                      selectedIndex: offset,
                    ),
                  ],
                );
              } else {
                return SizedBox();
              }
            },
          );
        },
      ),
    );
  }

  List<Widget> _pageNavigatorGenerate(int selectedIndex, int listlength, int maxPage) {
    List<Widget> result = [];
    int counter = 0;
    int pointer = selectedIndex - 2;
    while (counter < 5 && pointer < listlength) {
      if (pointer >= 0) {
        result.add(
          InvoiceTableNavigationButtom(
            index: pointer,
            selectedIndex: selectedIndex,
            maxPage: maxPage,
          ),
        );
        counter++;
      }
      pointer++;
    }
    return result;
  }
}
