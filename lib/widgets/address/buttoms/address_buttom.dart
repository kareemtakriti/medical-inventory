import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/address_cubit.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/widgets/address/dialogs/edit_address_dialog.dart';

class AddressButtom extends StatefulWidget {
  const AddressButtom({super.key, required this.data});

  final Address data;
  @override
  State<AddressButtom> createState() => _AddressButtomState();
}

class _AddressButtomState extends State<AddressButtom> {
  Color _color = Colors.transparent;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddressCubit, AddressState>(
      buildWhen: (previous, current) {
        return current is ChangeSlectedState;
      },
      builder: (context, state) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 5),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onHover: (value) {
              if (value) {
                _color = const Color.fromARGB(30, 33, 149, 243);
              } else {
                _color = Colors.transparent;
              }
              setState(() {});
            },
            onTap: () {
              BlocProvider.of<AddressCubit>(context).changeSelected(widget.data);
            },
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color:
                    (BlocProvider.of<AddressCubit>(context).selectedAddress != null) &&
                            (BlocProvider.of<AddressCubit>(context).selectedAddress!.id ==
                                widget.data.id)
                        ? const Color.fromARGB(40, 33, 149, 243)
                        : _color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5),
                    child: Text(widget.data.addressName, style: TextStyle(fontSize: 12)),
                  ),
                  PopupMenuButton(
                    borderRadius: BorderRadius.circular(16),
                    tooltip: 'خيارات',
                    iconSize: 15,
                    itemBuilder: (context) {
                      return [
                        _menuItem(title: "تعديل", icon: Icons.edit, onTap: _showEditDialog),
                        
                      ];
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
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

  void _showEditDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return EditAddressDialog(data: widget.data);
      },
    );
  }
}
