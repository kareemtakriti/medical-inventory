import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/invoices/invoice_colum_buttom.dart';

class InvoicesTableHeader extends StatelessWidget {
  const InvoicesTableHeader({super.key});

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
          Expanded(flex: 2, child: InvoiceColumButtom(lable: "رقم الفاتورة", value: 'id')),
          Expanded(flex: 2, child: InvoiceColumButtom(lable: "العميل", value: 'customer_id')),
          Expanded(flex: 2,child: InvoiceColumButtom(lable: "المندوب", value: 'delegate_id')),
          Expanded(flex: 2,child: InvoiceColumButtom(lable: "التاريخ", value: 'date')),
          Expanded(flex: 2,child: InvoiceColumButtom(lable: "السعر النهائي", value: 'final_price')),
          Expanded(flex: 2,child: InvoiceColumButtom(lable: "الديون المتبقية", value: 'loan')),
          Expanded(flex: 2,child: InvoiceColumButtom(lable: "صافي الارباح", value: 'grand_profit')),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}