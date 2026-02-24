import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/database/purchases_controller.dart';
import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/widgets/purchases/puchase_table_item.dart';
import 'package:medical_inventory/widgets/purchases/purchases_page_filter.dart';
import 'package:medical_inventory/widgets/purchases/purchases_page_header.dart';
import 'package:medical_inventory/widgets/purchases/purchases_table_header.dart';
import 'package:medical_inventory/widgets/purchases/purchases_table_navigation_bar.dart';
import 'package:medical_inventory/widgets/statistics_container.dart';

class PurchasesPage extends StatefulWidget {
  const PurchasesPage({super.key});

  @override
  State<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends State<PurchasesPage> {
  final PurchasesController _purchasesController = PurchasesController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            PurchasesPageHeader(),
            SizedBox(height: 30),
            BlocBuilder<PurchasesCubit,PurchasesState>(
              buildWhen: (previous, current) {
                return current is NewPurchaseState || current is PaymentChangeState;
              },
              builder: (context, state) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Expanded(
                      child: FutureBuilder<int>(
                        future: _purchasesController.getAllCount(isFullyPaid: 1),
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
                        future: _purchasesController.getAllCount(isFullyPaid: 2),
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
                        future: _purchasesController.getAllCount(),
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
                            title: "جميع المشتريات",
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
                  PurchasesPageFilter(),
                  PurchasesTableHeader(),
                  BlocBuilder<PurchasesCubit, PurchasesState>(
                    builder: (context, state) {
                      String orderBy = BlocProvider.of<PurchasesCubit>(context).orderBy;
                      int offset = BlocProvider.of<PurchasesCubit>(context).offset;
                      bool isASC = BlocProvider.of<PurchasesCubit>(context).isASC;
                      Supplier? supplier = BlocProvider.of<PurchasesCubit>(context).supplier;
                      DateTime? after = BlocProvider.of<PurchasesCubit>(context).after;
                      DateTime? before = BlocProvider.of<PurchasesCubit>(context).before;
                      int payStatus = BlocProvider.of<PurchasesCubit>(context).isFullyPaid;
                      return Expanded(
                        child: FutureBuilder(
                          future: _purchasesController.getAll(
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                            after: after,
                            before: before,
                            supplier: supplier,
                            isFullyPaid: payStatus,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              if (snapshot.data!.isNotEmpty) {
                                return SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return PuchaseTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(child: Text('لا يوجد مشتريات لعرضها'));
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
            PurchasesTableNavigationBar(),
          ],
        ),
      ),
    );
  }
}
