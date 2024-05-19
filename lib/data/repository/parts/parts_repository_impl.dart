import 'package:legacy_workshop/domain/api/parts_api/parts_api.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';

class PartsRepositoryImpl implements PartsRepository {
  final PartsApi partsApiImpl;

  PartsRepositoryImpl({required this.partsApiImpl});
  @override
  Future<bool> addItem( Item newItem) {
    try {
      return partsApiImpl.addItem(newItem);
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
  Future<bool> checkItemExists(String path, String itemId,) {
     try {
      return partsApiImpl.checkItemExists(path, itemId,);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<bool> updateItem(String path, Item newItem,String itemId) {
   try {
      return partsApiImpl.updateItem(path, newItem,itemId);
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
  
  @override
  Future<List<Item>> getLowStockItems(String path) {
   try {
      return partsApiImpl.getLowStockItems(path);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<List<String>> getBrands(String path) {
    try {
      return partsApiImpl.getBrands(path);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<List<String>> getCatrgories(String path) {
    try {
      return partsApiImpl.getCatrgories(path);
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<bool> deleteItem(Item item) {
   try {
      return partsApiImpl.deleteItem( item);
    } catch (e) {
      rethrow;
    }
  }
}
