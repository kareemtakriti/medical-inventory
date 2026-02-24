import 'package:animated_digit/animated_digit.dart';
import 'package:flutter/material.dart';

import 'package:medical_inventory/database/address_controller.dart';

class AddressProfitsContainer extends StatelessWidget {
  const AddressProfitsContainer({super.key, required this.addressId});
  final int addressId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<double, double>>(
      initialData: {0: 0},
      future: AddressController().getAddressProfits(addressId),
      builder: (context, snapshot) {
        return Container(
          margin: EdgeInsets.symmetric(vertical: 20, horizontal: 10),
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
              Icon(Icons.show_chart_rounded, size: 35 , textDirection: TextDirection.ltr,),
              SizedBox(height: 20),
              Directionality(
                textDirection: TextDirection.ltr,
                child: AnimatedDigitWidget(
                  duration: Duration(seconds: 1),
                  enableSeparator: true,
                  value: snapshot.data!.keys.first,
                  textStyle: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: AnimatedDigitWidget(
                      duration: Duration(seconds: 1),
                      enableSeparator: true,
                      fractionDigits: 2,
                      value: snapshot.data!.values.first,
                      textStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  Text(
                    "%",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                "مجموع الارباح",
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
