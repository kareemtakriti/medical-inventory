import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/database/suppliers_controller.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/models/purchase.dart';
import 'package:medical_inventory/models/purchase_item.dart';
import 'package:medical_inventory/models/supplier.dart';
import 'package:medical_inventory/sqldb.dart';

class PurchasesController {
  final Sqldb _db = Sqldb();

  Future<Purchase> get(int id) async {
    SuppliersController suppliersController = SuppliersController();
    List<Map<String, Object?>> purchaseData = await _db.selectQuery(
      "purchases",
      where: "id = ?",
      whereArgs: [id],
    );
    return _parse(purchaseData.first, await suppliersController.getAll(limit: 4999));
  }

  Future<int> insert({required Purchase data, required List<PurchaseItem> items}) async {
    ItemsController itemsController = ItemsController();
    int result = await _db.insertData('''
      INSERT INTO purchases(
      date,
      supplier_id,
      final_cost,
      loan
      )
      VALUES 
      ('${data.date}',
      ${data.supplier.id},
      ${data.finalCost},
      ${data.loan}
      )
    ''');

    await _db.updateMap(
      table: "suppliers",
      values: {
        "total_purchases": data.supplier.totalPurchases + data.finalCost,
        "total_loan": data.supplier.totalLoan + data.loan,
        "last_purchases_date": data.date.toString(),
      },
      where: "id = ?",
      whereArgs: [data.supplier.id],
    );
    for (PurchaseItem purchaseItem in items) {
      Item itemData = await itemsController.get(purchaseItem.item.id!);
      await _db.insertMap("purchases_items", {
        "purchase_id": result,
        "item_id": itemData.id,
        "quantity": purchaseItem.quantity,
        "cost": purchaseItem.price,
      });
      await _db.updateMap(
        table: "items",
        values: {"quantity": (itemData.quantity + purchaseItem.quantity)},
        where: "id = ?",
        whereArgs: [itemData.id],
      );
      int isUpdated = await _db.updateData(
        "UPDATE capital_tracker SET quantity = quantity + ${purchaseItem.quantity} WHERE item_id  = ${itemData.id} AND date = '${data.date.toString()}' AND capital_price = ${purchaseItem.price}",
      );
      if (isUpdated == 0) {
        await _db.insertMap("capital_tracker", {
          "item_id": itemData.id,
          "date": data.date.toString(),
          "capital_price": purchaseItem.price,
          "quantity": purchaseItem.quantity,
        });
      }
    }
    return result;
  }

