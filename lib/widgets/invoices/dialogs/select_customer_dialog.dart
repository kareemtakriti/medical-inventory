import 'package:flutter/material.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/widgets/doctors/dialogs/new_doctor_dialog.dart';
import 'package:medical_inventory/widgets/pharmacies/dialogs/new_pharmacie_dialog.dart';

class SelectCustomerDialog extends StatefulWidget {
  const SelectCustomerDialog({super.key, required this.onSelect, this.canSelectNull = true});
  final void Function(Customer? customerData) onSelect;
  final bool canSelectNull;

  @override
  State<SelectCustomerDialog> createState() => _SelectCustomerDialogState();
}

class _SelectCustomerDialogState extends State<SelectCustomerDialog> {
  final CustomersController _customersController = CustomersController();
  final TextEditingController _searchController = TextEditingController();
  Set<int> _selectedRule = {1};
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
                Text("أختيار عميل", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            SizedBox(height: 20),
            SegmentedButton<int>(
              expandedInsets: EdgeInsets.all(0),
              style: ButtonStyle(
                backgroundColor: WidgetStateMapper({
                  WidgetState.selected: Colors.blueAccent.withAlpha(200),
                  WidgetState.any: Colors.white,
                }),
              ),
              showSelectedIcon: false,
              onSelectionChanged: (p0) {
                _selectedRule = p0;
                setState(() {});
              },
              segments: [
                ButtonSegment(
                  value: 1,
                  label: Text(
                    'صيادلة',
                    style: TextStyle(
                      color: _selectedRule.first == 1 ? Colors.white : Colors.blueGrey,
                    ),
                  ),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text(
                    'أطباء',
                    style: TextStyle(
                      color: _selectedRule.first == 2 ? Colors.white : Colors.blueGrey,
                    ),
                  ),
                ),
              ],
              selected: _selectedRule,
            ),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(hintText: 'ابحث عن عملاء'),
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ),
                SizedBox(width: 10),
                IconButton(
                  tooltip: _selectedRule.first == 1 ? "صيدلية جديدة" : "طبيب جديد",
                  onPressed:
                      _selectedRule.first == 1 ? _showNewPharmacieDialog : _showNewDoctorDialog,
                  icon: Icon(Icons.add),
                ),
              ],
            ),
            SizedBox(height: 20),
            widget.canSelectNull
                ? Column(
                  children: [
                    ListTile(
                      title: Text("جميع العلماء"),
                      subtitle: Text("جميع العلاماء صيادلة و أطباء"),
                      onTap: () {
                        widget.onSelect(null);
                      },
                    ),
                    Divider(),
                  ],
                )
                : SizedBox(),
            Expanded(
              child: FutureBuilder(
                future: _customersController.getAllWithFilter(
                  rule: _selectedRule.first,
                  q: _searchController.text,
                  limit: 50,
                ),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    if (snapshot.data!.isNotEmpty) {
                      return SingleChildScrollView(
                        child: Column(
                          children: List.generate(snapshot.data!.length, (index) {
                            String customerName = "";
                            if (snapshot.data![index].rule == 1) {
                              customerName = snapshot.data![index].name!;
                            } else {
                              customerName =
                                  snapshot.data![index].doctorName ?? snapshot.data![index].name!;
                            }
                            return ListTile(
                              title: Text(customerName),
                              subtitle: Text(snapshot.data![index].addressName ?? "بدون منطقة"),
                              onTap: () {
                                widget.onSelect(snapshot.data![index]);
                              },
                            );
                          }),
                        ),
                      );
                    } else {
                      return Center(child: Text("لا يوجد عملاء لعرضهم"));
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

  void _showNewPharmacieDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return NewPharmacieDialog();
      },
    );
    setState(() {});
  }

  void _showNewDoctorDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return NewDoctorDialog();
      },
    );
    setState(() {});
  }
}
