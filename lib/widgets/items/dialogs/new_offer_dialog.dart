import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/offer.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class NewOfferDialog extends StatefulWidget {
  const NewOfferDialog({super.key, required this.data});
  final Item data;
  @override
  State<NewOfferDialog> createState() => _NewOfferDialogState();
}

class _NewOfferDialogState extends State<NewOfferDialog> {
  Set<int> _selectedSegment = {0};
  final TextEditingController _minimumQuantityController = TextEditingController();
  final TextEditingController _giftQuanController = TextEditingController();
  final TextEditingController _discountPriceController = TextEditingController();
  String? _error;
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          width: 400,
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              SegmentedButton<int>(
                style: ButtonStyle(
                  backgroundColor: WidgetStateMapper({
                    WidgetState.selected: Colors.blueAccent.withAlpha(200),
                    WidgetState.any: Colors.white,
                  }),
                ),
                showSelectedIcon: false,
                onSelectionChanged: (p0) {
                  setState(() {
                    _selectedSegment = p0;
                    _error = null;
                  });
                },
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text(
                      'عرض هدية',
                      style: TextStyle(
                        color: _selectedSegment.first == 0 ? Colors.white : Colors.blueGrey,
                      ),
                    ),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text(
                      'عرض كسر',
                      style: TextStyle(
                        color: _selectedSegment.first == 1 ? Colors.white : Colors.blueGrey,
                      ),
                    ),
                  ),
                ],
                multiSelectionEnabled: false,
                selected: _selectedSegment,
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(label: Text("اقل كمية للعرض")),
                controller: _minimumQuantityController,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              AnimatedCrossFade(
                crossFadeState:
                    _selectedSegment.first == 0
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                duration: Duration(milliseconds: 300),
                firstChild: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: TextField(
                    controller: _giftQuanController,
                    decoration: InputDecoration(label: Text("عدد الهدايا"), errorText: _error),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                secondChild: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: TextField(
                    controller: _discountPriceController,
                    decoration: InputDecoration(label: Text("سعر العرض"), errorText: _error , helperText: "السعر بدون عرض ${widget.data.netPrice}"),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CustomButtom(
                    bottomColor: Colors.transparent,
                    hoverColor: const Color.fromARGB(30, 33, 149, 243),
                    title: "إلغاء",
                    onTap: () {
                      Navigator.pop(context);
                    },
                    contentColor: Colors.blue,
                    contentHoverColor: Colors.blue,
                  ),
                  SizedBox(width: 10),
                  CustomButtom(
                    bottomColor: Colors.blue,
                    hoverColor: const Color.fromARGB(255, 84, 172, 243),
                    onTap: _createNewOffer,
                    title: "حفظ",
                    contentColor: Colors.white,
                    contentHoverColor: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _createNewOffer() async {
    if (_selectedSegment.first == 0) {
      if (_giftQuanController.text.isNotEmpty) {
        await BlocProvider.of<ItemsCubit>(context).addOffer(
          Offer(
            itemId: widget.data.id!,
            minimumQuantity: int.parse(_minimumQuantityController.text),
            isGiftOffer: true,
            giftQuan: int.parse(_giftQuanController.text),
          ),
        );
        Navigator.pop(context);
      } else {
        _error = "لا يمكن ان يكون فارغ";
      }
    } else {
      if (_discountPriceController.text.isNotEmpty) {
        await BlocProvider.of<ItemsCubit>(context).addOffer(
          Offer(
            itemId: widget.data.id!,
            minimumQuantity: int.parse(_minimumQuantityController.text),
            isGiftOffer: false,
            discountPrice: double.parse(_discountPriceController.text),
          ),
        );
        Navigator.pop(context);
      } else {
        _error = "لا يمكن ان يكون فارغ";
      }
    }
  }
}
