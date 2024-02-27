import 'package:legacy_workshop/domain/entities/config_entity.dart';

abstract class AdminApi {
  Future<bool> createAdminPassword(
      String password, String path,);
  Future<bool> updateAdminPassword(
      String password, String path,);
        Future<String?> getAdminPassword(String path);
  Future<bool> checkIfConfigExists(String path);
  Future<bool> setDefaultPrimaryDir(String dir, String path,);
  Future<bool> setDefaultBackupDir(String dir, String path,);
  Future<bool> setDefaultPrinterDir(
      String printer, String path,);
  Future<String?> getDefaultPrimaryDir(String path);
  Future<String?> getDefaultBackupDir(String path);
  Future<String?> getDefaultPrinterDir(String path);
  Future<bool> setConfig(Config config, String path);
  Future<bool> updatePrimaryDir(String dir, String path);
  Future<bool> updateBackupDir(String dir, String path);
  Future<bool> updateDefaultPrinterDir(String printer, String path);
  Future<String> generateSalesReport(List<int> bytes, String fileName, String path);
    Future<String> generateTransactionsReport(
      List<int> bytes, String fileName, String path);
  Future<String> generateGSTReport(List<int> bytes, String fileName, String path);
}
