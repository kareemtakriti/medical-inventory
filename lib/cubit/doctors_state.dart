part of 'doctors_cubit.dart';

@immutable
sealed class DoctorsState {}

final class DoctorsInitial extends DoctorsState {}
final class ChangeAddressFilterState extends DoctorsState {}
final class ChangeSearchFilterState extends DoctorsState {}
final class ChangeRateFilterState extends DoctorsState {}
final class ChangeOrderFilterState extends DoctorsState {}
final class ChangeOffsetState extends DoctorsState {}
final class NewDoctorState extends DoctorsState {}
