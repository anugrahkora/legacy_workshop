import 'dart:developer';
import 'dart:io';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/data/database_helper/database_helper.dart';
import 'package:legacy_workshop/domain/api/parts_api/parts_api.dart';
import 'package:legacy_workshop/domain/entities/db_entity/db_items_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;

class PartsApiImpl extends PartsApi {
  final DisksRepository repository;
  final AdminRepository adminRepository;
  PartsApiImpl({required this.repository, required this.adminRepository});
  @override
  Future<bool> addItem(Item newItem) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );
        final dbItem = DbItem.fromJson(newItem.toJson());
        await DatabaseHelper.createItem(dbPath, bkPath, dbItem).then((value) {
          if (value != 0) {
            res = true;
          }
        });
      }
      return res;
    } catch (e) {
      
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Item>> getItems(String path) async {
    List<Item> data = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getItems(dbPath, null).then((dbItems) {
          data = dbItems.map((e) => Item.fromJson(e.toJson())).toList();
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return data;
    } catch (e) {
      throw Exception(AppStrings.operationFailed);
    }
  }

  @override
  Future<bool> decrementItemQuantityFromStock(
      String path, String itemId, int quantity) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );

        await DatabaseHelper.decrementStock(dbPath, bkPath, quantity, itemId)
            .then((value) {
          if (value != 0) {
            res = true;
          }
        });
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> checkItemExists(
    String path,
    String itemId,
  ) async {
    bool res = false;
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.checkIfItemExists(dbPath, itemId).then((exists) {
          res = exists;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return res;
    } catch (e) {
      log(e.toString());
      throw Exception(AppStrings.operationFailed);
    }
  }

  @override
  Future<bool> updateItem(String path, Item newItem) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );
        final dbItem = DbItem.fromJson(newItem.toJson());
        await DatabaseHelper.updateItem(dbPath, bkPath, dbItem, newItem.itemId)
            .then((value) {
          res = true;
        });
      }

      return res;
    } on Exception catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> returnItems(String path, List<Item> items) async {
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );
        for (var item in items) {
          await DatabaseHelper.returnItem(
              dbPath, bkPath, item.qty ?? 0, item.itemId);
        }
        res = true;
      }

      return res;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<String?> _fetchPrimaryDirectory() async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    return await adminRepository.getDefaultPrimaryDir(path);
  }

  Future<String?> _fetchBackupDirectory() async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    return await adminRepository.getDefaultBackupDir(path);
  }

  @override
  Future<List<Item>> getLowStockItems(String path) async {
    List<Item> data = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getLowStockItems(dbPath).then((dbItems) {
          data = dbItems.map((e) => Item.fromJson(e.toJson())).toList();
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return data;
    } catch (e) {
      throw Exception(AppStrings.operationFailed);
    }
  }
  
  @override
  Future<List<String>> getBrands(String path) async{
    List<String> data = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getItemBrands(dbPath).then((brands) {
          data = brands;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return data;
    } catch (e) {
      throw Exception(AppStrings.operationFailed);
    }
  }
  
  @override
  Future<List<String>> getCatrgories(String path) async{
    List<String> data = [];
    try {
      final configPath = await _fetchPrimaryDirectory();

      if (configPath != null) {
        final Directory appDocumentsDir =
            Directory('$configPath/$appFolderName');

        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);

        await DatabaseHelper.getItemCategory(dbPath).then((category) {
          data = category;
        });
      } else {
        throw Exception(AppStrings.noData);
      }

      return data;
    } catch (e) {
      throw Exception(AppStrings.operationFailed);
    }
  }
  
  @override
  Future<bool> deleteItem(Item item) async{
    bool res = false;
    try {
      final path = await _fetchPrimaryDirectory();
      final backupPath = await _fetchBackupDirectory();
      if (path != null && backupPath != null) {
        final Directory appDocumentsDir = Directory('$path/$appFolderName');
        final Directory backupDir = Directory('$backupPath/$backupFolder');
        String dbPath =
            p.join(appDocumentsDir.path, databaseFolderName, primaryDb);
        String bkPath = p.join(
          backupDir.path,
          databaseFolderName,
        );
        final dbItem = DbItem.fromJson(item.toJson());
        await DatabaseHelper.deleteItem(dbPath, bkPath, dbItem, item.itemId)
            .then((value) {
          res = true;
        });
      }

      return res;
    } on Exception catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
