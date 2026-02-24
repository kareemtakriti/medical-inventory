import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/widgets/invoices/invoice_page_filter.dart';
import 'package:medical_inventory/widgets/invoices/invoice_table_item.dart';
import 'package:medical_inventory/widgets/invoices/invoice_table_navigation_bar.dart';
import 'package:medical_inventory/widgets/invoices/invoices_page_header.dart';
import 'package:medical_inventory/widgets/invoices/invoices_table_header.dart';
import 'package:medical_inventory/widgets/statistics_container.dart';

class InvoicesPage extends StatefulWidget {
  const InvoicesPage({super.key});

  @override
  State<InvoicesPage> createState() => _InvoicesPageState();
}

class _InvoicesPageState extends State<InvoicesPage> {
  final InvoicesController _invoicesController = InvoicesController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: SingleChildScrollView(
        child: Column(
          children: [
            InvoicesPageHeader(),
            SizedBox(height: 30),
            BlocBuilder<InvoicesCubit, InvoicesState>(
              buildWhen: (previous, current) {
                return current is NewInvoiceState || current is PaymentChangeState;
              },
              builder: (context, state) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: FutureBuilder<int>(
                        future: _invoicesController.getAllCount(payStatus: 1),
                        initialData: 0,
                        builder: (context, snapshot) {
                          return StatisticsContainer(
                            icon: SizedBox(
                              height: 40,
                              width: 40,
                              child: SvgPicture.asset(
                                "assets/svg/money-tick.svg",
                                colorFilter: ColorFilter.mode(Colors.green, BlendMode.srcATop),
                              ),
                            ),
                            title: "مكتملة الدفع",
                            value: snapshot.data!,
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<int>(
                        future: _invoicesController.getAllCount(payStatus: 2),
                        initialData: 0,
                        builder: (context, snapshot) {
                          return StatisticsContainer(
                            icon: SizedBox(
                              height: 40,
                              width: 40,
                              child: SvgPicture.asset(
                                "assets/svg/money-time.svg",
                                colorFilter: ColorFilter.mode(Colors.red, BlendMode.srcATop),
                              ),
                            ),
                            title: "غير مكتملة مكتملة الدفع",
                            value: snapshot.data!,
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: FutureBuilder<int>(
                        initialData: 0,
                        future: _invoicesController.getAllCount(),
                        builder: (context, snapshot) {
                          return StatisticsContainer(
                            icon: SizedBox(
                              height: 40,
                              width: 40,
                              child: SvgPicture.asset(
                                "assets/svg/invoice-receipt.svg",
                                colorFilter: ColorFilter.mode(Colors.black, BlendMode.srcATop),
                              ),
                            ),
                            title: "جميع الفواتير",
                            value: snapshot.data!,
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            SizedBox(height: 30),
            Container(
              height: 931,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  InvoicePageFilter(),
                  InvoicesTableHeader(),
                  BlocBuilder<InvoicesCubit, InvoicesState>(

                    builder: (context, state) {
                      String orderBy = BlocProvider.of<InvoicesCubit>(context).orderBy;
                      int offset = BlocProvider.of<InvoicesCubit>(context).offset;
                      bool isASC = BlocProvider.of<InvoicesCubit>(context).isASC;
                      DateTime? after = BlocProvider.of<InvoicesCubit>(context).after;
                      DateTime? before = BlocProvider.of<InvoicesCubit>(context).before;
                      int payStatus = BlocProvider.of<InvoicesCubit>(context).isFullyPaid;
                      Delegate? delegate = BlocProvider.of<InvoicesCubit>(context).delegate;
                      Customer? cusstomer = BlocProvider.of<InvoicesCubit>(context).customer;
                      return Expanded(
                        child: FutureBuilder(
                          future: _invoicesController.getAll(
                            after: after,
                            before: before,
                            customer: cusstomer,
                            delegate: delegate,
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                            payStatus: payStatus,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              if (snapshot.data!.isNotEmpty) {
                                return SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return InvoiceTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(child: Text("لا يوجد فواتير لعرضها"));
                              }
                            } else {
                              return Center(child: CircularProgressIndicator());
                            }
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            InvoiceTableNavigationBar()
          ],
        ),
      ),
    );
  }
}
