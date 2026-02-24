import 'package:medical_inventory/sqldb.dart';

class WarehouseInventoryController {
  final Sqldb _db = Sqldb();

  Future<double> getProfits({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(final_price) as total FROM customers_invoices WHERE 1";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getGrandProfits({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(grand_profit) as total FROM customers_invoices WHERE 1";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTotalDelegatePayments({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(amount) as total FROM money_log WHERE transaction_type = 6";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTotalCostsPayments({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(amount) as total FROM money_log WHERE transaction_type = 9";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTotalPurchases({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(final_cost) as total FROM purchases WHERE 1";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTotalSuppliersPayments({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(amount) as total FROM money_log WHERE transaction_type = 4";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTotalAdminWithdraw({DateTime? start, DateTime? end}) async {
    String q = "SELECT sum(amount) as total FROM money_log WHERE transaction_type = 5";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    var data = await _db.selectData(q);
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<List<Map<DateTime, double>>> getProfitsAndGrandProfitsLog({
    DateTime? start,
    DateTime? end,
  }) async {
    List<Map<DateTime, double>> result = [{}, {}];
    String q =
        "SELECT sum(customers_invoices.final_price) as totalProfits , sum(grand_profit) as totalGrandProfits , date FROM customers_invoices WHERE 1";
    if (start != null) {
      q = "$q AND date >= '$start'";
    }
    if (end != null) {
      q = "$q AND date <= '${DateTime(end.year, end.month, end.day, 23, 59, 59)}'";
    }
    q = '$q GROUP BY date';
    var data = await _db.selectData(q);
    for (var element in data) {
      result[0].addAll({
        DateTime.parse(element['date'].toString()): double.parse(
          element['totalProfits'].toString(),
        ),
      });
      result[1].addAll({
        DateTime.parse(element['date'].toString()): double.parse(
          element['totalGrandProfits'].toString(),
        ),
      });
    }
    return result;
  }
}
