import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/api/bills_api/bills_api.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

class BillsApiImpl extends BillsApi {
  @override
  Future<bool> saveBill(Bill bill, String path) async {
    String fullPath = '';
    bool res = false;

    final Directory appDocDirFolder = Directory('$path/$appFolderName');
    if (await appDocDirFolder.exists()) {
      fullPath = appDocDirFolder.path;
    } else {
      final Directory appDocDirNewFolder =
          await appDocDirFolder.create(recursive: true);
      fullPath = appDocDirNewFolder.path;
    }

    File file = File("$fullPath/$transactionsFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Bills transactions = Bills.fromJson(jsonData);

      transactions.bills?.add(bill);
      await file.writeAsString(
        json.encode(
          transactions.toJson(),
        ),
      );
      res = true;
    } else {
      final transactions = Bills(
        bills: [bill],
      );
      await file.writeAsString(
        json.encode(
          transactions.toJson(),
        ),
      );
      res = true;
    }
    return res;
  }

  @override
  Future<List<Bill>> fetchBills(String path) async {
    List<Bill> res = [];

    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$transactionsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());

          res = Bills.fromJson(jsonData).bills ?? [];
        } else {
          res = [];
        }
      } else {
        res = [];
      }
      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> updateBill(Bill bill, String path) async {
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
            savedBills[billIndex] = bill;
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

  @override
  Future<bool> deleteBill(Bill bill, String path) async {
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
            savedBills.removeAt(billIndex);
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
}
