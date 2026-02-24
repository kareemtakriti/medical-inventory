import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/customer.dart';

part 'doctors_state.dart';

class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit() : super(DoctorsInitial());
  List<Address> selectedAddressids = [];
  String searchQuery = '';
  String orderBy = 'name';
  String? rateFilter;
  int offset = 0;
  bool isASC = true;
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

  void changeRateFilter(String? newRate) {
    rateFilter = newRate;
    emit(ChangeRateFilterState());
  }

  Future<void> addDoctor({
    required int addressId,
    String? landlinePhone,
    String? name,
    String? doctorName,
    String? phoneNumber,
    String? rate,
  }) async {
    await _customerController.insert(
      Customer(
        addressId: addressId,
        name: name,
        doctorName: doctorName,
        landlinePhone: landlinePhone,
        phoneNumber: phoneNumber,
        rate: rate,
        rule: 2,
      ),
    );
    emit(NewDoctorState());
  }

  Future<void> editDoctor({
    required int addressId,
    String? landlinePhone,
    required String name,
    String? doctorName,
    String? phoneNumber,
    required int id,
    String? rate,
  }) async {
    await _customerController.update(
      Customer(
        addressId: addressId,
        name: name,
        doctorName: doctorName,
        landlinePhone: landlinePhone,
        phoneNumber: phoneNumber,
        id: id,
        rate: rate,
      ),
    );
    emit(NewDoctorState());
  }
}
