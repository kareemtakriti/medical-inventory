import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class EditItemDialog extends StatefulWidget {
  const EditItemDialog({super.key, required this.data});
  final Item data;
  @override
  State<EditItemDialog> createState() => _EditItemDialogState();
}

class _EditItemDialogState extends State<EditItemDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _scientificSynthesisController = TextEditingController();
  final TextEditingController _netPriceController = TextEditingController();
  final TextEditingController _publicPriceController = TextEditingController();
  String? _nameError;
  String? _netPriceError;
  String? _publicPriceError;

@override
  void initState() {
    super.initState();

    _nameController.text = widget.data.name;
    _scientificSynthesisController.text = widget.data.scientificSynthesis ?? '';
    _netPriceController.text = widget.data.netPrice.toString();
    _publicPriceController.text = widget.data.publicPrice.toString();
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
                children: [Text("تعديل الصنف", style: TextStyle(fontSize: 18))],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'اسم الصنف', errorText: _nameError),
                controller: _nameController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'التركيب العلمي'),
                controller: _scientificSynthesisController,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'سعر النت', errorText: _netPriceError),
                controller: _netPriceController,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(labelText: 'سعر العموم', errorText: _publicPriceError),
                controller: _publicPriceController,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
    if (_nameController.text.isEmpty) {
      _nameError = "لا يمكن ان يكون فارغ";
      setState(() {});
      return;
    }
    if (_netPriceController.text.isEmpty) {
      _netPriceError = "لا يمكن ان يكون فارغ";
      setState(() {});
      return;
    }

    if (_publicPriceController.text.isEmpty) {
      _publicPriceError = "لا يمكن ان يكون فارغ";
      setState(() {});
      return;
    }

    await BlocProvider.of<ItemsCubit>(context).editItem(
      Item(
        name: _nameController.text,
        netPrice: double.parse(_netPriceController.text),
        publicPrice: double.parse(_publicPriceController.text),
        scientificSynthesis: _scientificSynthesisController.text,
        quantity: widget.data.quantity,
        id: widget.data.id,
      ),
    );
    Navigator.pop(context);
  }
}