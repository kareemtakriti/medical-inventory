import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/widgets/items/items_page_filter.dart';
import 'package:medical_inventory/widgets/items/items_table_header.dart';
import 'package:medical_inventory/widgets/items/items_table_navigation_bar.dart';
import 'package:medical_inventory/widgets/items/table_item.dart';


class ItemSelectorDialog extends StatefulWidget {
  const ItemSelectorDialog({super.key, required this.onSelect});
  final void Function(Item item) onSelect;

  @override
  State<ItemSelectorDialog> createState() => _ItemSelectorDialogState();
}

class _ItemSelectorDialogState extends State<ItemSelectorDialog> {
  final ItemsController _itemsController = ItemsController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: EdgeInsets.all(30),
        width: MediaQuery.of(context).size.width * 0.8,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [Text("أختر صنف", style: TextStyle(fontSize: 18))],
            ),
            SizedBox(height: 20),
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
                        return FutureBuilder(
                          future: _itemsController.getAll(
                            q: searchQuery,
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                          ),
                          initialData: <Item>[],
                          builder: (context, snapshot) {
                            if (snapshot.data!.isNotEmpty) {
                              return Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return TableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                        onTap: snapshot.data![index].quantity > 0 ?  () {
                                          widget.onSelect(snapshot.data![index]);
                                        } : (){},
                                      );
                                    }),
                                  ),
                                ),
                              );
                            }else{
                              return Center(
                                child: Text("لا يوجد أصناف لعرضها"),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            ItemsTableNavigationBar(),
          ],
        ),
      ),
    );
  }
}