import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/suppliers/buttoms/suppliers_colum_buttom.dart';

class SupplierTableHeader extends StatelessWidget {
  const SupplierTableHeader({super.key});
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
          Expanded(flex: 2, child: SuppliersColumButtom(lable: "اسم المورد", value: 'name')),
          Expanded(
            flex: 2,
            child: SuppliersColumButtom(lable: "رقم الموبايل", value: 'phone_number'),
          ),
          Expanded(
            flex: 2,
            child: SuppliersColumButtom(lable: "مجموع المشتريات", value: 'total_purchases'),
          ),
          Expanded(
            flex: 2,
            child: SuppliersColumButtom(lable: "مجموع الديون", value: 'total_loan'),
          ),
          Expanded(
            flex: 2,
            child: SuppliersColumButtom(lable: "تاريخ اخر فاتورة", value: 'last_purchases_date'),
          ),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}
