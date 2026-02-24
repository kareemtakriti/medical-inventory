import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/address/address_best_customers_chart.dart';
import 'package:medical_inventory/widgets/address/address_best_items_bar_chart.dart';
import 'package:medical_inventory/widgets/address/address_profits_line_chart.dart';
import 'package:medical_inventory/widgets/address/address_selection.dart';
import 'package:medical_inventory/widgets/address/address_statistics.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AddressSelection(),
        Expanded(
          child: Container(
            alignment: Alignment.center,
            child: BlocBuilder<AddressCubit, AddressState>(
              buildWhen: (previous, current) {
                return current is ChangeSlectedState || current is NewAddressState;
              },
              builder: (context, state) {
                if (BlocProvider.of<AddressCubit>(context).selectedAddress != null) {
                  Address selectedAddressData =
                      BlocProvider.of<AddressCubit>(context).selectedAddress!;
                  return Padding(
                    padding: const EdgeInsets.all(30),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                "إحصائيات لمطقة ${selectedAddressData.addressName}",
                                style: TextStyle(fontSize: 22),
                              ),
                            ],
                          ),
                          SizedBox(height: 30),
                          AddressStatistics(data: selectedAddressData),
                          SizedBox(
                            height: 20, 
                          ), 
                          AddressProfitsLineChart(addressId: selectedAddressData.id!), 
                          SizedBox(height: 40,),
                          AddressBestItemsBarChart(addressId: selectedAddressData.id!), 
                          SizedBox(height: 40,),
                          AddressBestCustomersChart(addressId: selectedAddressData.id!),
                        ],
                      ),
                    ),
                  );
                } else {
                  return Center(child: Text("إختر منطقة لإظهار الاحصائيات"));
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
