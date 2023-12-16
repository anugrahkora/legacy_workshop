import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsState {

}

class PartsInitialState extends PartsState{}

class PartsLoadingState extends PartsState {
  final bool isLoading;

  PartsLoadingState(this.isLoading);
}

class PartsErrorState extends PartsState{
  final String message;

  PartsErrorState(this.message);
}

class PartsListFetchedState extends PartsState{
  final List<Item> parts;

  PartsListFetchedState({required this.parts});
}

class NewPartAddedState extends PartsState{
  final Item newItem;

  NewPartAddedState({required this.newItem});
}