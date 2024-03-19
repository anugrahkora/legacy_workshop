import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class DashBoardState {}

class DashBoardInitialState extends DashBoardState {}

class PartsListFetchedState extends DashBoardState {
  final List<Item> parts;

  PartsListFetchedState({required this.parts});
}

class TransactionsFetchedState extends DashBoardState {
  final List<Bill> bills;

  TransactionsFetchedState({required this.bills});
}
class RecentTransactionsFetchedState extends DashBoardState {
  final List<Bill> bills;

  RecentTransactionsFetchedState({required this.bills});
}

class DashBoardLoadingState extends DashBoardState {
  final bool isLoading;

  DashBoardLoadingState(this.isLoading);
}
class FetchTransactionLoadingState extends DashBoardState {
  final bool isLoading;

  FetchTransactionLoadingState(this.isLoading);
}
class FetchItemsLoadingState extends DashBoardState {
  final bool isLoading;

  FetchItemsLoadingState(this.isLoading);
}
class FetchEmployeesLoadingState extends DashBoardState {
  final bool isLoading;

  FetchEmployeesLoadingState(this.isLoading);
}

class DashBoardErrorState extends DashBoardState{
  final String message;

  DashBoardErrorState(this.message);
}

class ExpenseCreatedState extends DashBoardState{

}

class ExpenseCreationLoadingState extends DashBoardState {
  final bool isLoading;

  ExpenseCreationLoadingState(this.isLoading);
}
class CashAdjustmentLoadingState extends DashBoardState {
  final bool isLoading;

  CashAdjustmentLoadingState(this.isLoading);
}

class CashAdjustmentCreatedState extends DashBoardState {}

class EmployeesListFetchedState extends DashBoardState{
  final List<Employee> employees;

  EmployeesListFetchedState({required this.employees});
}

class NewEmployeeCreatedState extends DashBoardState{
  
}

class SalesReportGenerationLoadingState extends DashBoardState {
  final bool isLoading;

  SalesReportGenerationLoadingState(this.isLoading);
}
class SalesReportCreatedState extends DashBoardState {
  final String dir;

  SalesReportCreatedState({required this.dir});
}

class EmployeeDeletedState extends DashBoardState{

}

class AdminPasswordLoadingState extends DashBoardState{
  final bool isLoading;

  AdminPasswordLoadingState(this.isLoading);
}

class AdminPasswordState extends DashBoardState{
  final bool isValid;

  AdminPasswordState({required this.isValid});
}

class ExpensesNamesLoadingState extends DashBoardState{
  final bool isLoading;

  ExpensesNamesLoadingState(this.isLoading);
}


class ExpensesNamesLoadedState extends DashBoardState{
  final List<String> expensesNames;

  ExpensesNamesLoadedState({required this.expensesNames});
}
