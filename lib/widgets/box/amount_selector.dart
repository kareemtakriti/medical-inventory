import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';

class AmountSelector extends StatefulWidget {
  const AmountSelector({super.key});

  @override
  State<AmountSelector> createState() => _AmountSelectorState();
}

class _AmountSelectorState extends State<AmountSelector> {
  final TextEditingController _moreThanController = TextEditingController();
  final TextEditingController _lessThanController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    _moreThanController.text =
        BlocProvider.of<BoxCubit>(context).moreThan == null
            ? ""
            : BlocProvider.of<BoxCubit>(context).moreThan.toString();
    _lessThanController.text =
        BlocProvider.of<BoxCubit>(context).lessThan == null
            ? ""
            : BlocProvider.of<BoxCubit>(context).lessThan.toString();
    return Container(
      padding: EdgeInsets.all(10),
      width: 300,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _moreThanController,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
            decoration: InputDecoration(labelText: "اكبر او يساوي"),
            onChanged: (value) {
              if (value.isEmpty) {
                BlocProvider.of<BoxCubit>(context).changeMoreThan(null);
              } else {
                BlocProvider.of<BoxCubit>(context).changeMoreThan(double.parse(value));
              }
            },
          ),
          SizedBox(height: 20),
          TextField(
            controller: _lessThanController,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}'))],
            decoration: InputDecoration(labelText: "أصغر او يساوي"),
            onChanged: (value) {
              if (value.isEmpty) {
                BlocProvider.of<BoxCubit>(context).changeLessThan(null);
              } else {
                BlocProvider.of<BoxCubit>(context).changeLessThan(double.parse(value));
              }
            },
          ),
          SizedBox(height: 20,), 
          ElevatedButton(onPressed: () {
            _moreThanController.text = ""; 
            _lessThanController.text = ""; 
            BlocProvider.of<BoxCubit>(context).resSetAmuontRange();
          }, child: Icon(Icons.settings_backup_restore_rounded))
        ],
      ),
    );
  }
}
