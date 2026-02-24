import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/invoices_cubit.dart';

class InvoicesPagePayStateSelector extends StatefulWidget {
  const InvoicesPagePayStateSelector({super.key});

  @override
  State<InvoicesPagePayStateSelector> createState() => _InvoicesPagePayStateSelectorState();
}

class _InvoicesPagePayStateSelectorState extends State<InvoicesPagePayStateSelector> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 500,
      child: BlocBuilder<InvoicesCubit, InvoicesState>(
        builder: (context, state) {
          return SegmentedButton<int>(
            style: ButtonStyle(
              backgroundColor: WidgetStateMapper({
                WidgetState.selected: Colors.blueAccent.withAlpha(200),
                WidgetState.any: Colors.white,
              }),
            ),
            showSelectedIcon: false,
            onSelectionChanged: (p0) {
              BlocProvider.of<InvoicesCubit>(context).changeIsFullyPaid(p0.first);
            },
            segments: [
              ButtonSegment(
                value: 0,
                label: Text(
                  'الكل',
                  style: TextStyle(
                    color:
                        BlocProvider.of<InvoicesCubit>(context).isFullyPaid == 0
                            ? Colors.white
                            : Colors.blueGrey,
                  ),
                ),
              ),
              ButtonSegment(
                value: 1,
                label: Text(
                  'مكتملة الدفع',
                  style: TextStyle(
                    color:
                        BlocProvider.of<InvoicesCubit>(context).isFullyPaid == 1
                            ? Colors.white
                            : Colors.blueGrey,
                  ),
                ),
              ),
              ButtonSegment(
                value: 2,
                label: Text(
                  'غير مكتملة الدفع',
                  style: TextStyle(
                    color:
                        BlocProvider.of<InvoicesCubit>(context).isFullyPaid == 2
                            ? Colors.white
                            : Colors.blueGrey,
                  ),
                ),
              ),
            ],
            selected: {BlocProvider.of<InvoicesCubit>(context).isFullyPaid},
          );
        },
      ),
    );
  }
}
