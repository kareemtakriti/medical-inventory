import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/sqldb.dart';

class SuppliersController {
  final Sqldb _db = Sqldb();

  Future<List<Supplier>> getAll({
    String? q,
    String orderBy = 'name',
    int offset = 0,
    bool isASC = true,
    int limit = 10,
  }) async {
    List<Supplier> result = [];
    String query = _filter(q: q, isASC: isASC, offset: offset * 10, orderBy: orderBy, limit: limit);
    List<Map<String, Object?>> data = await _db.selectData(query);
    for (var supplier in data) {
      result.add(_parse(supplier));
    }
    return result;
  }

  Future<Supplier> get(int id) async {
    List<Map<String, Object?>> data = await _db.selectQuery("suppliers", where: "id = ?", whereArgs: [id]); 
    return _parse(data.first);
  }

  String _filter({
    String? q,
    bool isCount = false,
    String orderBy = 'name',
    int offset = 0,
    bool isASC = true,
    required int limit,
  }) {
    String query = "";
    if (isCount) {
      query = "SELECT count(*) as count FROM 'suppliers'";
    } else {
      query = "SELECT * FROM 'suppliers'";
    }

    if (q != null && q.isNotEmpty) {
      query = "$query WHERE name LIKE '%$q%'";
    }

    if (isASC) {
      query = "$query ORDER BY $orderBy ASC";
    } else {
      query = "$query ORDER BY $orderBy DESC";
    }

    query = "$query LIMIT $limit OFFSET $offset";
    return query;
  }

  Supplier _parse(Map<String, Object?> data) {
    DateTime? lastPurchasesDate;
    if (data['last_purchases_date'] == null) {
      lastPurchasesDate = null;
    } else {
      lastPurchasesDate = DateTime.parse(data['last_purchases_date'].toString());
    }
    return Supplier(
      name: data['name'].toString(),
      totalPurchases: double.parse(data['total_purchases'].toString()),
      totalLoan: double.parse(data['total_loan'].toString()),
      id: int.parse(data['id'].toString()),
      lastPurchasesDate: lastPurchasesDate,
      phoneNumber: data['phone_number'].toString(),
    );
  }

  Future<int> update(Supplier data) async {
    return await _db.updateData(
      "UPDATE suppliers SET name = '${data.name}',phone_number = '${data.phoneNumber}' WHERE id = ${data.id}",
    );
  }

  Future<int> getAllCount({String? q}) async {
    String query = _filter(isCount: true, q: q, limit: 4999);
    List<Map<String, Object?>> data = await _db.selectData(query);
    return int.parse(data[0]['count'].toString());
  }

  Future<int> delete(int id) async {
    return await _db.deleteData("DELETE FROM suppliers WHERE id = $id");
  }

  Future<int> insert(Supplier data) async {
    return await _db.insertData('''INSERT INTO suppliers(
      name,
      phone_number
      )
      VALUES (
      '${data.name}',
      '${data.phoneNumber}'
      )''');
  }
}
