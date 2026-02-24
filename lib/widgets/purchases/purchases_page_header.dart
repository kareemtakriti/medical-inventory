import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/new_purchase_cubit.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/new_purchase/new_purchase_dialog.dart';

class PurchasesPageHeader extends StatefulWidget {
  const PurchasesPageHeader({super.key});

  @override
  State<PurchasesPageHeader> createState() => _PurchasesPageHeaderState();
}

class _PurchasesPageHeaderState extends State<PurchasesPageHeader> {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('المشتريات', style: TextStyle(fontSize: 25)),
        CustomButtom(
          bottomColor: Colors.blue,
          hoverColor: const Color.fromARGB(255, 84, 172, 243),
          title: "اضافة قائمة مشرتريات",
          onTap: _showNewPurchaseDialog,
          contentColor: Colors.white,
          contentHoverColor: Colors.white,
        ),
      ],
    );
  }

  void _showNewPurchaseDialog() {
    showDialog(context: context, builder: (context) {
      return NewPurchaseDialog();
    },).then((value) {
      BlocProvider.of<NewPurchaseCubit>(context).dispose();
    },);
  }
}
