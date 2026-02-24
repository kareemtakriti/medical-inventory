import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'new_invoice_state.dart';

class NewInvoiceCubit extends Cubit<NewInvoiceState> {
  NewInvoiceCubit() : super(NewInvoiceInitial());

  void changeItemsData(){
    emit(ChangeItemData());
  }

  void changeListDate(){
    emit(ChangeListDataItems());
  }

  void hoverItem(){
    emit(HoverItem());
  }
}
