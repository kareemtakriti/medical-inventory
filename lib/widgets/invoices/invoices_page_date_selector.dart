import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';

class InvoicesPageDateSelector extends StatefulWidget {
  const InvoicesPageDateSelector({super.key});

  @override
  State<InvoicesPageDateSelector> createState() => _InvoicesPageDateSelectorState();
}

class _InvoicesPageDateSelectorState extends State<InvoicesPageDateSelector> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InvoicesCubit, InvoicesState>(
      buildWhen: (previous, current) {
        return current is ChangeDateState;
      },
      builder: (context, state) {
        bool isWithAfterDate = BlocProvider.of<InvoicesCubit>(context).after != null;
        bool isWithBeforeDate = BlocProvider.of<InvoicesCubit>(context).before != null;
        DateTime? after = BlocProvider.of<InvoicesCubit>(context).after;
        DateTime? before = BlocProvider.of<InvoicesCubit>(context).before;
        return Container(
          padding: EdgeInsets.all(10),
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: isWithAfterDate ? _showAfterDatePicker : null,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: Colors.white,
                    boxShadow:
                        after != null
                            ? [
                              BoxShadow(
                                blurRadius: 10,
                                color: const Color.fromARGB(255, 159, 181, 239),
                              ),
                            ]
                            : [
                              BoxShadow(
                                blurRadius: 10,
                                color: const Color.fromARGB(255, 223, 222, 222),
                              ),
                            ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "من تاريخ : ${after == null ? "اي تاريخ" : DateFormat('d/M/yyyy').format(after)}",
                      ),
                      SizedBox(width: 20),
                      Switch(value: isWithAfterDate, onChanged: _selectAfterDate),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: isWithBeforeDate ? _showBeforeDatePicker : null,
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    color: Colors.white,
                    boxShadow:
                        before != null
                            ? [
                              BoxShadow(
                                blurRadius: 10,
                                color: const Color.fromARGB(255, 159, 181, 239),
                              ),
                            ]
                            : [
                              BoxShadow(
                                blurRadius: 10,
                                color: const Color.fromARGB(255, 223, 222, 222),
                              ),
                            ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "الى تاريخ : ${before == null ? "اي تاريخ" : DateFormat('d/M/yyyy').format(before)}",
                      ),
                      SizedBox(width: 20),
                      Switch(value: isWithBeforeDate, onChanged: _selectBeforeDate),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAfterDatePicker() async {
    DateTime? after = BlocProvider.of<InvoicesCubit>(context).after;
    DateTime? before = BlocProvider.of<InvoicesCubit>(context).before;
    DateTime? date = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: before ?? DateTime.now(),
      initialDate: after,
    );
    if (date != null) {
      BlocProvider.of<InvoicesCubit>(context).changeAfterDate(date);
    }
  }

  void _showBeforeDatePicker() async {
    DateTime? before = BlocProvider.of<InvoicesCubit>(context).before;
    DateTime? after = BlocProvider.of<InvoicesCubit>(context).after;
    DateTime? date = await showDatePicker(
      context: context,
      firstDate: after ?? DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: before,
    );
    if (date != null) {
      BlocProvider.of<InvoicesCubit>(context).changeBeforeDate(date);
    }
  }

  void _selectBeforeDate(bool value) {
    if (!value) {
      BlocProvider.of<InvoicesCubit>(context).changeBeforeDate(null);
    } else {
      DateTime? after = BlocProvider.of<InvoicesCubit>(context).after;
      if (after != null) {
        if (DateTime.now().isAfter(after)) {
          BlocProvider.of<InvoicesCubit>(context).changeBeforeDate(
            DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
          );
        } else {
          BlocProvider.of<InvoicesCubit>(context).changeBeforeDate(after);
        }
      } else {
        BlocProvider.of<InvoicesCubit>(
          context,
        ).changeBeforeDate(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
      }
    }
  }

  void _selectAfterDate(bool value) {
    if (!value) {
      BlocProvider.of<InvoicesCubit>(context).changeAfterDate(null);
    } else {
      DateTime? before = BlocProvider.of<InvoicesCubit>(context).before;
      if (before != null) {
        if (DateTime.now().isBefore(before)) {
          BlocProvider.of<InvoicesCubit>(context).changeAfterDate(
            DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
          );
        } else {
          BlocProvider.of<InvoicesCubit>(context).changeAfterDate(before);
        }
      } else {
        BlocProvider.of<InvoicesCubit>(
          context,
        ).changeAfterDate(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
      }
    }
  }
}
