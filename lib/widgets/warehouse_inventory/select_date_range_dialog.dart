import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/warehouse_inventory/warehose_inventory_dialog.dart';

class SelectDateRangeDialog extends StatefulWidget {
  const SelectDateRangeDialog({super.key});

  @override
  State<SelectDateRangeDialog> createState() => _SelectDateRangeDialogState();
}

class _SelectDateRangeDialogState extends State<SelectDateRangeDialog> {
  DateTime? _start;
  DateTime? _end;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: EdgeInsets.all(30),
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  "حدد الفترة المراد جردها",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 40),
            InkWell(
              onTap: () async {
                _start = await showDatePicker(
                  context: context,
                  firstDate: DateTime(200),
                  lastDate: _end ?? DateTime(2100),
                  initialDate: _start,
                );
                setState(() {});
              },
              borderRadius: BorderRadius.circular(30),
              child: Container(
                alignment: Alignment.center,
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.grey, blurRadius: 10)],
                ),
                child: Text(
                  _start == null
                      ? 'من اي تاريخ'
                      : 'من تاريخ ${DateFormat('d/M/yyyy').format(_start!)}',
                ),
              ),
            ),
            SizedBox(height: 40),
            InkWell(
              onTap: () async {
                _end = await showDatePicker(
                  context: context,
                  firstDate: _start ?? DateTime(200),
                  lastDate: DateTime(2100),
                  initialDate: _end,
                );
                setState(() {});
              },
              child: Container(
                alignment: Alignment.center,
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.grey, blurRadius: 10)],
                ),
                child: Text(
                  _end == null
                      ? 'الى اي تاريخ'
                      : 'الى تاريخ ${DateFormat('d/M/yyyy').format(_end!)}',
                ),
              ),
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
                  onTap: (_start != null || _end != null) ? _showWarehoseDialog : null,
                  title: "جرد",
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

  void _showWarehoseDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return WarehoseInventoryDialog(start: _start, end: _end);
      },
    );
  }
}
