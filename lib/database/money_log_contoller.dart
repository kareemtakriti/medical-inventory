import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/database/invoices_controller.dart';
import 'package:medical_inventory/database/purchases_controller.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/sqldb.dart';

class MoneyLogContoller {
  final Sqldb _db = Sqldb();

  MoneyTransaction _parse(Map<String, Object?> data) {
    return MoneyTransaction(
      amount: double.parse(data['amount'].toString()),
      currentBenefits: double.parse(data['current_benefits'].toString()),
      currentCaputal: double.parse(data['current_capital'].toString()),
      date: DateTime.parse(data['date'].toString()),
      isFromBenfits: int.parse(data['is_form_benefits'].toString()) == 1,
      transactionType: int.parse(data['transaction_type'].toString()),
      id: int.parse(data['id'].toString()),
      idReference: data['id_reference'] != null ? int.parse(data['id_reference'].toString()) : null,
      note: data['note'].toString(),
    );
  }

  Future<MoneyTransaction> getLast() async {
    return _parse(await _db.getLastRow("money_log"));
  }

  //purchases :
  Future<void> payPurchase({
    required double amount,
    bool isFromBenefits = true,
    required DateTime date,
    String? note,
    required Purchase purchase,
  }) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    if (isFromBenefits) {
      newBenefits = newBenefits - amount;
    } else {
      newCapital = newCapital - amount;
    }
    await _db.insertMap("money_log", {
      "amount": amount,
      "is_form_benefits": isFromBenefits ? 1 : 0,
      "date": date.toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note": note ?? "عملية دفع للمورد ${purchase.supplier.name} , للفاتورة رقم ${purchase.id}",
      "transaction_type": 4,
      "id_reference": purchase.id,
    });

    await _db.updateData("UPDATE purchases set loan = loan - $amount WHERE id = ${purchase.id}");

