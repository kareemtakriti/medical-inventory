import 'package:medical_inventory/sqldb.dart';

class DataAnalysisController {
  final Sqldb _db = Sqldb();

  Future<Map<String, double>> getTopCustomers() async {
    Map<String, double> result = {};
    var data = await _db.selectData(
      "SELECT total_invoice , name , doctor, rule FROM customers WHERE total_invoice > 0 ORDER BY total_invoice DESC LIMIT 20",
    );
    for (var element in data) {
      String customerName = "";
      if (int.parse(element['rule'].toString()) == 1) {
        if (element['name'].toString().isNotEmpty) {
          customerName = element['name'].toString();
        } else {
          customerName = element['doctor'].toString();
        }
      } else {
        if (element['doctor'].toString().isNotEmpty) {
          customerName = element['doctor'].toString();
        } else {
          customerName = element['name'].toString();
        }
      }
      result.addAll({customerName: double.parse(element['total_invoice'].toString())});
    }
    return result;
  }

  Future<Map<String, double>> getTopAddress() async {
    Map<String, double> result = {};
    var data = await _db.selectData(
      "SELECT sum(customers_invoices.final_price) as total , address.address_name  FROM customers_invoices , customers , address WHERE customers_invoices.customer_id = customers.id AND customers.address_id = address.id GROUP BY customers.address_id ORDER BY total DESC LIMIT 20",
    );
    for (var element in data) {
      result.addAll({
        element['address_name'].toString(): double.parse(element['total'].toString()),
      });
    }
    return result;
  }

  Future<List<Map<DateTime, double>>> getProfitsAndGrandProfitsLog() async {
    List<Map<DateTime, double>> result = [{}, {}];
    var data = await _db.selectData(
      "SELECT sum(customers_invoices.final_price) as totalProfits , sum(grand_profit) as totalGrandProfits , date FROM customers_invoices  GROUP BY date",
    );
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

  Future<double> getTodayProfits() async {
    var data = await _db.selectData(
      "SELECT sum(final_price) as totalProfits  FROM customers_invoices WHERE date = '${DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)}'",
    );

    try {
      return double.parse(data.first['totalProfits'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getTodayGrandProfits() async {
    var data = await _db.selectData(
      "SELECT sum(grand_profit) as totalGrandProfits  FROM customers_invoices WHERE date = '${DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)}'",
    );

    try {
      return double.parse(data.first['totalGrandProfits'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getWeekProfits() async {
    DateTime weekStart = _mostRecentWeekday(DateTime.now(), 6);
    DateTime weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
    var data = await _db.selectData(
      "SELECT sum(final_price) as totalProfits FROM customers_invoices WHERE date >= '$weekStart' AND date <= '${DateTime(weekEnd.year, weekEnd.month, weekEnd.day, 23, 59, 59)}'",
    );
    try {
      return double.parse(data.first['totalProfits'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getWeekGrandProfits() async {
    DateTime weekStart = _mostRecentWeekday(DateTime.now(), 6);
    DateTime weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
    var data = await _db.selectData(
      "SELECT sum(grand_profit) as totalProfits FROM customers_invoices WHERE date >= '$weekStart' AND date <= '${DateTime(weekEnd.year, weekEnd.month, weekEnd.day, 23, 59, 59)}'",
    );
    try {
      return double.parse(data.first['totalProfits'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getMonthProfits() async {
    var data = await _db.selectData(
      "SELECT sum(final_price) as total FROM customers_invoices WHERE date like '${DateTime(DateTime.now().year, DateTime.now().month).toString().substring(0, 7)}%';",
    );
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getMonthGrandProfits() async {
    var data = await _db.selectData(
      "SELECT sum(grand_profit) as total FROM customers_invoices WHERE date like '${DateTime(DateTime.now().year, DateTime.now().month).toString().substring(0, 7)}%';",
    );
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getYearProfits() async {
    var data = await _db.selectData(
      "SELECT sum(final_price) as total FROM customers_invoices WHERE date like '${DateTime(DateTime.now().year, DateTime.now().month).toString().substring(0, 4)}%';",
    );
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getYearGrandProfits() async {
    var data = await _db.selectData(
      "SELECT sum(grand_profit) as total FROM customers_invoices WHERE date like '${DateTime(DateTime.now().year, DateTime.now().month).toString().substring(0, 4)}%';",
    );
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getProfits() async {
    var data = await _db.selectData("SELECT sum(final_price) as total FROM customers_invoices");
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> getGrandProfits() async {
    var data = await _db.selectData("SELECT sum(grand_profit) as total FROM customers_invoices");
    try {
      return double.parse(data.first['total'].toString());
    } catch (e) {
      return 0;
    }
  }

  Future<double> _getTotalCostsPayments({DateTime? start, DateTime? end}) async {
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

  Future<double> getTodayTotalCostsPayments() async {
    DateTime todayStart = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    return (await getTodayGrandProfits()) -
        (await _getTotalCostsPayments(start: todayStart, end: todayStart));
  }

  Future<double> getWeekTotalCostsPayments() async {
    DateTime weekStart = _mostRecentWeekday(DateTime.now(), 6);
    DateTime weekEnd = DateTime(weekStart.year, weekStart.month, weekStart.day + 6);
    return (await getWeekGrandProfits()) -
        (await _getTotalCostsPayments(start: weekStart, end: weekEnd));
  }

  Future<double> getMonthTotalCostsPayments() async {
    DateTime startDay = DateTime(DateTime.now().year, DateTime.now().month, 1);
    DateTime endDay = DateTime(DateTime.now().year, DateTime.now().month + 1, 0);
    return (await getMonthGrandProfits()) -
        (await _getTotalCostsPayments(start: startDay, end: endDay));
  }

  Future<double> getYearTotalCostsPayments() async {
    DateTime startDay = DateTime(DateTime.now().year, 1, 1);
    DateTime endDay = DateTime(DateTime.now().year, 12, 31);
    return (await getYearGrandProfits()) -
        (await _getTotalCostsPayments(start: startDay, end: endDay));
  }

  DateTime _mostRecentWeekday(DateTime date, int weekday) =>
      DateTime(date.year, date.month, date.day - (date.weekday - weekday) % 7);
}
