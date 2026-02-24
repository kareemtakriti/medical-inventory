import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/pharmacies_cubit.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/delegates/dialogs/add_address_to_list_dialog.dart';

class PharmaciesPageAddressSelector extends StatefulWidget {
  const PharmaciesPageAddressSelector({super.key});

  @override
  State<PharmaciesPageAddressSelector> createState() => _PharmaciesPageAddressSelectorState();
}

class _PharmaciesPageAddressSelectorState extends State<PharmaciesPageAddressSelector> {
  @override
  Widget build(BuildContext context) {
    List<Address> selectedAddress = BlocProvider.of<PharmaciesCubit>(context).selectedAddressids;
    return BlocBuilder<PharmaciesCubit, PharmaciesState>(
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(selectedAddress.length, (index) {
                    return _addressContainer(selectedAddress[index]);
                  }),
                ),
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AddAddressToListDialog(
                      onTap: (addressData) {
                        BlocProvider.of<PharmaciesCubit>(context).addAddressId(addressData);
                        Navigator.pop(context);
                      },
                    );
                  },
                );
              },
              child: Text("إضافة منطقة"),
            ),
          ],
        );
      },
    );
  }

  Widget _addressContainer(Address data) {
    return Stack(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          margin: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.blue.withAlpha(30),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(data.addressName),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 20,
              width: 20,
              child: FittedBox(
                fit: BoxFit.fill,
                child: IconButton(
                  onPressed: () {
                    BlocProvider.of<PharmaciesCubit>(context).removeAddressId(data);
                    setState(() {});
                  },
                  icon: Icon(Icons.remove),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateMapper({
                      WidgetState.hovered: Colors.transparent,
                      WidgetState.any: Colors.redAccent,
                    }),
                    iconColor: WidgetStateMapper({
                      WidgetState.hovered: Colors.redAccent,
                      WidgetState.any: Colors.white,
                    }),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}