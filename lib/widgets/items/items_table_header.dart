import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/items/bttoms/items_colum_buttom.dart';

class ItemsTableHeader extends StatelessWidget {
  const ItemsTableHeader({super.key});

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
          Expanded(flex: 2, child: ItemsColumButtom(lable: "الاسم", value: 'name')),
          Expanded(
            flex: 3,
            child: ItemsColumButtom(lable: "التركيب العلمي", value: 'scientific_synthesis'),
          ),
          Expanded(
            flex: 2,
            child: ItemsColumButtom(lable: "سعر النت", value: 'net_price'),
          ),
          Expanded(
            flex: 2,
            child: ItemsColumButtom(lable: "سعر العموم", value: 'public_price'),
          ),
          Expanded(
            flex: 2,
            child: ItemsColumButtom(lable: "العدد", value: 'quantity'),
          ),
          Expanded(
            flex: 2,
            child: ItemsColumButtom(lable: "اجمالي المبيعات", value: 'total_soled'),
          ),
          Expanded(
            flex: 2,
            child: ItemsColumButtom(lable: "اجمالي الربح", value: 'total_profit'),
          ),
          Expanded(
            flex: 2,
            child: ItemsColumButtom(lable: "اجمالي الربح الصافي", value: 'total_grand_profit'),
          ),
          Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}
