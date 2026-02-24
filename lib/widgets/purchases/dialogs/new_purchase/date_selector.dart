import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/new_purchase_cubit.dart';

class DateSelector extends StatefulWidget {
  const DateSelector({super.key});

  @override
  State<DateSelector> createState() => _DateSelectorState();
}

class _DateSelectorState extends State<DateSelector> {
  Color _shadowColor = Color.fromARGB(255, 205, 205, 205);
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewPurchaseCubit, NewPurchaseState>(
      buildWhen: (previous, current) {
        return current is AddDateState;
      },
      builder: (context, state) {
        DateTime selectedDate = BlocProvider.of<NewPurchaseCubit>(context).date;
        return InkWell(
          onTap: () async {
            DateTime? date = await showDatePicker(
              context: context,
              firstDate: DateTime(2000),
              lastDate: DateTime(2200),
              initialDate: selectedDate,
            );
            if (date != null) {
              BlocProvider.of<NewPurchaseCubit>(context).changeDate(date);
            }
          },
          onHover: (value) {
            if (value) {
              _shadowColor = const Color.fromARGB(255, 125, 173, 212);
            } else {
              _shadowColor = Color.fromARGB(255, 205, 205, 205);
            }
            setState(() {});
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: _shadowColor, blurRadius: 10)],
            ),
            child: Row(
              children: [
                Icon(Icons.date_range),
                SizedBox(width: 10),
                Text(DateFormat.yMEd().format(selectedDate), style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        );
      },
    );
  }
}
