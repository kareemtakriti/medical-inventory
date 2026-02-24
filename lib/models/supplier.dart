class Supplier {
  int? id;
  String name;
  String? phoneNumber;
  double totalPurchases;
  double totalLoan;
  DateTime? lastPurchasesDate;

  Supplier({
    this.id,
    required this.name,
    this.lastPurchasesDate,
    this.phoneNumber,
    required this.totalPurchases,
    required this.totalLoan,
  });
}
