import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class AddMoneyToCapital extends StatefulWidget {
  const AddMoneyToCapital({super.key});

  @override
  State<AddMoneyToCapital> createState() => _AddMoneyToCapitalState();
}

class _AddMoneyToCapitalState extends State<AddMoneyToCapital> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _error;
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
                children: [Text("إضافة مبلغ الى رأس المال", style: TextStyle(fontSize: 18))],
              ),
              SizedBox(height: 30),
              TextField(
                controller: _amountController,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
                decoration: InputDecoration(labelText: 'المبلغ', errorText: _error),
                onChanged: (value) {
                  if (value.isEmpty) {
                    _amountController.text = "0";
                  }
                },
              ),
              SizedBox(height: 30),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(labelText: 'ملاحظة'),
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
                    onTap: _addMoneyToCapital,
                    title: "إضافة",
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

  void _addMoneyToCapital() async {
    if (_amountController.text.isNotEmpty && double.parse(_amountController.text) > 0) {
      await BlocProvider.of<BoxCubit>(
        context,
      ).addMoneyToCapital(amount: double.parse(_amountController.text), note: _noteController.text);
      Navigator.pop(context);
    } else {
      _error = "لا يمكن ان يكون فارغ";
      setState(() {});
    }
  }
}
