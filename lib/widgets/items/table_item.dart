import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/widgets/items/dialogs/edit_item_dialog.dart';
import 'package:medical_inventory/widgets/items/dialogs/item_history_dialog.dart';
import 'package:medical_inventory/widgets/items/dialogs/items_details_dialog.dart';
import 'package:medical_inventory/widgets/items/dialogs/offers_dialog.dart';

class TableItem extends StatefulWidget {
  const TableItem({super.key, required this.data, required this.isLast, this.onTap});
  final Item data;
  final bool isLast;
  final void Function()? onTap;
  @override
  State<TableItem> createState() => _TableItemState();
}

class _TableItemState extends State<TableItem> {
  Color _containerColor = Color.fromARGB(0, 244, 244, 244);
  NumberFormat formater = NumberFormat("###,###.#", "en_US");

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: widget.onTap ?? _showItemDetails,
          onHover: (value) {
            if (value) {
              _containerColor = Color.fromARGB(255, 241, 243, 249);
            } else {
              _containerColor = Color.fromARGB(0, 244, 244, 244);
            }
            setState(() {});
          },
          mouseCursor: MouseCursor.defer,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(5),
            margin: EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: _containerColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(widget.data.name, overflow: TextOverflow.fade, maxLines: 1),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Text(
                      widget.data.scientificSynthesis!,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      formater.format(widget.data.netPrice),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      formater.format(widget.data.publicPrice),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.quantity.toString(),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.totalSoled.toString(),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      formater.format(widget.data.totalProfit),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      formater.format(widget.data.totalGrandProfit),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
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

  void _showEditItemDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return EditItemDialog(data: widget.data);
      },
    );
  }

  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    result.add(_menuItem(title: "تعديل", icon: Icons.edit, onTap: _showEditItemDialog));
    result.add(
      _menuItem(title: "العروض", icon: Icons.local_offer_outlined, onTap: _showOffersDialog),
    );
    result.add(
      _menuItem(title: "حركة مادة تفصيلية", icon: Icons.history, onTap: _showItemHistoryDialog),
    );
    return result;
  }

  void _showItemDetails() {
    showDialog(
      context: context,
      builder: (context) {
        return ItemsDetailsDialog(data: widget.data);
      },
    );
  }

  void _showOffersDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return OffersDialog(data: widget.data);
      },
    );
  }

  void _showItemHistoryDialog() async {
    showDialog(
      context: context,
      builder: (context) {
        return ItemHistoryDialog(data: widget.data);
      },
    );
  }
}
