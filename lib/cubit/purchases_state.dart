part of 'purchases_cubit.dart';

@immutable
sealed class PurchasesState {}

final class PurchasesInitial extends PurchasesState {}
final class NewPurchaseState extends PurchasesState {}
final class ChangeOrderFilterState extends PurchasesState {}
final class ChangeOffsetState extends PurchasesState {}
final class ChangeSupplierState extends PurchasesState {}
final class ChangeDateState extends PurchasesState {}
final class ChangeIsFullyPaidState extends PurchasesState {}
final class PaymentChangeState extends PurchasesState {}
