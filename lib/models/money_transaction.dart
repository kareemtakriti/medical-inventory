class MoneyTransaction {
  int? id;
  double amount;
  bool isFromBenfits;
  DateTime date;
  double currentCaputal;
  double currentBenefits;
  String? note;
  int transactionType;
  int? idReference;
  MoneyTransaction({
    this.id, 
    this.idReference, 
    this.note, 
    required this.amount,
    required this.currentBenefits, 
    required this.currentCaputal, 
    required this.date, 
    required this.isFromBenfits, 
    required this.transactionType,
  });
}