import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/doctors_cubit.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/doctors/doctor_page_header.dart';
import 'package:medical_inventory/widgets/doctors/doctors_page_filter.dart';
import 'package:medical_inventory/widgets/doctors/doctors_table_header.dart';
import 'package:medical_inventory/widgets/doctors/doctors_table_item.dart';
import 'package:medical_inventory/widgets/doctors/doctors_table_navigation_bar.dart';

class DoctorsPage extends StatefulWidget {
  const DoctorsPage({super.key});

  @override
  State<DoctorsPage> createState() => _DoctorsPageState();
}

class _DoctorsPageState extends State<DoctorsPage> {
  final CustomersController _customersController = CustomersController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          DoctorPageHeader(),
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
                  DoctorsPageFilter(),
                  DoctorsTableHeader(),
                  BlocBuilder<DoctorsCubit, DoctorsState>(
                    builder: (context, state) {
                      List<Address> selectedAddressids =
                          BlocProvider.of<DoctorsCubit>(context).selectedAddressids;
                      String searchQuery = BlocProvider.of<DoctorsCubit>(context).searchQuery;
                      String orderBy = BlocProvider.of<DoctorsCubit>(context).orderBy;
                      int offset = BlocProvider.of<DoctorsCubit>(context).offset;
                      bool isASC = BlocProvider.of<DoctorsCubit>(context).isASC;
                      String? rate = BlocProvider.of<DoctorsCubit>(context).rateFilter;
                      return Expanded(
                        child: FutureBuilder(
                          future: _customersController.getAllWithFilter(
                            addressId: selectedAddressids.isEmpty ? null : selectedAddressids,
                            isASC: isASC,
                            offset: offset,
                            orderBy: orderBy,
                            q: searchQuery,
                            rule: 2,
                            rate: rate,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              if (snapshot.data!.isNotEmpty) {
                                return SingleChildScrollView(
                                  child: Column(
                                    children: List.generate(snapshot.data!.length, (index) {
                                      return DoctorsTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(child: Text('لا يوجد عيادات لعرضها'));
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
          SizedBox(height: 50, width: double.infinity,
          child: DoctorsTableNavigationBar(),
          ),
        ],
      ),
    );
  }
}
