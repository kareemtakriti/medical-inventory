import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/cubit/pharmacies_cubit.dart';
import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/address/dialogs/new_address_dialog.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class NewPharmacieDialog extends StatefulWidget {
  const NewPharmacieDialog({super.key});

  @override
  State<NewPharmacieDialog> createState() => _NewPharmacieDialogState();
}

class _NewPharmacieDialogState extends State<NewPharmacieDialog> {
  final TextEditingController _addressTextEditingController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _landLinePhoneController = TextEditingController();
  final AddressController _addressController = AddressController();
  int? _selectedAddressId;
  String? _nameError;
  String? _addressError;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          width: 400,
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [Text("صيدلية جديدة", style: TextStyle(fontSize: 18))],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'اسم الصيدلية', errorText: _nameError),
                controller: _nameController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'اسم الصيدلاني'),
                controller: _doctorNameController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'رقم الموبايل'),
                controller: _phoneNumberController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'رقم الهاتف الارضي'),
                controller: _landLinePhoneController,
              ),
              SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: BlocBuilder<AddressCubit, AddressState>(
                      builder: (context, state) {
                        return FutureBuilder(
                          initialData: [],
                          future: _addressController.getAll(),
                          builder: (context, snapshot) {
                            return DropdownMenu<int?>(
                              onSelected: (value) {
                                _selectedAddressId = value;
                              },
                              errorText: _addressError,
                              controller: _addressTextEditingController,
                              label: Text("المنطقة"),
                              expandedInsets: EdgeInsets.all(0),
                              enableFilter: true,
                              dropdownMenuEntries: List.generate(snapshot.data!.length, (index) {
                                return DropdownMenuEntry(
                                  value: snapshot.data![index].id,
                                  label: snapshot.data![index].addressName,
                                );
                              }),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 20),
                  IconButton(
                    onPressed: _showNewAddressDialog,
                    icon: Icon(Icons.add),
                    tooltip: 'منطقة جديدة',
                  ),
                ],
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
                    onTap: _insertNewCustomer,
                    title: "حفظ",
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

  void _showNewAddressDialog() {
    showDialog(context: context, builder: (context) => NewAddressDialog());
  }

  void _insertNewCustomer() async {
    if (_nameController.text != "") {
      _nameError = null;
      if (_selectedAddressId != null) {
        Address? selectedAddress = await _addressController.get(_selectedAddressId!);
        if (selectedAddress != null &&
            selectedAddress.addressName == _addressTextEditingController.text) {
          await BlocProvider.of<PharmaciesCubit>(context).addPharmacie(
            addressId: _selectedAddressId!,
            name: _nameController.text,
            doctorName: _doctorNameController.text,
            landlinePhone: _landLinePhoneController.text,
            phoneNumber: _phoneNumberController.text,
          );
          Navigator.pop(context);
          return;
        }
      } else {
        _addressError = 'اختر منطقة من القائمة';
      }
    } else {
      _nameError = 'لا يمكن ان يكون فارغ';
    }
    setState(() {});
  }
}
