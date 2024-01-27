import 'package:legacy_workshop/domain/entities/bills_entity.dart';

abstract class DashBoardEvent {}

class DashBoardInitialEvent extends DashBoardEvent {}

class FetchPartsListEvent extends DashBoardEvent {}

class FetchTransactionsListEvent extends DashBoardEvent{}

class CreateExpenseEvent extends DashBoardEvent{
  final Bill bill;

  CreateExpenseEvent({required this.bill});
}
class AdjustCashEvent extends DashBoardEvent{
  final Bill bill;

  AdjustCashEvent({required this.bill});
}
