import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/cubit/items_cubit.dart';

class ItemsPageFilter extends StatefulWidget {
  const ItemsPageFilter({super.key});

  @override
  State<ItemsPageFilter> createState() => _ItemsPageFilterState();
}

class _ItemsPageFilterState extends State<ItemsPageFilter> {
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _searchController.text = BlocProvider.of<ItemsCubit>(context).searchQuery ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              BlocProvider.of<ItemsCubit>(context).changeSearchQuery(value);
            },
            cursorHeight: 12,
            style: TextStyle(fontSize: 14),
            decoration: InputDecoration(
              fillColor: const Color.fromARGB(255, 244, 244, 244),
              hintText: 'البحث عن أصناف',
              hintStyle: TextStyle(fontSize: 12, color: const Color.fromARGB(255, 93, 93, 93)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(40),
                borderSide: BorderSide(color: Colors.blueAccent, width: 0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
