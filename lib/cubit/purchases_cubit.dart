import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/database/purchases_controller.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/models/purchase_item.dart';
import 'package:medical_inventory/models/supplier.dart';

part 'purchases_state.dart';

class PurchasesCubit extends Cubit<PurchasesState> {
  PurchasesCubit() : super(PurchasesInitial());
  final PurchasesController _purchasesController = PurchasesController();
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  String orderBy = 'date';
  int offset = 0;
  bool isASC = true;
  Supplier? supplier;
  DateTime? after;
  DateTime? before;
  int isFullyPaid = 0;

  Future<void> addPurchase(Purchase data, List<PurchaseItem> itemsData) async {
    await _purchasesController.insert(data: data, items: itemsData);
    emit(NewPurchaseState());
  }

  Future<void> editPurchase(Purchase data, List<PurchaseItem> itemsData) async {
    await _purchasesController.update(data, itemsData);
    emit(NewPurchaseState());
  }

  Future<void> deletePurchase(Purchase data) async{
    await _purchasesController.delete(data);
    emit(NewPurchaseState());
  }

  Future<void> payPurchase(
    Purchase data, {
    required double amount,
    bool isFromBenefits = true,
    String? note,
    required DateTime date
  }) async {
    await _moneyLogContoller.payPurchase(
      amount: amount,
      date: date,
      purchase: data,
      isFromBenefits: isFromBenefits,
      note: note,
    );
    emit(PaymentChangeState());
  }

  Future<void> returnPaymentPurchase(MoneyTransaction data) async {
    await _moneyLogContoller.retuenPurchasePayment(data);
    emit(PaymentChangeState());
  }

  void changeSupplier(Supplier? data) {
    supplier = data;
    emit(ChangeSupplierState());
  }

  void changeAfterDate(DateTime? data) async {
    after = data;
    emit(ChangeDateState());
  }

  void changeBeforeDate(DateTime? data) async {
    before = data;
    emit(ChangeDateState());
  }

  void changeIsFullyPaid(int data) {
    isFullyPaid = data;
    emit(ChangeIsFullyPaidState());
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
}
