import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class Sqldb {
  static Database? _db;

  Future<Database?> get getDB async {
    if (_db != null) {
      return _db;
    } else {
      _db = await initialDB();
      return _db;
    }
  }

  Future<Database> initialDB() async {
    Directory cashDir =
        await getApplicationCacheDirectory(); //C:\Users\ASUS\AppData\Local\com.karmosoft\medical_inventory
    String path = join(
      cashDir.path,
      'databases',
    ); //C:\Users\ASUS\AppData\Local\com.karmosoft\medical_inventory/databases
    await Directory(path).create();
    String dbPath = join(
      path,
      'recordes.db',
    ); //C:\Users\ASUS\AppData\Local\com.karmosoft\medical_inventory/databases/recordes.db
    Database mydb = await openDatabase(
      dbPath,
      onCreate: _onCreate,
      version: 1,
      onUpgrade: _onUpgrade,
      onDowngrade: _onDowngrade,
    );
    return mydb;
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE address(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
      governorate TEXT,
      address_name TEXT
    )
  ''');
    await db.execute('''
    CREATE TABLE customers(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
      rule INTEGER DEFAULT 1,
      name TEXT,
      doctor TEXT,
      phone_number TEXT,
      landline_phone TEXT,
      address_id INTEGER,
      rate TEXT,
      total_invoice REAL DEFAULT 0,
      total_loan REAL DEFAULT 0,
      last_invoice_date TEXT,
      FOREIGN KEY (address_id) REFERENCES address (id)
    )
  '''); // rule values : 1 for pharmacies  - 2 for doctors
    await db.execute('''
    CREATE TABLE delegates(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
      name TEXT,
      phone_number TEXT,
      profit_ratio REAL, 
      total_invoice REAL DEFAULT 0,
      total_profit REAL DEFAULT 0,
      loan REAL REAL DEFAULT 0,
      last_invoice_date TEXT
    )
  '''); //
    await db.execute('''
    CREATE TABLE delegates_adress(
      address_id INTEGER,
      delegate_id INTEGER,
      FOREIGN KEY (address_id) REFERENCES address (id),
      FOREIGN KEY (delegate_id) REFERENCES delegates (id)
    )
  '''); //
    await db.execute('''
    CREATE TABLE customers_invoices(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      final_price REAL DEFAULT 0,
      total_discount REAL DEFAULT 0,
      grand_profit REAL DEFAULT 0,
      toatal_capital REAL DEFAULT 0,
      delegate_profits REAL DEFAULT 0,
      date TEXT,
      note TEXT, 
      loan REAL DEFAULT 0,
      is_deleted INTEGER DEFAULT 0,
      delegate_id INTEGER,
      customer_id INTEGER,
      FOREIGN KEY (delegate_id) REFERENCES delegates (id),
      FOREIGN KEY (customer_id) REFERENCES customers (id)
    )
  '''); //

    await db.execute('''
    CREATE TABLE customers_invoices_discounts(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
      invoice_id INTEGER,
      amount REAL,
      note TEXT,
      FOREIGN KEY (invoice_id) REFERENCES customers_invoices (id)
    )
    ''');
    await db.execute('''
    CREATE TABLE items(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      scientific_synthesis TEXT, 
      net_price REAL,
      public_price REAL, 
      quantity INTEGER, 
      total_soled INTEGER DEFAULT 0,
      total_grand_profit REAL DEFAULT 0,
      total_profit REAL DEFAULT 0
    )
  '''); //
    await db.execute('''
    CREATE TABLE gift_offers(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER,
      minimum_quan INTEGER, 
      gift_quan INTEGER,
      FOREIGN KEY (item_id) REFERENCES items (id)
    )
  '''); //
    await db.execute('''
    CREATE TABLE discount_offers(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER,
      minimum_quan INTEGER, 
      discount_price REAL,
      FOREIGN KEY (item_id) REFERENCES items (id)
    )
  '''); //
    await db.execute('''
    CREATE TABLE customer_invoice_items(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER,
      invoice_id INTEGER,
      quantity INTEGER, 
      item_price REAL,
      capital_cost REAL,
      capital_date TEXT,
      FOREIGN KEY (item_id) REFERENCES items (id),
      FOREIGN KEY (invoice_id) REFERENCES customers_invoices (id)
    )
  '''); //
    await db.execute('''
    CREATE TABLE suppliers(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      phone_number TEXT,
      total_purchases REAL DEFAULT 0,
      total_loan REAL DEFAULT 0,
      last_purchases_date TEXT
    )
  ''');
    await db.execute('''
    CREATE TABLE purchases(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      date TEXT,
      supplier_id INTEGER,
      final_cost REAL,
      loan real,
      is_deleted INTEGER DEFAULT 0,
      FOREIGN KEY (supplier_id) REFERENCES suppliers (id)
    )
  '''); //
    await db.execute('''
    CREATE TABLE purchases_items(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      purchase_id INTEGER,
      item_id INTEGER,
      quantity INTEGER,
      cost REAL,
      FOREIGN KEY (purchase_id) REFERENCES purchases (id),
      FOREIGN KEY (item_id) REFERENCES items (id)
    )
  '''); //
    await db.execute('''
    CREATE TABLE money_log(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      amount REAL,
      is_form_benefits INTEGER,
      date TEXT,
      current_capital REAL,
      current_benefits REAL, 
      note TEXT, 
      transaction_type INTEGER DEFAULT 1,
      id_reference INTEGER
    )
  '''); //

    await db.execute('''
    CREATE TABLE capital_tracker(
      id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
      item_id INTEGER,
      date TEXT,
      capital_price REAL,
      quantity  INTEGER,  
      FOREIGN KEY (item_id) REFERENCES items (id)
    )
  ''');

    await db.insert("money_log", {
      "amount": 0,
      "is_form_benefits": 0,
      "date": "${DateTime.now()}",
      "current_capital": 0,
      "current_benefits": 0,
      "note": "Initial row",
      "transaction_type": 3,
    });

    await db.execute('''
    CREATE TRIGGER delete_zero_quantity
    AFTER UPDATE OF quantity ON capital_tracker
    FOR EACH ROW
    WHEN NEW.quantity = 0
      BEGIN
        DELETE FROM capital_tracker WHERE id = NEW.id;
      END;
''');
  }

  /*Transactions typs in medical inventory : 
1. customer to inventory // incoming -- id reference = customer invoice id
2. return payment from customer invoce  //outgoing  -- id = invoice_id
3. admin to inventory // incoming -- id reference = NULL
4. inventory to supplyer // outgoing -- id reference = purchase id  
5. admin from inventory // outgoing -- id reference = NULL 
6. inventory to delegate //  outgoing -- id = delegate_id 
7. return payment from purchers //incoming -- id = purchase_id
8. retern payment from delegate // incoming -- id = delegate_id
9. inventory costs // outgoing -- id = null 
10. retern inventory costs // incoming -- id = null 
11.  
12. 
*/
  FutureOr<void> _onUpgrade(Database db, int oldVersion, int newVersion) {}

  FutureOr<void> _onDowngrade(Database db, int oldVersion, int newVersion) {}

  Future<List> getColumns(String tableName) async {
    Database? db = await getDB;
    return await db!.rawQuery(
      "SELECT sql FROM 'sqlite_master' WHERE tbl_name = '$tableName' AND type = 'table'",
    );
  }

  //SELECT
  Future<List<Map<String, Object?>>> selectData(String sqlQuery) async {
    Database? mydb = await getDB;
    List<Map<String, Object?>> response = await mydb!.rawQuery(sqlQuery);
    return response;
  }

  Future<List<Map<String, Object?>>> selectQuery(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async {
    Database? mydb = await getDB;

    return await mydb!.query(
      table,
      columns: columns,
      distinct: distinct,
      groupBy: groupBy,
      having: having,
      limit: limit,
      offset: offset,
      orderBy: orderBy,
      where: where,
      whereArgs: whereArgs,
    );
  }

  //INSERT
  Future<int> insertData(String sqlQuery) async {
    Database? mydb = await getDB;
    int response = await mydb!.rawInsert(sqlQuery);
    return response;
  }

  Future<int> insertMap(String tableName, Map<String, Object?> values) async {
    Database? mydb = await getDB;
    return await mydb!.insert(tableName, values);
  }

  //UPDATE
  Future<int> updateData(String sqlQuery) async {
    Database? mydb = await getDB;
    int response = await mydb!.rawUpdate(sqlQuery);
    return response;
  }

  Future<int> updateMap({
    required String table,
    required Map<String, Object?> values,
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    Database? mydb = await getDB;
    return await mydb!.update(
      table,
      values,
      where: where,
      conflictAlgorithm: conflictAlgorithm,
      whereArgs: whereArgs,
    );
  }

  //DELETE
  Future<int> deleteData(String sqlQuery) async {
    Database? mydb = await getDB;
    int response = await mydb!.rawDelete(sqlQuery);
    return response;
  }

  Future<int> deleteMap(String table, {String? where, List<Object?>? whereArgs}) async {
    Database? mydb = await getDB;
    return await mydb!.delete(table, where: where, whereArgs: whereArgs);
  }

  //get last inserted
  Future<Map<String, Object?>> getLastRow(String tableName) async {
    Database? db = await getDB;
    int id = int.parse(
      (await db!.rawQuery(
        "select seq as id from sqlite_sequence where name='$tableName'",
      )).first['id'].toString(),
    );
    var data = await db.query(tableName, where: "id = ?", whereArgs: [id]);

    return data.first;
  }
}
