import 'package:legacy_workshop/domain/api/admin_api/admin_api.dart';
import 'package:legacy_workshop/domain/entities/config_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';

class AdminRepositoryImpl extends AdminRepository{
  final AdminApi adminApi;

  AdminRepositoryImpl({required this.adminApi});
  @override
  Future<bool> createAdminPassword(String password, String path, ) {
    return adminApi.createAdminPassword(password, path,);
  }

  @override
  Future<bool> updateAdminPassword(String password, String path, ) {
  return adminApi.updateAdminPassword(password, path,);
  }
  
  @override
  Future<String?> getAdminPassword(path) {
    return adminApi.getAdminPassword(path);
  }
  
  @override
  Future<bool> checkIfConfigExists(path) {
   return adminApi.checkIfConfigExists(path);
  }
  
  @override
  Future<String?> getDefaultBackupDir(String path) {
   return adminApi.getDefaultBackupDir(path);
  }
  
  @override
  Future<String?> getDefaultPrimaryDir(String path) {
    return adminApi.getDefaultPrimaryDir(path);
  }
  
  @override
  Future<String?> getDefaultPrinterDir(String path) {
    return adminApi.getDefaultPrinterDir(path);
  }
  
  @override
  Future<bool> setDefaultBackupDir(String dir, String path, ) {
   return adminApi.setDefaultBackupDir(dir, path,);
  }
  
  @override
  Future<bool> setDefaultPrimaryDir(String dir, String path, ) {
    return adminApi.setDefaultPrimaryDir(dir, path,);
  }
  
  @override
  Future<bool> setDefaultPrinterDir(String printer, String path, ) {
    return adminApi.setDefaultPrinterDir(printer, path,);
  }

  @override
  Future<bool> setConfig(Config config, String path) {
   return adminApi.setConfig(config, path);
  }
  
  @override
  Future<bool> updateBackupDir(String dir, String path) {
   return adminApi.updateBackupDir(dir, path);
  }
  
  @override
  Future<bool> updateDefaultPrinterDir(String printer, String path) {
   return adminApi.updateDefaultPrinterDir(printer, path);
  }
  
  @override
  Future<bool> updatePrimaryDir(String dir, String path) {
    return adminApi.updatePrimaryDir(dir, path);
  }
  
  @override
  Future<String> generateGSTReport(List<int> bytes, String fileName, String path) {
    // TODO: implement generateGSTReport
    throw UnimplementedError();
  }
  
  @override
  Future<String> generateSalesReport(List<int> bytes, String fileName, String path) {
    return adminApi.generateSalesReport(bytes, fileName, path);
  }
  
  @override
  Future<String> generateTransactionsReport(List<int> bytes, String fileName, String path) {
     return adminApi.generateTransactionsReport(bytes, fileName, path);
  }

}