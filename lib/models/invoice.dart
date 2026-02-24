import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';

class Invoice {
  int? id;
  DateTime date;
  Customer customer;
  Delegate delegate;
  double finalPrice;
  double totalDiscount; 
  double grandProfits; 
  double totalCapital; 
  double delegateProfits;
  String? note;
  double loan;

  Invoice({
    this.id,
    this.note,
    required this.customer,
    required this.date,
    required this.delegate,
    this.finalPrice = 0,
    this.loan = 0, 
    this.delegateProfits = 0 , 
    this.grandProfits = 0, 
    this.totalCapital = 0, 
    this.totalDiscount = 0
  });
}
