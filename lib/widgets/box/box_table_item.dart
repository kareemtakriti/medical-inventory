import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/box_cubit.dart';
import 'package:medical_inventory/models/money_transaction.dart';

class BoxTableItem extends StatefulWidget {
  const BoxTableItem({
    super.key,
    required this.data,
    required this.isLast,
    required this.transactionColor,
    required this.transactionTypeName,
  });
  final MoneyTransaction data;
  final bool isLast;
  final Color transactionColor;
  final String transactionTypeName;
  @override
  State<BoxTableItem> createState() => _BoxTableItemState();
}

class _BoxTableItemState extends State<BoxTableItem> {
  bool _isHover = false;
  final NumberFormat _formater = NumberFormat("###,###.0#", "en_US");
  final List<int> _reternableTypes = [1, 4, 6, 9];
  final List<int> _incomingTransactions = [1, 3, 7, 8, 10];
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {},
          onHover: (value) {
            _isHover = value;
            setState(() {});
          },
          mouseCursor: MouseCursor.defer,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(5),
            margin: EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color:
                  _isHover
                      ? _getTransactionColor(widget.data.transactionType).withAlpha(20)
                      : _getTransactionColor(widget.data.transactionType).withAlpha(40),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      _formater.format(widget.data.amount),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      DateFormat('d/M/yyyy').format(widget.data.date),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: Text(widget.data.note ?? "-", overflow: TextOverflow.fade, maxLines: 1),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.isFromBenfits ? "الصندوق" : "رأس المال الكاش",
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.transactionTypeName,
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _incomingTransactions.contains(widget.data.transactionType)
                          ? Icon(Icons.arrow_upward_rounded, color: Colors.green)
                          : Icon(Icons.arrow_downward_rounded, color: Colors.red),
                      SizedBox(
                        child: PopupMenuButton(
                          tooltip: 'خيارات',
                          iconSize: 15,
                          itemBuilder: _popupMenuList,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        widget.isLast ? SizedBox() : Divider(thickness: 0.5),
      ],
    );
  }

  PopupMenuItem<dynamic> _menuItem({
    required String title,
    required IconData icon,
    required void Function()? onTap,
    Color? iconColor,
  }) {
    return PopupMenuItem(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 18, color: iconColor),
          Text(title, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    if (_reternableTypes.contains(widget.data.transactionType)) {
      result.add(
        _menuItem(title: "إعادة الدفعة", icon: Icons.request_quote_outlined, onTap: _reternPayment),
      );
    }
    if (widget.data.transactionType == 3) {
      result.add(
        _menuItem(
          title: "إستعادة المبلغ",
          icon: Icons.replay,
          onTap: () async {
            await BlocProvider.of<BoxCubit>(context).capitalRefound(widget.data);
          },
        ),
      );
    }
    return result;
  }

  Color _getTransactionColor(int transactionType) {
    switch (transactionType) {
      case 1:
        return Color(0xff4CAF50);
      case 2:
        return Color(0xff81C784);
      case 3:
        return Color(0xff2196F3);
      case 4:
        return Color(0xffF44336);
      case 5:
        return Color(0xff64B5F6);
      case 6:
        return Color(0xffFF9800);
      case 7:
        return Color(0xffE57373);
      case 8:
        return Color(0xffFFB74D);
      case 9:
        return Color(0xff9C27B0);
      case 10:
        return Color(0xffBA68C8);
      default:
        return Colors.transparent;
    }
  }

  void _reternPayment() async {
    await BlocProvider.of<BoxCubit>(context).reternPayment(widget.data);
  }
}
