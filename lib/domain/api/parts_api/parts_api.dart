import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsApi{
  Future<List<Item>> getItems(String path);
  Future<bool> addItem(Item newItem);
    Future<List<String>> getBrands(String path);
   Future<List<String>> getCatrgories(String path);
   Future<bool> deleteItem(Item item);
   Future<bool> decrementItemQuantityFromStock(String path, String itemId, int quantity);
     Future<bool> checkItemExists(String path,  String itemId,);
        Future<bool> updateItem(String path, Item newItem,String itemId);
        Future<bool> returnItems(String path, List<Item> items);
           Future<List<Item>> getLowStockItems(String path);
}