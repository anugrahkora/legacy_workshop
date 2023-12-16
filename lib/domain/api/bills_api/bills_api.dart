import 'package:legacy_workshop/domain/entities/bills_entity.dart';

abstract class BillsApi {
  Future<bool> saveBill(Bill bill,String path);
   Future<List<Bill>> fetchBills(String path);
}
