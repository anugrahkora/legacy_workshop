import 'package:legacy_workshop/domain/api/bills_api/bills_api.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';

class BillsRepositoryImpl extends BillsRepository {
  final BillsApi billsApi;

  BillsRepositoryImpl({required this.billsApi});
  @override
  Future<bool> saveBill(Bill bill, String path) {
    try {
      return billsApi.saveBill(bill, path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Bill>> fetchBills(String path) {
    try {
      return billsApi.fetchBills(path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> updateBill(Bill bill, String path) {
    try {
      return billsApi.updateBill(bill, path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> deleteBill(Bill bill, String path) {
    try {
      return billsApi.deleteBill(bill, path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> returnItem(Bill bill, List<Item> item, String path) {
    try {
      return billsApi.returnItem(bill, item, path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Bill>> fetchAdvancePayments(
      String path, String advanceInvoiceId) {
    try {
      return billsApi.fetchAdvancePayments(path, advanceInvoiceId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Bill>> fetchRecentSalesTransactions(String path) {
    try {
      return billsApi.fetchRecentSalesTransactions(path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Bill?> fetchBill(String path, String invoiceId) {
    try {
      return billsApi.fetchBill(path, invoiceId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<int> getReturnedQuantity(
      String path, String invoiceId, String itemId) {
    try {
      return billsApi.getReturnedQuantity(path, invoiceId, itemId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<String>> getExpensesName(String path) {
    try {
      return billsApi.getExpensesName(
        path,
      );
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<int> getTransactionCount(String path) {
   try {
      return billsApi.getTransactionCount(
        path,
      );
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<List<Bill>> fetchBillsByDate(String path, DateTime date) {
   try {
      return billsApi.fetchBillsByDate(
        path,
        date
      );
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<List<Bill>> fetchBillsByDateRange(String path, DateTime fromDate, DateTime toDate) {
    try {
      return billsApi.fetchBillsByDateRange(
        path,
        fromDate,
        toDate,
      );
    } catch (e) {
      rethrow;
    }
  }
}
