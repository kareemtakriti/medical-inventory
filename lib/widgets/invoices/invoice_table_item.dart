import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/invoice_discount.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/widgets/custom_alter_dialog.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/invoice_details.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/new_invoice_dialog.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/pay_invoice_dialog.dart';

class InvoiceTableItem extends StatefulWidget {
  const InvoiceTableItem({super.key, required this.data, required this.isLast});
  final Invoice data;
  final bool isLast;
  @override
  State<InvoiceTableItem> createState() => _InvoiceTableItemState();
}

class _InvoiceTableItemState extends State<InvoiceTableItem> {
  Color _containerColor = Color.fromARGB(0, 244, 244, 244);

  @override
  Widget build(BuildContext context) {
    String customerName = "";
    if (widget.data.customer.rule == 1) {
      customerName = widget.data.customer.name!;
    } else {
      customerName = widget.data.customer.doctorName ?? widget.data.customer.name!;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _showInvoiceDetails,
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
                    child: Text(
                      widget.data.id.toString(),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(customerName, overflow: TextOverflow.fade, maxLines: 1),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.delegate.name,
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      DateFormat('d/M/yyyy').format(widget.data.date),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.finalPrice.toStringAsFixed(0),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.loan > 0 ? widget.data.loan.toStringAsFixed(0) : "0",
                      style: TextStyle(color: widget.data.loan > 0 ? Colors.red : Colors.green),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.grandProfits.toStringAsFixed(2),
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

  void _showRemoveInvoiceDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return CustomAlterDialog(
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "إزالة الفاتورة يؤدي الى",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("1. إزالة جميع الكميات المسحوبة من هذه الفاتورة"),
                    Text("2. إرجاع جميع عمليات الدفع التي تمت لهذه الفاتورة للعميل"),
                  ],
                ),
              ),
            ],
          ),
          onOkTap: _deleteInvoice,
        );
      },
    );
  }

  //"إزالة قائمة المشتريات يؤدي الى :\n  1. إزالة جميع الكميات الماضفة من هذه القائة من الاصناف \n  2. إرجاع جميع عمليات الدفع التي تمت لهذه الفاتورة للمورد"
  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    result.add(_menuItem(title: "إزالة", icon: Icons.delete, onTap: _showRemoveInvoiceDialog));
    if (widget.data.loan > 0) {
      result.add(_menuItem(title: "دفع", icon: Icons.price_check, onTap: _showPayDialog));
    }
    result.add(_menuItem(title: "تعديل الفاتورة", icon: Icons.edit, onTap: _showEditeDialog));
    return result;
  }

  void _showInvoiceDetails() {
    showDialog(
      context: context,
      builder: (context) {
        return InvoiceDetails(invoiceData: widget.data);
      },
    );
  }

  void _showPayDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return PayInvoiceDialog(data: widget.data);
      },
    );
  }

  void _deleteInvoice() async {
    await BlocProvider.of<InvoicesCubit>(context).remove(widget.data);
    Navigator.pop(context);
  }

  void _showEditeDialog() async{
    InvoicesController invoiceController = InvoicesController();
    List<InvoiceItem> invoiceItems = await invoiceController.getInvoiceItems(widget.data.id!);
    List<InvoiceDiscount> invoiceDiscounts = await invoiceController.getInvoiceDiscounts(widget.data.id!);
    showDialog(context: context, builder: (context) {
      return NewInvoiceDialog(
        isEdit: true,
        initailInvoiceData: widget.data,
        initailItems: invoiceItems, 
        initialInoiceDiscount: invoiceDiscounts,
      );
    },);
  }
}
