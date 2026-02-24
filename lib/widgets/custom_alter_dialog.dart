import 'package:flutter/material.dart';
import 'package:medical_inventory/widgets/custom_buttom.dart';

class CustomAlterDialog extends StatefulWidget {
  const CustomAlterDialog({super.key, required this.title, this.okBtnLable = "تاكيد", this.onOkTap});
  final Widget title;
  final String okBtnLable;
  final void Function()? onOkTap;
  @override
  State<CustomAlterDialog> createState() => _CustomAlterDialogState();
}

class _CustomAlterDialogState extends State<CustomAlterDialog> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Container(
          width: 400, 
          padding: EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: widget.title,
              ), 
              SizedBox(height: 30,), 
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
                    onTap: widget.onOkTap,
                    title: widget.okBtnLable ,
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
}