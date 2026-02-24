import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';

class SuppliersTableNavigationButtom extends StatelessWidget {
  const SuppliersTableNavigationButtom({
    super.key,
    this.icon,
    this.index,
    this.isIndex = true,
    required this.selectedIndex,
    required this.maxPage,
    this.isForward,
  });
  final IconData? icon;
  final int? index;
  final bool isIndex;
  final int selectedIndex;
  final int maxPage;
  final bool? isForward;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () {
          if (isIndex) {
            BlocProvider.of<SuppliersCubit>(context).changeOffset((index!));
          } else {
            if (isForward!) {
              if (selectedIndex < maxPage - 1) {
                BlocProvider.of<SuppliersCubit>(context).changeOffset((selectedIndex + 1));
              }
            } else {
              if (selectedIndex > 0) {
                BlocProvider.of<SuppliersCubit>(context).changeOffset((selectedIndex - 1));
              }
            }
          }
        },
        child: Container(
          height: 40,
          width: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color.fromARGB(40, 68, 137, 255),
            borderRadius: BorderRadius.circular(6),
            border: selectedIndex == index ? Border.all(width: 0.5) : null,
          ),
          child: isIndex ? Text((index! + 1).toString()) : Icon(icon, size: 18),
        ),
      ),
    );
  }
}
