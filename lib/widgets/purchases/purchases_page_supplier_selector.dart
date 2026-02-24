import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/database/suppliers_controller.dart';
import 'package:medical_inventory/models/supplier.dart';

class PurchasesPageSupplierSelector extends StatefulWidget {
  const PurchasesPageSupplierSelector({super.key});

  @override
  State<PurchasesPageSupplierSelector> createState() => _PurchasesPageSupplierSelectorState();
}

class _PurchasesPageSupplierSelectorState extends State<PurchasesPageSupplierSelector> {
  final SuppliersController _suppliersController = SuppliersController();
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _suppliersController.getAll(
        limit: 4999
      ),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return BlocBuilder<PurchasesCubit, PurchasesState>(
            buildWhen: (previous, current) {
              return current is ChangeSupplierState;
            },
            builder: (context, state) {
              Color contentColor =
                  BlocProvider.of<PurchasesCubit>(context).supplier == null
                      ? Color.fromARGB(255, 244, 244, 244)
                      : const Color.fromARGB(44, 68, 137, 255);
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: contentColor,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(Icons.local_shipping_outlined, size: 18),
                    DropdownMenu<Supplier?>(
                      onSelected: (value) {
                        BlocProvider.of<PurchasesCubit>(context).changeSupplier(value);
                      },
                      textStyle: TextStyle(fontSize: 12, color: Colors.black),
                      inputDecorationTheme: InputDecorationTheme(
                        enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                      ),
                      initialSelection: BlocProvider.of<PurchasesCubit>(context).supplier,
                      enableFilter: true,
                      dropdownMenuEntries: [
                        DropdownMenuEntry(value: null, label: 'جميع الموردين'),
                        ...List.generate(snapshot.data!.length, (index) {
                          return DropdownMenuEntry(
                            value: snapshot.data![index],
                            label: snapshot.data![index].name,
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        } else {
          return CircularProgressIndicator();
        }
      },
    );
  }
}
