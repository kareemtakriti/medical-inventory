part of 'new_purchase_cubit.dart';

@immutable
sealed class NewPurchaseState {}

final class NewPurchaseInitial extends NewPurchaseState {}
final class AddSupplierState extends NewPurchaseState {}
final class AddDateState extends NewPurchaseState {}
final class AddPurchaseItemsListState extends NewPurchaseState {}
final class ChangeItemsListDataState extends NewPurchaseState {}


