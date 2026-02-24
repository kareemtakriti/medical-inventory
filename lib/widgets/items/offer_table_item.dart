import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/offer.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/items/dialogs/edit_offer_dialog.dart';

class OfferTableItem extends StatefulWidget {
  const OfferTableItem({
    super.key,
    required this.data,
    required this.isLast,
    required this.index,
    required this.itemData,
  });
  final Offer data;
  final bool isLast;
  final int index;
  final Item itemData;
  @override
  State<OfferTableItem> createState() => _OfferTableItemState();
}

class _OfferTableItemState extends State<OfferTableItem> {
  Color? _containerColor;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.data.isGiftOffer) {
      _containerColor = const Color.fromARGB(25, 33, 149, 243);
    } else {
      _containerColor = const Color.fromARGB(25, 76, 175, 79);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {},
          onHover: (value) {
            if (value) {
              if (widget.data.isGiftOffer) {
                _containerColor = const Color.fromARGB(50, 33, 149, 243);
              } else {
                _containerColor = const Color.fromARGB(50, 76, 175, 79);
              }
            } else {
              if (widget.data.isGiftOffer) {
                _containerColor = const Color.fromARGB(25, 33, 149, 243);
              } else {
                _containerColor = const Color.fromARGB(25, 76, 175, 79);
              }
            }
            setState(() {});
          },
          mouseCursor: MouseCursor.defer,
          child: Container(
            padding: EdgeInsets.all(5),
            width: double.infinity,
            decoration: BoxDecoration(
              color: _containerColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(child: _tableHeaderItem((widget.index + 1).toString())),
                Expanded(child: _tableHeaderItem(widget.data.minimumQuantity.toString())),
                Expanded(
                  child: _tableHeaderItem(
                    widget.data.isGiftOffer
                        ? widget.data.giftQuan.toString()
                        : widget.data.discountPrice.toString(),
                  ),
                ),
                Expanded(child: _tableHeaderItem(_calculateSaving())),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(_offerDiscription(), maxLines: 1, overflow: TextOverflow.fade),
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        child: PopupMenuButton(
                          tooltip: 'خيارات',
                          iconSize: 15,
                          itemBuilder: _popupMenuList,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        widget.isLast ? SizedBox() : Divider(thickness: 0.5),
      ],
    );
  }

  String _offerDiscription() {
    if (widget.data.isGiftOffer) {
      return "مع كل ${widget.data.minimumQuantity} قطع ${widget.data.giftQuan} هدية";
    } else {
      return "سعر القطعة ${widget.data.discountPrice} عند شارء ${widget.data.minimumQuantity} قطع او اكثر";
    }
  }

  Widget _tableHeaderItem(String title) {
    return Container(alignment: Alignment.center, child: Text(title));
  }

  String _calculateSaving() {
    if (widget.data.isGiftOffer) {
      return "~${widget.itemData.netPrice - ((widget.data.minimumQuantity * widget.itemData.netPrice) / (widget.data.giftQuan! + widget.data.minimumQuantity)).round()}";
    } else {
      return "${widget.itemData.netPrice - widget.data.discountPrice!}";
    }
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

  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    result.add(_menuItem(title: "تعديل", icon: Icons.edit, onTap: _showEditOfferDialog));
    result.add(
      _menuItem(
        title: "حذف",
        icon: Icons.delete_outline_rounded,
        iconColor: Colors.red,
        onTap: _showDeleteOfferDialog,
      ),
    );
    return result;
  }

  void _showEditOfferDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return EditOfferDialog(itemData: widget.itemData, offerData: widget.data);
      },
    );
  }

  void _showDeleteOfferDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: SingleChildScrollView(
            child: Container(width: 400, padding: EdgeInsets.all(30), child: Column(children: [
              Text("متأكد من حذف العرض ؟" ,style: TextStyle(fontSize: 16 , color: Colors.red),), 
              SizedBox(height: 30,), 
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtom(
                    bottomColor: Colors.transparent,
                    hoverColor: const Color.fromARGB(30, 33, 149, 243),
                    title: "إلغاء",
                    onTap: () {
                      Navigator.pop(context);
                    },
                    contentColor: Colors.blue,
                    contentHoverColor: Colors.blue,
                  ),
                  SizedBox(width: 10),
                  CustomButtom(
                    bottomColor: Colors.red,
                    hoverColor: Colors.redAccent,
                    onTap: (){
                      BlocProvider.of<ItemsCubit>(context).deleteOffer(widget.data);
                      Navigator.pop(context);
                    },
                    title: "نعم",
                    contentColor: Colors.white,
                    contentHoverColor: Colors.white,
                  ),
                ],
              ),
            ])),
          ),
        );
      },
    );
  }
}
