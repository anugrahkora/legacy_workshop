import 'dart:developer';

import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/shared_prefs/shared_prefs.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';

class LocalPrefsRepoImpl implements PrefsRepo {
  final AppSharedPrefs appPrefs;

  LocalPrefsRepoImpl({required this.appPrefs});

  @override
  Future<bool> clearPrefs() {
    return appPrefs.clear();
  }

  @override
  List<Bill>? getSavedBills() {
    List<Bill>? res;
    if (appPrefs.containsKey(billsKey)) {
      final json = appPrefs.getJson(billsKey);
      res = Bills.fromJson(json).bills;
    }
    return res;
  }

  @override
  Future<bool> saveBill(Bills bill) async {
    return await appPrefs.setJson(billsKey, bill.toJson());
  }

  @override
  Future<bool> clearBill(Bill bill, int index) async {
    final json = appPrefs.getJson(billsKey);
    List<Bill>? bills = Bills.fromJson(json).bills;
    if (bills != null && bills.isNotEmpty) {
      // print('invoice id ${bill.invoiceId}');
      // print('length ${bills.length}');
      // final index = bills.indexWhere((savedBill) {
      //   print('saved invoice id ${savedBill.invoiceId}');

      //   return savedBill.invoiceId == bill.invoiceId;
      // });
      if (!index.isNegative) {
        bills.removeAt(index);

        return await appPrefs.setJson(billsKey, Bills(bills: bills).toJson());
      }
    }
    return false;
  }

  @override
  String? getBackupDirectory() {}

  @override
  Employee? getBillGenerator() {
    Employee? data;
    final exists = appPrefs.containsKey(billGeneratorKey);
    if (exists) {
      final json = appPrefs.getJson(billGeneratorKey);
      data = Employee.fromJson(json);
    }
    return data;
  }

  @override
  String? getDefaultPrinter() {
    // TODO: implement getDefaultPrinter
    throw UnimplementedError();
  }

  @override
  String? getPrimaryDirectory() {
    String? res;
    if (appPrefs.containsKey(primaryDirectoryKey)) {
      res = appPrefs.getString(primaryDirectoryKey);
    }
    return res;
  }

  @override
  Future<bool> setBackupDirectory(String path) {
    // TODO: implement setBackupDirectory
    throw UnimplementedError();
  }

  @override
  Future<bool> setBillGenerator(Employee employee) {
    return appPrefs.setJson(billGeneratorKey, employee.toJson());
  }

  @override
  Future<bool> setDefaultPrinter(String printer) {
    // TODO: implement setDefaultPrinter
    throw UnimplementedError();
  }

  @override
  Future<bool> setPrimaryDirectory(String path) {
    return appPrefs.setString(primaryDirectoryKey, path);
  }

  @override
  Future<bool> deleteItemFromBill(Bill bill, Item item) async {
    final json = appPrefs.getJson(billsKey);
    Bills savedBill = Bills.fromJson(json);
    List<Bill> savedBills = Bills.fromJson(json).bills ?? [];
    if (savedBills.isNotEmpty) {
      log('here 1');
      final billIndex = savedBills
          .indexWhere((element) => element.invoiceId == bill.invoiceId);

      if (!billIndex.isNegative) {
        log('here 2');
        if (savedBills[billIndex].items != null &&
            savedBills[billIndex].items!.isNotEmpty) {
          final index = savedBills[billIndex]
              .items!
              .indexWhere((element) => element.itemId == item.itemId);
          if (!index.isNegative) {
            log('here 3');
            List<Item> prevItems = savedBills[billIndex].items!;
            log('prev length ${prevItems.length}');
            prevItems.removeAt(index);
            log('prev length ${prevItems.length}');
            savedBills[billIndex] = savedBills[billIndex].copyWith(
              items: prevItems,
            );
            savedBill.copyWith(bills: savedBills);
          }
        }
      }
    }

    return await appPrefs.setJson(billsKey, savedBill.toJson());
  }

  @override
  String? getBillSeries() {
    return appPrefs.getString(seriesKey);
  }

  @override
  Future<bool> setBillSeries(String series) {
    return appPrefs.setString(seriesKey, series);
  }
}
