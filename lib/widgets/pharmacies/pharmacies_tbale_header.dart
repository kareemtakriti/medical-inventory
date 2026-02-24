import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/pharmacies/buttoms/pharmacies_colum_buttom.dart';

class PharmaciesTbaleHeader extends StatelessWidget {
  const PharmaciesTbaleHeader({super.key});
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
          Expanded(flex: 2, child: PharmaciesColumButtom(lable: "اسم الصيدلية", value: 'name')),
          Expanded(flex: 2,child: PharmaciesColumButtom(lable: "اسم الصيدلاني", value: 'doctor')),
          Expanded(flex: 2,child: PharmaciesColumButtom(lable: "المنطقة", value: 'address_id')),
          Expanded(flex: 2,child: PharmaciesColumButtom(lable: "رقم الموبايل", value: 'phone_number')),
          Expanded(flex: 2,child: PharmaciesColumButtom(lable: "رقم الارضي", value: 'landline_phone')),
          Expanded(flex: 2,child: PharmaciesColumButtom(lable: "مجموع الفواتير", value: 'total_invoice')),
          Expanded(flex: 2,child: PharmaciesColumButtom(lable: "مجموع الديون", value: 'total_loan')),
          Expanded(
            flex: 2,
            child: PharmaciesColumButtom(lable: "تاريخ اخر فاتورة", value: 'last_invoice_date'),
          ),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}
