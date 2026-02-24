import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class AddAddressToListDialog extends StatefulWidget {
  const AddAddressToListDialog({super.key, required this.onTap});
  final void Function(Address addressData) onTap;
  @override
  State<AddAddressToListDialog> createState() => _AddAddressToListDialogState();
}

class _AddAddressToListDialogState extends State<AddAddressToListDialog> {
  final AddressController _addressController = AddressController();
  final TextEditingController _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        height: 600,
        padding: EdgeInsets.all(30),
        child: BlocBuilder<AddressCubit, AddressState>(
          builder: (context, state) {
            return Column(
              children: [
                Row(
                  children: [
                    Text("أختر منطقة لأضافتها الى القائمة")
                  ],
                ),
                SizedBox(
                  height: 10,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 5),
                  child: TextField(
                    style: TextStyle(fontSize: 12),
                    cursorColor: Colors.blueAccent,
                    decoration: InputDecoration(hintText: 'البحث عن مناطق'),
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {});
                    },
                  ),
                ),
                SizedBox(height: 20),
                FutureBuilder<List<Address>>(
                  future: _addressController.search(_searchController.text),
                  initialData: <Address>[],
                  builder: (context, snapshot) {
                    return Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: List.generate(snapshot.data!.length, (index) {
                            return CustomButtom(
                              bottomColor: const Color.fromARGB(255, 212, 211, 211),
                              hoverColor: const Color.fromARGB(255, 84, 172, 243),
                              onTap: () {
                                widget.onTap(snapshot.data![index]);
                              },
                              title: snapshot.data![index].addressName,
                              contentColor: Colors.black,
                              contentHoverColor: Colors.white,
                            );
                          }),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
