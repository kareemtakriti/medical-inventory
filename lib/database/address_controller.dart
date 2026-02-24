import 'package:medical_inventory/database/abstract_controller.dart';
import 'package:medical_inventory/models/address.dart';

class AddressController extends AbstractController<Address> {
  @override
  Future<List<Address>> getAll() async {
    List<Map<String, Object?>> data = await db.selectData("SELECT * FROM 'address'");
    List<Address> result = [];
    for (var element in data) {
      result.add(
        Address(
          id: int.parse(element['id'].toString()),
          addressName: element['address_name'].toString(),
          governorate: element['governorate'].toString(),
        ),
      );
    }
    return result;
  }

  @override
  Future<Address?> get(int id) async {
    List<Map<String, Object?>> data = await db.selectData("SELECT * FROM 'address' WHERE id = $id");
    Address? result;
    if (data.isNotEmpty) {
      result = Address(
        id: int.parse(data.first['id'].toString()),
        addressName: data.first['address_name'].toString(),
        governorate: data.first['governorate'].toString(),
      );
    }
    return result;
  }

  @override
  Future<int> insert(Address data) async {
    return await db.insertData(
      "INSERT INTO address(governorate,address_name) VALUES ('${data.governorate}','${data.addressName}')",
    );
  }

  @override
  Future<int> update(Address data) async {
    return await db.updateData(
      "UPDATE address SET governorate = '${data.governorate}', address_name = '${data.addressName}' WHERE id = ${data.id}",
    );
  }

  @override
  Future<int> delete(int id) async {
    return await db.deleteData("DELETE FROM address WHERE id = $id");
  }

  Future<List<Address>> search(String q) async {
    List<Map<String, Object?>> data = await db.selectData(
      "SELECT * FROM 'address' WHERE address_name LIKE '%$q%'",
    );
    List<Address> result = [];
    for (var element in data) {
      result.add(
        Address(
          id: int.parse(element['id'].toString()),
          addressName: element['address_name'].toString(),
          governorate: element['governorate'].toString(),
        ),
      );
    }
    return result;
  }

  Future<List<String>> getGovernorate() async {
    List<Map<String, Object?>> data = await db.selectData(
      "SELECT governorate FROM  'address' GROUP BY governorate",
    );
    List<String> result = [];
    for (var element in data) {
      result.add(element['governorate'].toString());
    }
    return result;
  }

  Future<List<Address>> getgetGovernorateAddress(String governorate) async {
    List<Map<String, Object?>> data = await db.selectData(
      "SELECT * FROM 'address' WHERE governorate = '$governorate' ORDER BY address_name",
    );
    List<Address> result = [];
    for (var element in data) {
      result.add(
        Address(
          id: int.parse(element['id'].toString()),
          addressName: element['address_name'].toString(),
          governorate: element['governorate'].toString(),
        ),
      );
    }
    return result;
  }

  Future<int> getAdressDelegatesNumber(int addressId) async {
    var data = await db.selectData(
      "SELECT count(*) as total FROM delegates_adress WHERE address_id = $addressId",
    );
    return int.parse(data.first['total'].toString());
  }

  Future<Map<int, double>> getAdressCustomersNumber(int addressId) async {
    var addresCustomersCount = await db.selectData(
      "SELECT count(*) as total FROM customers WHERE address_id = $addressId",
    );

    var allCustomersCount = await db.selectData("SELECT count(*) as total FROM customers");
    int allCustomers = int.parse(allCustomersCount.first['total'].toString());
    int addresCustomers = int.parse(addresCustomersCount.first['total'].toString());
    return {addresCustomers: ((addresCustomers * 100) / allCustomers)};
  }

  Future<Map<double, double>> getAddressProfits(int addressId) async {
    var totalAddressProfits = await db.selectData(
      "SELECT sum(customers_invoices.final_price) as total FROM customers_invoices , customers WHERE customers_invoices.customer_id = customers.id AND customers.address_id = $addressId",
    );
    var totalProfits = await db.selectData(
      "SELECT sum(final_price) as total FROM customers_invoices",
    );

    double addressProfits = 0;
    double profits = 0;
    try {
      addressProfits = double.parse(totalAddressProfits.first['total'].toString());
    } catch (e) {
      addressProfits = 0;
    }

    try {
      profits = double.parse(totalProfits.first['total'].toString());
    } catch (e) {
      profits = 0;
    }

    return {addressProfits: ((addressProfits * 100) / profits)};
  }

  Future<Map<double, double>> getAddressGrandProfits(int addressId) async {
    var totalAddressProfits = await db.selectData(
      "SELECT sum(customers_invoices.grand_profit) as total FROM customers_invoices , customers WHERE customers_invoices.customer_id = customers.id AND customers.address_id = $addressId",
    );
    var totalProfits = await db.selectData(
      "SELECT sum(grand_profit) as total FROM customers_invoices",
    );

    double addressProfits = 0;
    double profits = 0;
    try {
      addressProfits = double.parse(totalAddressProfits.first['total'].toString());
    } catch (e) {
      addressProfits = 0;
    }

    try {
      profits = double.parse(totalProfits.first['total'].toString());
    } catch (e) {
      profits = 0;
    }

    return {addressProfits: ((addressProfits * 100) / profits)};
  }

  Future<Map<DateTime, double>> getAdressProfitsLog(int addressId) async {
    Map<DateTime, double> result = {};
    var data = await db.selectData(
      "SELECT sum(customers_invoices.final_price) as total , customers_invoices.date FROM customers_invoices , customers WHERE customers_invoices.customer_id = customers.id AND customers.address_id = $addressId GROUP BY customers_invoices.date",
    );
    for (var element in data) {
      result.addAll({
        DateTime.parse(element['date'].toString()): double.parse(element['total'].toString()),
      });
    }
    return result;
  }

  Future<Map<String, double>> getTopItemsInAddress(int addressId) async {
    Map<String, double> result = {};
    var data = await db.selectData(
      "SELECT sum(customer_invoice_items.quantity) as total , items.name FROM customer_invoice_items , items , customers_invoices , customers WHERE customer_invoice_items.invoice_id = customers_invoices.id AND customers_invoices.customer_id = customers.id AND customers.address_id = $addressId AND customer_invoice_items.item_id = items.id GROUP BY items.id ORDER BY total LIMIT 10",
    );

    for (var element in data) {
      result.addAll({element['name'].toString(): double.parse(element['total'].toString())});
    }
    return result;
  }

  Future<Map<String, double>> getTopCustomersInAddress(int addressId) async {
    Map<String, double> result = {};
    var data = await db.selectData(
      "SELECT total_invoice ,rule , name , doctor FROM customers WHERE customers.address_id = $addressId AND total_invoice > 0 GROUP BY id ORDER BY total_invoice  LIMIT 10",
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
}
