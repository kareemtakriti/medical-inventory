import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/widgets/suppliers/dialogs/edit_supplier_dialog.dart';
import 'package:medical_inventory/widgets/suppliers/dialogs/supplier_money_log_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class SuppliersTableItem extends StatefulWidget {
  const SuppliersTableItem({super.key, required this.data, required this.isLast});
  final Supplier data;
  final bool isLast;
  @override
  State<SuppliersTableItem> createState() => _SuppliersTableItemState();
}

class _SuppliersTableItemState extends State<SuppliersTableItem> {
  Color _containerColor = Color.fromARGB(0, 244, 244, 244);

  @override
  Widget build(BuildContext context) {

    String phoneNumber = '-';

    String lastPurchasesDate = 'لا يوجد';

    if (widget.data.phoneNumber != null && widget.data.phoneNumber!.isNotEmpty) {
      phoneNumber = widget.data.phoneNumber!;
    }

    if (widget.data.lastPurchasesDate != null) {
      lastPurchasesDate = DateFormat('d/M/yyyy').format(widget.data.lastPurchasesDate!);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _showSupplierDetails,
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
                  flex: 2,
                  child: Center(child: Text(phoneNumber, overflow: TextOverflow.fade, maxLines: 1)),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.totalPurchases.toString(),
                      style: TextStyle(
                        color: widget.data.totalPurchases == 0 ? Colors.red : Colors.green,
                      ),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.totalLoan.toString(),
                      style: TextStyle(
                        color: widget.data.totalLoan > 0 ? Colors.red : Colors.green,
                      ),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(flex: 2, child: Center(child: Text(lastPurchasesDate))),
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

  void _showEditSupplierDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return EditSupplierDialog(
          data: widget.data,
        );
      },
    );
  }

  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    result.add(_menuItem(title: "تعديل", icon: Icons.edit, onTap: _showEditSupplierDialog));
    if (widget.data.phoneNumber != null && widget.data.phoneNumber!.isNotEmpty) {
      result.add(_menuItem(title: "مراسلة واتساب", icon: Icons.chat, onTap: _sendWhatsappMessage));
    }
    return result;
  }

  void _sendWhatsappMessage() async {
    String phoneNumber = widget.data.phoneNumber!;
    if (phoneNumber.startsWith('09')) {
      phoneNumber = '963${phoneNumber.substring(1)}';
    }
    if (!await launchUrl(Uri.parse("https://api.whatsapp.com/send?phone=$phoneNumber"))) {
      throw Exception('Could not launch $phoneNumber');
    }
  }

  void _showSupplierDetails() {
    showDialog(
      context: context,
      builder: (context) {
        return SupplierMoneyLogDialog(
          data: widget.data,
        );
      },
    );
  }
}