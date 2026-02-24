import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medical_inventory/models/invoice_discount.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class AddDiscountDialog extends StatefulWidget {
  const AddDiscountDialog({super.key, required this.onAdd, required this.cost});
  final void Function(InvoiceDiscount invoiceDiscount) onAdd;
  final double cost;
  @override
  State<AddDiscountDialog> createState() => _AddDiscountDialogState();
}

class _AddDiscountDialogState extends State<AddDiscountDialog> {
  final TextEditingController _ratioController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _ratioController.text = "1";
    _amountController.text = ((1 * widget.cost) / 100).toString();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [Text("إضافة حسم", style: TextStyle(fontWeight: FontWeight.bold))]),
            SizedBox(height: 30),
            Row(children: [Text("قيمة الفاتورة : ${widget.cost}")]),
            SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: TextField(
                    controller: _ratioController,
                    decoration: InputDecoration(labelText: "نسبة السحم %"),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
                    onChanged: (value) {
                      if (value.isEmpty) {
                        _ratioController.text = "0";
                      }
                      if (double.parse(_ratioController.text) > 100) {
                        _ratioController.text = "100";
                      }
                      _amountController.text =
                          ((double.parse(_ratioController.text) * widget.cost) / 100).toString();
                    },
                  ),
                ),
                Expanded(flex: 1, child: SizedBox()),
                Expanded(
                  flex: 5,
                  child: TextField(
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
                    controller: _amountController,
                    decoration: InputDecoration(labelText: "قيمة السحم"),
                    onChanged: (value) {
                      if (value.isEmpty) {
                        _amountController.text = "0";
                      }
                      if (double.parse(_amountController.text) > widget.cost) {
                        _amountController.text = "${widget.cost}";
                      }
                      _ratioController.text =
                          ((double.parse(_amountController.text) * 100) / widget.cost).toString();
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(labelText: "ملاحظة"),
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
                  onTap: () {
                    widget.onAdd(
                      InvoiceDiscount(
                        note: _noteController.text.isEmpty ? null : _noteController.text,
                        amount: double.parse(_amountController.text),
                      ),
                    );
                  },
                  title: "إضافة حسم",
                  contentColor: Colors.white,
                  contentHoverColor: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
