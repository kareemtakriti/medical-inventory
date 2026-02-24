import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/database/purchases_controller.dart';
import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/widgets/purchases/purchases_page_navigation_buttom.dart';

class PurchasesTableNavigationBar extends StatefulWidget {
  const PurchasesTableNavigationBar({super.key});

  @override
  State<PurchasesTableNavigationBar> createState() => _PurchasesTableNavigationBarState();
}

class _PurchasesTableNavigationBarState extends State<PurchasesTableNavigationBar> {
  final PurchasesController _purchasesController = PurchasesController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<PurchasesCubit, PurchasesState>(
        builder: (context, state) {
          DateTime? after = BlocProvider.of<PurchasesCubit>(context).after;
          DateTime? before = BlocProvider.of<PurchasesCubit>(context).before;
          int offset = BlocProvider.of<PurchasesCubit>(context).offset;
          int isFullyPaid = BlocProvider.of<PurchasesCubit>(context).isFullyPaid;
          Supplier? supplier = BlocProvider.of<PurchasesCubit>(context).supplier;
          return FutureBuilder(
            future: _purchasesController.getAllCount(
              after: after, 
              before: before, 
              isFullyPaid: isFullyPaid, 
              supplier: supplier,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PurchasesPageNavigationButtom(index: 0 , maxPage: pages,selectedIndex: offset,),
                    PurchasesPageNavigationButtom(icon: Icons.arrow_back_ios_new, isIndex: false , maxPage: pages,isForward: false,selectedIndex: offset,),
                    ..._pageNavigatorGenerate(offset, pages , pages),
                    PurchasesPageNavigationButtom(icon: Icons.arrow_forward_ios, isIndex: false, maxPage: pages,isForward: true,selectedIndex: offset,),
                    PurchasesPageNavigationButtom(index: pages - 1 , maxPage: pages,selectedIndex: offset,) ,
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

  List<Widget> _pageNavigatorGenerate(int selectedIndex, int listlength , int maxPage) {
    List<Widget> result = [];
    int counter = 0;
    int pointer = selectedIndex - 2;
    while (counter < 5 && pointer < listlength) {
      if (pointer >= 0) {
        result.add(PurchasesPageNavigationButtom(index: pointer , selectedIndex: selectedIndex, maxPage: maxPage,));
        counter++;
      }
      pointer++;
    }
    return result;
  }
}