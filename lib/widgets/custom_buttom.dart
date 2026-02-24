import 'package:flutter/material.dart';

class CustomButtom extends StatefulWidget {
  const CustomButtom({
    super.key,
    required this.bottomColor,
    required this.hoverColor,
    required this.title,
    required this.contentColor,
    this.onTap,
    required this.contentHoverColor,
    this.alignment = Alignment.center,
  });
  final Color bottomColor;
  final Color hoverColor;
  final String title;
  final Color contentColor;
  final Color contentHoverColor;
  final void Function()? onTap;
  final AlignmentGeometry alignment;

  @override
  State<CustomButtom> createState() => _CustomButtomState();
}

class _CustomButtomState extends State<CustomButtom> {
  Color? _color;
  Color? _contectColor;
  @override
  void initState() {
    _color = widget.bottomColor;
    _contectColor = widget.contentColor;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onHover: (value) {
          if (value) {
            _color = widget.hoverColor;
            _contectColor = widget.contentHoverColor;
          } else {
            _color = widget.bottomColor;
            _contectColor = widget.contentColor;
          }
          setState(() {});
        },
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          alignment: widget.alignment,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: widget.onTap == null ? Colors.grey : _color),
          child: Text(
            widget.title,
            style: TextStyle(color:  _contectColor),
          ),
        ),
      ),
    );
  }
}
