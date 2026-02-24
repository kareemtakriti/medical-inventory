import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/widgets/box/box_page_navigation_button.dart';

class BoxPageNavigationBar extends StatefulWidget {
  const BoxPageNavigationBar({super.key});

  @override
  State<BoxPageNavigationBar> createState() => _BoxPageNavigationBarState();
}

class _BoxPageNavigationBarState extends State<BoxPageNavigationBar> {
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10),
      child: BlocBuilder<BoxCubit, BoxState>(
        builder: (context, state) {
          List<int> transactionsTypes = BlocProvider.of<BoxCubit>(context).transactionsTypes;
          DateTime? after = BlocProvider.of<BoxCubit>(context).after;
          DateTime? before = BlocProvider.of<BoxCubit>(context).before;
          double? lessThan = BlocProvider.of<BoxCubit>(context).lessThan;
          double? moreThan = BlocProvider.of<BoxCubit>(context).moreThan;
          int offset = BlocProvider.of<BoxCubit>(context).offset;
          return FutureBuilder(
            future: _moneyLogContoller.getAllCount(
              transactionsTypes: transactionsTypes,
              after: after,
              before: before,
              lessThan: lessThan,
              moreThan: moreThan,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int pages = (snapshot.data! / 10).ceil();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BoxPageNavigationButton(index: 0, maxPage: pages, selectedIndex: offset),
                    BoxPageNavigationButton(
                      icon: Icons.arrow_back_ios_new,
                      isIndex: false,
                      maxPage: pages,
                      isForward: false,
                      selectedIndex: offset,
                    ),
                    ..._pageNavigatorGenerate(offset, pages, pages),
                    BoxPageNavigationButton(
                      icon: Icons.arrow_forward_ios,
                      isIndex: false,
                      maxPage: pages,
                      isForward: true,
                      selectedIndex: offset,
                    ),
                    BoxPageNavigationButton(
                      index: pages - 1,
                      maxPage: pages,
                      selectedIndex: offset,
                    ),
                  ],
                );
              } else {
                return SizedBox();
              }
            },
          );
        },
      ),
    );
  }

  List<Widget> _pageNavigatorGenerate(int selectedIndex, int listlength, int maxPage) {
    List<Widget> result = [];
    int counter = 0;
    int pointer = selectedIndex - 2;
    while (counter < 5 && pointer < listlength) {
      if (pointer >= 0) {
        result.add(
          BoxPageNavigationButton(index: pointer, selectedIndex: selectedIndex, maxPage: maxPage),
        );
        counter++;
      }
      pointer++;
    }
    return result;
  }
}
