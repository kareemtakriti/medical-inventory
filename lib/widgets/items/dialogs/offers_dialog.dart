import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/items/dialogs/new_offer_dialog.dart';
import 'package:medical_inventory/widgets/items/offer_table_item.dart';

class OffersDialog extends StatefulWidget {
  const OffersDialog({super.key, required this.data});
  final Item data;
  @override
  State<OffersDialog> createState() => _OffersDialogState();
}

class _OffersDialogState extends State<OffersDialog> {
  final ItemsController _itemsController = ItemsController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.all(70),
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  height: 30,
                  width: 30,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.close),
                      iconSize: 16,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateMapper({
                          WidgetState.hovered: Colors.transparent,
                          WidgetState.any: Colors.redAccent,
                        }),
                        iconColor: WidgetStateMapper({
                          WidgetState.hovered: Colors.redAccent,
                          WidgetState.any: Colors.white,
                        }),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("العروض", style: TextStyle(fontSize: 18)),
                CustomButtom(
                  bottomColor: Colors.blue,
                  hoverColor: const Color.fromARGB(255, 84, 172, 243),
                  title: "اضافة عرض",
                  onTap: _showAddOfferDialog,
                  contentColor: Colors.white,
                  contentHoverColor: Colors.white,
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _tableCatalogItem(const Color.fromARGB(75, 33, 149, 243), "عروض هدايا"),
                _tableCatalogItem(const Color.fromARGB(75, 76, 175, 79), "عروض كسر"),
              ],
            ),
            SizedBox(height: 30),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(width: 0.5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: BlocBuilder<ItemsCubit, ItemsState>(
                  buildWhen: (previous, current) {
                    return current is OfferChanggeState;
                  },
                  builder: (context, state) {
                    return FutureBuilder(
                      initialData: [],
                      future: _itemsController.getOffers(itemId: widget.data.id!),
                      builder: (context, snapshot) {
                        if (snapshot.data!.isEmpty) {
                          return Center(child: Text("لا يوجد عروض لهذا الصنف"));
                        } else {
                          return Column(
                            children: [
                              Container(
                                width: double.infinity,
                                margin: EdgeInsets.only(bottom: 20),
                                decoration: BoxDecoration(
                                  color: Color.fromARGB(255, 244, 244, 244),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(child: _tableHeaderItem("الترتيب")),
                                    Expanded(child: _tableHeaderItem("اقل عدد للعرض")),
                                    Expanded(child: _tableHeaderItem("عدد الهدايا / سعر التخفيض")),
                                    Expanded(child: _tableHeaderItem("التوفير للقطعة")),
                                    Expanded(flex: 2, child: _tableHeaderItem("وصف العرض")),
                                    Expanded(child: SizedBox()),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return OfferTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == snapshot.data!.length - 1,
                                        index: index,
                                        itemData: widget.data,
                                      );
                                    }),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOfferDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return NewOfferDialog(data: widget.data);
      },
    );
  }

  Widget _tableCatalogItem(Color color, String lable) {
    return Row(
      children: [
        Container(
          height: 25,
          width: 25,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 20),
        Text(lable),
      ],
    );
  }

  Widget _tableHeaderItem(String title) {
    return Container(
      alignment: Alignment.center,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
      child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
