import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/pharmacies_cubit.dart';
import 'package:medical_inventory/widgets/pharmacies/pharmacies_page_address_selector.dart';

class PharmaciesPageFilter extends StatelessWidget {
  const PharmaciesPageFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            onChanged: (value) {
              BlocProvider.of<PharmaciesCubit>(context).changeSearchQuery(value);
            },
            cursorHeight: 12,
            style: TextStyle(fontSize: 14),
            decoration: InputDecoration(
              fillColor: const Color.fromARGB(255, 244, 244, 244),
              hintText: 'البحث عن صيدليات',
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
        Expanded(child: PharmaciesPageAddressSelector()),
      ],
    );
  }
}
