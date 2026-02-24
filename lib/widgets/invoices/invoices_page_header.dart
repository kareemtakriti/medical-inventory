import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/invoices/dialogs/new_invoice/new_invoice_dialog.dart';

class InvoicesPageHeader extends StatefulWidget {
  const InvoicesPageHeader({super.key});

  @override
  State<InvoicesPageHeader> createState() => _InvoicesPageHeaderState();
}

class _InvoicesPageHeaderState extends State<InvoicesPageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('الفواتير', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "فاتورة جديدة",
          onTap: _showNewPharmacieDialog,
          contentColor: Colors.white,
          contentHoverColor: Colors.white,
        ),
      ],
    );
  }

  void _showNewPharmacieDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return NewInvoiceDialog();
      },
    );
  }
}
