import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/models/address.dart';

part 'address_state.dart';

class AddressCubit extends Cubit<AddressState> {
  AddressCubit() : super(AddressInitial());
  Address? selectedAddress;
  String searchQuery = "";

  void changeSelected(Address? data) {
    selectedAddress = data;
    emit(ChangeSlectedState());
  }

  void newAddress() {
    emit(NewAddressState());
  }

  void serach(String q) {
    searchQuery = q;
    emit(SearchState());
  }
}
