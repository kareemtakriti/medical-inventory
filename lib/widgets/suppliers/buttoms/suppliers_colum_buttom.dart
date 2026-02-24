import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/suppliers_cubit.dart';

class SuppliersColumButtom extends StatefulWidget {
  const SuppliersColumButtom({super.key, required this.lable, required this.value});
  final String lable;
  final String value;
  @override
  State<SuppliersColumButtom> createState() => _SuppliersColumButtomState();
}

class _SuppliersColumButtomState extends State<SuppliersColumButtom> {
  Color? _buttomColor;
  @override
  void initState() {
    _buttomColor = Colors.transparent;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: () {
          String orderBy = BlocProvider.of<SuppliersCubit>(context).orderBy;
          bool isASc = BlocProvider.of<SuppliersCubit>(context).isASC;
          if (orderBy == widget.value) {
            BlocProvider.of<SuppliersCubit>(context).changeOrderHierarchy(!isASc);
          } else {
            BlocProvider.of<SuppliersCubit>(context).changeOrderHierarchy(true);
            BlocProvider.of<SuppliersCubit>(context).changeOrder(widget.value);
          }
        },
        onHover: (value) {
          if (value) {
            _buttomColor = const Color.fromARGB(91, 212, 211, 211);
          } else {
            _buttomColor = const Color.fromARGB(0, 212, 211, 211);
          }
          setState(() {});
        },
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          padding: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: _buttomColor, borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BlocBuilder<SuppliersCubit, SuppliersState>(
                buildWhen: (previous, current) {
                  return current is ChangeOrderFilterState;
                },
                builder: (context, state) {
                  String orderBy = BlocProvider.of<SuppliersCubit>(context).orderBy;
                  bool isASc = BlocProvider.of<SuppliersCubit>(context).isASC;
                  if (orderBy == widget.value) {
                    if (isASc) {
                      return Icon(Icons.arrow_drop_up_rounded, size: 18);
                    } else {
                      return Icon(Icons.arrow_drop_down_rounded, size: 18);
                    }
                  } else {
                    return SizedBox();
                  }
                },
              ),
              Expanded(
                child: Center(
                  child: Text(
                    widget.lable,
                    style: TextStyle(fontSize: 12),
                    overflow: TextOverflow.fade,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
