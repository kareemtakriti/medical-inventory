import 'package:medical_inventory/models/item.dart';

class PurchaseItem {
  int? id;
  Item item;
  int quantity;
  double price;
  PurchaseItem({required this.item, required this.price, required this.quantity, this.id });
}
