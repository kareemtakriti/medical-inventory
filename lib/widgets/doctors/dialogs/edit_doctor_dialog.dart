import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/cubit/doctors_cubit.dart';
import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/widgets/address/dialogs/new_address_dialog.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class EditDoctorDialog extends StatefulWidget {
  const EditDoctorDialog({super.key, required this.data});
  final Customer data;
  @override
  State<EditDoctorDialog> createState() => _EditDoctorDialogState();
}

class _EditDoctorDialogState extends State<EditDoctorDialog> {
  final TextEditingController _addressTextEditingController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _doctorNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _landLinePhoneController = TextEditingController();
  final AddressController _addressController = AddressController();
  int? _selectedAddressId;
  String? _nameError;
  String? _addressError;
  final List<String> rateOptions = [
    'A+',
    'A',
    'A-',
    'B+',
    'B',
    'B-',
    'C+',
    'C',
    'C-',
    'D+',
    'D',
    'D-',
    'F',
  ];
  String _rate = "A+";

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.data.name ?? ''; 
    _addressTextEditingController.text = widget.data.addressName ?? '';
    _doctorNameController.text = widget.data.doctorName ?? '';
    _phoneNumberController.text = widget.data.phoneNumber ?? '';
    _landLinePhoneController.text = widget.data.landlinePhone ?? ''; 
    _selectedAddressId = widget.data.addressId;
    _rate = widget.data.rate ?? 'A+';
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 400,
        padding: EdgeInsets.all(30),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [Text("تعديل العيادة", style: TextStyle(fontSize: 18))],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'اسم العيادة', errorText: _nameError),
                controller: _nameController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'اسم الدكتور', errorText: _nameError),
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
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(flex: 2, child: Text("التقييم")),
                    Expanded(
                      child: DropdownButton<String>(
                        borderRadius: BorderRadius.circular(16),
                        isExpanded: true,
                        alignment: Alignment.center,
                        underline: SizedBox(),
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        focusColor: Colors.transparent,
                        value: _rate,
                        items: List.generate(
                          rateOptions.length,
                          (index) => DropdownMenuItem(
                            value: rateOptions[index],
                            child: Text(rateOptions[index]),
                            onTap: () {
                              _rate = rateOptions[index];
                              setState(() {});
                            },
                          ),
                        ),
                        onChanged: (value) {},
                      ),
                    ),
                  ],
                ),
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
    if (_nameController.text != "" || _doctorNameController.text != "") {
      _nameError = null;
      if (_selectedAddressId != null) {
        Address? selectedAddress = await _addressController.get(_selectedAddressId!);
        if (selectedAddress != null &&
            selectedAddress.addressName == _addressTextEditingController.text) {
          BlocProvider.of<DoctorsCubit>(context).editDoctor(
            id: widget.data.id!,
            addressId: _selectedAddressId!,
            doctorName: _doctorNameController.text,
            landlinePhone: _landLinePhoneController.text,
            name: _nameController.text,
            phoneNumber: _phoneNumberController.text,
            rate: _rate,
          );
          Navigator.pop(context);
          return;
        }
      } else {
        _addressError = 'اختر منطقة من القائمة';
      }
    } else {
      _nameError = 'يجب ادخال اسم العيادة او اسم الطبيب';
    }
    setState(() {});
  }
}