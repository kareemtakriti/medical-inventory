import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/new_purchase_cubit.dart';
import 'package:medical_inventory/database/suppliers_controller.dart';
import 'package:medical_inventory/models/supplier.dart';

class SupplierSelector extends StatefulWidget {
  const SupplierSelector({super.key});

  @override
  State<SupplierSelector> createState() => _SupplierSelectorState();
}

class _SupplierSelectorState extends State<SupplierSelector> {
  final SuppliersController _suppliersController = SuppliersController();
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text("المورد", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        SizedBox(width: 25,),
        FutureBuilder(
          initialData: [],
          future: _suppliersController.getAll(limit: 4999),
          builder: (context, snapshot) {
            return BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
              builder: (context, state) {
                Supplier? selectedSupplier = BlocProvider.of<NewPurchaseCubit>(context).supplier;
                return AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10), 
                    boxShadow: [
                      BoxShadow(
                        color: selectedSupplier == null ? const Color.fromARGB(255, 240, 137, 129) : const Color.fromARGB(255, 113, 168, 214), 
                        blurRadius: selectedSupplier == null ? 10 : 5,
                      )
                    ]
                  ),
                  child: DropdownMenu<Supplier?>(
                    onSelected: (value) {
                      BlocProvider.of<NewPurchaseCubit>(context).setSupplier(value);
                    },
                    textStyle: TextStyle(fontSize: 12, color: Colors.black),
                    inputDecorationTheme: InputDecorationTheme(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide.none,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                    ),
                    initialSelection: snapshot.hasData ? selectedSupplier : null,
                    enableFilter: true,
                    dropdownMenuEntries: [
                      DropdownMenuEntry(value: null, label: 'أختر المورد'),
                      ...List.generate(snapshot.data!.length, (index) {
                        return DropdownMenuEntry(
                          value: snapshot.data![index],
                          label: snapshot.data![index].name,
                        );
                      }),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
