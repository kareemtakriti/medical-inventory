import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';
import 'package:medical_inventory/database/delegates_controller.dart';

class InvoicesPageDelegateSelecter extends StatefulWidget {
  const InvoicesPageDelegateSelecter({super.key});

  @override
  State<InvoicesPageDelegateSelecter> createState() => _InvoicesPageDelegateSelecterState();
}

class _InvoicesPageDelegateSelecterState extends State<InvoicesPageDelegateSelecter> {
  final DelegatesController _delegatesController = DelegatesController();
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _delegatesController.getAll(limit: 4999),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return BlocBuilder<InvoicesCubit, InvoicesState>(
            buildWhen: (previous, current) {
              return current is ChangeDateState;
            },
            builder: (context, state) {
              Color contentColor =
                  BlocProvider.of<InvoicesCubit>(context).delegate == null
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
                    Icon(Icons.group, size: 18),
                    DropdownMenu<int?>(
                      onSelected: (value) {
                        BlocProvider.of<InvoicesCubit>(context).changeDelegate(
                          snapshot.data!.where((element) => element.id == value).toList().isEmpty
                              ? null
                              : snapshot.data!
                                  .where((element) => element.id == value)
                                  .toList()
                                  .first,
                        );
                      },
                      textStyle: TextStyle(fontSize: 12, color: Colors.black),
                      inputDecorationTheme: InputDecorationTheme(
                        enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                      ),
                      initialSelection: BlocProvider.of<InvoicesCubit>(context).delegate?.id,
                      enableFilter: true,
                      dropdownMenuEntries: [
                        DropdownMenuEntry(value: null, label: 'جميع المندوبين'),
                        ...List.generate(snapshot.data!.length, (index) {
                          return DropdownMenuEntry(
                            value: snapshot.data![index].id,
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
