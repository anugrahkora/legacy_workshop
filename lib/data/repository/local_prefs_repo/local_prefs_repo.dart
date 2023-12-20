import 'dart:developer';

import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/shared_prefs/shared_prefs.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:collection/collection.dart';

class LocalPrefsRepoImpl implements PrefsRepo {
  final AppSharedPrefs appPrefs;

  LocalPrefsRepoImpl({required this.appPrefs});

  @override
  Future<bool> clearPrefs() {
    return appPrefs.clear();
  }

  @override
  List<Bill>? getSavedBills() {
    final json = appPrefs.getJson(billsKey);
    return Bills.fromJson(json).bills;
  }

  @override
  Future<bool> saveBill(Bills bill) async {

    return await appPrefs.setJson(billsKey, bill.toJson());
  }

  @override
  Future<bool> clearBill(Bill bill) async {
    final json = appPrefs.getJson(billsKey);
    List<Bill>? bills = Bills.fromJson(json).bills;
    if (bills != null && bills.isNotEmpty) {
      final index = bills
          .indexWhere((savedBill) => savedBill.invoiceId == bill.invoiceId);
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
   final json =  appPrefs.getJson(billGeneratorKey);
   return Employee.fromJson(json);
  }

  @override
  String? getDefaultPrinter() {
    // TODO: implement getDefaultPrinter
    throw UnimplementedError();
  }

  @override
  String? getPrimaryDirectory() {
    return appPrefs.getString(primaryDirectoryKey);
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
}
