import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/suppliers/dialogs/new_supplier_dialog.dart';

class SuppliersPageHeader extends StatefulWidget {
  const SuppliersPageHeader({super.key});

  @override
  State<SuppliersPageHeader> createState() => _SuppliersPageHeaderState();
}

class _SuppliersPageHeaderState extends State<SuppliersPageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
      children: [
        Text('الموردين', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "اضافة مورد",
          onTap: _showNewSupplierDialog,
          contentColor: Colors.white,
          contentHoverColor: Colors.white,
        ),
      ],
    );
  }

  void _showNewSupplierDialog() {
    showDialog(context: context ,builder: (context) {
      return NewSupplierDialog();
    },);
  }
}