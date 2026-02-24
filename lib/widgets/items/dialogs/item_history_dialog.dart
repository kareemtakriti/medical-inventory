import 'package:flutter/material.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/models/item.dart';

class ItemHistoryDialog extends StatefulWidget {
  const ItemHistoryDialog({super.key, required this.data});
  final Item data;
  @override
  State<ItemHistoryDialog> createState() => _ItemHistoryDialogState();
}

class _ItemHistoryDialogState extends State<ItemHistoryDialog> {
  Set<int> _historyType = {1};
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsetsGeometry.all(50),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "الحركة التفصيلية لللمادة (${widget.data.name})",
                  style: TextStyle(fontSize: 20),
                ),
                CloseButton(color: Colors.red),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                SegmentedButton(
                  style: ButtonStyle(
                    backgroundColor: WidgetStateMapper({
                      WidgetState.selected: Colors.blueAccent.withAlpha(200),
                      WidgetState.any: Colors.white,
                    }),
                  ),
                  showSelectedIcon: false,
                  onSelectionChanged: (p0) {
                    _historyType = p0;
                    setState(() {});
                  },
                  segments: [
                    ButtonSegment(
                      value: 1,
                      label: Text(
                        "سجل المبيع",
                        style: TextStyle(
                          color: _historyType.first == 1 ? Colors.white : Colors.blueGrey,
                        ),
                      ),
                    ),
                    ButtonSegment(
                      value: 0,
                      label: Text(
                        "سجل الشراء",
                        style: TextStyle(
                          color: _historyType.first == 0 ? Colors.white : Colors.blueGrey,
                        ),
                      ),
                    ),
                  ],
                  selected: _historyType,
                ),
              ],
            ),
            SizedBox(height: 30),
            Container(
              padding: EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 208, 207, 207),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Center(child: Text(_historyType.first == 1 ? "العميل" : "المورد")),
                  ),
                  Expanded(child: Center(child: Text("الكمية"))),
                  Expanded(child: Center(child: Text("سعر القطعة"))),
                  Expanded(child: Center(child: Text("تاريخ العملية"))),
                ],
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: FutureBuilder(
                future:
                    _historyType.first == 1
                        ? ItemsController().getItemHistory(widget.data.id!)
                        : ItemsController().getItemPurchasesHistory(widget.data.id!),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    if (snapshot.data!.isNotEmpty) {
                      return SingleChildScrollView(
                        child: Column(
                          children: List.generate(snapshot.data!.length, (index) {
                            return Column(
                              children: [
                                Container(
                                  margin: EdgeInsets.symmetric(vertical: 5 ,  horizontal: 10),
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(255, 237, 235, 235),
                                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Center(
                                          child: Text(
                                            snapshot.data![index].name.isNotEmpty
                                                ? snapshot.data![index].name
                                                : snapshot.data![index].doctor,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: Text(snapshot.data![index].quantity.toString()),
                                        ),
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: Text(
                                            snapshot.data![index].itemPrice.toStringAsFixed(0),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: Text("${snapshot.data![index].date.year}/${snapshot.data![index].date.month}/${snapshot.data![index].date.day}"),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if ((snapshot.data!.length - 1) > index) Divider(),
                              ],
                            );
                          }),
                        ),
                      );
                    } else {
                      return Center(child: Text("لا يوجد سجل حركة لهذه المادة"));
                    }
                  } else {
                    return Center(child: CircularProgressIndicator());
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
