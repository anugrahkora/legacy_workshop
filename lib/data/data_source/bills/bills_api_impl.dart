import 'dart:convert';
import 'dart:io';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/data/database_helper/database_helper.dart';
import 'package:legacy_workshop/domain/api/bills_api/bills_api.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;

class BillsApiImpl extends BillsApi {
  final AdminRepository adminRepository;

  BillsApiImpl({required this.adminRepository});
  @override
  Future<bool> saveBill(Bill bill, String path) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );

        await DatabaseHelper.createTransaction(
            dbPath, bkPath, bill, bill.items ?? []);
        res = true;
      }
      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Bill>> fetchBills(String path) async {
    List<Bill> res = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getSavedBills(dbPath, null).then((bills) {
          res = bills;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> updateBill(Bill bill, String path) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );

        await DatabaseHelper.updateBill(dbPath, bkPath, bill, bill.invoiceId);
        res = true;
      }
      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> deleteBill(Bill bill, String path) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );

        await DatabaseHelper.deleteBill(dbPath, bkPath, bill.invoiceId);
        res = true;
      }
      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> returnItem(Bill bill, List<Item> item, String path) async {
    bool res = false;

    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$transactionsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());

          List<Bill> savedBills = Bills.fromJson(jsonData).bills ?? [];
          final billIndex = savedBills
              .indexWhere((savedBill) => savedBill.invoiceId == bill.invoiceId);
          if (!billIndex.isNegative) {
            savedBills[billIndex] = savedBills[billIndex].copyWith(items: item);
            final transactions = Bills(bills: savedBills);
            await file.writeAsString(
              json.encode(
                transactions.toJson(),
              ),
            );
            res = true;
          }
        }
      }
      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<String?> _fetchPrimaryDirectory() async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    return await adminRepository.getDefaultPrimaryDir(path);
  }

  Future<String?> _fetchBackupDirectory() async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    return await adminRepository.getDefaultBackupDir(path);
  }

  @override
  Future<List<Bill>> fetchAdvancePayments(
      String path, String advanceInvoiceId) async {
    List<Bill> res = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getAdvancePayments(dbPath, advanceInvoiceId)
            .then((bills) {
          res = bills;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Bill>> fetchRecentSalesTransactions(String path) async {
    List<Bill> res = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getRecentSalesTransactions(dbPath).then((bills) {
          res = bills;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<Bill?> fetchBill(String path, String invoiceId) async {
    Bill? res;
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getSavedBill(dbPath, invoiceId).then((bill) {
          res = bill;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<int> getReturnedQuantity(
      String path, String invoiceId, String itemId) async {
    int res = 0;
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getReturnedQuantity(dbPath, invoiceId, itemId)
            .then((quantity) {
          res = quantity;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<String>> getExpensesName(String path) async {
    List<String> namesList = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getExpenseNames(
          dbPath,
        ).then((names) {
          namesList.addAll(names);
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return namesList;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  
  @override
  Future<int> getTransactionCount(String path)async {
   int res=-1;
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getTransactionCount(
          dbPath,
        ).then((count) {
          res=count;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  
  @override
  Future<List<Bill>> fetchBillsByDate(String path, DateTime date)async {
    List<Bill> res = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getBillsBasedOnDate(dbPath, date,null).then((bills) {
          res = bills;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
  
  @override
  Future<List<Bill>> fetchBillsByDateRange(String path, DateTime fromDate, DateTime toDate)async {
   List<Bill> res = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getBillsBasedOnDateRange(dbPath, fromDate,toDate,null).then((bills) {
          res = bills;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
