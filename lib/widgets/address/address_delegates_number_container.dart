import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/address_controller.dart';

class AddressDelegatesNumberContainer extends StatelessWidget {
  const AddressDelegatesNumberContainer({super.key, required this.addressId});
  final int addressId;
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      initialData: 0,
      future: AddressController().getAdressDelegatesNumber(addressId),
      builder: (context, snapshot) {
        return Container(
          margin: EdgeInsets.symmetric(vertical: 20 , horizontal: 10),
          width: 250,
          height: 250,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [BoxShadow(color: const Color.fromARGB(255, 208, 203, 203), blurRadius: 10)],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.groups, size: 35),
              SizedBox(height: 20),
              Directionality(
                textDirection: TextDirection.ltr,
                child: AnimatedDigitWidget(
                  value: snapshot.data,
                  textStyle: TextStyle(color: Colors.indigo,fontWeight: FontWeight.bold, fontSize: 25),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "عدد المندوبين في المنطقة",
                style: TextStyle(
                  color: const Color.fromARGB(255, 142, 141, 141),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
