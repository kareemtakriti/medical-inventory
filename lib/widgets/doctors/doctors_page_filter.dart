import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/doctors_cubit.dart';
import 'package:medical_inventory/widgets/doctors/doctors_page_address_selector.dart';
import 'package:medical_inventory/widgets/doctors/doctors_page_rate_selector.dart';

class DoctorsPageFilter extends StatelessWidget {
  const DoctorsPageFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            onChanged: (value) {
              BlocProvider.of<DoctorsCubit>(context).changeSearchQuery(value);
            },
            cursorHeight: 12,
            style: TextStyle(fontSize: 14),
            decoration: InputDecoration(
              fillColor: const Color.fromARGB(255, 244, 244, 244),
              hintText: 'البحث عن أطباء',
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
        Expanded(
          child: Row(
            children: [
              Expanded(child: DoctorsPageAddressSelector()),
              SizedBox(width: 20,),
              DoctorsPageRateSelector(),
            ],
          ),
        ),
      ],
    );
  }
}