import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';
import 'package:medical_inventory/database/suppliers_controller.dart';
import 'package:medical_inventory/widgets/suppliers/supplier_page_filter.dart';
import 'package:medical_inventory/widgets/suppliers/supplier_table_header.dart';
import 'package:medical_inventory/widgets/suppliers/suppliers_page_header.dart';
import 'package:medical_inventory/widgets/suppliers/suppliers_table_item.dart';
import 'package:medical_inventory/widgets/suppliers/suppliers_table_navigation_bar.dart';

class SuppliersPage extends StatefulWidget {
  const SuppliersPage({super.key});

  @override
  State<SuppliersPage> createState() => _SuppliersPageState();
}

class _SuppliersPageState extends State<SuppliersPage> {
  final SuppliersController _suppliersController = SuppliersController(); 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SuppliersPageHeader(),
          SizedBox(height: 30),
          Expanded(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  SupplierPageFilter(),
                  SupplierTableHeader(),
                  BlocBuilder<SuppliersCubit, SuppliersState>(
                    builder: (context, state) {

                      String? searchQuery = BlocProvider.of<SuppliersCubit>(context).searchQuery;
                      String orderBy = BlocProvider.of<SuppliersCubit>(context).orderBy;
                      int offset = BlocProvider.of<SuppliersCubit>(context).offset;
                      bool isASC = BlocProvider.of<SuppliersCubit>(context).isASC;
                      return Expanded(
                        child: FutureBuilder(
                          future: _suppliersController.getAll(
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                            q: searchQuery,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              if (snapshot.data!.isNotEmpty) {
                                return SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return SuppliersTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(
                                  child: Text('لا يوجد موردين لعرضهم'),
                                );
                              }
                            } else {
                              return Center(child: CircularProgressIndicator());
                            }
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            child: SuppliersTableNavigationBar(),
          ),
        ],
      ),
    );
  }
}
