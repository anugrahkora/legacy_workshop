import 'package:legacy_workshop/domain/api/parts_api/parts_api.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';

class PartsRepositoryImpl implements PartsRepository {
  final PartsApi partsApiImpl;

  PartsRepositoryImpl({required this.partsApiImpl});
  @override
  Future<bool> addItem(String path, Item newItem) {
    try {
      return partsApiImpl.addItem(path, newItem);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Item>> getItems(String path) async {
    try {
      return partsApiImpl.getItems(path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> decrementItemQuantityFromStock(String path, String itemId, int quantity) {
    try {
      return partsApiImpl.decrementItemQuantityFromStock(path, itemId,quantity);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<bool> checkItemExists(String path, String? itemId, String? itemName) {
     try {
      return partsApiImpl.checkItemExists(path, itemId, itemName);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<bool> updateItem(String path, Item newItem) {
   try {
      return partsApiImpl.updateItem(path, newItem);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<bool> returnItems(String path, List<Item> items) {
    try {
      return partsApiImpl.returnItems(path, items);
    } catch (e) {
      rethrow;
    }
  }
}
