import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/table_container.dart';

class CustomTableRow extends StatefulWidget {
  const CustomTableRow({
    super.key,
    required this.rowItems,
    required this.isLastIndex,
    this.hasTrailung = true,
  });
  final List<Widget> rowItems;
  final bool isLastIndex;
  final bool hasTrailung;
  @override
  State<CustomTableRow> createState() => _CustomTableRowState();
}

class _CustomTableRowState extends State<CustomTableRow> {
  Color contanerColor = Colors.white;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          mouseCursor: MouseCursor.defer,
          onTap: () {},
          onHover: (value) {
            if (value) {
              contanerColor = Colors.grey.withAlpha(30);
            } else {
              contanerColor = Colors.white;
            }
            setState(() {});
          },
          child: Container(
            padding: EdgeInsets.all(5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: contanerColor,
            ),
            child: Row(
              children: List.generate(widget.rowItems.length, (index) {
                return TableContainer(
                  flex: (widget.hasTrailung && index == (widget.rowItems.length - 1)) ? 1 : 2,
                  child: widget.rowItems[index],
                );
              }),
            ),
          ),
        ),
        widget.isLastIndex ? SizedBox() : Divider(),
      ],
    );
  }
}
