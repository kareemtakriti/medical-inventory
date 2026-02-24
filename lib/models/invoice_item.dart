import 'package:medical_inventory/models/item.dart';

class InvoiceItem {
  int? id;
  Item item;
  int? invoiceId;
  int quantity;
  double itemPrice;
  double capitalCost;
  DateTime? capitalDate;
  InvoiceItem({
    this.id,
    this.invoiceId,
    required this.item,
    required this.itemPrice,
    required this.quantity,
    required this.capitalCost, 
    this.capitalDate,
  });
}
