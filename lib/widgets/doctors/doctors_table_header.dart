import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/doctors/buttoms/doctors_colum_buttom.dart';

class DoctorsTableHeader extends StatelessWidget {
  const DoctorsTableHeader({super.key});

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
          Expanded(flex: 2, child: DoctorsColumButtom(lable: "اسم العيادة", value: 'name')),
          Expanded(flex: 2,child: DoctorsColumButtom(lable: "اسم الطبيب", value: 'doctor')),
          Expanded(flex: 2,child: DoctorsColumButtom(lable: "المنطقة", value: 'address_id')),
          Expanded(flex: 2,child: DoctorsColumButtom(lable: "التقييم", value: 'rate')),
          Expanded(flex: 2,child: DoctorsColumButtom(lable: "رقم الموبايل", value: 'phone_number')),
          Expanded(flex: 2,child: DoctorsColumButtom(lable: "مجموع الفواتير", value: 'total_invoice')),
          Expanded(flex: 2,child: DoctorsColumButtom(lable: "مجموع الديون", value: 'total_loan')),
          Expanded(
            flex: 2,
            child: DoctorsColumButtom(lable: "تاريخ اخر فاتورة", value: 'last_invoice_date'),
          ),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}