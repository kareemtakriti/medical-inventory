import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/address/dialogs/new_address_dialog.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class NewAddressButtom extends StatefulWidget {
  const NewAddressButtom({super.key});

  @override
  State<NewAddressButtom> createState() => _NewAddressButtomState();
}

class _NewAddressButtomState extends State<NewAddressButtom> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: CustomButtom(
        title: "منطقة جديدة",
        onTap: _showNewAddressDialog,
        bottomColor: Colors.blue,
        hoverColor: const Color.fromARGB(255, 84, 172, 243),
        contentColor: Colors.white,
        contentHoverColor: Colors.white,
      ),
    );
  }

  void _showNewAddressDialog() {
    showDialog(context: context, builder: (context) => NewAddressDialog());
  }
}
