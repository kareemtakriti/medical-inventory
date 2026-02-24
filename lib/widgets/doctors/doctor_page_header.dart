import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/doctors/dialogs/new_doctor_dialog.dart';

class DoctorPageHeader extends StatefulWidget {
  const DoctorPageHeader({super.key});

  @override
  State<DoctorPageHeader> createState() => _DoctorPageHeaderState();
}

class _DoctorPageHeaderState extends State<DoctorPageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('الأطباء', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "اضافة طبيب",
          onTap: _showNewPharmacieDialog,
          contentColor: Colors.white,
          contentHoverColor: Colors.white,
        ),
      ],
    );
  }

  void _showNewPharmacieDialog() {
    showDialog(context: context ,builder: (context) {
      return NewDoctorDialog();
    },);

  }
}