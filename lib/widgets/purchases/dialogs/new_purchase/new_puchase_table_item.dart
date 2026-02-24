import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/new_purchase_cubit.dart';

class NewPuchaseTableItem extends StatefulWidget {
  const NewPuchaseTableItem({super.key, required this.index});
  final int index;
  @override
  State<NewPuchaseTableItem> createState() => _NewPuchaseTableItemState();
}

class _NewPuchaseTableItemState extends State<NewPuchaseTableItem> {
  final TextEditingController _quanController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  Color containerColor = Color.fromARGB(0, 244, 244, 244);

  @override
  Widget build(BuildContext context) {
    _quanController.text =
        BlocProvider.of<NewPurchaseCubit>(context).items[widget.index].quantity.toString();
    _priceController.text =
        BlocProvider.of<NewPurchaseCubit>(context).items[widget.index].price.toString();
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
            setState(() {});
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
                  flex: 2,
                  child: Center(
                    child: Text(
                      BlocProvider.of<NewPurchaseCubit>(context).items[widget.index].item.name,
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      BlocProvider.of<NewPurchaseCubit>(
                            context,
                          ).items[widget.index].item.scientificSynthesis ??
                          "-",
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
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
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            onChanged: (value) {
                              if (value.isNotEmpty) {
                                BlocProvider.of<NewPurchaseCubit>(
                                  context,
                                ).setQuan(widget.index, int.parse(_quanController.text));
                              } else {
                                BlocProvider.of<NewPurchaseCubit>(context).setQuan(widget.index, 0);
                              }
                            },
                          ),
                        ),
                        IconButton(onPressed: _increaseQuan, icon: Icon(Icons.add)),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: SizedBox(
                      width: 100,
                      child: TextField(
                        controller: _priceController,
                        textAlign: TextAlign.center,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            BlocProvider.of<NewPurchaseCubit>(
                              context,
                            ).setPrice(widget.index, double.parse(value));
                          } else {
                            BlocProvider.of<NewPurchaseCubit>(
                              context,
                            ).setPrice(widget.index,0);
                          }
                        },
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        onPressed: () {
                          BlocProvider.of<NewPurchaseCubit>(
                            context,
                          ).removePurchaseItem(widget.index);
                        },
                        icon: Icon(Icons.delete),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        widget.index == (BlocProvider.of<NewPurchaseCubit>(context).items.length - 1)
            ? SizedBox()
            : Divider(thickness: 0.5),
      ],
    );
  }

  void _decreaseQuan() {
    if (int.parse(_quanController.text) > 1) {
      _quanController.text = (int.parse(_quanController.text) - 1).toString();
      BlocProvider.of<NewPurchaseCubit>(
        context,
      ).setQuan(widget.index, int.parse(_quanController.text));
    }
  }

  void _increaseQuan() {
    _quanController.text = (int.parse(_quanController.text) + 1).toString();
    BlocProvider.of<NewPurchaseCubit>(
      context,
    ).setQuan(widget.index, int.parse(_quanController.text));
  }
}
