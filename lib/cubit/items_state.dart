part of 'items_cubit.dart';

@immutable
sealed class ItemsState {}

final class ItemsInitial extends ItemsState {}
final class NewItemState extends ItemsState {}
final class ChangeOrderFilterState extends ItemsState {}
final class ChangeOffsetState extends ItemsState {}
final class ChangeSearchFilterState extends ItemsState {}
final class OfferChanggeState extends ItemsState {}
