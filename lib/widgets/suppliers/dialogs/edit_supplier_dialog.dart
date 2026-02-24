import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';
import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class EditSupplierDialog extends StatefulWidget {
  const EditSupplierDialog({super.key, required this.data});
  final Supplier data;
  @override
  State<EditSupplierDialog> createState() => _EditSupplierDialogState();
}

class _EditSupplierDialogState extends State<EditSupplierDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  String? _nameError;
  @override
  void initState() {
    super.initState();
    _nameController.text = widget.data.name;
    _phoneNumberController.text = widget.data.phoneNumber ?? '';
  }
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
                children: [Text("تعديل المورد", style: TextStyle(fontSize: 18))],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'اسم المورد', errorText: _nameError),
                controller: _nameController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'رقم الموبايل'),
                controller: _phoneNumberController,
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

  void _insertNewCustomer() async {
    if (_nameController.text != "") {
      _nameError = null;
      await BlocProvider.of<SuppliersCubit>(context).updateSupplier(
        Supplier(
          id: widget.data.id,
          name: _nameController.text,
          totalPurchases: 0,
          totalLoan: 0,
          phoneNumber: _phoneNumberController.text,
        ),
      );
      Navigator.pop(context);
    } else {
      _nameError = 'لا يمكن ان يكون فارغ';
    }
    setState(() {});
  }
}
