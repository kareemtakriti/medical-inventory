import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class PayInvoiceDialog extends StatefulWidget {
  const PayInvoiceDialog({super.key, required this.data});
  final Invoice data;
  @override
  State<PayInvoiceDialog> createState() => _PayInvoiceDialogState();
}

class _PayInvoiceDialogState extends State<PayInvoiceDialog> {
  final InvoicesController _invoicesController = InvoicesController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _error;
  DateTime? _selectedData;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: EdgeInsets.all(30),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    "إضافاة دفعة للفاتورة",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("تمت بتاريخ"),
                  TextButton(
                    onPressed: () async {
                      _selectedData = await showDatePicker(
                        context: context,
                        firstDate: DateTime(200),
                        lastDate: DateTime(2100),
                        initialDate: _selectedData,
                      );
                      if (_selectedData != null) {
                        setState(() {});
                      }
                    },
                    child: Text(DateFormat('d/M/yyyy').format(_selectedData ?? DateTime.now())),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  FutureBuilder(
                    future: _invoicesController.get(widget.data.id!),
                    initialData: widget.data,
                    builder: (context, snapshot) {
                      return Column(
                        children: [
                          Text(
                            "الدين الباقي : ${snapshot.data!.loan}",
                            style: TextStyle(fontSize: 12),
                          ),
                          Text(
                            "ديون العميل : ${snapshot.data!.customer.totalLoan}",
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              SizedBox(height: 30),
              TextField(
                controller: _amountController,
                decoration: InputDecoration(errorText: _error, labelText: "المبلغ"),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
              ),
              SizedBox(height: 20),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: 'ملاحظة'),
              ),
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtom(
                    bottomColor: Colors.transparent,
                    hoverColor: const Color.fromARGB(30, 33, 149, 243),
                    title: "إلغاء",
                    onTap: () {
                      Navigator.pop(context);
                    },
                    contentColor: Colors.blue,
                    contentHoverColor: Colors.blue,
                  ),
                  SizedBox(width: 10),
                  CustomButtom(
                    bottomColor: Colors.blue,
                    hoverColor: const Color.fromARGB(255, 84, 172, 243),
                    onTap: () async {
                      await BlocProvider.of<InvoicesCubit>(context).payInvoice(
                        amount: double.parse(_amountController.text),
                        date: _selectedData ?? DateTime.now(),
                        invoice: widget.data,
                        note: _noteController.text.isEmpty ? null : _noteController.text,
                      );
                      Navigator.pop(context);
                    },
                    title: "إضافة دفعة",
                    contentColor: Colors.white,
                    contentHoverColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
