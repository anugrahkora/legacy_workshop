import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsEvent {}

class PartsInitialEvent extends PartsEvent {}

class FetchPartsListEvent extends PartsEvent{}

class AddNewPartEvent extends PartsEvent{
  final Item newItem;

  AddNewPartEvent({required this.newItem});
}

class CheckIfItemExists extends PartsEvent{
  final String? itemName;
  final String? itemId;

  CheckIfItemExists({ this.itemName,  this.itemId});
}

class UpdateItemEvent extends PartsEvent{
  final Item item;

  UpdateItemEvent({required this.item});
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