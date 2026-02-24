import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_popup/flutter_popup.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/widgets/box/amount_selector.dart';
import 'package:medical_inventory/widgets/box/box_date_selector.dart';

class BoxPageFilter extends StatefulWidget {
  const BoxPageFilter({super.key});

  @override
  State<BoxPageFilter> createState() => _BoxPageFilterState();
}

class _BoxPageFilterState extends State<BoxPageFilter> {
  final _popupKey = GlobalKey<CustomPopupState>();
  Set<int> _selectedTransactions = {0};
  @override
  void initState() {
    super.initState();
    BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([]);
  }
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CustomPopup(
              key: _popupKey,
              content: BoxDateSelector(),
              child: BlocBuilder<BoxCubit, BoxState>(
                buildWhen: (previous, current) {
                  return current is ChangeDateState;
                },
                builder: (context, state) {
                  Color contanerColor = const Color.fromARGB(255, 201, 200, 200);
                  if (BlocProvider.of<BoxCubit>(context).before != null ||
                      BlocProvider.of<BoxCubit>(context).after != null) {
                    contanerColor = const Color.fromARGB(255, 153, 180, 226);
                  }
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: contanerColor, blurRadius: 10)],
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
            SizedBox(width: 20,),
            CustomPopup(
              content: AmountSelector(),
              child: BlocBuilder<BoxCubit, BoxState>(
                builder: (context, state) {
                  Color contanerColor = const Color.fromARGB(255, 201, 200, 200);
                  if (BlocProvider.of<BoxCubit>(context).moreThan != null ||
                      BlocProvider.of<BoxCubit>(context).lessThan != null) {
                    contanerColor = const Color.fromARGB(255, 153, 180, 226);
                  }
                  return AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: contanerColor, blurRadius: 10)],
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.stacked_line_chart_rounded),
                        SizedBox(width: 10),
                        Text("المبلغ"),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        SegmentedButton<int>(
          style: ButtonStyle(
            backgroundColor: WidgetStateMapper({
              WidgetState.selected: Colors.blueAccent.withAlpha(200),
              WidgetState.any: Colors.white,
            }),
          ),
          showSelectedIcon: false,
          onSelectionChanged: _changeTransactionsTypes,
          segments: [
            ButtonSegment(
              value: 0,
              label: Text(
                "الكل",
                style: TextStyle(
                  color: _selectedTransactions.first == 0 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ), //empty
            ButtonSegment(
              value: 1,
              label: Text(
                "الفواتير",
                style: TextStyle(
                  color: _selectedTransactions.first == 1 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ), //1,2
            ButtonSegment(
              value: 2,
              label: Text(
                "المدير",
                style: TextStyle(
                  color: _selectedTransactions.first == 2 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ), //3,5
            ButtonSegment(
              value: 3,
              label: Text(
                "الموردين",
                style: TextStyle(
                  color: _selectedTransactions.first == 3 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ), //4,7
            ButtonSegment(
              value: 4,
              label: Text(
                "المندوبين",
                style: TextStyle(
                  color: _selectedTransactions.first == 4 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ), //6,8
            ButtonSegment(
              value: 5,
              label: Text(
                "المصاريف",
                style: TextStyle(
                  color: _selectedTransactions.first == 5 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ), //9,10
          ],
          selected: _selectedTransactions,
        ),
      ],
    );
  }

  void _changeTransactionsTypes(Set<int> p1) {
    if (p1.first != _selectedTransactions.first) {
      _selectedTransactions = p1;
      switch (p1.first) {
        case 0:
          BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([]);
          break;
        case 1:
          BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([1, 2]);
          break;
        case 2:
          BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([3, 5]);
          break;
        case 3:
          BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([4, 7]);
          break;
        case 4:
          BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([6, 8]);
          break;
        case 5:
          BlocProvider.of<BoxCubit>(context).changeTransactionsTypes([9, 10]);
          break;
      }
      setState(() {});
    }
  }
}
