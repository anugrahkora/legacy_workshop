import 'package:legacy_workshop/domain/entities/transaction_entity.dart';

abstract class TransactionRepository{
  Future<bool> saveTransaction(Transaction transaction);
  
}