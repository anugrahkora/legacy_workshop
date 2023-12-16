import 'package:legacy_workshop/domain/entities/bills_entity.dart';

abstract class BillsRepository {
  Future<bool> saveBill(Bill bill,String path);
  Future<List<Bill>> fetchBills(String path);
}
