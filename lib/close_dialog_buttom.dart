import 'package:flutter/material.dart';

class CloseDialogButtom extends StatelessWidget {
  const CloseDialogButtom({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(
          height: 30,
          width: 30,
          child: FittedBox(
            fit: BoxFit.fill,
            child: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: Icon(Icons.close),
              iconSize: 16,
              style: ButtonStyle(
                backgroundColor: WidgetStateMapper({
                  WidgetState.hovered: Colors.transparent,
                  WidgetState.any: Colors.redAccent,
                }),
                iconColor: WidgetStateMapper({
                  WidgetState.hovered: Colors.redAccent,
                  WidgetState.any: Colors.white,
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
