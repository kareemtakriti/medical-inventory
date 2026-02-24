import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/database/purchases_controller.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/models/purchase_item.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/new_purchase/add_item_to_purchases_list_dialog.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/custom_table_row.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/table_container.dart';

class ItemsList extends StatefulWidget {
  const ItemsList({super.key, required this.data});
  final Purchase data;
  @override
  State<ItemsList> createState() => _ItemsListState();
}

class _ItemsListState extends State<ItemsList> {
  final PurchasesController _purchasesController = PurchasesController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  String? _error;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("قائمة المشريات", style: TextStyle(fontWeight: FontWeight.bold)),
            IconButton(
              tooltip: "أضافة صنف الى القائمة",
              style: ButtonStyle(
                backgroundColor: WidgetStateMapper({WidgetState.any: Colors.blue}),
              ),
              onPressed: _showAddItemToListDialog,
              icon: Icon(Icons.add, color: Colors.white),
            ),
          ],
        ),
        Container(
          margin: EdgeInsets.symmetric(vertical: 20),
          padding: EdgeInsets.all(20),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 0.5),
            borderRadius: BorderRadius.circular(16),
          ),
          child: BlocBuilder<PurchasesCubit, PurchasesState>(
            builder: (context, state) {
              return Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 244, 244, 244),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        TableContainer(child: Text("الاسم")),
                        TableContainer(child: Text("التركيب العلمي")),
                        TableContainer(child: Text("العدد")),
                        TableContainer(child: Text("سعر القطعة")),
                        TableContainer(flex: 1, child: SizedBox()),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  FutureBuilder(
                    future: _purchasesController.getPurchaseItems(widget.data),
                    initialData: <PurchaseItem>[],
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return SingleChildScrollView(
                          child: Column(
                            children: List.generate(snapshot.data!.length, (index) {
                              return CustomTableRow(
                                rowItems: [
                                  Text(snapshot.data![index].item.name),
                                  Text(snapshot.data![index].item.scientificSynthesis.toString()),
                                  Text(snapshot.data![index].quantity.toString()),
                                  Text(snapshot.data![index].price.toString()),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      SizedBox(
                                        child: PopupMenuButton(
                                          tooltip: 'خيارات',
                                          iconSize: 15,
                                          itemBuilder: (context) {
                                            return _popupMenuList(
                                              context: context,
                                              items: snapshot.data!,
                                              currentIndex: index,
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                isLastIndex: index == (snapshot.data!.length - 1),
                              );
                            }),
                          ),
                        );
                      } else {
                        return Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
                  SizedBox(height: 50),
                  Divider(),
                  FutureBuilder(
                    future: _purchasesController.get(widget.data.id!),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return SizedBox(
                          width: double.infinity,
                          child: Center(child: Text("قيمة الفاتورة : ${snapshot.data!.finalCost}")),
                        );
                      } else {
                        return SizedBox();
                      }
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  List<PopupMenuEntry> _popupMenuList({
    required BuildContext context,
    required List<PurchaseItem> items,
    required int currentIndex,
  }) {
    List<PopupMenuEntry> result = [];
    if (items.length > 1) {
      result.add(
        _menuItem(
          title: "إزالة",
          icon: Icons.remove_circle_outline,
          onTap: () async {
            items.removeAt(currentIndex);
            await BlocProvider.of<PurchasesCubit>(context).editPurchase(widget.data, items);
          },
        ),
      );
    }
    return result;
  }

  PopupMenuItem<dynamic> _menuItem({
    required String title,
    required IconData icon,
    required void Function()? onTap,
    Color? iconColor,
  }) {
    return PopupMenuItem(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 18, color: iconColor),
          Text(title, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void _showAddItemToListDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AddItemToPurchasesListDialog(
          onTap: (purchaseItemData) {
            showDialog(
              context: context,
              builder: (context) {
                return Dialog(
                  child: SingleChildScrollView(
                    child: Container(
                      width: 400,
                      padding: EdgeInsets.all(30),
                      child: Column(
                        children: [
                          Row(
                            children: [Text("أضافة ${purchaseItemData.name} الى قائمة المشتريات")],
                          ),
                          SizedBox(height: 20),
                          TextField(
                            controller: _quantityController,
                            decoration: InputDecoration(labelText: "العدد", errorText: _error),
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                          SizedBox(height: 20),
                          TextField(
                            controller: _priceController,
                            decoration: InputDecoration(labelText: "سعر القطعة", errorText: _error),
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          ),
                          SizedBox(height: 30),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              CustomButtom(
                                bottomColor: Colors.transparent,
                                hoverColor: const Color.fromARGB(30, 33, 149, 243),
                                title: "إلغاء",
                                onTap: () {
                                  _priceController.text = "";
                                  _quantityController.text = "";
                                  Navigator.pop(context);
                                },
                                contentColor: Colors.blue,
                                contentHoverColor: Colors.blue,
                              ),
                              SizedBox(width: 10),
                              CustomButtom(
                                bottomColor: Colors.blue,
                                hoverColor: const Color.fromARGB(255, 84, 172, 243),
                                onTap: () {
                                  _addItemToPurchasesList(purchaseItemData);
                                },
                                title: "حفظ",
                                contentColor: Colors.white,
                                contentHoverColor: Colors.white,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ).then((value) {
              _priceController.text = "";
              _quantityController.text = "";
              _error = null;
            });
          },
        );
      },
    );
  }

  void _addItemToPurchasesList(Item item) async {
    if (_priceController.text.isNotEmpty && _quantityController.text.isNotEmpty) {
      List<PurchaseItem> purchaseItemsData = await _purchasesController.getPurchaseItems(
        widget.data,
      );
      purchaseItemsData.add(
        PurchaseItem(
          item: item,
          price: double.parse(_priceController.text),
          quantity: int.parse(_quantityController.text),
        ),
      );
      await BlocProvider.of<PurchasesCubit>(context).editPurchase(widget.data, purchaseItemsData);
      Navigator.pop(context);
      Navigator.pop(context);
    } else {
      setState(() {
        _error = "يجب ادخال العدد و السعر";
      });
    }
  }
}
