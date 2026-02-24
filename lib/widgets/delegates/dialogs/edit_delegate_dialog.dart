import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';
import 'package:medical_inventory/widgets/delegates/dialogs/add_address_to_list_dialog.dart';

class EditDelegateDialog extends StatefulWidget {
  const EditDelegateDialog({super.key, required this.data});
  final Delegate data;
  @override
  State<EditDelegateDialog> createState() => _EditDelegateDialogState();
}

class _EditDelegateDialogState extends State<EditDelegateDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _profitController = TextEditingController();
  final TextEditingController _phonenumberController = TextEditingController();
  String? _nameError;
  String? _profitsRatioError;
  String? _addressListError;
  List<Address> _addressList = [];

  @override
  void initState() {
    super.initState();
    _addressList = widget.data.address;
    _nameController.text = widget.data.name;
    _phonenumberController.text = widget.data.phoneNumber ?? '';
    _profitController.text = widget.data.profitRatio.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          width: 400,
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [Text("تعديل المندوب", style: TextStyle(fontSize: 18))],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: "الاسم", errorText: _nameError),
                controller: _nameController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: "رقم الموبايل"),
                controller: _phonenumberController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: "نسبة الربح", errorText: _profitsRatioError),
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
                controller: _profitController,
              ),
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("المناطق :", style: TextStyle(fontSize: 16)),
                  IconButton(
                    color: Colors.white,
                    tooltip: 'اضافة منطقة',
                    style: ButtonStyle(
                      backgroundColor: WidgetStateMapper({WidgetState.any: Colors.blue}),
                    ),
                    onPressed: _showAddAddressDialog,
                    icon: Icon(Icons.add),
                  ),
                ],
              ),
              SizedBox(height: 20),
              _addressList.isEmpty
                  ? Center(
                    child: Text(
                      _addressListError ?? "قم باضافة مناطق للمندوب",
                      style: TextStyle(color: _addressListError == null ? null : Colors.red),
                    ),
                  )
                  : Wrap(
                    direction: Axis.horizontal,
                    children: List.generate(_addressList.length, (index) {
                      return _addressContainer(index);
                    }),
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
                    onTap: _addNewDelegate,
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

  void _addNewDelegate() async {
    if (_nameController.text.isEmpty) {
      _nameError = "لا يمكن ان يكون فراغ";
    }
    if (_profitController.text.isEmpty) {
      _profitsRatioError = "لا يمكن ان يكون فراغ";
    }

    if (_addressList.isEmpty) {
      _addressListError = "يجب اضافة منطقة واحدة على الاقل";
      setState(() {});
      return;
    }

    if (_nameController.text.isNotEmpty && _profitController.text.isNotEmpty) {
      await BlocProvider.of<DelegatesCubit>(context).editDelegate(
        Delegate(
          id: widget.data.id,
          name: _nameController.text,
          phoneNumber: _phonenumberController.text,
          profitRatio: double.parse(_profitController.text),
          totalIvoiceNumber: 0,
          address: _addressList,
        ),
      );
      Navigator.pop(context);
    }
  }

  void _showAddAddressDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AddAddressToListDialog(
          onTap: (addressData) {
            List<Address> temp =
                _addressList.where((element) => element.id == addressData.id).toList();
            if (temp.isEmpty) {
              _addressList.add(addressData);
              _addressListError = null;
              setState(() {});
            }
            Navigator.pop(context);
          },
        );
      },
    );
  }

  Widget _addressContainer(int index) {
    return Stack(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          margin: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.blue.withAlpha(30),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(_addressList[index].addressName),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: FittedBox(
                fit: BoxFit.fill,
                child: IconButton(
                  onPressed: () {
                    _addressList.removeAt(index);
                    setState(() {});
                  },
                  icon: Icon(Icons.remove),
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
      ],
    );
  }
}
