import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/offer.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class EditOfferDialog extends StatefulWidget {
  const EditOfferDialog({super.key, required this.itemData, required this.offerData});
  final Offer offerData;
  final Item itemData;
  @override
  State<EditOfferDialog> createState() => _EditOfferDialogState();
}

class _EditOfferDialogState extends State<EditOfferDialog> {
  final TextEditingController _minimumQuantityController = TextEditingController();
  final TextEditingController _giftQuanController = TextEditingController();
  final TextEditingController _discountPriceController = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _minimumQuantityController.text = widget.offerData.minimumQuantity.toString();
    if(widget.offerData.isGiftOffer){
      _giftQuanController.text = widget.offerData.giftQuan.toString();
    }else{
      _discountPriceController.text = widget.offerData.discountPrice.toString();
    }
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          width: 400,
          padding: EdgeInsets.all(30),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start, 
                children: [
                  Text("تعديل العرض")
                ],
              ),
              SizedBox(height: 30),
              TextField(
                decoration: InputDecoration(label: Text("اقل كمية للعرض")),
                controller: _minimumQuantityController,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
              widget.offerData.isGiftOffer
                  ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: TextField(
                      controller: _giftQuanController,
                      decoration: InputDecoration(label: Text("عدد الهدايا"), errorText: _error),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  )
                  : Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: TextField(
                      controller: _discountPriceController,
                      decoration: InputDecoration(
                        label: Text("سعر العرض"),
                        errorText: _error,
                        helperText: "السعر بدون عرض ${widget.itemData.netPrice}",
                      ),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
    if (widget.offerData.isGiftOffer) {
      if (_giftQuanController.text.isNotEmpty) {
        await BlocProvider.of<ItemsCubit>(context).updateOffer(
          Offer(
            id: widget.offerData.id,
            itemId: widget.itemData.id!,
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
        await BlocProvider.of<ItemsCubit>(context).updateOffer(
          Offer(
            id: widget.offerData.id,
            itemId: widget.itemData.id!,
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