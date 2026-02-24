import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/models/purchase_item.dart';
import 'package:medical_inventory/models/supplier.dart';

part 'new_purchase_state.dart';

class NewPurchaseCubit extends Cubit<NewPurchaseState> {
  NewPurchaseCubit() : super(NewPurchaseInitial());
  Supplier? supplier;
  DateTime date = DateTime(DateTime.now().year ,DateTime.now().month ,DateTime.now().day);
  List<PurchaseItem> items = [];


  void dispose(){
    supplier = null; 
    date = DateTime(DateTime.now().year ,DateTime.now().month ,DateTime.now().day);
    items = [];
    emit(NewPurchaseInitial());
  }

  void setSupplier(Supplier? data){
    supplier = data; 
    emit(AddSupplierState());
  }

  void changeDate(DateTime data){
    date = data;
    emit(AddDateState());
  }

  void addPurchaseItem(PurchaseItem data) { 
    items.add(data);
    emit(AddPurchaseItemsListState());
  }

  void removePurchaseItem(int data) { 
    items.removeAt(data);
    emit(AddPurchaseItemsListState());
  }

  void resetPurchaseItemList() { 
    items = [];
    emit(AddPurchaseItemsListState());
  }

  bool isAllDataInserted(){
    return supplier != null && items.isNotEmpty;
  }

  void setQuan(int index , int quan) async { 
    items[index].quantity = quan;
    emit(ChangeItemsListDataState());
  }
  void setPrice(int index , double price) async { 
    items[index].price = price;
    emit(ChangeItemsListDataState());
  }

}
