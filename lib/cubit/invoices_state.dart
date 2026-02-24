part of 'invoices_cubit.dart';

@immutable
sealed class InvoicesState {}

final class InvoicesInitial extends InvoicesState {}
final class NewInvoiceState extends InvoicesState {}
final class ChangeOrderFilterState extends InvoicesState {}
final class ChangeOffsetState extends InvoicesState {}
final class ChangeDateState extends InvoicesState {}
final class ChangeIsFullyPaidState extends InvoicesState {}
final class PaymentChangeState extends InvoicesState {}
final class ChangeDelegateState extends InvoicesState {}
final class ChangeCustomerState extends InvoicesState {}

