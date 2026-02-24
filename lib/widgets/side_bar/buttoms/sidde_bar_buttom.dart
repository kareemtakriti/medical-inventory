import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/side_navigation_bar_cubit.dart';

class SiddeBarButtom extends StatefulWidget {
  const SiddeBarButtom({
    super.key,
    this.bottomColor = Colors.transparent,
    this.hoverColor = const Color.fromARGB(55, 33, 149, 243),
    required this.title,
    required this.icon,
    this.contentColor = const Color.fromARGB(255, 96, 96, 96),
    this.selectedColor = const Color.fromARGB(150, 33, 149, 243),
    required this.index,
    this.selectedContentColor = Colors.white,
    this.onTap,
    this.isExpanded = false
  });
  final Color bottomColor;
  final Color hoverColor;
  final String title;
  final IconData icon;
  final Color contentColor;
  final Color selectedContentColor;
  final Color selectedColor;
  final int index;
  final void Function()? onTap;
  final bool isExpanded;
  @override
  State<SiddeBarButtom> createState() => _SiddeBarButtomState();
}

class _SiddeBarButtomState extends State<SiddeBarButtom> {
  Color? _color;
  @override
  void initState() {
    _color = widget.bottomColor;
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
          } else {
            _color = widget.bottomColor;
          }
          setState(() {});
        },
        onTap:
            widget.onTap ??
            () {
              BlocProvider.of<SideNavigationBarCubit>(context).changeState(widget.index);
            },
        borderRadius: BorderRadius.circular(16),
        child: BlocBuilder<SideNavigationBarCubit, SideNavigationBarState>(
          builder: (context, state) {
            Color contentColor =
                BlocProvider.of<SideNavigationBarCubit>(context).getStateIndex() == widget.index
                    ? widget.selectedContentColor
                    : widget.contentColor;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                  left:
                      Localizations.localeOf(context).toString() == "ar"
                          ? Radius.circular(16)
                          : Radius.zero,

                  right: 
                      Localizations.localeOf(context).toString() != "ar"
                          ? Radius.circular(16)
                          : Radius.zero,
                ),
                color:
                    BlocProvider.of<SideNavigationBarCubit>(context).getStateIndex() == widget.index
                        ? widget.selectedColor
                        : _color,
              ),
              child: Material(
                color: Colors.transparent,
                child: ListTile(
                  textColor: contentColor,
                  iconColor: contentColor,
                  leading: Icon(widget.icon, size: 18),
                  title: Text(widget.title, style: TextStyle(fontSize: 12)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
