import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/presentation/pages/dashboard/dashboard_page.dart';

enum SortTransBy{
today,
currentYear,
currentMonth,
custom,
lifeTime

}
abstract class DashBoardEvent {}

class DashBoardInitialEvent extends DashBoardEvent {}

class FetchPartsListEvent extends DashBoardEvent {}

class FetchTransactionsListEvent extends DashBoardEvent{

}

class FetchTransactionsListByTodayEvent extends DashBoardEvent{


  
}

class FetchTransactionListByDateRangeEvent extends DashBoardEvent{
   final DateTime fromDate;
   final DateTime toDate;

  FetchTransactionListByDateRangeEvent({required this.fromDate, required this.toDate});
}

class CreateExpenseEvent extends DashBoardEvent{
  final Bill bill;

  CreateExpenseEvent({required this.bill});
}
class AdjustCashEvent extends DashBoardEvent{
  final Bill bill;

  AdjustCashEvent({required this.bill});
}

class FetchEmployeesEvent extends DashBoardEvent{

}

class CreateNewEmployeeEvent extends DashBoardEvent {
  final Employee newEmployee;

  CreateNewEmployeeEvent({required this.newEmployee});
}
class DeleteEmployeeEvent extends DashBoardEvent {
  final Employee employee;

  DeleteEmployeeEvent({required this.employee});
}

class GenerateSalesReportEvent extends DashBoardEvent{
  final List<Bill> bills;
  final DateTime date;

  GenerateSalesReportEvent({required this.bills,required this.date});
}
class GenerateTransactionsReportEvent extends DashBoardEvent{
  final List<Bill> bills;
  final DateTime date;

  GenerateTransactionsReportEvent({required this.bills,required this.date});
}

class FetchRecentSalesTransactionsEvent extends DashBoardEvent {}

class GetAdminPasswordEvent extends DashBoardEvent{
  final String adminPassword;

  GetAdminPasswordEvent({required this.adminPassword});
}
class GetExpenseNamesEvent extends DashBoardEvent{}