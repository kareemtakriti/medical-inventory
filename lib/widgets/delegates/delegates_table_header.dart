import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/delegates/delegates_colum_buttom.dart';

class DelegatesTableHeader extends StatelessWidget {
  const DelegatesTableHeader({super.key});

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
          Expanded(flex: 2, child: DelegatesColumButtom(lable: "الاسم", value: 'name')),
          Expanded(flex: 2,child: DelegatesColumButtom(lable: "نسبة الربح", value: 'profit_ratio')),
          Expanded(flex: 2,child: DelegatesColumButtom(lable: "رقم الموبايل", value: 'phone_number')),
          Expanded(flex: 2,child: DelegatesColumButtom(lable: "مجموع الفواتير", value: 'total_invoice')),
          Expanded(flex: 2,child: DelegatesColumButtom(lable: "مجموع الارباح", value: 'total_profit')),
          Expanded(flex: 2,child: DelegatesColumButtom(lable: "الدين الباقي", value: 'loan')),
          Expanded(flex: 2,child: DelegatesColumButtom(lable: "تاريخ آخر فاتورة", value: 'last_invoice_date')),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}