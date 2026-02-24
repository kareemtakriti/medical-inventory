import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/widgets/items/bttoms/items_table_navigation_buttom.dart';

class ItemsTableNavigationBar extends StatefulWidget {
  const ItemsTableNavigationBar({super.key});

  @override
  State<ItemsTableNavigationBar> createState() => _ItemsTableNavigationBarState();
}

class _ItemsTableNavigationBarState extends State<ItemsTableNavigationBar> {
  final ItemsController _itemsController = ItemsController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<ItemsCubit, ItemsState>(
        builder: (context, state) {
          String? searchQuery = BlocProvider.of<ItemsCubit>(context).searchQuery;
          int offset = BlocProvider.of<ItemsCubit>(context).offset;
          return FutureBuilder(
            future: _itemsController.getAllCount(q: searchQuery),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ItemsTableNavigationButtom(index: 0, maxPage: pages, selectedIndex: offset),
                    ItemsTableNavigationButtom(
                      icon: Icons.arrow_back_ios_new,
                      isIndex: false,
                      maxPage: pages,
                      isForward: false,
                      selectedIndex: offset,
                    ),
                    ..._pageNavigatorGenerate(offset, pages, pages),
                    ItemsTableNavigationButtom(
                      icon: Icons.arrow_forward_ios,
                      isIndex: false,
                      maxPage: pages,
                      isForward: true,
                      selectedIndex: offset,
                    ),
                    ItemsTableNavigationButtom(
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
          ItemsTableNavigationButtom(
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