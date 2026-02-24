import 'package:flutter/material.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/address/address_customers_number_container.dart';
import 'package:medical_inventory/widgets/address/address_delegates_number_container.dart';
import 'package:medical_inventory/widgets/address/address_grand_profits_container.dart';
import 'package:medical_inventory/widgets/address/address_profits_container.dart';

class AddressStatistics extends StatelessWidget {
  const AddressStatistics({super.key, required this.data});
  final Address data;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          AddressDelegatesNumberContainer(addressId: data.id!),
          AddressCustomersNumberContainer(addressId: data.id!),
          AddressProfitsContainer(addressId: data.id!),
          AddressGrandProfitsContainer(addressId: data.id!,)
        ],
      ),
    );
  }
}
