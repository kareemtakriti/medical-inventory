import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/delegates/delegate_page_header.dart';
import 'package:medical_inventory/widgets/delegates/delegate_table_item.dart';
import 'package:medical_inventory/widgets/delegates/delegates_page_filter.dart';
import 'package:medical_inventory/widgets/delegates/delegates_page_navigation_bar.dart';
import 'package:medical_inventory/widgets/delegates/delegates_table_header.dart';

class DelegatesPage extends StatefulWidget {
  const DelegatesPage({super.key});

  @override
  State<DelegatesPage> createState() => _DelegatesPageState();
}

class _DelegatesPageState extends State<DelegatesPage> {
  final DelegatesController _delegatesController = DelegatesController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          DelegatePageHeader(),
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
                  DelegatesPageFilter(),
                  DelegatesTableHeader(),
                  BlocBuilder<DelegatesCubit, DelegatesState>(
                    builder: (context, state) {
                      List<Address> selectedAddressId =
                          BlocProvider.of<DelegatesCubit>(context).selectedAddressids;
                      String searchQuery = BlocProvider.of<DelegatesCubit>(context).searchQuery;
                      String orderBy = BlocProvider.of<DelegatesCubit>(context).orderBy;
                      int offset = BlocProvider.of<DelegatesCubit>(context).offset;
                      bool isASC = BlocProvider.of<DelegatesCubit>(context).isASC;
                      return Expanded(
                        child: FutureBuilder(
                          future: _delegatesController.getAll(
                            address:  selectedAddressId.isEmpty ? null : selectedAddressId,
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
                                      return DelegateTableItem(
                                        data: snapshot.data![index],
                                        isLast: index == (snapshot.data!.length - 1),
                                      );
                                    }),
                                  ),
                                );
                              } else {
                                return Center(child: Text("لايوجد مندوبين لعضهم"));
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
          DelegatesPageNavigationBar(),
        ],
      ),
    );
  }
}
