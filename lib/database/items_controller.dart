import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/item_history.dart';
import 'package:medical_inventory/models/offer.dart';
import 'package:medical_inventory/sqldb.dart';

class ItemsController {
  final Sqldb _db = Sqldb();

  Future<int> insert(Item data) async {
    return await _db.insertData(
      "INSERT INTO items(name,scientific_synthesis,net_price,public_price,quantity) VALUES ('${data.name}','${data.scientificSynthesis}',${data.netPrice} , ${data.publicPrice} , ${data.quantity})",
    );
  }

  Future<int> update(Item data) async {
    return await _db.updateData(
      "UPDATE items SET name = '${data.name}' ,scientific_synthesis = '${data.scientificSynthesis}', net_price = ${data.netPrice} , public_price = ${data.publicPrice} , quantity = ${data.quantity}  WHERE id = ${data.id}",
    );
  }

  Future<Item> get(int id) async {
    List<Map<String, Object?>> data = await _db.selectData("SELECT * FROM 'items' WHERE id = $id");
    return _parse(data.first);
  }

  Future<List<Item>> getAll({
    String? q,
    String orderBy = 'name',
    int offset = 0,
    bool isASC = true,
  }) async {
    String query = _filter(
      isASC: isASC,
      isCount: false,
      offset: offset * 10,
      orderBy: orderBy,
      q: q,
    );
    List<Map<String, Object?>> data = await _db.selectData(query);
    List<Item> result = [];
    for (var item in data) {
      result.add(_parse(item));
    }
    return result;
  }

  String _filter({
    String? q,
    String orderBy = 'name',
    int offset = 0,
    bool isASC = true,
    bool isCount = false,
  }) {
    String query = '';
    if (isCount) {
      query = "SELECT count(*) as count FROM 'items'";
    } else {
      query = "SELECT * FROM 'items'";
    }
    if (q != null && q.isNotEmpty) {
      query = "$query WHERE (name LIKE '%$q%' OR scientific_synthesis LIKE '%$q%')";
    }

    if (isASC) {
      query = "$query ORDER BY $orderBy ASC";
    } else {
      query = "$query ORDER BY $orderBy DESC";
    }

    query = "$query LIMIT 10 OFFSET $offset";
    return query;
  }

  Item _parse(Map<String, Object?> data) {
    return Item(
      name: data['name'].toString(),
      netPrice: double.parse(data['net_price'].toString()),
      publicPrice: double.parse(data['public_price'].toString()),
      quantity: int.parse(data['quantity'].toString()),
      id: int.parse(data['id'].toString()),
      scientificSynthesis: data['scientific_synthesis'].toString(),
      totalGrandProfit: double.parse(data['total_grand_profit'].toString()),
      totalProfit: double.parse(data['total_profit'].toString()),
      totalSoled: int.parse(data['total_soled'].toString()),
    );
  }

  Future<int> getAllCount({String? q}) async {
    String query = _filter(isCount: true, q: q);
    List<Map<String, Object?>> data = await _db.selectData(query);
    return int.parse(data[0]['count'].toString());
  }

  Future<List<Offer>> getOffers({required int itemId}) async {
    List<Offer> result = [];
    String query = "SELECT * FROM gift_offers WHERE item_id = $itemId";
    List<Map<String, Object?>> data = await _db.selectData(query);
    for (var offer in data) {
      result.add(_parseGiftOffer(offer));
    }

    query = "SELECT * FROM discount_offers WHERE item_id = $itemId";

    data = await _db.selectData(query);

    for (var offer in data) {
      result.add(_parseDiscountOffer(offer));
    }
    result.sort();
    return result;
  }

  Offer _parseGiftOffer(Map<String, Object?> data) {
    return Offer(
      itemId: int.parse(data['item_id'].toString()),
      minimumQuantity: int.parse(data['minimum_quan'].toString()),
      isGiftOffer: true,
      id: int.parse(data['id'].toString()),
      giftQuan: int.parse(data['gift_quan'].toString()),
    );
  }

  Offer _parseDiscountOffer(Map<String, Object?> data) {
    return Offer(
      id: int.parse(data['id'].toString()),
      itemId: int.parse(data['item_id'].toString()),
      minimumQuantity: int.parse(data['minimum_quan'].toString()),
      isGiftOffer: false,
      discountPrice: double.parse(data['discount_price'].toString()),
    );
  }

  Future<int> insertOffer(Offer data) async {
    if (data.isGiftOffer) {
      return await _db.insertData(
        "INSERT INTO gift_offers(item_id,minimum_quan,gift_quan) VALUES (${data.itemId},${data.minimumQuantity},${data.giftQuan})",
      );
    } else {
      return await _db.insertData(
        "INSERT INTO discount_offers(item_id,minimum_quan,discount_price) VALUES (${data.itemId},${data.minimumQuantity},${data.discountPrice})",
      );
    }
  }

  Future<int> deletOffer(Offer data) async {
    if (data.isGiftOffer) {
      return await _db.deleteData("DELETE FROM gift_offers WHERE id = ${data.id}");
    } else {
      return await _db.deleteData("DELETE FROM discount_offers WHERE id = ${data.id}");
    }
  }

