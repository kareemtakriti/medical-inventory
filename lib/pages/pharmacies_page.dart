import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/pharmacies_cubit.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/pharmacies/pharmacies_page_filter.dart';
import 'package:medical_inventory/widgets/pharmacies/pharmacies_table_item.dart';
import 'package:medical_inventory/widgets/pharmacies/pharmacies_table_navigation_bar.dart';
import 'package:medical_inventory/widgets/pharmacies/pharmacies_tbale_header.dart';
import 'package:medical_inventory/widgets/pharmacies/pharmacies_page_header.dart';

class PharmaciesPage extends StatefulWidget {
  const PharmaciesPage({super.key});

  @override
  State<PharmaciesPage> createState() => _PharmaciesPageState();
}

class _PharmaciesPageState extends State<PharmaciesPage> {
  final CustomersController _customersController = CustomersController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          PharmaciesPageHeader(),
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
                  PharmaciesPageFilter(),
                  PharmaciesTbaleHeader(),
                  BlocBuilder<PharmaciesCubit, PharmaciesState>(
                    builder: (context, state) {
                      List<Address> selectedAddressids =
                          BlocProvider.of<PharmaciesCubit>(context).selectedAddressids;
                      String searchQuery = BlocProvider.of<PharmaciesCubit>(context).searchQuery;
                      String orderBy = BlocProvider.of<PharmaciesCubit>(context).orderBy;
                      int offset = BlocProvider.of<PharmaciesCubit>(context).offset;
                      bool isASC = BlocProvider.of<PharmaciesCubit>(context).isASC;
                      return Expanded(
                        child: FutureBuilder(
                          future: _customersController.getAllWithFilter(
                            addressId: selectedAddressids.isEmpty ? null : selectedAddressids,
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                            q: searchQuery,
                            rule: 1,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              if (snapshot.data!.isNotEmpty) {
                                return SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return PharmaciesTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(child: Text('لا يوجد صيدليات لعرضها'));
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
          SizedBox(height: 50, width: double.infinity, child: PharmaciesTableNavigationBar()),
        ],
      ),
    );
  }
}
