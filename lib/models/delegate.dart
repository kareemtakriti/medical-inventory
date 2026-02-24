import 'package:medical_inventory/models/address.dart';

class Delegate {
  int? id;
  String name;
  String? phoneNumber;
  int totalIvoiceNumber;
  double profitRatio;
  double totalInvoice;
  double totalProfit;
  DateTime? lastInvoiceDate;
  List<Address> address;
  double loan;
  Delegate({
    required this.name,
    required this.phoneNumber,
    this.id,
    required this.profitRatio,
    required this.totalIvoiceNumber,
    required this.address,
    this.lastInvoiceDate,
    this.totalInvoice = 0,
    this.totalProfit = 0,
    this.loan = 0
  });
}
