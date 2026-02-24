import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/invoice_discount.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/models/money_transaction.dart';

part 'invoices_state.dart';

class InvoicesCubit extends Cubit<InvoicesState> {
  InvoicesCubit() : super(InvoicesInitial());
  final InvoicesController _invoicesController = InvoicesController();
  final MoneyLogContoller _moneyLogContoller = MoneyLogContoller();
  String orderBy = 'date';
  int offset = 0;
  bool isASC = false;
  Customer? customer;
  Delegate? delegate;
  DateTime? after;
  DateTime? before;
  int isFullyPaid = 0;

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

  void changeDelegate(Delegate? data) {
    delegate = data;
    offset = 0;
    emit(ChangeDateState());
  }

  void changeCustomerState(Customer? data) {
    customer = data;
    offset = 0;
    emit(ChangeCustomerState());
  }

  Future<void> addInvoice({
    required Invoice invoiceData,
    required List<InvoiceItem> invoiceItemsData,
    required List<InvoiceDiscount> discountsData,
  }) async {
    await _invoicesController.insert(invoiceData, invoiceItemsData, discountsData);
    emit(NewInvoiceState());
  }

  Future<void> editInvoice({
    required Invoice invoiceData,
    required List<InvoiceItem> invoiceItemsData,
    required List<InvoiceDiscount> discountsData,
    DateTime? date,
  }) async {
    await _invoicesController.updateInvoice(
      invoiceData: invoiceData,
      invoiceItems: invoiceItemsData,
      discounts: discountsData,
      date: date,
    );
    emit(NewInvoiceState());
  }

  Future<void> payInvoice({
    required double amount,
    required DateTime date,
    required Invoice invoice,
    String? note,
  }) async {
    await _moneyLogContoller.payInvoice(amount: amount, date: date, invoice: invoice, note: note);
    emit(PaymentChangeState());
  }

  Future<void> reternInvoicePayment(MoneyTransaction moneyTransactionData) async {
    await _moneyLogContoller.retuenInvoicePayment(moneyTransactionData);
    emit(PaymentChangeState());
  }

  Future<void> remove(Invoice invoiceData) async {
    await _invoicesController.delete(invoiceData);
    emit(NewInvoiceState());
  }
}
