import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class BillsApi {
  Future<bool> saveBill(Bill bill,String path);
   Future<List<Bill>> fetchBills(String path);
   Future<List<Bill>> fetchAdvancePayments(String path, String advanceInvoiceId);
     Future<List<Bill>> fetchRecentSalesTransactions(String path);
     Future<bool> updateBill(Bill bill, String path);
     Future<bool> deleteBill(Bill bill, String path);
     Future<bool> returnItem(Bill bill, List<Item> item, String path);
}
