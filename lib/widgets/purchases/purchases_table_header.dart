import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/purchases/purchases_colum_buttom.dart';

class PurchasesTableHeader extends StatelessWidget {
  const PurchasesTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5),
      margin: EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 244, 244, 244),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(flex: 2, child: PurchasesColumButtom(lable: "رقم القائمة", value: 'id')),
          Expanded(flex: 2, child: PurchasesColumButtom(lable: "اسم المورد", value: 'supplier_id')),
          Expanded(flex: 2,child: PurchasesColumButtom(lable: "قيمة المشتريات", value: 'final_cost')),
          Expanded(flex: 2,child: PurchasesColumButtom(lable: "الديون المتبقية", value: 'loan')),
          Expanded(flex: 2,child: PurchasesColumButtom(lable: "تاريخ الشراء", value: 'date')),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}