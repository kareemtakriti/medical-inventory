import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/suppliers_controller.dart';
import 'package:medical_inventory/models/supplier.dart';

part 'suppliers_state.dart';

class SuppliersCubit extends Cubit<SuppliersState> {
  SuppliersCubit() : super(SuppliersInitial());
  int offset = 0;
  bool isASC = true;
  String orderBy = 'name';
  String? searchQuery;

  final SuppliersController _suppliersController = SuppliersController();
  Future<void> addSupplier(Supplier data) async {
    await _suppliersController.insert(data);
    emit(NewSupplierState());
  }

  Future<void> updateSupplier(Supplier newData) async {
    await _suppliersController.update(newData);
    emit(NewSupplierState());
  }

  void changeOffset(int newOffset) {
    offset = newOffset;
    emit(ChangeOffsetState());
  }

  void changeOrderHierarchy(bool value) {
    isASC = value;
    offset = 0;
    emit(ChangeOrderFilterState());
  }

  void changeOrder(String newOrder) {
    orderBy = newOrder;
    offset = 0;
    emit(ChangeOrderFilterState());
  }

  void changeSearchQuery(String? value) {
    searchQuery = value;
    offset = 0;
    emit(ChangeSearchFilterState());
  }
}
