import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/doctors_cubit.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/doctors/buttoms/doctors_table_navigation_buttom.dart';

class DoctorsTableNavigationBar extends StatefulWidget {
  const DoctorsTableNavigationBar({super.key});

  @override
  State<DoctorsTableNavigationBar> createState() => _DoctorsTableNavigationBarState();
}

class _DoctorsTableNavigationBarState extends State<DoctorsTableNavigationBar> {
  final CustomersController _customerController = CustomersController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<DoctorsCubit, DoctorsState>(
        builder: (context, state) {
          List<Address> selectedAddressids =
              BlocProvider.of<DoctorsCubit>(context).selectedAddressids;
          String searchQuery = BlocProvider.of<DoctorsCubit>(context).searchQuery;
          int offset = BlocProvider.of<DoctorsCubit>(context).offset;
          String? rate = BlocProvider.of<DoctorsCubit>(context).rateFilter;
          return FutureBuilder(
            future: _customerController.getFilterCount(
              addressId: selectedAddressids.isEmpty ? null : selectedAddressids,
              q: searchQuery,
              rule: 2,
              rate: rate,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DoctorsTableNavigationButtom(index: 0, maxPage: pages, selectedIndex: offset),
                    DoctorsTableNavigationButtom(
                      icon: Icons.arrow_back_ios_new,
                      isIndex: false,
                      maxPage: pages,
                      isForward: false,
                      selectedIndex: offset,
                    ),
                    ..._pageNavigatorGenerate(offset, pages, pages),
                    DoctorsTableNavigationButtom(
                      icon: Icons.arrow_forward_ios,
                      isIndex: false,
                      maxPage: pages,
                      isForward: true,
                      selectedIndex: offset,
                    ),
                    DoctorsTableNavigationButtom(
                      index: pages - 1,
                      maxPage: pages,
                      selectedIndex: offset,
                    ),
                  ],
                );
              } else {
                return SizedBox();
              }
            },
          );
        },
      ),
    );
  }

  List<Widget> _pageNavigatorGenerate(int selectedIndex, int listlength, int maxPage) {
    List<Widget> result = [];
    int counter = 0;
    int pointer = selectedIndex - 2;
    while (counter < 5 && pointer < listlength) {
      if (pointer >= 0) {
        result.add(
          DoctorsTableNavigationButtom(
            index: pointer,
            selectedIndex: selectedIndex,
            maxPage: maxPage,
          ),
        );
        counter++;
      }
      pointer++;
    }
    return result;
  }
}
