import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/widgets/address/buttoms/address_buttom.dart';

class AddressList extends StatefulWidget {
  const AddressList({super.key, this.q});
  final String? q;
  
  @override
  State<AddressList> createState() => _AddressListState();
}

class _AddressListState extends State<AddressList> {
  final AddressController _addressController = AddressController();
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddressCubit, AddressState>(
      buildWhen: (previous, current) {
        return current is NewAddressState || current is SearchState;
      },
      builder: (context, state) {
        if (BlocProvider.of<AddressCubit>(context).searchQuery.isNotEmpty) {
          String q = BlocProvider.of<AddressCubit>(context).searchQuery;
          return FutureBuilder(
            future: _addressController.search(q),
            builder: (context, address) {
              if (address.hasData) {
                return Column(
                  children: List.generate(address.data!.length, (addressIndex) {
                    return AddressButtom(data: address.data![addressIndex]);
                  }),
                );
              } else {
                return Center(child: CircularProgressIndicator());
              }
            },
          );
        } else {
          return FutureBuilder(
            future: _addressController.getGovernorate(),
            builder: (context, governorate) {
              if (governorate.hasData) {
                return Column(
                  children: List.generate(governorate.data!.length, (governorateIndex) {
                    return Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5),
                          child: Row(
                            children: [
                              Text(governorate.data![governorateIndex],style: TextStyle(fontWeight: FontWeight.bold),),
                            ],
                          ),
                        ),
                        FutureBuilder(
                          future: _addressController.getgetGovernorateAddress(
                            governorate.data![governorateIndex],
                          ),
                          builder: (context, address) {
                            if (address.hasData) {
                              return Column(
                                children: List.generate(address.data!.length, (addressIndex) {
                                  return AddressButtom(data: address.data![addressIndex]);
                                }),
                              );
                            } else {
                              return Center(child: CircularProgressIndicator());
                            }
                          },
                        ),
                      ],
                    );
                  }),
                );
              } else {
                return Center(child: CircularProgressIndicator());
              }
            },
          );
        }
      },
    );
  }
}
