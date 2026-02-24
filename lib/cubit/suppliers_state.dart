part of 'suppliers_cubit.dart';

@immutable
sealed class SuppliersState {}

final class SuppliersInitial extends SuppliersState {}
final class NewSupplierState extends SuppliersState {}
final class ChangeOrderFilterState extends SuppliersState {}
final class ChangeOffsetState extends SuppliersState {}
final class ChangeSearchFilterState extends SuppliersState {}
