import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';
import 'package:medical_inventory/database/suppliers_controller.dart';
import 'package:medical_inventory/widgets/suppliers/buttoms/suppliers_table_navigation_buttom.dart';

class SuppliersTableNavigationBar extends StatefulWidget {
  const SuppliersTableNavigationBar({super.key});

  @override
  State<SuppliersTableNavigationBar> createState() => _SuppliersTableNavigationBarState();
}

class _SuppliersTableNavigationBarState extends State<SuppliersTableNavigationBar> {
  final SuppliersController _suppliersController = SuppliersController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<SuppliersCubit, SuppliersState>(
        builder: (context, state) {
          String? searchQuery = BlocProvider.of<SuppliersCubit>(context).searchQuery;
          int offset = BlocProvider.of<SuppliersCubit>(context).offset;
          return FutureBuilder(
            future: _suppliersController.getAllCount(q: searchQuery),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SuppliersTableNavigationButtom(index: 0, maxPage: pages, selectedIndex: offset),
                    SuppliersTableNavigationButtom(
                      icon: Icons.arrow_back_ios_new,
                      isIndex: false,
                      maxPage: pages,
                      isForward: false,
                      selectedIndex: offset,
                    ),
                    ..._pageNavigatorGenerate(offset, pages, pages),
                    SuppliersTableNavigationButtom(
                      icon: Icons.arrow_forward_ios,
                      isIndex: false,
                      maxPage: pages,
                      isForward: true,
                      selectedIndex: offset,
                    ),
                    SuppliersTableNavigationButtom(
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
          SuppliersTableNavigationButtom(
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
