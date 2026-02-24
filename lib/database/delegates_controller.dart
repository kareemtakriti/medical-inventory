import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/sqldb.dart';

class DelegatesController {
  final Sqldb _db = Sqldb();

  Future<Delegate?> get(int id) async {
    List<Map<String, Object?>> data = await _db.selectData(
      "SELECT * FROM 'delegates' WHERE id = $id",
    );
    Delegate? result;
    if (data.isNotEmpty) {
      result = await _parse(data.first);
    }
    return result;
  }

  Future<List<Delegate>> getAll({
    String? q,
    List<Address>? address,
    String orderBy = 'name',
    bool isASC = true,
    int offset = 0,
    int limit = 10,
  }) async {
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        address: address,
        isASC: isASC,
        isCount: false,
        offset: offset * 10,
        orderBy: orderBy,
        q: q,
        limit: limit,
      ),
    );
    List<Delegate> result = [];
    for (Map<String, Object?> element in data) {
      result.add(await _parse(element));
    }
    return result;
  }

  Future<int> getAllCount({String? q, List<Address>? address}) async {
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(isCount: true, address: address, q: q),
    );
    return data.length;
  }

  String _filter({
    String? q,
    List<Address>? address,
    String orderBy = 'name',
    bool isASC = true,
    int offset = 0,
    bool isCount = false,
    int limit = 10,
  }) {
    String query = "";
    if (address != null) {
      String addressQuery = "(delegates_adress.address_id = ${address[0].id}";
      for (int i = 1; i < (address.length - 1); i++) {
        addressQuery = "$addressQuery OR delegates_adress.address_id = ${address[i].id}";
      }
      addressQuery = "$addressQuery OR delegates_adress.address_id = ${address.last.id})";
      if (isCount) {
        query =
            "SELECT count(*) as count FROM  delegates,delegates_adress WHERE delegates.id = delegates_adress.delegate_id AND $addressQuery";
      } else {
        query = '''SELECT delegates.*
            FROM delegates,delegates_adress
            WHERE delegates.id = delegates_adress.delegate_id 
            AND $addressQuery''';
      }
    } else {
      if (isCount) {
        query = "SELECT count(*) as count FROM  delegates  WHERE 1";
      } else {
        query = "SELECT * FROM  delegates WHERE 1";
      }
    }

    if (q != null && q.isNotEmpty) {
      query = "$query AND name LIKE '%$q%'";
    }
    query = "$query GROUP BY delegates.id";
    if (isASC) {
      query = "$query ORDER BY $orderBy ASC";
    } else {
      query = "$query ORDER BY $orderBy DESC";
    }

    query = "$query LIMIT $limit OFFSET $offset";
    return query;
  }

  Future<void> insert(Delegate data) async {
    int id = await _db.insertMap("delegates", {
      "name": data.name,
      "phone_number": data.phoneNumber,
      "profit_ratio": data.profitRatio,
    });

    for (Address addressData in data.address) {
      await _db.insertMap("delegates_adress", {"address_id": addressData.id, "delegate_id": id});
    }
  }

  Future<int> update(Delegate data) async {
    List<Address> currentAddress = await _getDelegateAddreses(data.id!);
    for (Address addressData in currentAddress) {
      await _db.deleteMap(
        "delegates_adress",
        where: "address_id = ? AND delegate_id = ?",
        whereArgs: [addressData.id, data.id],
      );
    }

    for (Address addressData in data.address) {
      await _db.insertMap("delegates_adress", {
        "address_id": addressData.id,
        "delegate_id": data.id,
      });
    }

    return await _db.updateMap(
      table: "delegates",
      values: {
        "name": data.name,
        "phone_number": data.phoneNumber,
        "profit_ratio": data.profitRatio,
      },
      where: "id = ?",
      whereArgs: [data.id],
    );
  }

  Future<List<Address>> _getDelegateAddreses(int id) async {
    List<Address> result = [];
    AddressController addtessController = AddressController();
    List<Map<String, Object?>> addresesIds = await _db.selectData(
      "SELECT address_id FROM 'delegates_adress' WHERE delegate_id = $id",
    );
    for (Map<String, Object?> element in addresesIds) {
      Address? temp = await addtessController.get(int.parse(element['address_id'].toString()));
      if (temp != null) {
        result.add(temp);
      }
    }
    return result;
  }

  Future<Delegate> _parse(Map<String, Object?> data) async {
    int totalInvoiceNumber = 0;
    List<Map<String, Object?>> totalInvoiceNumberData = await _db.selectQuery(
      "customers_invoices",
      columns: ["count(*) as count"],
      where: "delegate_id = ?",
      whereArgs: [data['id']],
    );
    DateTime? lastInvoiceDate;
    if (data['last_invoice_date'] != null) {
      lastInvoiceDate = DateTime.parse(data['last_invoice_date'].toString());
    }
    totalInvoiceNumber = int.parse(totalInvoiceNumberData.first['count'].toString());
    List<Address> delegateAddress = await _getDelegateAddreses(int.parse(data['id'].toString()));
    return Delegate(
      id: int.parse(data['id'].toString()),
      profitRatio: double.parse(data['profit_ratio'].toString()),
      name: data['name'].toString(),
      phoneNumber: data['phone_number'].toString(),
      address: delegateAddress,
      totalIvoiceNumber: totalInvoiceNumber,
      lastInvoiceDate: lastInvoiceDate,
      totalInvoice: double.parse(data['total_invoice'].toString()),
      totalProfit: double.parse(data['total_profit'].toString()),
      loan: double.parse(data['loan'].toString()),
    );
  }
}