  Future<int> updateOffer(Offer data) async {
    if (data.isGiftOffer) {
      return await _db.insertData(
        "UPDATE gift_offers SET minimum_quan = ${data.minimumQuantity} ,gift_quan = ${data.giftQuan}  WHERE id = ${data.id}",
      );
    } else {
      return await _db.insertData(
        "UPDATE discount_offers SET minimum_quan = ${data.minimumQuantity} ,discount_price = ${data.discountPrice}  WHERE id = ${data.id}",
      );
    }
  }

  Future<Map<int, double>> getItemCapitalPrice(int itemId, {int offset = 0}) async {
    List<Map<String, Object?>> pricesData = await _db.selectData(
      "SELECT  purchases_items.cost, purchases_items.quantity FROM purchases_items,purchases WHERE  purchases.is_deleted = 0 AND purchases_items.purchase_id = purchases.id   AND purchases_items.item_id = $itemId  ORDER BY purchases.date",
    );

    Item itemData = await get(itemId);
    int quan = 0;
    for (int i = 0; i < pricesData.length; i++) {
      quan += int.parse(pricesData[i]['quantity'].toString());
      if (quan > (itemData.totalSoled + offset)) {
        return {
          quan - (itemData.totalSoled + offset): double.parse(pricesData[i]['cost'].toString()),
        };
      }
    }
    return {0: 0};
  }

  Future<List<InvoiceItem>> getAllCapitalPrices(InvoiceItem data) async {
    List<InvoiceItem> result = [];
    int leftQuantity = data.quantity;
    int priceIndex = 0;
    while (leftQuantity > 0) {
      List<Map<String, Object?>> capitalPricesData = await _db.selectData(
        "SELECT capital_price , date , quantity FROM capital_tracker WHERE item_id = ${data.item.id} ORDER BY date",
      );
      if (priceIndex > (capitalPricesData.length - 1)) {
        return [data];
      }
      if (int.parse(capitalPricesData[priceIndex]['quantity'].toString()) < leftQuantity) {
        result.add(
          InvoiceItem(
            item: data.item,
            itemPrice: data.itemPrice,
            quantity: int.parse(capitalPricesData[priceIndex]['quantity'].toString()),
            capitalCost: double.parse(capitalPricesData[priceIndex]['capital_price'].toString()),
            capitalDate: DateTime.parse(capitalPricesData[priceIndex]['date'].toString()),
          ),
        );
        leftQuantity -= int.parse(capitalPricesData[priceIndex]['quantity'].toString());
        priceIndex++;
      } else {
        result.add(
          InvoiceItem(
            item: data.item,
            itemPrice: data.itemPrice,
            quantity: leftQuantity,
            capitalCost: double.parse(capitalPricesData[priceIndex]['capital_price'].toString()),
            capitalDate: DateTime.parse(capitalPricesData[priceIndex]['date'].toString()),
          ),
        );
        leftQuantity = 0;
      }
    }
    return result;
  }

  Future<Map<String, double>> getItemDelegatesDistributions(int itemId) async {
    Map<String, double> result = {};
    var data = await _db.selectData(
      "SELECT sum(customer_invoice_items.quantity) as total, delegates.name FROM customer_invoice_items ,customers_invoices , delegates WHERE customer_invoice_items.item_id =  $itemId  AND customer_invoice_items.invoice_id = customers_invoices.id AND customers_invoices.delegate_id = delegates.id  GROUP BY delegates.name ORDER BY total DESC",
    );
    for (var element in data) {
      result.addAll({element['name'].toString(): double.parse(element['total'].toString())});
    }
    return result;
  }

  Future<List<ItemHistory>> getItemHistory(int itemId) async {
    List<ItemHistory> result = [];
    var data = await _db.selectData(
      "SELECT customer_invoice_items.quantity , customer_invoice_items.item_price , customers.name , customers.doctor , customers_invoices.date FROM customer_invoice_items, customers_invoices , customers WHERE customers_invoices.customer_id = customers.id AND customers_invoices.id = customer_invoice_items.invoice_id AND customer_invoice_items.item_id = $itemId ORDER BY customers_invoices.date DESC",
    );
    for (var element in data) {
      result.add(
        ItemHistory(
          date: DateTime.parse(element['date'].toString()),
          doctor: element['doctor'].toString(),
          itemPrice: double.parse(element['item_price'].toString()),
          name: element['name'].toString(),
          quantity: int.parse(element['quantity'].toString()),
        ),
      );
    }
    return result;
  }

  Future<List<ItemHistory>> getItemPurchasesHistory(int itemId) async {
    List<ItemHistory> result = [];
    var data = await _db.selectData(
      '''SELECT purchases_items.quantity , purchases_items.cost , suppliers.name , purchases.date
FROM purchases_items , purchases , suppliers 
WHERE purchases_items.item_id = $itemId
AND purchases_items.purchase_id = purchases.id 
AND purchases.supplier_id = suppliers.id 
ORDER BY purchases.date DESC''',
    );
    for (var element in data) {
      result.add(
        ItemHistory(
          date: DateTime.parse(element['date'].toString()),
          doctor: element['name'].toString(),
          itemPrice: double.parse(element['cost'].toString()),
          name: element['name'].toString(),
          quantity: int.parse(element['quantity'].toString()),
        ),
      );
    }
    return result;
  }
}
