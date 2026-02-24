import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/offer.dart';

part 'items_state.dart';

class ItemsCubit extends Cubit<ItemsState> {
  ItemsCubit() : super(ItemsInitial());

  int offset = 0;
  bool isASC = true;
  String orderBy = 'name';
  String? searchQuery;

  final ItemsController _itemsController = ItemsController();

  Future<void> addItem(Item data) async {
    await _itemsController.insert(data);
    emit(NewItemState());
  }

  Future<void> editItem(Item data) async {
    await _itemsController.update(data);
    emit(NewItemState());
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

  Future<void> addOffer(Offer data) async {
    await _itemsController.insertOffer(data);
    emit(OfferChanggeState());
  }

  Future<void> updateOffer(Offer data) async {
    await _itemsController.updateOffer(data);
    emit(OfferChanggeState());
  }

  Future<void> deleteOffer(Offer data) async {
    await _itemsController.deletOffer(data);
    emit(OfferChanggeState());
  }

  void resetFilters(){
    offset = 0;
    isASC = true;
    orderBy = 'name';
    searchQuery = null;
    emit(ItemsInitial());
  }
}
