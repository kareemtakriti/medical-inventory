import 'package:medical_inventory/database/customer_controller.dart';
import 'package:medical_inventory/database/delegates_controller.dart';
import 'package:medical_inventory/database/items_controller.dart';
import 'package:medical_inventory/database/money_log_contoller.dart';
import 'package:medical_inventory/models/customer.dart';
import 'package:medical_inventory/models/delegate.dart';
import 'package:medical_inventory/models/invoice.dart';
import 'package:medical_inventory/models/invoice_discount.dart';
import 'package:medical_inventory/models/invoice_item.dart';
import 'package:medical_inventory/models/item.dart';
import 'package:medical_inventory/models/money_transaction.dart';
import 'package:medical_inventory/sqldb.dart';

class InvoicesController {
  final Sqldb _db = Sqldb();

  Future<Invoice> _parse(Map<String, Object?> data) async {
    DelegatesController delegatesController = DelegatesController();
    CustomersController customersController = CustomersController();
    Delegate? delegate = await delegatesController.get(int.parse(data['delegate_id'].toString()));
    Customer? customer = await customersController.get(int.parse(data['customer_id'].toString()));
    return Invoice(
      customer: customer!,
      date: DateTime.parse(data['date'].toString()),
      delegate: delegate!,
      finalPrice: double.parse(data['final_price'].toString()),
      loan: double.parse(data['loan'].toString()),
      id: int.parse(data['id'].toString()),
      note: data['note'].toString(),
      delegateProfits: double.parse(data['delegate_profits'].toString()),
      grandProfits: double.parse(data['grand_profit'].toString()),
      totalCapital: double.parse(data['toatal_capital'].toString()),
      totalDiscount: double.parse(data['total_discount'].toString()),
    );
  }

  String _filter({
    Delegate? delegate,
    Customer? customer,
    DateTime? after,
    DateTime? before,
    int payStatus = 0,
    int offset = 0,
    bool isASC = true,
    String orderBy = 'date',
    bool isCount = false,
  }) {
    String query = "";
    if (isCount) {
      query = "SELECT count(*) as count FROM 'customers_invoices'";
    } else {
      query = "SELECT *  FROM 'customers_invoices'";
    }

    query = "$query WHERE is_deleted = 0";

    if (delegate != null) {
      query = "$query AND delegate_id = ${delegate.id}";
    }

    if (customer != null) {
      query = "$query AND customer_id = ${customer.id}";
    }

    if (after != null) {
      query = "$query AND date >= '$after'";
    }

    if (before != null) {
      query = "$query AND date <= '${DateTime(before.year, before.month, before.day)}'";
    }

    if (payStatus == 1) {
      query = "$query AND loan <= 0";
    }

    if (payStatus == 2) {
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

  Future<List<Invoice>> getAll({
    Delegate? delegate,
    Customer? customer,
    DateTime? after,
    DateTime? before,
    int payStatus = 0,
    int offset = 0,
    bool isASC = true,
    String orderBy = 'date',
  }) async {
    List<Invoice> result = [];
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        after: after,
        before: before,
        customer: customer,
        delegate: delegate,
        isASC: isASC,
        isCount: false,
        offset: offset * 10,
        orderBy: orderBy,
        payStatus: payStatus,
      ),
    );

    for (Map<String, Object?> invoice in data) {
      result.add(await _parse(invoice));
    }
    return result;
  }

  Future<int> getAllCount({
    Delegate? delegate,
    Customer? customer,
    DateTime? after,
    DateTime? before,
    int payStatus = 0,
  }) async {
    List<Map<String, Object?>> data = await _db.selectData(
      _filter(
        after: after,
        before: before,
        customer: customer,
        delegate: delegate,
        payStatus: payStatus,
        isCount: true,
      ),
    );

    return int.parse(data.first['count'].toString());
  }

  Future<Invoice> get(int id) async {
    List<Map<String, Object?>> data = await _db.selectQuery(
      "customers_invoices",
      where: "id = ?",
      whereArgs: [id],
    );
    return await _parse(data.first);
  }

