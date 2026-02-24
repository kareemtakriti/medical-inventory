import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/new_invoice_cubit.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/item_selector_dialog.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/new_invoice_table_item.dart';

class SelectInvoiceItems extends StatefulWidget {
  const SelectInvoiceItems({super.key, required this.onContinue , this.inititalData});
  final List<InvoiceItem>? inititalData;
  final void Function(List<InvoiceItem> invoiceItems) onContinue;
  @override
  State<SelectInvoiceItems> createState() => _SelectInvoiceItemsState();
}

class _SelectInvoiceItemsState extends State<SelectInvoiceItems> {
  final List<InvoiceItem> _invoiceItems = [];

  @override
  void initState() {
    super.initState();
    if(widget.inititalData != null){
      _invoiceItems.addAll(widget.inititalData!);
    }
  }
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 600,
      child: Column(
        children: [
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
                          Text(
                            "القيمة الحالية للفاتورة :  ",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          BlocBuilder<NewInvoiceCubit, NewInvoiceState>(
                            buildWhen: (previous, current) {
                              return current is! HoverItem;
                            },
                            builder: (context, state) {
                              return Text(
                                _getFinalCost().toString(),
                                style: TextStyle(
                                  color: _getFinalCost() == 0 ? Colors.red : Colors.green,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      ElevatedButton(
                        style: ButtonStyle(
                          iconColor: WidgetStateMapper({WidgetState.any: Colors.white}),
                          backgroundColor: WidgetStateMapper({
                            WidgetState.hovered: Colors.blue.withAlpha(200),
                            WidgetState.any: Colors.blue,
                          }),
                        ),
                        onPressed: _showItemSelectorDialog,
                        child: Text(
                          "اضافة صنف الى الفاتورة",
                          style: TextStyle(color: Colors.white),
                        ),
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
                        _tableHeaderItem("No.", flex: 1),
                        _tableHeaderItem("اسم الصنف"),
                        _tableHeaderItem("التركيب العلمي"),
                        _tableHeaderItem("العدد"),
                        _tableHeaderItem("سعر القطعة"),
                        Expanded(child: SizedBox()),
                      ],
                    ),
                  ),
                  BlocBuilder<NewInvoiceCubit, NewInvoiceState>(
                    buildWhen: (previous, current) {
                      return current is! ChangeItemData;
                    },
                    builder: (context, state) {
                      return Expanded(
                        child:
                            _invoiceItems.isEmpty
                                ? Center(child: Text("قم باضافة اصناف الى الفاتورة"))
                                : SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(_invoiceItems.length, (index) {
                                      return NewInvoiceTableItem(
                                        isNew: widget.inititalData != null ? _isNewItem(_invoiceItems[index].item.id!) : true,
                                        isEdite:  widget.inititalData != null,
                                        maxQuan: _getTotalSelectedQuan(
                                          _invoiceItems[index].item.id!,
                                          index: index,
                                        ),
                                        inedx: index,
                                        initialData: _invoiceItems[index],
                                        isLastItem: index == (_invoiceItems.length - 1),
                                        onChange: (item) {
                                          _invoiceItems[index] = item;
                                          BlocProvider.of<NewInvoiceCubit>(
                                            context,
                                          ).changeItemsData();
                                        },
                                        onDelete: () {
                                          _invoiceItems.removeAt(index);
                                          BlocProvider.of<NewInvoiceCubit>(
                                            context,
                                          ).changeListDate();
                                        },
                                      );
                                    }),
                                  ),
                                ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              SizedBox(width: 10),
              BlocBuilder<NewInvoiceCubit, NewInvoiceState>(
                buildWhen: (previous, current) {
                  return current is ChangeListDataItems;
                },
                builder: (context, state) {
                  return ElevatedButton(
                    style: ButtonStyle(
                      shape: WidgetStatePropertyAll(
                        ContinuousRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      ),
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                      ),
                      iconColor: WidgetStateMapper({WidgetState.any: Colors.white}),
                      backgroundColor: WidgetStateMapper({
                        WidgetState.disabled: Colors.grey,
                        WidgetState.hovered: Colors.blue.withAlpha(200),
                        WidgetState.any: Colors.blue,
                      }),
                    ),
                    onPressed:
                        _invoiceItems.isEmpty
                            ? null
                            : () {
                              widget.onContinue(_invoiceItems);
                            },
                    child: Text("متابعة", style: TextStyle(color: Colors.white)),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _getFinalCost() {
    double finalCost = 0;
    for (InvoiceItem element in _invoiceItems) {
      finalCost += (element.itemPrice * element.quantity);
    }
    return finalCost;
  }

  Widget _tableHeaderItem(String title, {int flex = 4}) {
    return Expanded(
      flex: flex,
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }

  void _showItemSelectorDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return ItemSelectorDialog(
          onSelect: (item) async {
            if (_getTotalSelectedQuan(item.id!) < item.quantity) {
              ItemsController itemsController = ItemsController();
              double capitalPrice = (await itemsController.getItemCapitalPrice(item.id!)).values.first;
              _invoiceItems.add(
                InvoiceItem(
                  item: item,
                  itemPrice: item.netPrice,
                  quantity: 1,
                  capitalCost: capitalPrice,
                ),
              );
              BlocProvider.of<NewInvoiceCubit>(context).changeListDate();
            }
            Navigator.pop(context);
          },
        );
      },
    );
  }

  int _getTotalSelectedQuan(int itemId, {int? index}) {
    List<InvoiceItem> temp = [];
    for (var element in _invoiceItems) {
      temp.add(element);
    }
    if (index != null) {
      temp.removeAt(index);
    }
    List<InvoiceItem> selectedItemList =
        temp.where((element) => element.item.id == itemId).toList();
    int quan = 0;
    for (InvoiceItem element in selectedItemList) {
      quan += element.quantity;
    }
    
    return quan;
  }

  bool _isNewItem(int itemId){
    List<InvoiceItem> temp = widget.inititalData!.where((element) => element.item.id == itemId,).toList();
    return temp.isEmpty;
  }
}
