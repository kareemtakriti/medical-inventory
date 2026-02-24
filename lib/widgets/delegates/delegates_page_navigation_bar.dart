import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/delegates/delegates_page_navigation_buttom.dart';

class DelegatesPageNavigationBar extends StatefulWidget {
  const DelegatesPageNavigationBar({super.key});

  @override
  State<DelegatesPageNavigationBar> createState() => _DelegatesPageNavigationBarState();
}

class _DelegatesPageNavigationBarState extends State<DelegatesPageNavigationBar> {
  final DelegatesController _delegatesController = DelegatesController();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<DelegatesCubit, DelegatesState>(
        builder: (context, state) {
          List<Address> selectedAddressIds = BlocProvider.of<DelegatesCubit>(context).selectedAddressids;
          String searchQuery = BlocProvider.of<DelegatesCubit>(context).searchQuery;
          int offset = BlocProvider.of<DelegatesCubit>(context).offset;
          return FutureBuilder(
            future: _delegatesController.getAllCount(
              address: selectedAddressIds.isEmpty ? null : selectedAddressIds,
              q: searchQuery,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
              
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DelegatesPageNavigationButtom(index: 0 , maxPage: pages,selectedIndex: offset,),
                    DelegatesPageNavigationButtom(icon: Icons.arrow_back_ios_new, isIndex: false , maxPage: pages,isForward: false,selectedIndex: offset,),
                    ..._pageNavigatorGenerate(offset, pages , pages),
                    DelegatesPageNavigationButtom(icon: Icons.arrow_forward_ios, isIndex: false, maxPage: pages,isForward: true,selectedIndex: offset,),
                    DelegatesPageNavigationButtom(index: pages - 1 , maxPage: pages,selectedIndex: offset,) ,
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
        result.add(DelegatesPageNavigationButtom(index: pointer , selectedIndex: selectedIndex, maxPage: maxPage,));
        counter++;
      }
      pointer++;
    }
    return result;
  }
}