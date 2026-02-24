class Item {
  int? id;
  String name;
  String? scientificSynthesis;
  double netPrice;
  double publicPrice;
  int quantity;
  int totalSoled;
  double totalGrandProfit;
  double totalProfit;

  Item({
    this.id,
    required this.name,
    required this.netPrice,
    required this.publicPrice,
    required this.quantity,
    this.totalGrandProfit = 0,
    this.totalProfit = 0,
    this.totalSoled = 0,
    this.scientificSynthesis,
  });
}
