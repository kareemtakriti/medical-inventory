class Customer {
  int? id;
  String? name;
  int rule;
  String? doctorName;
  String? phoneNumber;
  String? landlinePhone;
  int addressId;
  double totalInvoice;
  double totalLoan;
  DateTime? lastInvoiceDate;
  String? addressName;
  String? rate;

  Customer({
    this.id,
    required this.addressId,
    this.landlinePhone,
    required this.name,
    this.doctorName,
    this.phoneNumber,
    this.lastInvoiceDate,
    this.rule = 1,
    this.totalInvoice = 0,
    this.totalLoan = 0,
    this.addressName,
    this.rate
  });
}
