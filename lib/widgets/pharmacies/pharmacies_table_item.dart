import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/widgets/customers/customers_details_dialog.dart';
import 'package:medical_inventory/widgets/pharmacies/dialogs/edit_pharmacie_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class PharmaciesTableItem extends StatefulWidget {
  const PharmaciesTableItem({super.key, required this.data, this.isLast = false});
  final Customer data;
  final bool isLast;
  @override
  State<PharmaciesTableItem> createState() => _PharmaciesTableItemState();
}

class _PharmaciesTableItemState extends State<PharmaciesTableItem> {
  Color _containerColor = Color.fromARGB(0, 244, 244, 244);

  @override
  Widget build(BuildContext context) {
    String doctorName = '-';
    String phoneNumber = '-';
    String landlinePhone = '-';
    String lastInvoiceDate = 'لا يوجد';
    if (widget.data.doctorName != null && widget.data.doctorName!.isNotEmpty) {
      doctorName = widget.data.doctorName!;
    }
    if (widget.data.phoneNumber != null && widget.data.phoneNumber!.isNotEmpty) {
      phoneNumber = widget.data.phoneNumber!;
    }
    if (widget.data.landlinePhone != null && widget.data.landlinePhone!.isNotEmpty) {
      landlinePhone = widget.data.landlinePhone!;
    }
    if (widget.data.lastInvoiceDate != null) {
      lastInvoiceDate = DateFormat('d/M/yyyy').format(widget.data.lastInvoiceDate!);
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _showPharmacieDetails,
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
                    child: Text(widget.data.name!, overflow: TextOverflow.fade, maxLines: 1),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(child: Text(doctorName, overflow: TextOverflow.fade, maxLines: 1)),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.addressName ?? '-',
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(child: Text(phoneNumber, overflow: TextOverflow.fade, maxLines: 1)),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(landlinePhone, overflow: TextOverflow.fade, maxLines: 1),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.totalInvoice.toString(),
                      style: TextStyle(
                        color: widget.data.totalInvoice == 0 ? Colors.red : Colors.green,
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
                Expanded(flex: 2, child: Center(child: Text(lastInvoiceDate))),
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

  void _showEditPharmacieDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return EditPharmacieDialog(
          id: widget.data.id!,
          name: widget.data.name!,
          addressId: widget.data.addressId,
          addressName: widget.data.addressName!,
          doctorName: widget.data.doctorName,
          landLineNumber: widget.data.landlinePhone,
          phoneNUmber: widget.data.phoneNumber,
        );
      },
    );
  }

  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    result.add(_menuItem(title: "تعديل", icon: Icons.edit, onTap: _showEditPharmacieDialog));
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

  void _showPharmacieDetails() {
    showDialog(
      context: context,
      builder: (context) {
        return CustomersDetailsDialog(
          data: widget.data,
        );
      },
    );
  }
}
