import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/customer.dart';
part 'pharmacies_state.dart';

class PharmaciesCubit extends Cubit<PharmaciesState> {
  PharmaciesCubit() : super(PharmaciesInitial());

  List<Address> selectedAddressids = [];
  String searchQuery = '';
  String orderBy = 'name';
  int offset = 0;
  bool isASC = false;

  final CustomersController _customerController = CustomersController();
  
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

  Future<void> addPharmacie({
    required int addressId,
    String? landlinePhone,
    required String name,
    String? doctorName,
    String? phoneNumber,
  }) async {
    await _customerController.insert(
      Customer(
        addressId: addressId,
        name: name,
        doctorName: doctorName,
        landlinePhone: landlinePhone,
        phoneNumber: phoneNumber,
        rule: 1,
      ),
    );
    emit(NewPharmacieState());
  }

  Future<void> editPharmacie({
    required int addressId,
    String? landlinePhone,
    required String name,
    String? doctorName,
    String? phoneNumber,
    required int id,
  }) async {
    await _customerController.update(
      Customer(
        addressId: addressId,
        name: name,
        doctorName: doctorName,
        landlinePhone: landlinePhone,
        phoneNumber: phoneNumber,
        id: id,
      ),
    );
    emit(NewPharmacieState());
  }
}
