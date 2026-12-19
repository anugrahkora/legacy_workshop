import 'dart:convert';
import 'dart:io';

import 'package:encrypt/encrypt.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/api/admin_api/admin_api.dart';
import 'package:legacy_workshop/domain/entities/config_entity.dart';
import 'package:legacy_workshop/utils/encrypt_decrypt.dart';
import 'package:path_provider/path_provider.dart';

class AdminApiImpl extends AdminApi {
  @override
  Future<bool> checkIfConfigExists(path) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      res = true;
    } else {
      res = false;
    }
    return res;
  }

  @override
  Future<bool> createAdminPassword(
    String password,
    String path,
  ) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(
        admin: encrypt(securityKey, password).base64,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      final config = Config(
        admin: encrypt(securityKey, password).base64,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    }
    return res;
  }

  @override
  Future<bool> updateAdminPassword(
    String password,
    String path,
  ) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);
    
      Encrypted encrypted = encrypt(securityKey, password);

      final configToSet = config.copyWith(
        admin: encrypted.base64,
      );

      await file.writeAsString(
        json.encode(
          configToSet.toJson(),
        ),
      );
      res = true;
    } else {
      res = false;
    }
    return res;
  }

  @override
  Future<String?> getAdminPassword(path) async {
    String? password;

    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$configFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());

          password = Config.fromJson(jsonData).admin;
        }
      } else {
        throw Exception(AppStrings.noData);
      }
      return password;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String?> getDefaultBackupDir(String path) async {
    String? dir;

    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$configFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());

          dir = Config.fromJson(jsonData).defaultBackupDir;
        }
      } else {
        throw Exception(AppStrings.noData);
      }
      return dir;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String?> getDefaultPrimaryDir(String path) async {
    String? dir;

    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$configFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());

          dir = Config.fromJson(jsonData).defaultPrimaryDir;
        }
      } else {
        throw Exception(AppStrings.noData);
      }
      return dir;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String?> getDefaultPrinterDir(String path) async {
    String? printer;

    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$configFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());

          printer = Config.fromJson(jsonData).defaultPrinter;
        }
      } else {
        throw Exception(AppStrings.noData);
      }
      return printer;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> setDefaultBackupDir(
    String dir,
    String path,
  ) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(
        defaultBackupDir: dir,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      final config = Config(
        defaultBackupDir: dir,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    }
    return res;
  }

  @override
  Future<bool> setDefaultPrimaryDir(
    String dir,
    String path,
  ) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(
        defaultPrimaryDir: dir,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      final config = Config(
        defaultPrimaryDir: dir,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    }
    return res;
  }

  @override
  Future<bool> setDefaultPrinterDir(
    String printer,
    String path,
  ) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(
        defaultPrinter: printer,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      final config = Config(
        defaultPrinter: printer,
      );
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    }
    return res;
  }

  @override
  Future<bool> setConfig(Config config, String path) async {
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

    File file = File("$fullPath/$configFile");
    final adminPassword = config.admin;
    Encrypted encrypted = encrypt(securityKey, adminPassword!);

    final configToSet = config.copyWith(
      admin: encrypted.base64,
    );
    if (file.existsSync()) {
      res = false;
    } else {
      await file.writeAsString(
        json.encode(
          configToSet.toJson(),
        ),
      );
      res = true;
    }
    return res;
  }

  @override
  Future<bool> updateBackupDir(String dir, String path) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(defaultBackupDir: dir);
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      res = false;
    }
    return res;
  }

  @override
  Future<bool> updateDefaultPrinterDir(String printer, String path) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(defaultPrinter: printer);
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      res = false;
    }
    return res;
  }

  @override
  Future<bool> updatePrimaryDir(String dir, String path) async {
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

    File file = File("$fullPath/$configFile");

    if (file.existsSync()) {
      final jsonData = json.decode(await file.readAsString());
      Config config = Config.fromJson(jsonData);

      config = config.copyWith(defaultPrimaryDir: dir);
      await file.writeAsString(
        json.encode(
          config.toJson(),
        ),
      );
      res = true;
    } else {
      res = false;
    }
    return res;
  }

  @override
  Future<String> generateGSTReport(
      List<int> bytes, String fileName, String path) {
    // TODO: implement generateGSTReport
    throw UnimplementedError();
  }

  @override
  Future<String> generateSalesReport(
      List<int> bytes, String fileName, String path) async {




    String fullPath = '';
    final Directory? appDownloadsDir = await getDownloadsDirectory();
   
    
   
    if (appDownloadsDir != null && await appDownloadsDir.exists()) {
      final Directory reportSaveDir = Directory(
          '${appDownloadsDir.path}/$reportsFolderName');

      if (await reportSaveDir.exists()) {
        fullPath = reportSaveDir.path;
      } else {
        final Directory reportSaveDirNew =
            await reportSaveDir.create(recursive: true);
        fullPath = reportSaveDirNew.path;
      }
    }

    File file = File("$fullPath/sales_report_$fileName.xlsx");

    final report = await file.writeAsBytes(bytes);

    return report.path;
  }
  
  @override
  Future<String> generateTransactionsReport(List<int> bytes, String fileName, String path)async {
  
    String fullPath = '';
    final Directory? appDownloadsDir = await getDownloadsDirectory();

    if (appDownloadsDir != null && await appDownloadsDir.exists()) {
      final Directory reportSaveDir =
          Directory('${appDownloadsDir.path}/$reportsFolderName');

      if (await reportSaveDir.exists()) {
        fullPath = reportSaveDir.path;
      } else {
        final Directory reportSaveDirNew =
            await reportSaveDir.create(recursive: true);
        fullPath = reportSaveDirNew.path;
      }
    }

    File file = File("$fullPath/transactions_report_$fileName.xlsx");

    final report = await file.writeAsBytes(bytes);

    return report.path;
  }
}
