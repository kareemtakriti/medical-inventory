part of 'new_invoice_cubit.dart';

@immutable
sealed class NewInvoiceState {}

final class NewInvoiceInitial extends NewInvoiceState {}
final class ChangeListDataItems extends NewInvoiceState {}
final class ChangeItemData extends NewInvoiceState {}
final class HoverItem extends NewInvoiceState {}
