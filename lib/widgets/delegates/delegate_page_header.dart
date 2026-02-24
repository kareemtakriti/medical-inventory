import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/delegates/dialogs/new_delegate_dialog.dart';

class DelegatePageHeader extends StatefulWidget {
  const DelegatePageHeader({super.key});

  @override
  State<DelegatePageHeader> createState() => _DelegatePageHeaderState();
}

class _DelegatePageHeaderState extends State<DelegatePageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('المندوبين', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "اضافة مندوب",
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
        return NewDelegateDialog();
      },
    );
  }
}
