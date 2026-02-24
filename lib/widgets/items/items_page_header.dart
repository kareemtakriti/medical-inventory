import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/items/dialogs/new_item_dialog.dart';

class ItemsPageHeader extends StatefulWidget {
  const ItemsPageHeader({super.key});

  @override
  State<ItemsPageHeader> createState() => _ItemsPageHeaderState();
}

class _ItemsPageHeaderState extends State<ItemsPageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, 
      children: [
        Text('الأصناف', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "اضافة صنف",
          onTap: _showNewItemDialog,
          contentColor: Colors.white,
          contentHoverColor: Colors.white,
        ),
      ],
    );
  }

  void _showNewItemDialog() {
    showDialog(context: context ,builder: (context) {
      return NewItemDialog();
    },);
  }
}