part of 'address_cubit.dart';

@immutable
sealed class AddressState {}

final class AddressInitial extends AddressState {} 
final class ChangeSlectedState extends AddressState {} 
final class NewAddressState extends AddressState {} 
final class SearchState extends AddressState {} 



