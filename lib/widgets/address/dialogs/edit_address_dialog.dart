import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class EditAddressDialog extends StatefulWidget {
  const EditAddressDialog({super.key, required this.data});
  final Address data;
  @override
  State<EditAddressDialog> createState() => _EditAddressDialogState();
}

class _EditAddressDialogState extends State<EditAddressDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _governorateController = TextEditingController();
  final AddressController _addressController = AddressController();
  @override
  void initState() {
    _nameController.text = widget.data.addressName;
    _governorateController.text = widget.data.governorate;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [Text("تعديل المنطقة", style: TextStyle(fontSize: 18))],
            ),
            SizedBox(height: 30),
            Material(
              child: TextField(
                decoration: InputDecoration(labelText: "اسم المنطقة"),
                controller: _nameController,
              ),
            ),
            SizedBox(height: 30),
            FutureBuilder(
              initialData: [],
              future: _addressController.getGovernorate(),
              builder: (context, snapshot) {
                return DropdownMenu(
                    controller: _governorateController,
                    label: Text("المحافظة"),
                    expandedInsets: EdgeInsets.all(5),
                    enableFilter: true,
                    trailingIcon: SizedBox(),
                    dropdownMenuEntries: List.generate(snapshot.data!.length, (index) {
                      return DropdownMenuEntry(
                        value: snapshot.data![index],
                        label: snapshot.data![index],
                      );
                    }),
                  );
              },
            ),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Material(
                  child: CustomButtom(
                    bottomColor: Colors.transparent,
                    hoverColor: const Color.fromARGB(30, 33, 149, 243),
                    title: "إلغاء",
                    onTap: () {
                      Navigator.pop(context);
                    },
                    contentColor: Colors.blue,
                    contentHoverColor: Colors.blue,
                  ),
                ),
                SizedBox(width: 10),
                Material(
                  child: CustomButtom(
                    bottomColor: Colors.blue,
                    hoverColor: const Color.fromARGB(255, 84, 172, 243),
                    onTap: () async {
                      if (_governorateController.text.isNotEmpty &&
                          _nameController.text.isNotEmpty) {
                        AddressController addressController = AddressController();
                        await addressController.update(
                          Address(
                            id: widget.data.id,
                            addressName: _nameController.text,
                            governorate: _governorateController.text,
                          ),
                        );
                        BlocProvider.of<AddressCubit>(context).newAddress();
                      }
                      Navigator.pop(context);
                    },
                    title: "حفظ",
                    contentColor: Colors.white,
                    contentHoverColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
