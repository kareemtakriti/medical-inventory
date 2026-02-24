part of 'pharmacies_cubit.dart';

@immutable
sealed class PharmaciesState {}

final class PharmaciesInitial extends PharmaciesState {}
final class ChangeAddressFilterState extends PharmaciesState {}
final class ChangeSearchFilterState extends PharmaciesState {}
final class ChangeOrderFilterState extends PharmaciesState {}
final class ChangeOffsetState extends PharmaciesState {}
final class NewPharmacieState extends PharmaciesState {}

