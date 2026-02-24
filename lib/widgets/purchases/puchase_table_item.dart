import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:medical_inventory/cubit/purchases_cubit.dart';
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/widgets/custom_alter_dialog.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/pay_purchase_dialog.dart';
import 'package:medical_inventory/widgets/purchases/dialogs/purchase_details/purshase_details_dialog.dart';

class PuchaseTableItem extends StatefulWidget {
  const PuchaseTableItem({super.key, required this.data, required this.isLast});
  final Purchase data;
  final bool isLast;
  @override
  State<PuchaseTableItem> createState() => _PuchaseTableItemState();
}

class _PuchaseTableItemState extends State<PuchaseTableItem> {
  Color _containerColor = Color.fromARGB(0, 244, 244, 244);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: _showPurchaseDetails,
          onHover: (value) {
            if (value) {
              _containerColor = Color.fromARGB(255, 241, 243, 249);
            } else {
              _containerColor = Color.fromARGB(0, 244, 244, 244);
            }
            setState(() {});
          },
          mouseCursor: MouseCursor.defer,
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.all(5),
            margin: EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: _containerColor,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.id.toString(),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.supplier.name,
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.finalCost.toString(),
                      overflow: TextOverflow.fade,
                      maxLines: 1,
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Center(
                    child: Text(
                      widget.data.loan.toString(),
                      style: TextStyle(color: widget.data.loan > 0 ? Colors.red : Colors.green),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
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

  void _showRemovePurchaseDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return CustomAlterDialog(title: Column(
          mainAxisSize: MainAxisSize.min, 
          children: [
            Text("إزالة قائمة المشتريات يؤدي الى" ,style: TextStyle(fontSize: 16 , fontWeight: FontWeight.bold),), 
            SizedBox(
              height: 20,
            ),
            Padding(padding: EdgeInsets.symmetric(horizontal: 20) , child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("1. إزالة جميع الكميات الماضفة من هذه القائة من الاصناف"),
                Text("2. إرجاع جميع عمليات الدفع التي تمت لهذه الفاتورة من المورد"),
              ],
            ),)
          ],
        ), 
        onOkTap: _deletePurchase,
        );
      },
    );
  }
//"إزالة قائمة المشتريات يؤدي الى :\n  1. إزالة جميع الكميات الماضفة من هذه القائة من الاصناف \n  2. إرجاع جميع عمليات الدفع التي تمت لهذه الفاتورة للمورد"
  List<PopupMenuEntry> _popupMenuList(BuildContext context) {
    List<PopupMenuEntry> result = [];
    result.add(_menuItem(title: "إزالة", icon: Icons.edit, onTap: _showRemovePurchaseDialog));
    if(widget.data.loan > 0){
      result.add(_menuItem(title: "دفع", icon: Icons.price_check, onTap: _showPayDialog));
    }
    return result;
  }

  void _showPurchaseDetails() {
    showDialog(
      context: context,
      builder: (context) {
        return PurshaseDetailsDialog(data: widget.data,);
      },
    );
  }

  void _showPayDialog() {
    showDialog(context: context, builder: (context) {
      return PayPurchaseDialog(data: widget.data);
    },);
  }

  void _deletePurchase() async{
    await BlocProvider.of<PurchasesCubit>(context).deletePurchase(widget.data);
    Navigator.pop(context);
  }
}
