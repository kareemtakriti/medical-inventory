import 'package:flutter/material.dart';
import 'package:medical_inventory/close_dialog_buttom.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/widgets/items/items_delegates_distributions_bar_chart.dart';

class ItemsDetailsDialog extends StatefulWidget {
  const ItemsDetailsDialog({super.key, required this.data});
  final Item data;
  @override
  State<ItemsDetailsDialog> createState() => _ItemsDetailsDialogState();
}

class _ItemsDetailsDialogState extends State<ItemsDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              CloseDialogButtom(),
              SizedBox(height: 30),
              Row(children: [Text("توزيع المندوبين", style: TextStyle(fontSize: 25))]),
              SizedBox(height: 30),
              Container(
                height: 700,
                padding: EdgeInsets.symmetric(horizontal: 20),
                margin: EdgeInsets.symmetric(horizontal: 50),
                decoration: BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.green),
                  boxShadow: [
                    BoxShadow(color: const Color.fromARGB(255, 136, 198, 248), blurRadius: 10),
                  ],
                ),
                child: ItemsDelegatesDistributionsBarChart(itemId: widget.data.id!),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
