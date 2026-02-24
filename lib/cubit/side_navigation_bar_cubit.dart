import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'side_navigation_bar_state.dart';

class SideNavigationBarCubit extends Cubit<SideNavigationBarState> {
  SideNavigationBarCubit() : super(InvoicesState());

  void changeState(int index) {
    switch (index) {
      case 0:
        emit(NewInvoiceState());
        break;
      case 1:
        emit(DataAnalysisState());
        break;
      case 2:
        emit(InvoicesState());
        break;
      case 3:
        emit(DelegatesState());
        break;
      case 4:
        emit(PharmacysState());
        break;
      case 5:
        emit(DoctorsState());
        break;
      case 6:
        emit(SuppliersState());
        break;
      case 7:
        emit(PurchasesState());
        break;
      case 8:
        emit(ItemsState());
        break;
      case 9:
        emit(BoxState());
        break;
      case 10:
        emit(LocationsState());
        break;
      case 11:
        emit(SettingsState());
        break;
      default:
        emit(InvoicesState());
    }
  }

  int getStateIndex() {
    switch (state) {
      case NewInvoiceState():
        return 0;
      case DataAnalysisState():
        return 1;
      case InvoicesState():
        return 2;
      case DelegatesState():
        return 3;
      case PharmacysState():
        return 4;
      case DoctorsState():
        return 5;
      case SuppliersState():
        return 6;
      case PurchasesState():
        return 7;
      case ItemsState():
        return 8;
      case BoxState():
        return 9;
      case LocationsState():
        return 10;
      case SettingsState():
        return 11;
    }
  }
}
