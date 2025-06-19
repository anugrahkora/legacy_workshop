import 'dart:developer';
import 'dart:io';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/data/database_helper/database_configs.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/db_entity/db_bills_entity.dart';
import 'package:legacy_workshop/domain/entities/db_entity/db_invoice_items.dart';
import 'package:legacy_workshop/domain/entities/db_entity/db_items_entity.dart';
import 'package:legacy_workshop/domain/entities/db_entity/db_partial_payments_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static Future<void> createTransactionTable(Database database) async {
    await database.execute(DatabaseConfigs.createTransactionsTableQuery);
  }

  static Future<void> createItemsTable(Database database) async {
    await database.execute(DatabaseConfigs.createItemsTableQuery);
  }

  static Future<void> createInvoiceItemsTable(Database database) async {
    await database.execute(DatabaseConfigs.createInvoiceItemTableQuery);
  }

  static Future<void> createPartialPaymentsTable(Database database) async {
    await database.execute(DatabaseConfigs.createPartialPaymentTableQuery);
  }
  static Future<void> createNumberingTable(Database database) async {
    await database.execute(DatabaseConfigs.createNumberingTableQuery);
  }

  static Future<Database> db(String path) async {
    databaseFactoryOrNull = null;
    databaseFactory = databaseFactoryFfi;
    return databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await createTransactionTable(db);
          await createInvoiceItemsTable(db);
          await createItemsTable(db);
          await createPartialPaymentsTable(db);
          await createNumberingTable(db);
        },
      ),
    );
  }

  static Future<void> backupDatabase(String path, String backupPath) async {
    final db = await DatabaseHelper.db(path);
    String fullPath = '';
    final Directory backupDir = Directory(backupPath);
    if (await backupDir.exists()) {
      fullPath = backupDir.path;
    } else {
      final Directory appDocDirNewFolder =
          await backupDir.create(recursive: true);
      fullPath = appDocDirNewFolder.path;
    }
    File dbFile = File(db.path);
    if (File("$fullPath/$backupDb").existsSync()) {
      File("$fullPath/$backupDb").writeAsBytes(await dbFile.readAsBytes());
    } else {
      await dbFile.copy("$fullPath/$backupDb");
    }
  }

  static Future<int> createItem(
      String path, String backupPath, DbItem item) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.insert(DatabaseConfigs.itemsTable, item.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<List<DbItem>> getItems(String path, int? length) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.itemsTable, limit: length);
    return res.map((e) => DbItem.fromJson(e)).toList();
  }

  static Future<DbItem> getItem(String path, String itemId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.itemsTable,
        where: 'itemId = ?', whereArgs: [itemId]);
    return DbItem.fromJson(res.first);
  }

  static Future<List<String>> getItemBrands(
    String path,
  ) async {
    final db = await DatabaseHelper.db(path);
    final res = await db
        .query(DatabaseConfigs.itemsTable, distinct: true, columns: ['brand']);

    return res
        .map((e) => e['brand'] != null ? e['brand'].toString() : '')
        .toList();
  }

  static Future<List<String>> getItemCategory(
    String path,
  ) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.itemsTable,
        distinct: true, columns: ['category']);

    return res
        .map((e) => e['category'] != null ? e['category'].toString() : '')
        .toList();
  }

  static Future<List<DbItem>> getLowStockItems(String path) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.rawQuery(
        'SELECT * FROM ${DatabaseConfigs.itemsTable} WHERE stock <= minStock OR stock = 0');
    return res.map((e) => DbItem.fromJson(e)).toList();
  }

  static Future<int> updateItem(
      String path, String backupPath, DbItem item, String itemId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.update(DatabaseConfigs.itemsTable, item.toJson(),
        where: "itemId = ?", whereArgs: [itemId]);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<int> deleteItem(
      String path, String backupPath, DbItem item, String itemId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.delete(DatabaseConfigs.itemsTable,
        where: "itemId = ?", whereArgs: [itemId]);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<int> decrementStock(
      String path, String backupPath, int quantity, String itemId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.rawUpdate(
        'UPDATE ${DatabaseConfigs.itemsTable} SET stock = stock - $quantity WHERE itemId = ? AND stock >0',
        [itemId]);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<int> returnItem(
      String path, String backupPath, int quantity, String itemId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.rawUpdate(
        'UPDATE ${DatabaseConfigs.itemsTable} SET stock = stock + $quantity WHERE itemId = ?',
        [itemId]);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<bool> checkIfItemExists(String path, String itemId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.rawQuery(
        'SELECT DISTINCT 1 itemId FROM ${DatabaseConfigs.itemsTable} WHERE itemId = ?',
        [itemId]);
    return res.isNotEmpty;
  }

  static Future<void> createTransaction(
      String path, String backupPath, Bill bill, List<Item> items) async {
    final db = await DatabaseHelper.db(path);
    DbBill dbBill = DbBill.fromJsonToDbModel(bill.toJson());
    List<DbInvoiceItem> items = bill.items != null
        ? bill.items!
            .map((e) => DbInvoiceItem(
                  id: Utils.generateRandomId(),
                  discountPercentage: e.discountPercentage,
                  invoiceId: bill.invoiceId,
                  mop: e.mop,
                  mrp: e.mrp,
                  qty: e.qty,
                  gst: e.gst,
                  itemId: e.itemId,
                  itemName: e.itemName,
                ))
            .toList()
        : [];
    await db.insert(DatabaseConfigs.transactionsTable, dbBill.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    for (var item in items) {
      await db.insert(DatabaseConfigs.invoiceItemsTable, item.toJson());
    }
    if (bill.isPartiallyPaid != null &&
        bill.isPartiallyPaid! &&
        bill.partialPayments != null &&
        bill.partialPayments!.isNotEmpty) {
      List<DbPartialPayment> partialPayments = bill.partialPayments!
          .map((e) => DbPartialPayment(
                id: e.id,
                invoiceId: bill.invoiceId,
                amount: e.amount,
                paymentMode: e.paymentMode,
              ))
          .toList();
      for (var partialPayment in partialPayments) {
        await db.insert(
            DatabaseConfigs.partialPaymentsTable, partialPayment.toJson());
      }
    }
    await backupDatabase(path, backupPath);
  }

  static Future<List<Bill>> getSavedBills(String path, int? length) async {
    final db = await DatabaseHelper.db(path);
    List<Bill> bills = [];
    List<PartialPayment> partialPayments = [];
    final res =
        await db.query(DatabaseConfigs.transactionsTable, limit: length);
List<DbBill> dbBill =[];
for (var index = 0; index < res.length; index++) {
  dbBill.add(DbBill.fromJson(res[index]));
}

for (var index = 0; index < res.length; index++) {
  final dbBillModel=DbBill.fromJson(res[index]);
  dbBill.add(dbBillModel);
  bills.add(Bill.fromJson(dbBillModel.toBillJson()));
}
    
    // bills = dbBill.map((e) => Bill.fromJson(e.toBillJson())).toList();
    for (var index = 0; index < bills.length; ++index) {
      List<Item> items = [];
      if (bills[index].transactionType == AppStrings.cashAdjustment ||
          bills[index].transactionType == AppStrings.expenses) {
        final invoiceItems =
            await getInvoiceItems(path, bills[index].invoiceId);
        items = invoiceItems
            .map((e) =>
                Item(itemId: e.itemId, itemName: Utils.parseString(e.itemName)))
            .toList();
      } else if (bills[index].transactionType == AppStrings.sales ||
          bills[index].transactionType == AppStrings.returns) {
        items = await getBillItems(path, bills[index].invoiceId);
      }
      partialPayments =
          await getBillPartialPayments(path, bills[index].invoiceId);
      bills[index] =
          bills[index].copyWith(items: items, partialPayments: partialPayments);
    }
    return bills;
  }


  static Future<Bill?> getSavedBill(String path, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    Bill? bill;
    List<PartialPayment> partialPayments = [];
    final res = await db.query(DatabaseConfigs.transactionsTable,
        where: 'invoiceId = ?', whereArgs: [invoiceId]);
    if (res.isNotEmpty) {
      DbBill dbBill = DbBill.fromJson(res.first);
      bill = Bill.fromJson(dbBill.toBillJson());
      List<Item> items = [];
      if (bill.transactionType == AppStrings.cashAdjustment ||
          bill.transactionType == AppStrings.expenses) {
        final invoiceItems = await getInvoiceItems(path, bill.invoiceId);
        items = invoiceItems
            .map((e) =>
                Item(itemId: e.itemId, itemName: Utils.parseString(e.itemName)))
            .toList();
      } else if (bill.transactionType == AppStrings.sales ||
          bill.transactionType == AppStrings.returns) {
        items = await getBillItems(path, bill.invoiceId);
      }
      partialPayments = await getBillPartialPayments(path, bill.invoiceId);
      bill = bill.copyWith(items: items, partialPayments: partialPayments);
    }

    return bill;
  }

  static Future<int> getReturnedQuantity(
      String path, String invoiceId, String itemId) async {
    int quantity = 0;
    final db = await DatabaseHelper.db(path);

    final res = await db.query(DatabaseConfigs.transactionsTable,
        where: 'returnInvoiceId = ?', whereArgs: [invoiceId]);
    if (res.isNotEmpty) {
      DbBill dbBill = DbBill.fromJson(res.first);

      if (dbBill.invoiceId != null) {
        final item = await getInvoiceItem(path, dbBill.invoiceId!, itemId);
        if (item != null) {
          quantity = item.qty ?? 0;
        }
      }
    }

    return quantity;
  }

  static Future<List<Bill>> getAdvancePayments(
      String path, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    List<Bill> bills = [];
    List<PartialPayment> partialPayments = [];
    final res = await db.query(
      DatabaseConfigs.transactionsTable,
      where: 'advanceInvoiceId = ?',
      whereArgs: [invoiceId],
    );

    List<DbBill> dbBill = res.map((e) => DbBill.fromJson(e)).toList();
    bills = dbBill.map((e) => Bill.fromJson(e.toBillJson())).toList();
    for (var index = 0; index < bills.length; ++index) {
      partialPayments =
          await getBillPartialPayments(path, bills[index].invoiceId);
      bills[index] = bills[index].copyWith(partialPayments: partialPayments);
    }
    return bills;
  }

  static Future<List<Bill>> getRecentSalesTransactions(String path) async {
    final db = await DatabaseHelper.db(path);
    List<Bill> bills = [];
    List<PartialPayment> partialPayments = [];
    List<Item> items = [];
    final res = await db.query(
      DatabaseConfigs.transactionsTable,
      where: 'transactionType = ?',
      whereArgs: [AppStrings.sales],
      orderBy: 'invoiceDate DESC',
      limit: 7,
    );

    List<DbBill> dbBill = res.map((e) => DbBill.fromJson(e)).toList();
    bills = dbBill.map((e) => Bill.fromJson(e.toBillJson())).toList();

    for (var index = 0; index < bills.length; ++index) {
      items = await getBillItems(path, bills[index].invoiceId);
      partialPayments =
          await getBillPartialPayments(path, bills[index].invoiceId);
      bills[index] =
          bills[index].copyWith(partialPayments: partialPayments, items: items);
    }
    return bills;
  }

  static Future<List<DbInvoiceItem>> getInvoiceItems(
      String path, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.invoiceItemsTable,
        where: 'invoiceId = ?', whereArgs: [invoiceId]);
    return res.map((e) => DbInvoiceItem.fromJson(e)).toList();
  }

  static Future<DbInvoiceItem?> getInvoiceItem(
      String path, String invoiceId, String itemId) async {
    DbInvoiceItem? invoiceItem;
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.invoiceItemsTable,
        where: 'invoiceId = ?', whereArgs: [invoiceId]);
    if (res.isNotEmpty) {
      invoiceItem = DbInvoiceItem.fromJson(res.first);
    }
    return invoiceItem;
  }

  static Future<List<Item>> getBillItems(String path, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db
        .rawQuery('''SELECT i.itemId,i.gst,it.mrp,it.mop,i.description,it.qty,
    it.discountPercentage, i.stock,i.minStock,i.hsnCode,i.brand,i.category,i.location,i.itemName
    from ${DatabaseConfigs.itemsTable} AS i INNER JOIN ${DatabaseConfigs.invoiceItemsTable} AS it ON
    i.itemId = it.itemId where it.invoiceId = ?
    ''', [invoiceId]);
    return res.map((e) => Item.fromJson(e)).toList();
  }

  static Future<List<PartialPayment>> getBillPartialPayments(
      String path, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.partialPaymentsTable,
        where: 'invoiceId = ?', whereArgs: [invoiceId]);
    return res.map((e) => PartialPayment.fromJson(e)).toList();
  }

  static Future<void> deleteBill(
      String path, String backupPath, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    await db.delete(DatabaseConfigs.transactionsTable,
        where: "invoiceId = ?", whereArgs: [invoiceId]);
    await db.delete(DatabaseConfigs.invoiceItemsTable,
        where: "invoiceId = ?", whereArgs: [invoiceId]);
    await db.delete(DatabaseConfigs.partialPaymentsTable,
        where: "invoiceId = ?", whereArgs: [invoiceId]);

    await backupDatabase(path, backupPath);
  }

  static Future<void> updateBill(
      String path, String backupPath, Bill bill, String invoiceId) async {
    final db = await DatabaseHelper.db(path);
    DbBill dbBill = DbBill.fromJsonToDbModel(bill.toJson());

    await db.update(DatabaseConfigs.transactionsTable, dbBill.toJson(),
        where: "invoiceId = ?", whereArgs: [invoiceId]);
    if (bill.partialPayments != null && bill.partialPayments!.isNotEmpty) {
      List<DbPartialPayment> partialPayments = bill.partialPayments!
          .map((e) => DbPartialPayment(
                id: e.id,
                invoiceId: invoiceId,
                amount: e.amount,
                paymentMode: e.paymentMode,
              ))
          .toList();
      for (var partialPayment in partialPayments) {
        await db.update(
            DatabaseConfigs.partialPaymentsTable, partialPayment.toJson(),
            where: "invoiceId = ? AND id = ?",
            whereArgs: [invoiceId, partialPayment.id]);
      }
    }
    await backupDatabase(path, backupPath);
  }

  static Future<int> createEmployee(
      String path, String backupPath, Employee employee) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.insert(
        DatabaseConfigs.employeesTable, employee.toJson(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<int> deleteEmployee(
      String path, String backupPath, DbItem item, String employeeId) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.delete(DatabaseConfigs.employeesTable,
        where: "employeeId = ?", whereArgs: [employeeId]);
    await backupDatabase(path, backupPath);
    return res;
  }

  static Future<List<String>> getExpenseNames(
    String path,
  ) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.transactionsTable,
        where: 'transactionType = ?', whereArgs: [AppStrings.expenses]);
    List<String> expenseNames = [];
    final expensesIds = res
        .map((e) => e['invoiceId'] != null ? e['invoiceId'].toString() : '')
        .toList();
    for (var id in expensesIds) {
      final names = await db.query(DatabaseConfigs.invoiceItemsTable,
          where: 'invoiceId = ?', whereArgs: [id], columns: ['itemId']);

      expenseNames.add(names.first['itemId'] != null
          ? names.first['itemId'].toString()
          : '');
    }
    return expenseNames;
  }

  static Future<int> getTransactionCount(
    String path,
  ) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.rawQuery(
      '''SELECT COUNT(*) FROM ${DatabaseConfigs.transactionsTable}
    ''',
    );

    return (int.tryParse(res.first['COUNT(*)'] != null
            ? res.first['COUNT(*)'].toString()
            : '-1') ??
        -1);
  }

  static Future<int> getLastSalesTransactionCount(
    String path,
  ) async {
    final db = await DatabaseHelper.db(path);
    final res = await db.query(DatabaseConfigs.transactionsTable,
        where: 'transactionType = ?', whereArgs: [AppStrings.sales]);
 
    return (int.tryParse(res.last['invoiceId'] != null
            ? res.first['invoiceId'].toString()
            : '-1') ??
        -1);
  }

    static Future<List<Bill>> getBillsBasedOnDate(String path,DateTime date, int? length) async {
    final db = await DatabaseHelper.db(path);
    List<Bill> bills = [];  
    List<DbBill> dbBill=[];
    final convertedDate=DateHelper.convertDateToSQLDateTime(date);
    List<PartialPayment> partialPayments = [];
   final res = await  db.rawQuery(
        'SELECT * FROM ${DatabaseConfigs.transactionsTable} WHERE Date(invoiceDate) = \'$convertedDate\'');
  
        // await db.query(DatabaseConfigs.transactionsTable, limit: length);
for (var index = 0; index < res.length; index++) {
  final dbBillModel=DbBill.fromJson(res[index]);
  dbBill.add(dbBillModel);
  bills.add(Bill.fromJson(dbBillModel.toBillJson()));
}
 

    for (var index = 0; index < bills.length; ++index) {
      List<Item> items = [];
      if (bills[index].transactionType == AppStrings.cashAdjustment ||
          bills[index].transactionType == AppStrings.expenses) {
        final invoiceItems =
            await getInvoiceItems(path, bills[index].invoiceId);
        items = invoiceItems
            .map((e) =>
                Item(itemId: e.itemId, itemName: Utils.parseString(e.itemName)))
            .toList();
      } else if (bills[index].transactionType == AppStrings.sales ||
          bills[index].transactionType == AppStrings.returns) {
        items = await getBillItems(path, bills[index].invoiceId);
      }
      partialPayments =
          await getBillPartialPayments(path, bills[index].invoiceId);
      bills[index] =
          bills[index].copyWith(items: items, partialPayments: partialPayments);
    }
    return bills;
  }

  static Future<List<Bill>> getBillsBasedOnDateRange(String path,DateTime fromDate,DateTime toDate, int? length) async {
    final db = await DatabaseHelper.db(path);
    List<Bill> bills = [];  List<DbBill> dbBill=[];
    final convertedFromDate=DateHelper.convertDateToSQLDateTime(fromDate);
    final convertedToDate=DateHelper.convertDateToSQLDateTime(toDate);
    List<PartialPayment> partialPayments = [];
   final res = await  db.rawQuery(
        'SELECT * FROM ${DatabaseConfigs.transactionsTable} WHERE Date(invoiceDate) BETWEEN \'$convertedFromDate\' AND \'$convertedToDate\'');
  
        // await db.query(DatabaseConfigs.transactionsTable, limit: length);
for (var index = 0; index < res.length; index++) {
  final dbBillModel=DbBill.fromJson(res[index]);
  dbBill.add(dbBillModel);
  bills.add(Bill.fromJson(dbBillModel.toBillJson()));
}
 

    for (var index = 0; index < bills.length; ++index) {
      List<Item> items = [];
      if (bills[index].transactionType == AppStrings.cashAdjustment ||
          bills[index].transactionType == AppStrings.expenses) {
        final invoiceItems =
            await getInvoiceItems(path, bills[index].invoiceId);
        items = invoiceItems
            .map((e) =>
                Item(itemId: e.itemId, itemName: Utils.parseString(e.itemName)))
            .toList();
      } else if (bills[index].transactionType == AppStrings.sales ||
          bills[index].transactionType == AppStrings.returns) {
        items = await getBillItems(path, bills[index].invoiceId);
      }
      partialPayments =
          await getBillPartialPayments(path, bills[index].invoiceId);
      bills[index] =
          bills[index].copyWith(items: items, partialPayments: partialPayments);
    }
    return bills;
  }
}
