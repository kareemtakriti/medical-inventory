import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/widgets/items/items_page_filter.dart';
import 'package:medical_inventory/widgets/items/items_page_header.dart';
import 'package:medical_inventory/widgets/items/items_table_header.dart';
import 'package:medical_inventory/widgets/items/items_table_navigation_bar.dart';
import 'package:medical_inventory/widgets/items/table_item.dart';

class ItemsPage extends StatefulWidget {
  const ItemsPage({super.key});

  @override
  State<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<ItemsPage> {
  final ItemsController _itemsController = ItemsController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        children: [
          ItemsPageHeader(),
          SizedBox(height: 30),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  ItemsPageFilter(), 
                  ItemsTableHeader(), 
                  BlocBuilder<ItemsCubit, ItemsState>(
                    builder: (context, state) {

                      String? searchQuery = BlocProvider.of<ItemsCubit>(context).searchQuery;
                      String orderBy = BlocProvider.of<ItemsCubit>(context).orderBy;
                      int offset = BlocProvider.of<ItemsCubit>(context).offset;
                      bool isASC = BlocProvider.of<ItemsCubit>(context).isASC;
                      return Expanded(
                        child: FutureBuilder(
                          future: _itemsController.getAll(
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                            q: searchQuery,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              if (snapshot.data!.isNotEmpty) {
                                return SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return TableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(
                                  child: Text('لا يوجد أصناف لعرضهم'),
                                );
                              }
                            } else {
                              return Center(child: CircularProgressIndicator());
                            }
                          },
                        ),
                      );
                    },
                  )
                ],
              ),
            ),
          ),
          ItemsTableNavigationBar()
        ],
      ),
    );
  }
}
