part of 'box_cubit.dart';

@immutable
sealed class BoxState {}

final class BoxInitial extends BoxState {}
final class ChangeCapitalState extends BoxState {}
final class ChangeProfitsState extends BoxState {}
final class ChangeDateState extends BoxState {}
final class ChangeOffsetState extends BoxState {}
final class ChangeAmountState extends BoxState {}
final class ChangeTransactionsTypesState extends BoxState {}