  Future<List<Purchase>> getAll({
    Supplier? supplier,
    DateTime? after,
    DateTime? before,
    int isFullyPaid = 0,
    int offset = 0,
    bool isASC = true,
    String orderBy = 'date',
  }) async {
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        after: after,
        before: before,
        isASC: isASC,
        isCount: false,
        isFullyPaid: isFullyPaid,
        offset: offset * 10,
        orderBy: orderBy,
        supplier: supplier,
      ),
    );
    SuppliersController suppliersController = SuppliersController();
    List<Supplier> suppliersData = await suppliersController.getAll(limit: 4999);
    List<Purchase> result = [];
    for (Map<String, Object?> purchase in data) {
      result.add(_parse(purchase, suppliersData));
    }
    return result;
  }

  Future<int> getAllCount({
    Supplier? supplier,
    DateTime? after,
    DateTime? before,
    int isFullyPaid = 0,
  }) async {
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        after: after,
        before: before,
        isCount: true,
        isFullyPaid: isFullyPaid,
        supplier: supplier,
      ),
    );

    return int.parse(data[0]['count'].toString());
  }

  String _filter({
    Supplier? supplier,
    DateTime? after,
    DateTime? before,
    int isFullyPaid = 0,
    bool isCount = false,
    int offset = 0,
    bool isASC = true,
    String orderBy = 'date',
  }) {
    String query = "";
    if (isCount) {
      query = "SELECT count(*) as count FROM 'purchases'";
    } else {
      query = "SELECT * FROM 'purchases'";
    }

    query = "$query WHERE is_deleted = 0";

    if (supplier != null) {
      query = "$query AND supplier_id = ${supplier.id}";
    }

    if (after != null) {
      query = "$query AND date >= '$after'";
    }

    if (before != null) {
      query = "$query AND date <= '${DateTime(before.year, before.month, before.day)}'";
    }

    if (isFullyPaid == 1) {
      query = "$query AND loan = 0";
    }

    if (isFullyPaid == 2) {
      query = "$query AND loan > 0";
    }

    if (isASC) {
      query = "$query ORDER BY $orderBy ASC";
    } else {
      query = "$query ORDER BY $orderBy DESC";
    }

    query = "$query LIMIT 10 OFFSET $offset";
    return query;
  }

  Purchase _parse(Map<String, Object?> data, List<Supplier> suppliers) {
    Supplier supplierData =
        suppliers
            .where((element) => element.id == int.parse(data['supplier_id'].toString()))
            .toList()
            .first;
    return Purchase(
      date: DateTime.parse(data['date'].toString()),
      finalCost: double.parse(data['final_cost'].toString()),
      loan: double.parse(data['loan'].toString()),
      supplier: supplierData,
      id: int.parse(data['id'].toString()),
    );
  }

  Future<List<PurchaseItem>> getPurchaseItems(Purchase purchaseData) async {
    List<Map<String, Object?>> data = await _db.selectQuery(
      "purchases_items",
      where: "purchase_id = ?",
      whereArgs: [purchaseData.id],
    );
    List<PurchaseItem> result = [];
    for (Map<String, Object?> purchaseItem in data) {
      result.add(await _parsePurchaseItem(purchaseItem));
    }
    return result;
  }

  Future<PurchaseItem> _parsePurchaseItem(Map<String, Object?> data) async {
    ItemsController itemsController = ItemsController();
    Item item = await itemsController.get(int.parse(data['item_id'].toString()));
    return PurchaseItem(
      item: item,
      price: double.parse(data['cost'].toString()),
      quantity: int.parse(data['quantity'].toString()),
      id: int.parse(data['id'].toString()),
    );
  }

  Future<void> pay({
    required Purchase purchaseData,
    required double amount,
    required bool isFromBenefits,
  }) async {
    Map<String, Object?> data = await _db.getLastRow("money_log");
    double currentBenefits = double.parse(data['current_benefits'].toString());
    double currentCapital = double.parse(data['current_capital'].toString());
    await _db.insertMap("money_log", {
      "amount": amount,
      "is_form_benefits": isFromBenefits ? 1 : 0,
      "date": DateTime.now().toString(),
      "current_capital": isFromBenefits ? currentCapital : currentCapital - amount,
      "current_benefits": isFromBenefits ? currentBenefits - amount : currentBenefits,
      "note": "Pay the Supplyer for purchase",
      "transaction_type": 4,
      "id_reference": purchaseData.id,
    });

    await _db.updateMap(
      table: "purchases",
      values: {"loan": purchaseData.loan - amount},
      where: "id = ?",
      whereArgs: [purchaseData.id],
    );
  }

  Future<int> update(Purchase data, List<PurchaseItem> items) async {
    Purchase purchaseData = await get(data.id!);
    ItemsController itemsController = ItemsController();
    List<PurchaseItem> oldItems = await getPurchaseItems(purchaseData);
    for (PurchaseItem purchaseItem in oldItems) {
      Item itemData = await itemsController.get(purchaseItem.item.id!);
      await _db.deleteMap("purchases_items", where: "id = ?", whereArgs: [purchaseItem.id]);
      await _db.updateMap(
        table: "items",
        values: {"quantity": itemData.quantity - purchaseItem.quantity},
        where: "id = ?",
        whereArgs: [itemData.id],
      );
      await _db.updateData(
        "UPDATE capital_tracker SET quantity = quantity - ${purchaseItem.quantity} WHERE item_id  = ${itemData.id} AND date = '${data.date.toString()}' AND capital_price = ${purchaseItem.price}",
      );
    }
    double newFinalCost = 0;
    for (PurchaseItem purchaseItem in items) {
      Item itemData = await itemsController.get(purchaseItem.item.id!);
      newFinalCost = newFinalCost + (purchaseItem.price * purchaseItem.quantity);
      await _db.insertMap("purchases_items", {
        "purchase_id": purchaseData.id,
        "item_id": purchaseItem.item.id,
        "quantity": purchaseItem.quantity,
        "cost": purchaseItem.price,
      });
      await _db.updateMap(
        table: "items",
        values: {"quantity": itemData.quantity + purchaseItem.quantity},
        where: "id = ?",
        whereArgs: [purchaseItem.item.id],
      );
      int isUpdated = await _db.updateData(
        "UPDATE capital_tracker SET quantity = quantity + ${purchaseItem.quantity} WHERE item_id  = ${itemData.id} AND date = '${data.date.toString()}' AND capital_price = ${purchaseItem.price}",
      );
      if (isUpdated == 0) {
        await _db.insertMap("capital_tracker", {
          "item_id": itemData.id,
          "date": data.date.toString(),
          "capital_price": purchaseItem.price,
          "quantity": purchaseItem.quantity,
        });
      }
    }

    await _db.updateMap(
      table: "purchases",
      values: {
        "supplier_id": purchaseData.supplier.id,
        "date": purchaseData.date.toString(),
        "final_cost": newFinalCost,
        "loan": purchaseData.loan - (purchaseData.finalCost - newFinalCost),
      },
      where: "id = ?",
      whereArgs: [purchaseData.id],
    );

    SuppliersController suppliersController = SuppliersController();
    Supplier supplierData = await suppliersController.get(purchaseData.supplier.id!);
    await _db.updateMap(
      table: "suppliers",
      values: {
        "total_purchases": supplierData.totalPurchases - (purchaseData.finalCost - newFinalCost),
        "total_loan": supplierData.totalLoan - (purchaseData.finalCost - newFinalCost),
      },
      where: "id = ?",
      whereArgs: [purchaseData.supplier.id],
    );
    return 0;
  }

  Future<void> delete(Purchase data) async {
    //1. return all payment to penefits - to capital
    final MoneyLogContoller moneyController = MoneyLogContoller();
    List<MoneyTransaction> purchasePayments = await moneyController.getPurchasePaymentsLog(data);
    for (MoneyTransaction purchasePayment in purchasePayments) {
      if (purchasePayment.transactionType == 4) {
        await moneyController.retuenPurchasePayment(purchasePayment);
      }
    }
    //2. remove the items quantitys
    List<PurchaseItem> purchaseItemsData = await getPurchaseItems(data);
    for (PurchaseItem purchaseItem in purchaseItemsData) {
      await _db.updateMap(
        table: "items",
        values: {"quantity": purchaseItem.item.quantity - purchaseItem.quantity},
        where: "id = ?",
        whereArgs: [purchaseItem.item.id],
      );
      await _db.updateData(
        "UPDATE capital_tracker SET quantity = quantity - ${purchaseItem.quantity} WHERE item_id  = ${purchaseItem.item.id} AND date = '${data.date.toString()}' AND capital_price = ${purchaseItem.price}",
      );
    }
    //3. upadte suppliers
    await _db.updateMap(
      table: "suppliers",
      values: {
        "total_purchases": data.supplier.totalPurchases - data.finalCost,
        "total_loan": data.supplier.totalLoan - data.loan,
      },
      where: "id = ?",
      whereArgs: [data.supplier.id],
    );
    //4. delete purshase
    await _db.updateMap(
      table: "purchases",
      values: {"is_deleted": 1},
      where: "id =?",
      whereArgs: [data.id],
    );
  }
}
