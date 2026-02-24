import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/side_bar/buttoms/sidde_bar_buttom.dart';
import 'package:medical_inventory/widgets/warehouse_inventory/select_date_range_dialog.dart';

class SideBar extends StatefulWidget {
  const SideBar({super.key});

  @override
  State<SideBar> createState() => _SideBarState();
}

class _SideBarState extends State<SideBar> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        bottom: 20,
        left: Localizations.localeOf(context).toString() == "ar" ? 20 : 0,
        right: Localizations.localeOf(context).toString() == "ar" ? 0 : 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SiddeBarButtom(
              index: 0,
              icon: Icons.animation,
              title: "إعدات تقرير جرد",
              bottomColor: Colors.blue,
              contentColor: Colors.white,
              hoverColor: Colors.lightGreen,
              selectedColor: Colors.lightGreen,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return SelectDateRangeDialog();
                  },
                );
              },
            ),
            SiddeBarButtom(title: "تحليل البيانات", icon: Icons.stacked_bar_chart, index: 1),
            SiddeBarButtom(title: "الفواتير", icon: Icons.document_scanner, index: 2),
            SiddeBarButtom(title: "المندوبين", icon: Icons.groups_2_rounded, index: 3),
            SiddeBarButtom(title: "الصيدليات", icon: Icons.local_pharmacy_outlined, index: 4),
            SiddeBarButtom(title: "الاطباء", icon: Icons.medical_information, index: 5),
            SiddeBarButtom(title: "الموردين", icon: Icons.local_shipping_outlined, index: 6),
            SiddeBarButtom(title: "المشتريات", icon: Icons.shopping_cart_outlined, index: 7),
            SiddeBarButtom(title: "الأصناف", icon: Icons.medication_liquid_sharp, index: 8),
            SiddeBarButtom(title: "الصندوق", icon: Icons.all_inbox, index: 9),
            SiddeBarButtom(title: "المناطق", icon: Icons.location_on_outlined, index: 10),
            SiddeBarButtom(title: "الإعدادات", icon: Icons.settings, index: 11),
          ],
        ),
      ),
    );
  }
}
