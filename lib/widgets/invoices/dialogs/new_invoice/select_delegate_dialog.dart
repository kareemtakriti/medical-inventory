import 'package:flutter/material.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/widgets/delegates/dialogs/new_delegate_dialog.dart';

class SelectDelegateDialog extends StatefulWidget {
  const SelectDelegateDialog({super.key, required this.onSelect});
  final void Function(Delegate delegate) onSelect;
  @override
  State<SelectDelegateDialog> createState() => _SelectDelegateDialogState();
}

class _SelectDelegateDialogState extends State<SelectDelegateDialog> {
  final TextEditingController _searchController = TextEditingController();
  final DelegatesController _delegatesController = DelegatesController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        height: 800,
        padding: EdgeInsets.all(30),
        child: Column(
          children: [
            Row(
              children: [
                Text("أختيار مندوب", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(hintText: 'ابحث عن مندوبين'),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ),
                SizedBox(width: 10,),
                IconButton(
                  tooltip: "مندوب جديد",
                  onPressed: () async {
                    await showDialog(
                      context: context,
                      builder: (context) {
                        return NewDelegateDialog();
                      },
                    );
                    setState(() {});
                  },
                  icon: Icon(Icons.add),
                ),
              ],
            ),
            SizedBox(height: 20),
            Expanded(
              child: FutureBuilder(
                future: _delegatesController.getAll(limit: 50, q: _searchController.text),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    if (snapshot.data!.isNotEmpty) {
                      return SingleChildScrollView(
                        child: Column(
                          children: List.generate(snapshot.data!.length, (index) {
                            return ListTile(
                              title: Text(snapshot.data![index].name),
                              onTap: () {
                                widget.onSelect(snapshot.data![index]);
                              },
                            );
                          }),
                        ),
                      );
                    } else {
                      return Center(child: Text("لا يوجد مندوبين لعرضهم"));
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
