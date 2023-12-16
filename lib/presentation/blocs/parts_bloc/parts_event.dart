import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class PartsEvent {}

class PartsInitialEvent extends PartsEvent {}

class FetchPartsListEvent extends PartsEvent{}

class AddNewPartEvent extends PartsEvent{
  final Item newItem;

  AddNewPartEvent({required this.newItem});
}

