import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsApi{
  Future<List<Item>> getItems(String path);
  Future<bool> addItem(String path,Item newItem);
   Future<bool> decrementItemQuantityFromStock(String path, String itemId);
     Future<bool> checkItemExists(String path, String? itemId, String? itemName);
        Future<bool> updateItem(String path, Item newItem);
}