  Future<void> insert(
    Invoice invoiceData,
    List<InvoiceItem> invoiceItems,
    List<InvoiceDiscount> discounts,
  ) async {
    int invoiceId = await _db.insertMap("customers_invoices", {
      "date":
          DateTime(invoiceData.date.year, invoiceData.date.month, invoiceData.date.day).toString(),
      "note": invoiceData.note,
      "delegate_id": invoiceData.delegate.id,
      "customer_id": invoiceData.customer.id,
    });

    double totalDiscount = 0.0;
    double finalPrice = 0.0;
    for (InvoiceDiscount element in discounts) {
      await _db.insertMap("customers_invoices_discounts", {
        "invoice_id": invoiceId,
        "amount": element.amount,
        "note": element.note,
      });
      totalDiscount += element.amount;
    }
    for (InvoiceItem invoiceItemData in invoiceItems) {
      double profits = (invoiceItemData.itemPrice * invoiceItemData.quantity);
      finalPrice += profits;
    }

    double discountRatio = (totalDiscount * 100) / finalPrice;
    double grandProfits = 0.0;
    double totalCapital = 0.0;
    for (InvoiceItem invoiceItemData in invoiceItems) {
      await _db.insertMap("customer_invoice_items", {
        "item_id": invoiceItemData.item.id,
        "invoice_id": invoiceId,
        "quantity": invoiceItemData.quantity,
        "item_price": invoiceItemData.itemPrice,
        "capital_cost": invoiceItemData.capitalCost,
        "capital_date": invoiceItemData.capitalDate.toString(),
      });
      double profits =
          (invoiceItemData.itemPrice - (invoiceItemData.itemPrice * 0.01 * discountRatio)) *
          invoiceItemData.quantity;
      totalCapital += (invoiceItemData.capitalCost * invoiceItemData.quantity);
      double grandProfit =
          profits -
          (profits * 0.01 * invoiceData.delegate.profitRatio) -
          (invoiceItemData.quantity * invoiceItemData.capitalCost);
      grandProfits += grandProfit;
      await _db.updateData(
        "UPDATE items SET quantity = quantity - ${invoiceItemData.quantity} , total_soled = total_soled + ${invoiceItemData.quantity}, total_profit = total_profit + $profits , total_grand_profit = total_grand_profit + $grandProfit WHERE id = ${invoiceItemData.item.id}",
      );
      await _db.updateData(
        "UPDATE capital_tracker SET quantity = quantity - ${invoiceItemData.quantity} WHERE item_id  = ${invoiceItemData.item.id} AND date = '${invoiceItemData.capitalDate.toString()}' AND capital_price = ${invoiceItemData.capitalCost}",
      );
    }

    double delegateProfits = (finalPrice - totalDiscount) * 0.01 * invoiceData.delegate.profitRatio;
    await _db.updateMap(
      table: "customers_invoices",
      values: {
        "final_price": finalPrice - totalDiscount,
        "total_discount": totalDiscount,
        "grand_profit": grandProfits,
        "toatal_capital": totalCapital,
        "delegate_profits": delegateProfits,
        "loan": finalPrice - totalDiscount,
      },
      where: "id = ?",
      whereArgs: [invoiceId],
    );

    await _db.updateData(
      "UPDATE customers SET total_invoice = total_invoice + ${finalPrice - totalDiscount} , total_loan = total_loan + ${finalPrice - totalDiscount} , last_invoice_date = '${invoiceData.date}' WHERE id = ${invoiceData.customer.id}",
    );

    await _db.updateData(
      "UPDATE delegates SET total_profit = total_profit + $delegateProfits , total_invoice = total_invoice + ${finalPrice - totalDiscount} , loan = loan + $delegateProfits , last_invoice_date = '${invoiceData.date}'  WHERE id =  ${invoiceData.delegate.id}",
    );
  }

  Future<List<InvoiceDiscount>> getInvoiceDiscounts(int invoiceId) async {
    List<Map<String, Object?>> data = await _db.selectQuery(
      "customers_invoices_discounts",
      where: "invoice_id = ?",
      whereArgs: [invoiceId],
    );
    List<InvoiceDiscount> result = [];
    for (Map<String, Object?> element in data) {
      result.add(_incoiceDiscountParser(element));
    }
    return result;
  }

  InvoiceDiscount _incoiceDiscountParser(Map<String, Object?> data) {
    return InvoiceDiscount(
      amount: double.parse(data['amount'].toString()),
      id: int.parse(data['id'].toString()),
      note: data['note'].toString(),
    );
  }

  Future<List<InvoiceItem>> getInvoiceItems(int invoiceId) async {
    List<Map<String, Object?>> data = await _db.selectQuery(
      "customer_invoice_items",
      where: "invoice_id = ?",
      whereArgs: [invoiceId],
    );
    List<InvoiceItem> result = [];
    for (Map<String, Object?> element in data) {
      result.add(await _incoiceItemParser(element));
    }
    return result;
  }

