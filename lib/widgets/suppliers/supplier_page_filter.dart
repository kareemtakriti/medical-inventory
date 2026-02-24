import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';

class SupplierPageFilter extends StatelessWidget {
  const SupplierPageFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            onChanged: (value) {
              BlocProvider.of<SuppliersCubit>(context).changeSearchQuery(value);
            },
            cursorHeight: 12,
            style: TextStyle(fontSize: 14),
            decoration: InputDecoration(
              fillColor: const Color.fromARGB(255, 244, 244, 244),
              hintText: 'البحث عن موردين',
              hintStyle: TextStyle(fontSize: 12, color: const Color.fromARGB(255, 93, 93, 93)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide(color: Colors.blueAccent, width: 0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}