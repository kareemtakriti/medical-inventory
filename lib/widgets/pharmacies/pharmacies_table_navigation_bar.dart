import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/pharmacies_cubit.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/pharmacies/buttoms/table_navigation_buttom.dart';

class PharmaciesTableNavigationBar extends StatefulWidget {
  const PharmaciesTableNavigationBar({super.key});

  @override
  State<PharmaciesTableNavigationBar> createState() => _PharmaciesTableNavigationBarState();
}

class _PharmaciesTableNavigationBarState extends State<PharmaciesTableNavigationBar> {
  final CustomersController _customerController = CustomersController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<PharmaciesCubit, PharmaciesState>(
        builder: (context, state) {
          List<Address> selectedAddressids = BlocProvider.of<PharmaciesCubit>(context).selectedAddressids;
          String searchQuery = BlocProvider.of<PharmaciesCubit>(context).searchQuery;
          int offset = BlocProvider.of<PharmaciesCubit>(context).offset;
          return FutureBuilder(
            future: _customerController.getFilterCount(
              addressId: selectedAddressids.isEmpty ? null : selectedAddressids,
              q: searchQuery,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TableNavigationButtom(index: 0 , maxPage: pages,selectedIndex: offset,),
                    TableNavigationButtom(icon: Icons.arrow_back_ios_new, isIndex: false , maxPage: pages,isForward: false,selectedIndex: offset,),
                    ..._pageNavigatorGenerate(offset, pages , pages),
                    TableNavigationButtom(icon: Icons.arrow_forward_ios, isIndex: false, maxPage: pages,isForward: true,selectedIndex: offset,),
                    TableNavigationButtom(index: pages - 1 , maxPage: pages,selectedIndex: offset,) ,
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

  List<Widget> _pageNavigatorGenerate(int selectedIndex, int listlength , int maxPage) {
    List<Widget> result = [];
    int counter = 0;
    int pointer = selectedIndex - 2;
    while (counter < 5 && pointer < listlength) {
      if (pointer >= 0) {
        result.add(TableNavigationButtom(index: pointer , selectedIndex: selectedIndex, maxPage: maxPage,));
        counter++;
      }
      pointer++;
    }
    return result;
  }
}