    await _db.updateData(
      "UPDATE suppliers set total_loan = total_loan - $amount WHERE id = ${purchase.supplier.id}",
    );
  }

  Future<void> retuenPurchasePayment(MoneyTransaction data) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    final PurchasesController purchasesController = PurchasesController();
    Purchase purchaseData = await purchasesController.get(data.idReference!);
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    if (data.isFromBenfits) {
      newBenefits = newBenefits + data.amount;
    } else {
      newCapital = newCapital + data.amount;
    }
    await _db.insertMap("money_log", {
      "amount": data.amount,
      "is_form_benefits": data.isFromBenfits ? 1 : 0,
      "date": DateTime.now().toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note":
          "عملية اعادة الدفعة من المورد ${purchaseData.supplier.name} للدفعة بتاريخ ${data.date}",
      "transaction_type": 7,
      "id_reference": data.idReference,
    });

    await _db.updateMap(
      table: "purchases",
      values: {"loan": purchaseData.loan + data.amount},
      where: "id = ?",
      whereArgs: [data.idReference],
    );
    await _db.updateMap(
      table: "suppliers",
      values: {"total_loan": purchaseData.supplier.totalLoan + data.amount},
      where: "id = ?",
      whereArgs: [purchaseData.supplier.id],
    );
    await _db.deleteMap("money_log", where: "id = ?", whereArgs: [data.id]);
  }

  Future<List<MoneyTransaction>> getPurchasePaymentsLog(Purchase data) async {
    List<MoneyTransaction> result = [];
    List<Map<String, Object?>> moneyLogData = await _db.selectData(
      "SELECT * FROM money_log WHERE (transaction_type = 4 OR transaction_type = 7) AND id_reference = ${data.id} ORDER BY date DESC",
    );
    for (Map<String, Object?> moneyTransaction in moneyLogData) {
      result.add(_parse(moneyTransaction));
    }
    return result;
  }

  //invoices :
  Future<void> payInvoice({
    required double amount,
    required DateTime date,
    String? note,
    required Invoice invoice,
  }) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    newBenefits += amount;
    await _db.insertMap("money_log", {
      "amount": amount,
      "is_form_benefits": 1,
      "date": date.toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note":
          note ??
          "عملية دفع العميل للمستودع ${invoice.customer.name ?? invoice.customer.doctorName} , للفاتورة رقم ${invoice.id}",
      "transaction_type": 1,
      "id_reference": invoice.id,
    });
    double totalLoan = 0;
    var customerData = await CustomersController().get(invoice.customer.id!);
    if (customerData != null) {
      totalLoan =  customerData.totalLoan - invoice.loan;
    }
    if (amount < invoice.loan && totalLoan < 0) {
      if ((amount + totalLoan) >= invoice.loan) {
        await _db.updateData(
          "UPDATE customers_invoices set loan = loan - ${invoice.loan} WHERE id = ${invoice.id}",
        );
      } else {
        await _db.updateData(
          "UPDATE customers_invoices set loan = loan - ${amount + totalLoan.abs()} WHERE id = ${invoice.id}",
        );
      }
    } else {
      await _db.updateData(
        "UPDATE customers_invoices set loan = loan - $amount WHERE id = ${invoice.id}",
      );
    }
    await _db.updateData(
      "UPDATE customers set total_loan = total_loan - $amount WHERE id = ${invoice.customer.id}",
    );
  }

  Future<void> retuenInvoicePayment(MoneyTransaction data) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    newBenefits -= data.amount;
    await _db.insertMap("money_log", {
      "amount": data.amount,
      "is_form_benefits": 1,
      "date": DateTime.now().toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note": "عملية إعادة الدفعة للعميل للفاتورة رقم ${data.idReference}",
      "transaction_type": 2,
      "id_reference": data.idReference,
    });
    var invoiceData = await InvoicesController().get(data.idReference!);
    await _db.updateData(
      "UPDATE customers_invoices set loan = loan + ${data.amount} WHERE id = ${invoiceData.id}",
    );
    await _db.updateData(
      "UPDATE customers set total_loan = total_loan + ${data.amount} WHERE id = ${invoiceData.customer.id}",
    );
    await _db.deleteMap("money_log", where: "id = ?", whereArgs: [data.id]);
  }

  Future<List<MoneyTransaction>> getInvoicePaymentsLog(Invoice data) async {
    List<MoneyTransaction> result = [];
    List<Map<String, Object?>> moneyLogData = await _db.selectData(
      "SELECT * FROM money_log WHERE (transaction_type = 1 OR transaction_type = 2) AND id_reference = ${data.id} ORDER BY date DESC",
    );
    for (Map<String, Object?> moneyTransaction in moneyLogData) {
      result.add(_parse(moneyTransaction));
    }
    return result;
  }

  //delegate :
  Future<void> payDelegate({
    required double amount,
    bool isFromBenefits = true,
    required DateTime date,
    String? note,
    required Delegate delegate,
  }) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    if (isFromBenefits) {
      newBenefits = newBenefits - amount;
    } else {
      newCapital = newCapital - amount;
    }
    await _db.insertMap("money_log", {
      "amount": amount,
      "is_form_benefits": isFromBenefits ? 1 : 0,
      "date": date.toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note": note ?? "عملية دفع للمندوب ${delegate.name}",
      "transaction_type": 6,
      "id_reference": delegate.id,
    });

    await _db.updateData("UPDATE delegates set loan = loan - $amount WHERE id = ${delegate.id}");
  }

  Future<void> reternDelegatePayment(MoneyTransaction data) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    Delegate? delegateData = await DelegatesController().get(data.idReference!);
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    if (data.isFromBenfits) {
      newBenefits = newBenefits + data.amount;
    } else {
      newCapital = newCapital + data.amount;
    }
    await _db.insertMap("money_log", {
      "amount": data.amount,
      "is_form_benefits": data.isFromBenfits ? 1 : 0,
      "date": DateTime.now().toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note": "للدفعة بتاريخ ${data.date} ${delegateData!.name} عملية اعادة الدفعة من المندوب",
      "transaction_type": 8,
      "id_reference": data.idReference,
    });

    await _db.updateData(
      "UPDATE delegates set loan = loan + ${data.amount} WHERE id = ${data.idReference}",
    );
    await _db.deleteMap("money_log", where: "id = ?", whereArgs: [data.id]);
  }

  Future<List<MoneyTransaction>> getDelegatePaymentsLog(Delegate data) async {
    List<MoneyTransaction> result = [];
    List<Map<String, Object?>> moneyLogData = await _db.selectData(
      "SELECT * FROM money_log WHERE (transaction_type = 6 OR transaction_type = 8) AND id_reference = ${data.id} ORDER BY date DESC",
    );
    for (Map<String, Object?> moneyTransaction in moneyLogData) {
      result.add(_parse(moneyTransaction));
    }
    return result;
  }

  Future<List<MoneyTransaction>> getAll({
    required List<int> transactionsTypes,
    int offset = 0,
    DateTime? after,
    DateTime? before,
    double? moreThan,
    double? lessThan,
  }) async {
    List<MoneyTransaction> result = [];
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        transactionsTypes: transactionsTypes,
        after: after,
        before: before,
        isCount: false,
        lessThan: lessThan,
        moreThan: moreThan,
        offset: offset * 10,
      ),
    );

    for (var element in data) {
      result.add(_parse(element));
    }
    return result;
  }

  Future<int> getAllCount({
    required List<int> transactionsTypes,
    DateTime? after,
    DateTime? before,
    double? moreThan,
    double? lessThan,
  }) async {
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        transactionsTypes: transactionsTypes,
        isCount: true,
        after: after,
        before: before,
        lessThan: lessThan,
        moreThan: moreThan,
      ),
    );

    return int.parse(data.first['count'].toString());
  }

  String _filter({
    bool isCount = false,
    required List<int> transactionsTypes,
    int offset = 0,
    DateTime? after,
    DateTime? before,
    double? moreThan,
    double? lessThan,
  }) {
    String query = "";
    if (isCount) {
      query = "SELECT count(*) as count FROM money_log WHERE id != 1";
    } else {
      query = "SELECT * FROM money_log WHERE id != 1";
    }
    if (transactionsTypes.isNotEmpty) {
      query =
          "$query AND (transaction_type = ${transactionsTypes[0]} OR transaction_type = ${transactionsTypes[1]})";
    }
    if (after != null) {
      query = "$query AND date >= '$after'";
    }

    if (before != null) {
      query = "$query AND date <= '${DateTime(before.year, before.month, before.day, 23, 59, 59)}'";
    }

    if (moreThan != null) {
      query = "$query AND amount >= $moreThan";
    }

    if (lessThan != null) {
      query = "$query AND amount <= $lessThan";
    }

    query = "$query ORDER BY date DESC";
    query = "$query LIMIT 10 OFFSET $offset";
    return query;
  }

  Future<double> getallItemsCapital() async {
    List<Map<String, Object?>> data = await _db.selectData(
      "SELECT sum(capital_price * quantity) as result FROM capital_tracker",
    );
    double total = 0;
    try {
      total = double.parse(data.first['result'].toString());
    } catch (e) {
      total = 0;
    }
    return total;
  }

  Future<void> addMoneyToCapital(double amount, {String? note}) async {
    MoneyTransaction last = await getLast();
    await _db.insertMap("money_log", {
      "amount": amount,
      "is_form_benefits": 0,
      "date": DateTime.now().toString(),
      "current_capital": last.currentCaputal + amount,
      "current_benefits": last.currentBenefits,
      "note": note ?? "إضافة المدير مبلغ للراس المال الكاش",
      "transaction_type": 3,
    });
  }

  Future<void> withdrawMoney({
    required double amount,
    required isFromCapital,
    required int type,
    String? note,
  }) async {
    MoneyTransaction last = await getLast();
    await _db.insertMap("money_log", {
      "amount": amount,
      "is_form_benefits": isFromCapital ? 0 : 1,
      "date": DateTime.now().toString(),
      "current_capital": isFromCapital ? last.currentCaputal - amount : last.currentCaputal,
      "current_benefits": isFromCapital ? last.currentBenefits : last.currentBenefits - amount,
      "note": (note == null || note.isEmpty) ? "سحب المدير من المستودع" : note,
      "transaction_type": type, //5 or 9
    });
  }

  Future<double> getOnInventoryLoan() async {
    List<Map<String, Object?>> delegatesLoan = await _db.selectData(
      "SELECT sum(loan) as total FROM delegates",
    );
    List<Map<String, Object?>> suppliersLoan = await _db.selectData(
      "SELECT sum(total_loan) as total FROM suppliers",
    );

    double totalDelegatesLoan = 0;
    try {
      totalDelegatesLoan = double.parse(delegatesLoan.first['total'].toString());
    } catch (e) {
      totalDelegatesLoan = 0;
    }
    double totalSuppliersLoan = 0;
    try {
      totalSuppliersLoan = double.parse(suppliersLoan.first['total'].toString());
    } catch (e) {
      totalSuppliersLoan = 0;
    }

    return totalDelegatesLoan + totalSuppliersLoan;
  }

  Future<double> getForInventoryLoan() async {
    List<Map<String, Object?>> customersLoan = await _db.selectData(
      "SELECT sum(total_loan) as total FROM customers",
    );

    double totalLoan = 0;
    try {
      totalLoan = double.parse(customersLoan.first['total'].toString());
    } catch (e) {
      totalLoan = 0;
    }
    return totalLoan;
  }

  Future<Map<String, double>> getOnInventoryLoanDetails() async {
    List<Map<String, Object?>> delegatesLoan = await _db.selectData(
      "SELECT sum(loan) as total FROM delegates",
    );
    List<Map<String, Object?>> suppliersLoan = await _db.selectData(
      "SELECT sum(total_loan) as total FROM suppliers",
    );
    double totalDelegatesLoan = 0;
    try {
      totalDelegatesLoan = double.parse(delegatesLoan.first['total'].toString());
    } catch (e) {
      totalDelegatesLoan = 0;
    }
    double totalSuppliersLoan = 0;
    try {
      totalSuppliersLoan = double.parse(suppliersLoan.first['total'].toString());
    } catch (e) {
      totalSuppliersLoan = 0;
    }
    return {"delegatesLoan": totalDelegatesLoan, "suppliersLoan": totalSuppliersLoan};
  }

  Future<Map<String, double>> getForInventoryLoanDetails() async {
    List<Map<String, Object?>> pharmaciesLoan = await _db.selectData(
      "SELECT sum(total_loan) as total FROM customers WHERE rule = 1",
    );
    List<Map<String, Object?>> doctorsLoan = await _db.selectData(
      "SELECT sum(total_loan) as total FROM customers WHERE rule = 2",
    );
    double totalPharmaciesLoan = 0;
    try {
      totalPharmaciesLoan = double.parse(pharmaciesLoan.first['total'].toString());
    } catch (e) {
      totalPharmaciesLoan = 0;
    }
    double totalDoctorsLoan = 0;
    try {
      totalDoctorsLoan = double.parse(doctorsLoan.first['total'].toString());
    } catch (e) {
      totalDoctorsLoan = 0;
    }
    return {"pharmaciesLoan": totalPharmaciesLoan, "doctorsLoan": totalDoctorsLoan};
  }

  Future<void> reternCostsPayment(MoneyTransaction data) async {
    MoneyTransaction lastTransaction = _parse(await _db.getLastRow("money_log"));
    double newCapital = lastTransaction.currentCaputal;
    double newBenefits = lastTransaction.currentBenefits;
    if (data.isFromBenfits) {
      newBenefits = newBenefits + data.amount;
    } else {
      newCapital = newCapital + data.amount;
    }
    await _db.insertMap("money_log", {
      "amount": data.amount,
      "is_form_benefits": data.isFromBenfits ? 1 : 0,
      "date": DateTime.now().toString(),
      "current_capital": newCapital,
      "current_benefits": newBenefits,
      "note": "(إعادة الدفعة) ${data.note}",
      "transaction_type": 10,
    });

    await _db.deleteMap("money_log", where: "id = ?", whereArgs: [data.id]);
  }

  Future<void> returnTransaction(MoneyTransaction data) async {
    switch (data.transactionType) {
      case 1:
        await retuenInvoicePayment(data);
        break;
      case 4:
        await retuenPurchasePayment(data);
        break;
      case 6:
        await reternDelegatePayment(data);
        break;
      case 9:
        await reternCostsPayment(data);
        break;
      default:
    }
  }

  Future<List<MoneyTransaction>> getCustomersMoneyLog(int customerId) async {
    List<MoneyTransaction> result = [];
    var data = await _db.selectData(
      "SELECT money_log .* FROM money_log , customers_invoices WHERE (money_log.transaction_type = 1  OR money_log.transaction_type = 2) AND money_log.id_reference = customers_invoices.id AND customers_invoices.customer_id = $customerId ORDER BY money_log.date DESC",
    );
    for (var element in data) {
      result.add(_parse(element));
    }
    return result;
  }

  Future<List<MoneyTransaction>> getSupplierMoneyLog(int supplierId) async {
    List<MoneyTransaction> result = [];
    var data = await _db.selectData(
      "SELECT money_log.* FROM money_log , purchases WHERE (money_log.transaction_type = 4  OR money_log.transaction_type = 7) AND money_log.id_reference = purchases.id AND purchases.supplier_id = $supplierId ORDER BY money_log.date DESC",
    );
    for (var element in data) {
      result.add(_parse(element));
    }
    return result;
  }

  Future<void> capitalRefound(MoneyTransaction data) async {
    MoneyTransaction last = await getLast();
    if (last.id != data.id) {
      await _db.updateMap(
        table: "money_log",
        values: {"current_capital": last.currentCaputal - data.amount},
        where: "id = ?",
        whereArgs: [last.id],
      );
      await _db.deleteMap("money_log", where: "id = ?", whereArgs: [data.id]);
    } else {
      MoneyTransaction? beforeLast;
      int lastId = last.id!;
      while (beforeLast == null) {
        lastId = lastId - 1;
        List<Map<String, Object?>> beforeLastData = await _db.selectQuery(
          "money_log",
          where: "id = ?",
          whereArgs: [lastId],
        );
        if (beforeLastData.isNotEmpty) {
          beforeLast = _parse(beforeLastData.first);
          Map<String, Object?> newData = {
            "amount": beforeLast.amount,
            "is_form_benefits": beforeLast.isFromBenfits ? 1 : 0,
            "date": beforeLast.date.toString(),
            "current_capital": last.currentCaputal - last.amount,
            "current_benefits": last.currentBenefits,
            "transaction_type": beforeLast.transactionType,
          };
          if (beforeLast.idReference != null) {
            newData.addAll({"id_reference": beforeLast.idReference});
          }
          if (beforeLast.note != null) {
            newData.addAll({"note": beforeLast.note});
          }
          await _db.insertMap("money_log", newData);
          await _db.deleteMap("money_log", where: "id = ?", whereArgs: [last.id]);
          await _db.deleteMap("money_log", where: "id = ?", whereArgs: [beforeLast.id]);
        }
      }
    }
  }
}
