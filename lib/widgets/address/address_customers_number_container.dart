import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';
import 'package:medical_inventory/database/address_controller.dart';

class AddressCustomersNumberContainer extends StatelessWidget {
  const AddressCustomersNumberContainer({super.key, required this.addressId});
  final int addressId;
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<int, double>>(
      initialData: {0: 0},
      future: AddressController().getAdressCustomersNumber(addressId),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_pharmacy_outlined, size: 35),
                  Icon(Icons.medical_information, size: 35),
                ],
              ),
              SizedBox(height: 20),
              Directionality(
                textDirection: TextDirection.ltr,
                child: AnimatedDigitWidget(
                  value: snapshot.data!.keys.first,
                  textStyle: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: AnimatedDigitWidget(
                      fractionDigits: 2,
                      value: snapshot.data!.values.first,
                      textStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                      enableSeparator: true,
                    ),
                  ),
                  Text("%", style: TextStyle(fontSize: 16, color: Colors.indigo)),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "عدد العملاء في المنطقة",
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
