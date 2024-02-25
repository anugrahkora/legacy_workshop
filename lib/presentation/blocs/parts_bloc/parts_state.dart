import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsState {}

class PartsInitialState extends PartsState {}

class PartsLoadingState extends PartsState {
  final bool isLoading;

  PartsLoadingState(this.isLoading);
}

class PartsErrorState extends PartsState {
  final String message;

  PartsErrorState(this.message,);
}

class PartsListFetchedState extends PartsState {
  final List<Item> parts;

  PartsListFetchedState({required this.parts});
}

class NewPartAddedState extends PartsState {
  final Item newItem;

  NewPartAddedState({required this.newItem});
}

class ItemCheckLoadingState extends PartsState {
  final bool isLoading;

  ItemCheckLoadingState( this.isLoading);
}
class ItemUpdatingState extends PartsState {
  final bool isLoading;

  ItemUpdatingState( this.isLoading);
}

class ItemExistsStatusState extends PartsState {
  final bool itemExists;

  ItemExistsStatusState({required this.itemExists});
}

class ItemUpdatedState extends PartsState{

}

class LowStockPartsListFetchedState extends PartsState {
  final List<Item> parts;

  LowStockPartsListFetchedState({required this.parts});
}

class StockAddedState extends PartsState{

}

class AddStockLoadingState extends PartsState {
  final bool isLoading;

  AddStockLoadingState(this.isLoading);
}

class AdminPasswordLoadingState extends PartsState{
  final bool isLoading;

  AdminPasswordLoadingState(this.isLoading);
}

class AdminPasswordState extends PartsState{
  final bool isValid;

  AdminPasswordState({required this.isValid});
}

class BrandsListFetchedState extends PartsState{
  final List<String> brands;

  BrandsListFetchedState({required this.brands});
}
class CateogryListFetchedState extends PartsState{
  final List<String> category;

  CateogryListFetchedState({required this.category});
}

class PartsDeleteLoadingState extends PartsState{
  final bool isLoading;

  PartsDeleteLoadingState(this.isLoading);
}

class PartDeleteSuccessState extends PartsState{
  
}