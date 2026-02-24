import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/items_list.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/payments_list.dart';

class PurshaseDetailsDialog extends StatefulWidget {
  const PurshaseDetailsDialog({super.key, required this.data});

  final Purchase data;

  @override
  State<PurshaseDetailsDialog> createState() => _PurshaseDetailsDialogState();
}

class _PurshaseDetailsDialogState extends State<PurshaseDetailsDialog> {

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 40 , vertical: 10),
        width: MediaQuery.of(context).size.width * 0.9,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  height: 30,
                  width: 30,
                  child: FittedBox(
                    fit: BoxFit.fill,
                    child: IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(Icons.close),
                      iconSize: 16,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateMapper({
                          WidgetState.hovered: Colors.transparent,
                          WidgetState.any: Colors.redAccent,
                        }),
                        iconColor: WidgetStateMapper({
                          WidgetState.hovered: Colors.redAccent,
                          WidgetState.any: Colors.white,
                        }),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10,),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(children: [Text("تفاصيل قائمة المشتريات", style: TextStyle(fontSize: 18))]),
                    SizedBox(height: 30),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 50),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("المورد : ${widget.data.supplier.name}"),
                          Text("التاريخ : ${DateFormat('d/M/yyyy').format(widget.data.date)}"),
                        ],
                      ),
                    ),
                    SizedBox(height: 30),
                    ItemsList(data: widget.data),
                    SizedBox(height: 30,),
                    PaymentsList(data: widget.data),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