  Future<InvoiceItem> _incoiceItemParser(Map<String, Object?> data) async {
    ItemsController itemsController = ItemsController();
    Item item = await itemsController.get(int.parse(data['item_id'].toString()));
    return InvoiceItem(
      id: int.parse(data['id'].toString()),
      item: item,
      itemPrice: double.parse(data['item_price'].toString()),
      quantity: int.parse(data['quantity'].toString()),
      invoiceId: int.parse(data['invoice_id'].toString()),
      capitalCost: double.parse(data['capital_cost'].toString()),
      capitalDate:
          data['capital_date'] == null ? null : DateTime.parse(data['capital_date'].toString()),
    );
  }

  Future<void> updateInvoice({
    required Invoice invoiceData,
    required List<InvoiceItem> invoiceItems,
    DateTime? date,
    required List<InvoiceDiscount> discounts,
  }) async {
    await _reset(invoiceData.id!);
    double totalDiscount = 0.0;
    double finalPrice = 0.0;
    for (InvoiceDiscount element in discounts) {
      await _db.insertMap("customers_invoices_discounts", {
        "invoice_id": invoiceData.id,
        "amount": element.amount,
        "note": element.note,
      });

      totalDiscount += element.amount;
    }
    for (InvoiceItem invoiceItemData in invoiceItems) {
      double profits = (invoiceItemData.itemPrice * invoiceItemData.quantity);
      finalPrice += profits;
    }

    double discountRatio = (totalDiscount * 100) / finalPrice;
    double grandProfits = 0.0;
    double totalCapital = 0.0;
    for (InvoiceItem invoiceItemData in invoiceItems) {
      ItemsController itemsController = ItemsController();
      List<InvoiceItem> invoiceItemWithCapitalPrices = await itemsController.getAllCapitalPrices(
        invoiceItemData,
      );
      for (InvoiceItem capital in invoiceItemWithCapitalPrices) {
        await _db.insertMap("customer_invoice_items", {
          "item_id": capital.item.id,
          "invoice_id": invoiceData.id,
          "quantity": capital.quantity,
          "item_price": capital.itemPrice,
          "capital_cost": capital.capitalCost,
          "capital_date": capital.capitalDate.toString(),
        });
        double profits =
            (capital.itemPrice - (capital.itemPrice * 0.01 * discountRatio)) * capital.quantity;
        totalCapital += (capital.capitalCost * capital.quantity);
        double grandProfit =
            profits -
            (profits * 0.01 * invoiceData.delegate.profitRatio) -
            (capital.quantity * capital.capitalCost);
        grandProfits += grandProfit;
        await _db.updateData(
          "UPDATE items SET quantity = quantity - ${capital.quantity} , total_soled = total_soled + ${capital.quantity}, total_profit = total_profit + $profits , total_grand_profit = total_grand_profit + $grandProfit WHERE id = ${capital.item.id}",
        );
        await _db.updateData(
          "UPDATE capital_tracker SET quantity = quantity - ${capital.quantity} WHERE item_id  = ${capital.item.id} AND date = '${capital.capitalDate.toString()}' AND capital_price = ${capital.capitalCost}",
        );
      }
    }

    double delegateProfits = (finalPrice - totalDiscount) * 0.01 * invoiceData.delegate.profitRatio;

    List<Map<String, Object?>> totalPaymentsData = await _db.selectData(
      "SELECT sum(amount) as total FROM money_log WHERE transaction_type = 1 AND id_reference = ${invoiceData.id}",
    );
    double totalPayments = 0;
    try {
      totalPayments = double.parse(totalPaymentsData.first['total'].toString());
    } catch (e) {
      totalPayments = 0;
    }
    await _db.updateMap(
      table: "customers_invoices",
      values: {
        "delegate_id": invoiceData.delegate.id,
        "customer_id": invoiceData.customer.id,
        "date":
            date != null
                ? DateTime(date.year, date.month, date.day).toString()
                : DateTime(
                  invoiceData.date.year,
                  invoiceData.date.month,
                  invoiceData.date.day,
                ).toString(),
        "final_price": finalPrice - totalDiscount,
        "total_discount": totalDiscount,
        "grand_profit": grandProfits,
        "toatal_capital": totalCapital,
        "delegate_profits": delegateProfits,
        "loan": (finalPrice - totalDiscount) - totalPayments,
      },
      where: "id = ?",
      whereArgs: [invoiceData.id],
    );
    await _db.updateData(
      "UPDATE customers SET total_invoice = total_invoice + ${finalPrice - totalDiscount} , total_loan = total_loan + ${finalPrice - totalDiscount} , last_invoice_date = '${invoiceData.date}' WHERE id = ${invoiceData.customer.id}",
    );

    await _db.updateData(
      "UPDATE delegates SET total_profit = total_profit + $delegateProfits , total_invoice = total_invoice + ${finalPrice - totalDiscount} , loan = loan + $delegateProfits , last_invoice_date = '${invoiceData.date}'  WHERE id =  ${invoiceData.delegate.id}",
    );

    if (date != null) {
      await _db.updateMap(
        table: "customers_invoices",
        values: {"date": date.toString()},
        where: "id = ?",
        whereArgs: [invoiceData.id],
      );
    }
  }

