import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/money_transaction.dart';

part 'box_state.dart';

class BoxCubit extends Cubit<BoxState> {
  BoxCubit() : super(BoxInitial());
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();

  int offset = 0;
  DateTime? after;
  DateTime? before;
  double? moreThan;
  double? lessThan;
  List<int> transactionsTypes = [];

  Future<void> addMoneyToCapital({required double amount, String? note}) async {
    await _moneyLogContoller.addMoneyToCapital(amount, note: note);
    emit(ChangeCapitalState());
  }

  Future<void> withdrawMoney({
    required double amount,
    required isFromCapital,
    required int type,
    String? note,
  }) async {
    await _moneyLogContoller.withdrawMoney(
      amount: amount,
      isFromCapital: isFromCapital,
      type: type,
      note: note,
    );
    if (isFromCapital) {
      emit(ChangeCapitalState());
    } else {
      emit(ChangeProfitsState());
    }
  }

  void changeAfterDate(DateTime? data) async {
    after = data;
    offset = 0;
    emit(ChangeDateState());
  }

  void changeBeforeDate(DateTime? data) async {
    before = data;
    offset = 0;
    emit(ChangeDateState());
  }

  void changeOffset(int newOffset) {
    offset = newOffset;
    emit(ChangeOffsetState());
  }

  void changeTransactionsTypes(List<int> newTransactionsTypes) {
    transactionsTypes.clear();
    transactionsTypes.addAll(newTransactionsTypes);
    offset = 0;
    emit(ChangeTransactionsTypesState());
  }

  void changeMoreThan(double? data) {
    moreThan = data;
    offset = 0;
    emit(ChangeAmountState());
  }

  void changeLessThan(double? data) {
    lessThan = data;
    offset = 0;
    emit(ChangeAmountState());
  }

  void resSetAmuontRange() {
    lessThan = null;
    moreThan = null;
    offset = 0;
    emit(ChangeAmountState());
  }

  Future<void> reternPayment(MoneyTransaction data) async {
    await _moneyLogContoller.returnTransaction(data);
    if (data.isFromBenfits) {
      emit(ChangeProfitsState());
    } else {
      emit(ChangeCapitalState());
    }
  }

  Future<void> capitalRefound(MoneyTransaction data) async {
    if (data.transactionType == 3) {
      await _moneyLogContoller.capitalRefound(data);
      emit(ChangeCapitalState());
    }
  }
}
