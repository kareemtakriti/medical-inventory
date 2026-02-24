part of 'delegates_cubit.dart';

@immutable
sealed class DelegatesState {}

final class DelegatesInitial extends DelegatesState {}
final class ChangeAddressFilterState extends DelegatesState {}
final class ChangeSearchFilterState extends DelegatesState {}
final class ChangeOrderFilterState extends DelegatesState {}
final class ChangeOffsetState extends DelegatesState {}
final class NewDelegateState extends DelegatesState {}
final class PaymentChangeState extends DelegatesState {}
