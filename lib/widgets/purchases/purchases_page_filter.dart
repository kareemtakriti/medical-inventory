import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_popup/flutter_popup.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/widgets/purchases/purchases_page_date_selector.dart';
import 'package:medical_inventory/widgets/purchases/purchases_page_pay_state_selector.dart';
import 'package:medical_inventory/widgets/purchases/purchases_page_supplier_selector.dart';

class PurchasesPageFilter extends StatefulWidget {
  const PurchasesPageFilter({super.key});

  @override
  State<PurchasesPageFilter> createState() => _PurchasesPageFilterState();
}

class _PurchasesPageFilterState extends State<PurchasesPageFilter> {
  final _popupKey = GlobalKey<CustomPopupState>();
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        PurchasesPageSupplierSelector(),
        Row(
          children: [
            CustomPopup(
              key: _popupKey,
              content: PurchasesPageDateSelector(),
              child: BlocBuilder<PurchasesCubit, PurchasesState>(
                builder: (context, state) {
                  Color contanerColor = const Color.fromARGB(255, 201, 200, 200);
                  if(BlocProvider.of<PurchasesCubit>(context).before != null || BlocProvider.of<PurchasesCubit>(context).after != null){
                    contanerColor = const Color.fromARGB(255, 153, 180, 226);
                  }
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: contanerColor, blurRadius: 10),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.date_range_rounded),
                        SizedBox(width: 10),
                        Text("التاريخ"),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(width: 20),
            PurchasesPagePayStateSelector(),
          ],
        ),
      ],
    );
  }
}
