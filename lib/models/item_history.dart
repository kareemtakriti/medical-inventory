class ItemHistory {
  int quantity;
  double itemPrice;
  String name;
  String doctor;
  DateTime date;
  ItemHistory({
    required this.date,
    required this.doctor,
    required this.itemPrice,
    required this.name,
    required this.quantity,
  });
}
