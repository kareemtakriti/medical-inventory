import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/cubit/new_purchase_cubit.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart' as purchases_manger;
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/models/purchase_item.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/new_purchase/add_item_to_purchases_list_dialog.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/new_purchase/date_selector.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/new_purchase/new_puchase_table_item.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/new_purchase/supplier_selector.dart';

class NewPurchaseDialog extends StatefulWidget {
  const NewPurchaseDialog({super.key});

  @override
  State<NewPurchaseDialog> createState() => _NewPurchaseDialogState();
}

class _NewPurchaseDialogState extends State<NewPurchaseDialog> {
  final WidgetStatesController _statesController = WidgetStatesController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.max,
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
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("قائمة مشتريات جديدة", style: TextStyle(fontSize: 18)),
                Row(
                  children: [
                    BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                      builder: (context, state) {
                        return ElevatedButton(
                          statesController: _statesController,
                          style: ButtonStyle(
                            backgroundColor: WidgetStateColor.fromMap({
                              WidgetState.disabled: Colors.grey,
                              WidgetState.any: Colors.blue,
                            }),
                          ),
                          onPressed:
                              BlocProvider.of<NewPurchaseCubit>(context).isAllDataInserted()
                                  ? _saveData
                                  : null,
                          child: Text("حفظ", style: TextStyle(color: Colors.white)),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            SupplierSelector(),
                            SizedBox(width: 20),
                            BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                              builder: (context, state) {
                                double finalCost = 0.0;
                                for (PurchaseItem element
                                    in BlocProvider.of<NewPurchaseCubit>(context).items) {
                                  finalCost += (element.price * element.quantity);
                                }
                                return Row(
                                  children: [
                                    Text(" القيمة الحالية للفاتورة: "),
                                    Text("$finalCost" ,style: TextStyle(color: Colors.red),)
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            DateSelector(),
                            SizedBox(width: 30),
                            IconButton(
                              tooltip: "أضافة صنف الى القائمة",
                              style: ButtonStyle(
                                iconColor: WidgetStateMapper({WidgetState.any: Colors.white}),
                                backgroundColor: WidgetStateMapper({
                                  WidgetState.hovered: Colors.green,
                                  WidgetState.any: Colors.blue,
                                }),
                              ),
                              onPressed: _showItemsSelectorDialog,
                              icon: Icon(Icons.add),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Divider(height: 40),
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 244, 244, 244),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          _tableHeaderItem("اسم الصنف"),
                          _tableHeaderItem("التركيب العلمي"),
                          _tableHeaderItem("العدد"),
                          _tableHeaderItem("سعر القطعة"),
                          Expanded(child: SizedBox()),
                        ],
                      ),
                    ),
                    BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
                      buildWhen: (previous, current) {
                        return current is! ChangeItemsListDataState;
                      },
                      builder: (context, state) {
                        if (BlocProvider.of<NewPurchaseCubit>(context).items.isNotEmpty) {
                          return Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                children: List.generate(
                                  BlocProvider.of<NewPurchaseCubit>(context).items.length,
                                  (index) {
                                    return NewPuchaseTableItem(index: index);
                                  },
                                ),
                              ),
                            ),
                          );
                        } else {
                          return Expanded(
                            child: Center(child: Text("قم باضافة أصناف الى القائمة")),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveData() async {
    double finalCost = 0.0;
    for (PurchaseItem element in BlocProvider.of<NewPurchaseCubit>(context).items) {
      finalCost += (element.price * element.quantity);
    }
    await BlocProvider.of<purchases_manger.PurchasesCubit>(context).addPurchase(
      Purchase(
        date: BlocProvider.of<NewPurchaseCubit>(context).date,
        finalCost: finalCost,
        loan: finalCost,
        supplier: BlocProvider.of<NewPurchaseCubit>(context).supplier!,
      ),
      BlocProvider.of<NewPurchaseCubit>(context).items,
    );
    Navigator.pop(context);
  }

  Widget _tableHeaderItem(String title) {
    return Expanded(
      flex: 2,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  void _showItemsSelectorDialog() {
    BlocProvider.of<ItemsCubit>(context).resetFilters();
    showDialog(
      context: context,
      builder: (context) {
        return AddItemToPurchasesListDialog();
      },
    ).then((value) {
      BlocProvider.of<ItemsCubit>(context).resetFilters();
    });
  }
}
