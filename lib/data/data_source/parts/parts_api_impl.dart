import 'dart:convert';
import 'dart:io';
import 'package:collection/collection.dart';
import 'package:disks_desktop/disks_desktop.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/api/parts_api/parts_api.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

class PartsApiImpl extends PartsApi {
  final DisksRepository repository;

  PartsApiImpl({required this.repository});
  @override
  Future<bool> addItem(String path, Item newItem) async {
    bool res = false;
    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;
      } else {
        final Directory appDocDirNewFolder =
            await appDocDirFolder.create(recursive: true);
        fullPath = appDocDirNewFolder.path;
      }

      File file = File("$fullPath/$partsFile");
      if (file.existsSync()) {
        final jsonData = json.decode(await file.readAsString());
        Items items = Items.fromJson(jsonData);
        items.items?.add(newItem);
        await file.writeAsString(
          json.encode(
            items.toJson(),
          ),
        );
        res = true;
      } else {
        final itemList = Items(
          items: [newItem],
        );
        await file.writeAsString(
          json.encode(
            itemList.toJson(),
          ),
        );
        res = true;
      }
      return res;
    } catch (e) {
      res = false;
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<Item>> getItems(String path) async {
    List<Item> data = [];
    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$partsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());
          data = Items.fromJson(jsonData).items ?? [];
        }
      } else {
        throw Exception(AppStrings.noData);
      }
      return data;
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> decrementItemQuantityFromStock(
      String path, String itemId, int quantity) async {
    bool res = false;
    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$partsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());
          final items = Items.fromJson(jsonData).items ?? [];
          if (items.isNotEmpty) {
            final index = items.indexWhere((item) => item.itemId == itemId);
            Item? itemToModify =
                items.firstWhereOrNull((item) => item.itemId == itemId);

            if (itemToModify != null) {
              if (itemToModify.stock != null && itemToModify.stock! > 0) {
                int stock = itemToModify.stock!;
                stock = stock - quantity;
                itemToModify = itemToModify.copyWith(
                  stock: stock,
                );
                items[index] = itemToModify;
                final itemList = Items(
                  items: items,
                );

                await file.writeAsString(
                  json.encode(
                    itemList.toJson(),
                  ),
                );
                res = true;
              }
            } else {
              return res;
            }
          }
        }
      }
      return res;
    } on Exception catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> checkItemExists(
      String path, String? itemId, String? itemName) async {
    bool res = false;
    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$partsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());
          final items = Items.fromJson(jsonData).items ?? [];
          if (items.isNotEmpty) {
            if (itemId != null) {
              final index = items.indexWhere((item) => item.itemId == itemId);
              if (!index.isNegative) {
                res = true;
              }
            } else if (itemName != null) {
              final index =
                  items.indexWhere((item) => item.itemName == itemName);
              if (!index.isNegative) {
                res = true;
              }
            }
          }
        }
      }
      return res;
    } on Exception catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<bool> updateItem(String path, Item newItem) async {
    bool res = false;
    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$partsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());
          final items = Items.fromJson(jsonData).items ?? [];

          if (items.isNotEmpty) {
            final index =
                items.indexWhere((item) => item.itemId == newItem.itemId);

            Item? itemToModify =
                items.firstWhereOrNull((item) => item.itemId == newItem.itemId);

            if (itemToModify != null) {
              itemToModify = itemToModify.copyWith(
                gst: newItem.gst,
                mrp: newItem.mrp,
                mop: newItem.mop,
                margin: newItem.margin,
                itemName: newItem.itemName,
                description: newItem.description,
                stock: newItem.stock,
                hsnCode: newItem.hsnCode,
                discountPercentage: newItem.discountPercentage,
                brand: newItem.brand,
                category: newItem.category,
                location: newItem.location,
                minStock: newItem.minStock,
              );

              items[index] = itemToModify;
              final itemList = Items(
                items: items,
              );

              await file.writeAsString(
                json.encode(
                  itemList.toJson(),
                ),
              );
              res = true;
            }
          }
        }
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
    String fullPath = '';
    try {
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$partsFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());
          final savedItems = Items.fromJson(jsonData).items ?? [];

          for (var itemToReturn in items) {
            if (savedItems.isNotEmpty) {
              final index = savedItems
                  .indexWhere((item) => item.itemId == itemToReturn.itemId);
              Item? itemToModify = savedItems.firstWhereOrNull(
                  (item) => item.itemId == itemToReturn.itemId);

              if (itemToModify != null &&
                  savedItems[index].stock != null &&
                  itemToModify.stock != null &&
                  itemToReturn.qty != null) {
                int stock = savedItems[index].stock!;
                stock = stock + itemToReturn.qty!;
                itemToModify = itemToModify.copyWith(
                  stock: stock,
                );
                savedItems[index] = itemToModify;
              }
            }
          }
          final itemList = Items(
            items: savedItems,
          );

          await file.writeAsString(
            json.encode(
              itemList.toJson(),
            ),
          );
          res = true;
        }
      }
      return res;
    } on Exception catch (e) {
      throw Exception(e.toString());
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
