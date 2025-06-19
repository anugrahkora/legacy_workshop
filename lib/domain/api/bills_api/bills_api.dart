import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class BillsApi {
  Future<bool> saveBill(Bill bill,String path);
   Future<List<Bill>> fetchBills(String path);
     Future<Bill?> fetchBill(String path, String invoiceId);
   Future<List<Bill>> fetchAdvancePayments(String path, String advanceInvoiceId);
    Future<int> getReturnedQuantity(String path, String invoiceId, String itemId);
     Future<List<Bill>> fetchRecentSalesTransactions(String path);
     Future<bool> updateBill(Bill bill, String path);
     Future<bool> deleteBill(Bill bill, String path);
     Future<bool> returnItem(Bill bill, List<Item> item, String path);
       Future<List<String>> getExpensesName(String path);
        Future<int> getTransactionCount(String path);
         Future<List<Bill>> fetchBillsByDate(String path,DateTime date);
  Future<List<Bill>> fetchBillsByDateRange(String path,DateTime fromDate,DateTime toDate);

}
