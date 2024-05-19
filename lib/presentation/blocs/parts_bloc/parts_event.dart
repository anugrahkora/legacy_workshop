import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsEvent {}

class PartsInitialEvent extends PartsEvent {}

class FetchPartsListEvent extends PartsEvent{}

class AddNewPartEvent extends PartsEvent{
  final Item newItem;

  AddNewPartEvent({required this.newItem});
}

class CheckIfItemExists extends PartsEvent{
 
  final String itemId;

  CheckIfItemExists({ required this.itemId,  });
}

class UpdateItemEvent extends PartsEvent{
  final Item item;
final String itemId;
  UpdateItemEvent({required this.item,required this.itemId});
}

class FetchLowStockItemsListEvent extends PartsEvent{
  final int lowStockItemLimit;

  FetchLowStockItemsListEvent({required this.lowStockItemLimit});
}

class AddStockEvent extends PartsEvent{
  final Item item;
  final int totalStock;

  AddStockEvent({required this.item, required this.totalStock});
}

class GetAdminPasswordEvent extends PartsEvent{
  final String adminPassword;

  GetAdminPasswordEvent({required this.adminPassword});
}

class GetBrandsListEvent extends PartsEvent{
  
} 
class GetCatrgoryListEvent extends PartsEvent{

} 

class DeletePartsEvent extends PartsEvent{
  final Item item;

  DeletePartsEvent({required this.item});
}