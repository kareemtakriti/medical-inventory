import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/widgets/address/address_list.dart';

import 'package:medical_inventory/widgets/address/new_address_buttom.dart';

class AddressSelection extends StatefulWidget {
  const AddressSelection({super.key});

  @override
  State<AddressSelection> createState() => _AddressSelectionState();
}

class _AddressSelectionState extends State<AddressSelection> {
    final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 230,
      height: double.infinity,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 243, 242, 242), 
        boxShadow: [
          BoxShadow(offset: Offset(-10, 10), 
          blurRadius: 10, 
          color: const Color.fromARGB(255, 218, 218, 218)
          )
        ]
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            NewAddressButtom(),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5),
              child: TextField(
                style: TextStyle(fontSize: 12),
                cursorColor: Colors.blueAccent,
                controller: _controller,
                decoration: InputDecoration(hintText: 'البحث عن مناطق'),
                onChanged: (value) {
                  BlocProvider.of<AddressCubit>(context).serach(value);
                },
              ),
            ),
            AddressList()
          ],
        ),
      ),
    );
  }
}
