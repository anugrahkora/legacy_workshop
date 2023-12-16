import 'package:legacy_workshop/domain/entities/bills_entity.dart';

abstract class PrefsRepo {
  Future<bool> clearPrefs();
  Future<bool> saveBill(Bills bill);
  List<Bill>? getSavedBills();
  Future<bool> clearBill(Bill bill);
}
