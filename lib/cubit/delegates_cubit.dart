import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/money_transaction.dart';
part 'delegates_state.dart';

class DelegatesCubit extends Cubit<DelegatesState> {
  DelegatesCubit() : super(DelegatesInitial());

  final DelegatesController _delegatesController = DelegatesController();
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();

  List<Address> selectedAddressids = [];
  String searchQuery = '';
  String orderBy = 'name';
  int offset = 0;
  bool isASC = true;

  void addAddressId(Address newId) {
    if (selectedAddressids.where((element) => element.id == newId.id).isEmpty) {
      selectedAddressids.add(newId);
      offset = 0;
      emit(ChangeAddressFilterState());
    }
  }

  void removeAddressId(Address addressId) {
    selectedAddressids.removeWhere((element) => element.id == addressId.id);
    offset = 0;
    emit(ChangeAddressFilterState());
  }

  void resSetAddress() {
    selectedAddressids.clear();
    offset = 0;
    emit(ChangeAddressFilterState());
  }

  void changeSearchQuery(String value) {
    searchQuery = value;
    offset = 0;
    emit(ChangeSearchFilterState());
  }

  void changeOrder(String value) {
    orderBy = value;
    offset = 0;
    emit(ChangeOrderFilterState());
  }

  void changeOrderHierarchy({bool value = true}) {
    isASC = value;
    offset = 0;
    emit(ChangeOrderFilterState());
  }

  void changeOffset(int newOffset) {
    offset = newOffset;
    emit(ChangeOffsetState());
  }

  Future<void> addDelegate(Delegate data) async {
    await _delegatesController.insert(data);
    emit(NewDelegateState());
  }

  Future<void> editDelegate(Delegate data) async {
    await _delegatesController.update(data);
    emit(NewDelegateState());
  }

  Future<void> payDelegate({
    required double amount,
    bool isFromBenefits = true,
    required DateTime date,
    String? note,
    required Delegate delegate,
  }) async {
    await _moneyLogContoller.payDelegate(amount: amount, date: date, delegate: delegate);
    emit(PaymentChangeState());
  }

  Future<void> reternPayment(MoneyTransaction data) async {
    await _moneyLogContoller.reternDelegatePayment(data);
    emit(PaymentChangeState());
  }
}