  Future<void> _reset(int invoiceId) async {
    double totalDiscount = 0.0;
    double finalPrice = 0.0;
    List<InvoiceDiscount> discounts = await getInvoiceDiscounts(invoiceId);
    List<InvoiceItem> invoiceItems = await getInvoiceItems(invoiceId);
    Invoice invoiceData = await get(invoiceId);
    for (InvoiceDiscount element in discounts) {
      await _db.insertMap("customers_invoices_discounts", {
        "invoice_id": invoiceId,
        "amount": element.amount,
        "note": element.note,
      });

      totalDiscount += element.amount;
    }
    for (InvoiceItem invoiceItemData in invoiceItems) {
      double profits = (invoiceItemData.itemPrice * invoiceItemData.quantity);
      finalPrice += profits;
    }

    double discountRatio = (totalDiscount * 100) / finalPrice;
    double totalValue = 0.0;
    for (InvoiceItem invoiceItemData in invoiceItems) {
      double itemsValue = (invoiceItemData.item.netPrice * invoiceItemData.quantity);
      totalValue += itemsValue;
      double profits =
          (invoiceItemData.itemPrice - (invoiceItemData.itemPrice * 0.01 * discountRatio)) *
          invoiceItemData.quantity;

      double grandProfit =
          profits -
          (itemsValue * 0.01 * invoiceData.delegate.profitRatio) -
          (invoiceItemData.capitalCost * invoiceItemData.quantity);

      await _db.updateData(
        "UPDATE items SET quantity = quantity + ${invoiceItemData.quantity} , total_soled = total_soled - ${invoiceItemData.quantity}, total_profit = total_profit - $profits , total_grand_profit = total_grand_profit - $grandProfit WHERE id = ${invoiceItemData.item.id}",
      );
      int isUpdated = await _db.updateData(
        "UPDATE capital_tracker SET quantity = quantity + ${invoiceItemData.quantity} WHERE item_id  = ${invoiceItemData.item.id} AND date = '${invoiceItemData.capitalDate.toString()}' AND capital_price = ${invoiceItemData.capitalCost}",
      );
      if (isUpdated == 0) {
        await _db.insertMap("capital_tracker", {
          "item_id": invoiceItemData.item.id,
          "date": invoiceItemData.capitalDate.toString(),
          "capital_price": invoiceItemData.capitalCost,
          "quantity": invoiceItemData.quantity,
        });
      }
    }

    double delegateProfits = totalValue * 0.01 * invoiceData.delegate.profitRatio;
    await _db.updateMap(
      table: "customers_invoices",
      values: {
        "final_price": 0,
        "total_discount": 0,
        "grand_profit": 0,
        "toatal_capital": 0,
        "delegate_profits": 0,
        "loan": 0,
      },
      where: "id = ?",
      whereArgs: [invoiceId],
    );

    await _db.updateData(
      "UPDATE customers SET total_invoice = total_invoice - ${finalPrice - totalDiscount} , total_loan = total_loan - ${finalPrice - totalDiscount}  WHERE id = ${invoiceData.customer.id}",
    );

    await _db.updateData(
      "UPDATE delegates SET total_profit = total_profit - $delegateProfits , total_invoice = total_invoice - ${finalPrice - totalDiscount} , loan = loan - $delegateProfits  WHERE id =  ${invoiceData.delegate.id}",
    );
    await _db.deleteMap(
      "customers_invoices_discounts",
      where: "invoice_id = ?",
      whereArgs: [invoiceId],
    );

    await _db.deleteMap("customer_invoice_items", where: "invoice_id = ?", whereArgs: [invoiceId]);
  }

  Future<void> delete(Invoice data) async {
    MoneyLogContoller logContoller = MoneyLogContoller();
    List<MoneyTransaction> invoicePayments = await logContoller.getInvoicePaymentsLog(data);
    for (MoneyTransaction element in invoicePayments) {
      if (element.transactionType == 1) {
        await logContoller.retuenInvoicePayment(element);
      }
    }
    await _reset(data.id!);
    await _db.deleteMap("customers_invoices", where: "id = ?", whereArgs: [data.id]);
  }
}
