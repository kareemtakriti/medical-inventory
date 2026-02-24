import 'package:flutter/material.dart';
import 'package:medical_inventory/close_dialog_buttom.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/widgets/customers/customer_bar_chart.dart';
import 'package:medical_inventory/widgets/customers/customer_pay_log.dart';

class CustomersDetailsDialog extends StatefulWidget {
  const CustomersDetailsDialog({super.key, required this.data});
  final Customer data;
  @override
  State<CustomersDetailsDialog> createState() => _CustomersDetailsDialogState();
}

class _CustomersDetailsDialogState extends State<CustomersDetailsDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              CloseDialogButtom(),
              SizedBox(height: 20),
              Center(
                child: Text("تفاصيل العميل ${_getCustomerName()}", style: TextStyle(fontSize: 16)),
              ),
              SizedBox(height: 30),
              Row(children: [Text("الاصناف", style: TextStyle(fontSize: 25))]),
              SizedBox(height: 30),
              Container(
                height: 700,
                padding: EdgeInsets.symmetric(horizontal: 20),
                margin: EdgeInsets.symmetric(horizontal: 50),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      const Color.fromARGB(255, 163, 221, 248),
                      Color(0xFFF8FAFC),
                      Color(0xFFF8FAFC),
                      Color(0xFFF8FAFC),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.green),
                  boxShadow: [
                    BoxShadow(color: const Color.fromARGB(255, 136, 198, 248), blurRadius: 10),
                  ],
                ),
                child: CustomerBarChart(customerID: widget.data.id!),
              ),
              Divider(height: 50, color: Colors.black),
              Row(children: [Text("السجل المالي", style: TextStyle(fontSize: 25))]),
              SizedBox(height: 30),
              CustomerPayLog(data: widget.data),
            ],
          ),
        ),
      ),
    );
  }

  String _getCustomerName() {
    if (widget.data.rule == 1) {
      return widget.data.name ?? widget.data.doctorName!;
    } else {
      return widget.data.doctorName ?? widget.data.name!;
    }
  }
}
