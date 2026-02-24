import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/new_invoice_cubit.dart';
import 'package:medical_inventory/models/invoice_item.dart';

class NewInvoiceTableItem extends StatefulWidget {
  const NewInvoiceTableItem({
    super.key,
    required this.initialData,
    required this.onChange,
    required this.onDelete,
    required this.isLastItem,
    required this.inedx,
    required this.maxQuan,
    this.isEdite = false,
    this.isNew = true,
  });
  final InvoiceItem initialData;
  final void Function(InvoiceItem item) onChange;
  final void Function() onDelete;
  final bool isLastItem;
  final int inedx;
  final int maxQuan;
  final bool isEdite;
  final bool isNew;
  @override
  State<NewInvoiceTableItem> createState() => _NewInvoiceTableItemState();
}

class _NewInvoiceTableItemState extends State<NewInvoiceTableItem> {
  final TextEditingController _quanController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  Color containerColor = Color.fromARGB(0, 244, 244, 244);
  int itemQuantaty = 0;
  @override
  void initState() {
    super.initState();
    itemQuantaty = widget.initialData.item.quantity;
    if (widget.isEdite) {
      itemQuantaty +=  widget.maxQuan;
      if (!widget.isNew) {
        itemQuantaty += widget.initialData.quantity;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _quanController.text = widget.initialData.quantity.toString();
    _priceController.text = widget.initialData.itemPrice.toString();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {},
          onHover: (value) {
            if (value) {
              containerColor = Color.fromARGB(255, 241, 243, 249);
            } else {
              containerColor = Color.fromARGB(0, 244, 244, 244);
            }
            BlocProvider.of<NewInvoiceCubit>(context).hoverItem();
          },
          mouseCursor: MouseCursor.defer,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(5),
            margin: EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Center(
                    child: Text(
                      (widget.inedx + 1).toString(),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Text(
                      widget.initialData.item.name,
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Text(
                      widget.initialData.item.scientificSynthesis ?? "-",
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: const Color.fromARGB(255, 212, 212, 212), blurRadius: 10),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        IconButton(onPressed: _decreaseQuan, icon: Icon(Icons.remove)),
                        SizedBox(
                          width: 100,
                          child: TextField(
                            textAlign: TextAlign.center,
                            controller: _quanController,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'[0-9,\b]')),
                            ],
                            onChanged: _onQuanChange,
                          ),
                        ),
                        IconButton(onPressed: _increaseQuan, icon: Icon(Icons.add)),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: SizedBox(
                      width: 100,
                      child: TextField(
                        controller: _priceController,
                        textAlign: TextAlign.center,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}')),
                        ],
                        onChanged: (value) {
                          widget.onChange(
                            InvoiceItem(
                              capitalCost: widget.initialData.capitalCost,
                              item: widget.initialData.item,
                              itemPrice: value.isNotEmpty ? double.parse(_priceController.text) : 0,
                              quantity:
                                  _quanController.text.isNotEmpty
                                      ? int.parse(_quanController.text)
                                      : 0,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [IconButton(onPressed: widget.onDelete, icon: Icon(Icons.delete))],
                  ),
                ),
              ],
            ),
          ),
        ),
        widget.isLastItem ? SizedBox() : Divider(thickness: 0.5),
      ],
    );
  }

  void _decreaseQuan() {
    if (int.parse(_quanController.text) > 1) {
      _quanController.text = (int.parse(_quanController.text) - 1).toString();
      widget.onChange(
        InvoiceItem(
          capitalCost: widget.initialData.capitalCost,
          item: widget.initialData.item,
          itemPrice: double.parse(_priceController.text),
          quantity: int.parse(_quanController.text),
        ),
      );
    }
  }

  void _increaseQuan() {
    if ((itemQuantaty - widget.maxQuan) >=
        (int.parse(_quanController.text.isEmpty ? "0" : _quanController.text) + 1)) {
      _quanController.text = (int.parse(_quanController.text) + 1).toString();
      widget.onChange(
        InvoiceItem(
          capitalCost: widget.initialData.capitalCost,
          item: widget.initialData.item,
          itemPrice: double.parse(_priceController.text),
          quantity: int.parse(_quanController.text),
        ),
      );
    }
  }

  void _onQuanChange(String value) {
    if (value == "0") {
      _quanController.text = "1";
    }
    if ((itemQuantaty - widget.maxQuan) <
        int.parse(_quanController.text.isEmpty ? "1" : _quanController.text)) {
      _quanController.text = (itemQuantaty - widget.maxQuan).toString();
    }
    widget.onChange(
      InvoiceItem(
        capitalCost: widget.initialData.capitalCost,
        item: widget.initialData.item,
        itemPrice: _priceController.text.isNotEmpty ? double.parse(_priceController.text) : 0,
        quantity: value.isNotEmpty ? int.parse(_quanController.text) : 1,
      ),
    );
  }
}
