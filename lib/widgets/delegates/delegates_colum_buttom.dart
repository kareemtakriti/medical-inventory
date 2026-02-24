import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/delegates_cubit.dart';

class DelegatesColumButtom extends StatefulWidget {
  const DelegatesColumButtom({super.key , required this.lable, required this.value});
  final String lable;
  final String value;
  @override
  State<DelegatesColumButtom> createState() => _DelegatesColumButtomState();
}

class _DelegatesColumButtomState extends State<DelegatesColumButtom> {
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
          String orderBy = BlocProvider.of<DelegatesCubit>(context).orderBy;
          bool isASc = BlocProvider.of<DelegatesCubit>(context).isASC;
          if (orderBy == widget.value) {
            BlocProvider.of<DelegatesCubit>(context).changeOrderHierarchy(value: !isASc);
          } else {
            BlocProvider.of<DelegatesCubit>(context).changeOrderHierarchy(value: true);
            BlocProvider.of<DelegatesCubit>(context).changeOrder(widget.value);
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
              BlocBuilder<DelegatesCubit, DelegatesState>(
                buildWhen: (previous, current) {
                  return current is ChangeOrderFilterState;
                },
                builder: (context, state) {
                  String orderBy = BlocProvider.of<DelegatesCubit>(context).orderBy;
                  bool isASc = BlocProvider.of<DelegatesCubit>(context).isASC;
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