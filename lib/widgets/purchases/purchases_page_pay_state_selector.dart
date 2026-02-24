import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';

class PurchasesPagePayStateSelector extends StatefulWidget {
  const PurchasesPagePayStateSelector({super.key});

  @override
  State<PurchasesPagePayStateSelector> createState() => _PurchasesPagePayStateSelectorState();
}

class _PurchasesPagePayStateSelectorState extends State<PurchasesPagePayStateSelector> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PurchasesCubit, PurchasesState>(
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
            BlocProvider.of<PurchasesCubit>(context).changeIsFullyPaid(p0.first);
          },
          segments: [
            ButtonSegment(
              value: 0,
              label: Text(
                'الكل',
                style: TextStyle(
                  color: BlocProvider.of<PurchasesCubit>(context).isFullyPaid == 0 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ),
            ButtonSegment(
              value: 1,
              label: Text(
                'مكتملة الدفع',
                style: TextStyle(
                  color: BlocProvider.of<PurchasesCubit>(context).isFullyPaid == 1 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ),
            ButtonSegment(
              value: 2,
              label: Text(
                'غير مكتملة الدفع',
                style: TextStyle(
                  color: BlocProvider.of<PurchasesCubit>(context).isFullyPaid == 2 ? Colors.white : Colors.blueGrey,
                ),
              ),
            ),
          ],
          selected: {BlocProvider.of<PurchasesCubit>(context).isFullyPaid},
        );
      },
    );
  }
}
