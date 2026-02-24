import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/widgets/delegates/delegates_page_address_selector.dart';

class DelegatesPageFilter extends StatelessWidget {
  const DelegatesPageFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            onChanged: (value) {
              BlocProvider.of<DelegatesCubit>(context).changeSearchQuery(value);
            },
            cursorHeight: 12,
            style: TextStyle(fontSize: 14),
            decoration: InputDecoration(
              fillColor: const Color.fromARGB(255, 244, 244, 244),
              hintText: 'البحث عن مندوبين',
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
        SizedBox(width: 10,),
        Expanded(child: DelegatesPageAddressSelector()),
      ],
    );
  }
}
