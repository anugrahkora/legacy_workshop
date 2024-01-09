import 'package:legacy_workshop/domain/entities/transaction_entity.dart';

abstract class CashCounterState{

}


class CashCounterInitialState extends CashCounterState{
  
}

class TransactionsFetchedState extends CashCounterState{
  final List<Transaction> transactions;

  TransactionsFetchedState({required this.transactions});
}

class CashCounterLoadingState extends CashCounterState{
  final bool isLoading;

  CashCounterLoadingState(this.isLoading);
}

class CashCounterErrorState extends CashCounterState{
  final String message;

  CashCounterErrorState(this.message);
}