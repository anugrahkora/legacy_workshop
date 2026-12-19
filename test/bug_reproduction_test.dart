import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/data/data_source/admin/admin_api_impl.dart';
import 'package:legacy_workshop/data/database_helper/database_configs.dart';
import 'package:legacy_workshop/data/database_helper/database_helper.dart';
import 'package:legacy_workshop/data/repository/local_prefs_repo/local_prefs_repo.dart';
import 'package:legacy_workshop/data/shared_prefs/shared_prefs.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/config_entity.dart';
import 'package:legacy_workshop/domain/entities/db_entity/db_items_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/utils/disk_helper.dart';
import 'package:legacy_workshop/utils/encrypt_decrypt.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakePartsRepo implements PartsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeBillsRepo implements BillsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEmployeeRepo implements EmployeeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAdminRepo implements AdminRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  late Directory tempDir;
  late String dbPath;
  late String backupDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('legacy_workshop_test_');
    dbPath = p.join(tempDir.path, 'test.db');
    backupDir = p.join(tempDir.path, 'backup');
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await DatabaseHelper.closeDb(dbPath);
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DatabaseHelper & DatabaseConfigs bug reproductions', () {
    test('Bug 1: createEmployeesTableQuery has valid SQL syntax', () async {
      final db = await DatabaseHelper.db(dbPath);
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
        [DatabaseConfigs.employeesTable],
      );
      expect(tables, isNotEmpty);
      await db.close();
    });

    test('Bug 2: getInvoiceItem filters by both invoiceId and itemId',
        () async {
      final item1 = DbItem(itemId: 'ITEM-1', itemName: 'Filter', stock: 10, minStock: 2, mrp: '100', mop: '80');
      final item2 = DbItem(itemId: 'ITEM-2', itemName: 'Plug', stock: 10, minStock: 2, mrp: '200', mop: '150');
      await DatabaseHelper.createItem(dbPath, backupDir, item1);
      await DatabaseHelper.createItem(dbPath, backupDir, item2);

      final returnBill = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: 'RET-1',
        returnInvoiceId: 'SALE-1',
        invoiceDate: DateTime(2026, 1, 1),
        transactionType: AppStrings.returns,
        transactionCompleted: true,
        items: [
          Item(itemId: 'ITEM-1', itemName: 'Filter', qty: 3, mrp: '100'),
          Item(itemId: 'ITEM-2', itemName: 'Plug', qty: 7, mrp: '200'),
        ],
      );
      await DatabaseHelper.createTransaction(
          dbPath, backupDir, returnBill, returnBill.items!);

      final qtyForItem2 =
          await DatabaseHelper.getReturnedQuantity(dbPath, 'SALE-1', 'ITEM-2');
      expect(qtyForItem2, equals(7));
    });

    test('Bug 3: decrementStock does not allow stock to go negative', () async {
      final item = DbItem(itemId: 'ITEM-NEG', itemName: 'Belt', stock: 2, minStock: 1, mrp: '100', mop: '80');
      await DatabaseHelper.createItem(dbPath, backupDir, item);

      final updatedRows =
          await DatabaseHelper.decrementStock(dbPath, backupDir, 5, 'ITEM-NEG');
      final fetched = await DatabaseHelper.getItem(dbPath, 'ITEM-NEG');

      expect(updatedRows, equals(0));
      expect(fetched.stock, greaterThanOrEqualTo(0));
    });

    test('Bug 4: deleting a bill does not cause next invoiceId collision',
        () async {
      final b1 = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: '1',
        invoiceDate: DateTime(2026, 1, 1),
        transactionType: AppStrings.sales,
        transactionCompleted: true,
        grandTotal: '100',
      );
      final b2 = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: '2',
        invoiceDate: DateTime(2026, 1, 2),
        transactionType: AppStrings.sales,
        transactionCompleted: true,
        grandTotal: '200',
      );
      await DatabaseHelper.createTransaction(dbPath, backupDir, b1, []);
      await DatabaseHelper.createTransaction(dbPath, backupDir, b2, []);
      await DatabaseHelper.deleteBill(dbPath, backupDir, '1');

      final nextId = (await DatabaseHelper.getTransactionCount(dbPath)) + 1;
      expect(nextId, equals(3));
    });

    test('Bug 5: getExpenseNames does not crash when expense has no items',
        () async {
      final expenseWithoutItems = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: 'EXP-1',
        invoiceDate: DateTime(2026, 1, 1),
        transactionType: AppStrings.expenses,
        transactionCompleted: true,
        grandTotal: '50',
      );
      await DatabaseHelper.createTransaction(
          dbPath, backupDir, expenseWithoutItems, []);

      final names = await DatabaseHelper.getExpenseNames(dbPath);
      expect(names, isEmpty);
    });

    test('Bug 6: getLastSalesTransactionCount returns last sales ID safely',
        () async {
      final emptyResult =
          await DatabaseHelper.getLastSalesTransactionCount(dbPath);
      expect(emptyResult, equals(0));

      await DatabaseHelper.createTransaction(
          dbPath,
          backupDir,
          Bill(
            billGeneratedBy: 'Admin',
            invoiceId: '10',
            invoiceDate: DateTime(2026, 1, 1),
            transactionType: AppStrings.sales,
            transactionCompleted: true,
          ),
          []);
      await DatabaseHelper.createTransaction(
          dbPath,
          backupDir,
          Bill(
            billGeneratedBy: 'Admin',
            invoiceId: '25',
            invoiceDate: DateTime(2026, 1, 2),
            transactionType: AppStrings.sales,
            transactionCompleted: true,
          ),
          []);

      final lastId = await DatabaseHelper.getLastSalesTransactionCount(dbPath);
      expect(lastId, equals(25));
    });
  });

  group('AdminApiImpl config.json bug reproductions', () {
    test('Bug 7: createAdminPassword encrypts with securityKey and updates existing config',
        () async {
      final adminApi = AdminApiImpl();
      await adminApi.setConfig(
        Config(
          admin: 'oldpass',
          defaultPrimaryDir: 'C:\\',
          defaultBackupDir: 'D:\\',
          defaultPrinter: 'PrinterA',
        ),
        tempDir.path,
      );

      final updated =
          await adminApi.createAdminPassword('newpass123', tempDir.path);
      expect(updated, isTrue);

      final stored = await adminApi.getAdminPassword(tempDir.path);
      expect(stored, equals(encrypt(securityKey, 'newpass123').base64));
    });

    test('Bug 8: setDefaultPrimaryDir / BackupDir / PrinterDir persist on existing config.json',
        () async {
      final adminApi = AdminApiImpl();
      await adminApi.setConfig(
        Config(
          admin: 'pass',
          defaultPrimaryDir: 'C:\\',
          defaultBackupDir: 'D:\\',
          defaultPrinter: 'PrinterA',
        ),
        tempDir.path,
      );

      await adminApi.setDefaultPrimaryDir('E:\\', tempDir.path);
      await adminApi.setDefaultBackupDir('F:\\', tempDir.path);
      await adminApi.setDefaultPrinterDir('PrinterB', tempDir.path);

      expect(await adminApi.getDefaultPrimaryDir(tempDir.path), equals('E:\\'));
      expect(await adminApi.getDefaultBackupDir(tempDir.path), equals('F:\\'));
      expect(await adminApi.getDefaultPrinterDir(tempDir.path),
          equals('PrinterB'));
    });
  });

  group('LocalPrefsRepoImpl & BillsBloc & Utils bug reproductions', () {
    test('Bug 9: deleteItemFromBill removes item from persisted SharedPreferences',
        () async {
      final prefs = await AppSharedPrefs.getInstance();
      final repo = LocalPrefsRepoImpl(appPrefs: prefs);
      final item1 = Item(itemId: 'A', itemName: 'Item A', qty: 1);
      final item2 = Item(itemId: 'B', itemName: 'Item B', qty: 1);
      final bill = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: 'INV-1',
        invoiceDate: DateTime(2026, 1, 1),
        items: [item1, item2],
        transactionCompleted: false,
      );
      await repo.saveBill(Bills(bills: [bill]));

      await repo.deleteItemFromBill(bill, item1);
      final saved = repo.getSavedBills();
      expect(saved, isNotNull);
      expect(saved!.first.items!.length, equals(1));
      expect(saved.first.items!.first.itemId, equals('B'));
    });

    test('Bug 10: UpdateAddedBillItem increments qty when item already exists in bill',
        () async {
      final prefs = await AppSharedPrefs.getInstance();
      final repo = LocalPrefsRepoImpl(appPrefs: prefs);
      final item1 = Item(itemId: 'A', itemName: 'Item A', qty: 1);
      final bill = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: 'INV-1',
        invoiceDate: DateTime(2026, 1, 1),
        items: [item1],
        transactionCompleted: false,
      );
      await repo.saveBill(Bills(bills: [bill]));

      final bloc = BillsBloc(
        BillsInitialState(),
        partsRepository: _FakePartsRepo(),
        billsRepository: _FakeBillsRepo(),
        prefsRepo: repo,
        employeeRepository: _FakeEmployeeRepo(),
        adminRepository: _FakeAdminRepo(),
      );

      bloc.add(AddNewBillsEvent());
      await Future.delayed(const Duration(milliseconds: 50));
      final activeBill = bloc.bills.first;
      bloc.add(AddNewItemToBillEvent(bill: activeBill, items: [item1]));
      await Future.delayed(const Duration(milliseconds: 50));
      bloc.add(UpdateAddedBillItem(oldItem: item1, newItem: item1));
      await Future.delayed(const Duration(milliseconds: 50));

      expect(bloc.bills.first.items!.first.qty, equals(2));
      await bloc.close();
    });

    test('Bug 11: calculateProfit returns 0.00 for non-sales/incomplete bills',
        () {
      final expenseBill = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: 'EXP-1',
        invoiceDate: DateTime(2026, 1, 1),
        transactionType: AppStrings.expenses,
        transactionCompleted: true,
        roundoff: '2.00',
        balanceDue: '50.00',
        grandTotal: '100.00',
      );
      expect(Utils.calculateProfit(expenseBill), equals('0.00'));
    });
  });

  group('DiskHelper & updateBill & DB caching fixes', () {
    test('Bug 12: DiskHelper safely handles empty mountpoints and USB drives',
        () {
      expect(DiskHelper.resolveConfigBasePathFromMountpoints([]), isNull);

      final selected = DiskHelper.resolveConfigBasePathFromMountpoints(
        ['C:\\', 'E:\\'],
        configExists: (path) => path.startsWith('C:\\'),
      );
      expect(selected, equals('C:\\'));

      final fallback = DiskHelper.resolveConfigBasePathFromMountpoints(
        ['C:\\', 'D:\\'],
        configExists: (_) => false,
      );
      expect(fallback, equals('D:\\'));
    });

    test('Bug 13: updateBill syncs invoiceItems and inserts new partialPayments',
        () async {
      final item1 = DbItem(itemId: 'P1', itemName: 'Pad', stock: 10, minStock: 1, mrp: '100', mop: '70');
      final item2 = DbItem(itemId: 'P2', itemName: 'Disc', stock: 10, minStock: 1, mrp: '500', mop: '350');
      await DatabaseHelper.createItem(dbPath, backupDir, item1);
      await DatabaseHelper.createItem(dbPath, backupDir, item2);

      final original = Bill(
        billGeneratedBy: 'Admin',
        invoiceId: 'INV-UPD-1',
        invoiceDate: DateTime(2026, 2, 1),
        transactionType: AppStrings.sales,
        transactionCompleted: true,
        isPartiallyPaid: true,
        items: [Item(itemId: 'P1', itemName: 'Pad', qty: 1, mrp: '100')],
        partialPayments: [PartialPayment(id: 'PP-1', amount: '50', paymentMode: 'Cash')],
      );
      await DatabaseHelper.createTransaction(
          dbPath, backupDir, original, original.items!);

      final updated = original.copyWith(
        items: [
          Item(itemId: 'P1', itemName: 'Pad', qty: 2, mrp: '100'),
          Item(itemId: 'P2', itemName: 'Disc', qty: 1, mrp: '500'),
        ],
        partialPayments: [
          PartialPayment(id: 'PP-1', amount: '50', paymentMode: 'Cash'),
          PartialPayment(id: 'PP-2', amount: '150', paymentMode: 'Bank'),
        ],
      );
      await DatabaseHelper.updateBill(dbPath, backupDir, updated, 'INV-UPD-1');

      final fetched = await DatabaseHelper.getSavedBill(dbPath, 'INV-UPD-1');
      expect(fetched, isNotNull);
      expect(fetched!.items!.length, equals(2));
      expect(fetched.partialPayments!.length, equals(2));
    });
  });
}
