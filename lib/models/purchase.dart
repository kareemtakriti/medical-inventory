import 'package:medical_inventory/models/supplier.dart';

class Purchase {
  int? id;
  DateTime date; 
  Supplier supplier; 
  double finalCost;
  double loan;

  Purchase({
    this.id, 
    required this.date, 
    required this.finalCost, 
    required this.loan, 
    required this.supplier
  });
}