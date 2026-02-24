import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/pharmacies/dialogs/new_pharmacie_dialog.dart';

class PharmaciesPageHeader extends StatefulWidget {
  const PharmaciesPageHeader({super.key});

  @override
  State<PharmaciesPageHeader> createState() => _PharmaciesPageHeaderState();
}

class _PharmaciesPageHeaderState extends State<PharmaciesPageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('الصيدليات', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "اضافة صيدلية",
          onTap: _showNewPharmacieDialog,
          contentColor: Colors.white,
          contentHoverColor: Colors.white,
        ),
      ],
    );
  }

  void _showNewPharmacieDialog() {
    showDialog(context: context ,builder: (context) {
      return NewPharmacieDialog();
    },);

  }
}
