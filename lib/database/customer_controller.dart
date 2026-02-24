import 'package:medical_inventory/database/address_controller.dart';
import 'package:medical_inventory/models/address.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/sqldb.dart';

class CustomersController {
  final Sqldb _db = Sqldb();
  Future<int> delete(int id) async {
    return await _db.deleteData("DELETE FROM Customers WHERE id = $id");
  }

  Future<Customer?> get(int id) async {
    List<Map<String, Object?>> data = await _db.selectData(
      "SELECT * FROM 'Customers' WHERE id = $id",
    );
    Customer? result;
    if (data.isNotEmpty) {
      AddressController addressController = AddressController();
      List<Address> address = await addressController.getAll();
      result = _parse(data.first, address: address);
    }
    return result;
  }

  Future<List<Customer>> getAll() async {
    List<Map<String, Object?>> data = await _db.selectData("SELECT * FROM 'Customers'");
    List<Customer> result = [];
    for (var element in data) {
      AddressController addressController = AddressController();
      List<Address> address = await addressController.getAll();
      result.add(_parse(element, address: address));
    }
    return result;
  }

  Future<int> insert(Customer data) async {
    return await _db.insertData('''INSERT INTO Customers(
      rule,
      name,
      doctor,
      phone_number,
      landline_phone,
      address_id, 
      rate
      )
      VALUES (
      ${data.rule},
      '${data.name}',
      '${data.doctorName}',
      '${data.phoneNumber}',
      '${data.landlinePhone}',
      ${data.addressId}, 
      '${data.rate}'
      )''');
  }

  Future<int> update(Customer data) async {
    return await _db.updateData(
      "UPDATE Customers SET name = '${data.name}', doctor = '${data.doctorName}' ,phone_number = '${data.phoneNumber}',landline_phone = '${data.landlinePhone}',address_id = ${data.addressId}, rate = '${data.rate}' WHERE id = ${data.id}",
    );
  }

  Future<List<Customer>> getAllWithFilter({
    String? q,
    List<Address>? addressId,
    int rule = 1,
    String orderBy = 'name',
    bool isASC = true,
    int offset = 0,
    String? rate,
    int limit = 10,
  }) async {
    String query = _filter(
      address: addressId,
      isASC: isASC,
      offset: offset * 10,
      orderBy: orderBy,
      q: q,
      rule: rule,
      rate: rate,
      isCount: false,
      limit: limit,
    );

    List<Map<String, Object?>> data = await _db.selectData(query);
    List<Customer> result = [];
    AddressController addressController = AddressController();
    List<Address> address = await addressController.getAll();
    for (int i = 0; i < data.length; i++) {
      result.add(_parse(data[i], address: address));
    }
    return result;
  }

  String _filter({
    String? q,
    List<Address>? address,
    int rule = 1,
    String orderBy = 'name',
    bool isASC = true,
    String? rate,
    int offset = 0,
    bool isCount = false,
    int limit = 10,
  }) {
    String query = "";

    if (isCount) {
      query = "SELECT count(*) as count FROM 'Customers'";
    } else {
      query = "SELECT * FROM 'Customers'";
    }
    query = "$query WHERE rule = $rule";

    if (address != null) {
      String addressQuery = "(address_id = ${address[0].id}";
      for (int i = 1; i < (address.length - 1); i++) {
        addressQuery = "$addressQuery OR address_id = ${address[i].id}";
      }
      addressQuery = "$addressQuery OR address_id = ${address.last.id})";
      query = "$query AND $addressQuery";
    }
    if (q != null && q.isNotEmpty) {
      query = "$query AND (name LIKE '%$q%' OR doctor LIKE '%$q%')";
    }
    if (rate != null) {
      query = "$query AND rate = '$rate'";
    }
    if (isASC) {
      query = "$query ORDER BY $orderBy ASC";
    } else {
      query = "$query ORDER BY $orderBy DESC";
    }

    query = "$query LIMIT $limit OFFSET $offset";
    return query;
  }

  Future<int> getFilterCount({String? q, List<Address>? addressId, int rule = 1, String? rate}) async {
    String query = _filter(address : addressId, q: q, rule: rule, isCount: true, rate: rate);
    var data = await _db.selectData(query);
    return int.parse(data.first['count'].toString());
  }

  Customer _parse(Map<String, Object?> data, {required List<Address> address}) {
    DateTime? lastInvoiceDate;
    if (data['last_invoice_date'] == null) {
      lastInvoiceDate = null;
    } else {
      lastInvoiceDate = DateTime.parse(data['last_invoice_date'].toString());
    }
    String addressName = "بدون منطقة";
    List<Address> addressData =
        address.where((element) => element.id == int.parse(data['address_id'].toString())).toList();
    if (addressData.isNotEmpty) {
      addressName = addressData.first.addressName;
    }
    return Customer(
      addressId: int.parse(data['address_id'].toString()),
      landlinePhone: data['landline_phone'].toString(),
      name: data['name'].toString(),
      id: int.parse(data['id'].toString()),
      doctorName: data['doctor'].toString(),
      phoneNumber: data['phone_number'].toString(),
      lastInvoiceDate: lastInvoiceDate,
      rule: int.parse(data['rule'].toString()),
      totalInvoice: double.parse(data['total_invoice'].toString()),
      totalLoan: double.parse(data['total_loan'].toString()),
      addressName: addressName,
      rate: data['rate'].toString(),
    );
  }

  Future<Map<String, double>> getTotalCustomersItems(int customerId) async {
    Map<String, double> result = {};
    List<Map<String, Object?>> data = await _db.selectData(
      "SELECT sum(customer_invoice_items.quantity) as total ,items.name FROM customer_invoice_items,customers_invoices,items WHERE   customer_invoice_items.invoice_id = customers_invoices.id AND customers_invoices.customer_id = $customerId AND customer_invoice_items.item_id = items.id GROUP BY items.name",
    );
    for (var element in data) {
      result.addAll({element['name'].toString(): double.parse(element['total'].toString())});
    }
    return result;
  }
}
