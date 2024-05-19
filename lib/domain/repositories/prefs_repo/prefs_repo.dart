import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PrefsRepo {
  Future<bool> clearPrefs();
  Future<bool> saveBill(Bills bill);
  List<Bill>? getSavedBills();
  Future<bool> clearBill(Bill bill,int index);
  Future<bool> setPrimaryDirectory(String path);
  String? getPrimaryDirectory();
  Future<bool> setBackupDirectory(String path);
  String? getBackupDirectory();
  Future<bool> setDefaultPrinter(String printer);
  String? getDefaultPrinter();
  Future<bool> setBillGenerator(Employee employee);
  Employee? getBillGenerator();
  Future<bool> deleteItemFromBill(Bill bill, Item item);
  Future<bool> setBillSeries(String series);
  String? getBillSeries();
}
