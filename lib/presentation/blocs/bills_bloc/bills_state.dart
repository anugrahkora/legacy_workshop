import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class BillsState {
 
}

class BillsInitialState extends BillsState {}

class BillsInitialisedState extends BillsState {
  final List<Bill> bills;

  BillsInitialisedState({required this.bills});
}

class NewBillAddedState extends BillsState {
  final List<Bill> bills;

  NewBillAddedState({required this.bills});
}

class NewItemAddedToBillState extends BillsState {
  final Bill bill;
  final List<Bill> bills;
  final List<Item> items;

  NewItemAddedToBillState({required this.bill,required this.bills, required this.items});
}

class BillsErrorState extends BillsState{
  final String? message;
final ErrorType error;
  BillsErrorState(this.message, this.error);
}

class BillDataSavedState extends BillsState{
  final List<Bill> bills;
  final Bill bill;

  BillDataSavedState({required this.bills,required this.bill});
}

class BillsLoadingState extends BillsState {
  final bool isLoading;

  BillsLoadingState(this.isLoading);
}

class ItemListFetchedState extends BillsState{
  final List<Item> items;

  ItemListFetchedState({required this.items});
}

class ItemListLoadingState extends BillsState{
  final bool isLoading;

  ItemListLoadingState(this.isLoading);
}

class BillIndexChangedState extends BillsState{
  final int index;
final Bill bill;
  BillIndexChangedState({required this.index,required this.bill});
}
class BillsSavingLoadingState extends BillsState{
  final bool isLoading;

  BillsSavingLoadingState(this.isLoading);
}

class BillsSavedState extends BillsState{
  
}
class BillClearedState extends BillsState{
  final List<Bill> bills;
  final int newBillIndex;
  BillClearedState(  {required this.newBillIndex, required this.bills,});
}

class BillsFetchedState extends BillsState{
  final List<Bill> bills;

  BillsFetchedState({required this.bills});
}
class BillFetchedState extends BillsState{
  final Bill? bill;

  BillFetchedState({required this.bill});
}
class EmployeeFetchedState extends BillsState{
  final List<Employee> employees;
  final Employee defaultEmployee;

  EmployeeFetchedState({required this.employees,required this.defaultEmployee});
}

class DefaultEmployeeFetchedState extends BillsState{
  final Employee employee;

  DefaultEmployeeFetchedState({required this.employee});
}

class AddedItemUpdatedState extends BillsState{
  final Bill updatedBill;
 

  AddedItemUpdatedState({ required this.updatedBill});

}

class BillGeneratorSetState extends BillsState{
  final Employee employee;

  BillGeneratorSetState({required this.employee});
}

class BillPrintedSuccessState extends BillsState{
   final Bill bill;
  final List<Bill> bills;

  BillPrintedSuccessState({required this.bill, required this.bills});
}

class PrintingLoadingState extends BillsState{
  final bool isLoading;

  PrintingLoadingState(this.isLoading);
}

class BillItemRemovedState extends BillsState
{
  final Bill bill;
  final List<Bill> bills;

  BillItemRemovedState({required this.bill, required this.bills});
}

class DefaultPrinterAvailableCheckingState extends BillsState{
  final bool isLoading;

  DefaultPrinterAvailableCheckingState( this.isLoading);
}

class DefaultPrinterStatusState extends BillsState {
  final bool isAvailable;
  final String? name;

  DefaultPrinterStatusState( this.isAvailable,this.name);
}

class PrintedSuccessState extends BillsState {
  final Bill bill;
  final List<Bill> bills;

  PrintedSuccessState({required this.bill, required this.bills});
}

class BillUpdatedState extends BillsState{

}

class BillUpdateLoadingStateState extends BillsState {
  final bool isLoading;

  BillUpdateLoadingStateState(this.isLoading);
}

class BillDeletedState extends BillsState {}

class BillDeleteLoadingStateState extends BillsState {
  final bool isLoading;

  BillDeleteLoadingStateState(this.isLoading);
}
class InvoiceReturnSuccessState extends BillsState{

}

class InvoiceReturnLoadingState extends BillsState{
  final bool isLoading;

  InvoiceReturnLoadingState(this.isLoading);
}

class AdminLoadingState extends BillsState {
  final bool isLoading;

  AdminLoadingState(this.isLoading);
}

class AdminPasswordFetchState extends BillsState{
  final String adminPassword;

  AdminPasswordFetchState({required this.adminPassword});
}

class AdminPasswordState extends BillsState{
  final bool isValid;

  AdminPasswordState({required this.isValid});
}

class SavingLoadingState extends BillsState {
  final bool isLoading;

  SavingLoadingState(this.isLoading);
}

class BillPdfTransactionSavedState extends BillsState{
  final Bill bill;
  final List<Bill> bills;

  BillPdfTransactionSavedState({required this.bill, required this.bills});
}

class AdvancePaymentCreatedState extends BillsState{
  final Bill bill;
    final List<Bill> bills;
  final Bill advance;

  AdvancePaymentCreatedState({required this.bill, required this.bills,required this.advance});
}

class AdvanceFetchLoadingState extends BillsState {
  final bool isLoading;

  AdvanceFetchLoadingState(this.isLoading);
}

class AdvancePaymentsLoadedState extends BillsState{
  final List<Bill> advances;

  AdvancePaymentsLoadedState({required this.advances});
}

class BillItemReturnedQuantityFetchedState extends BillsState{
   final int quantity;
   final String itemId;

  BillItemReturnedQuantityFetchedState({required this.quantity,required this.itemId});
}
class ReturnQuantityFetchLoadingState extends BillsState{
  final bool isLoading;

  ReturnQuantityFetchLoadingState( this.isLoading);
}

class TransactionCountFetchedState extends BillsState{
  final int count;

  TransactionCountFetchedState({required this.count});
}

class BillSeriesSetState extends BillsState{

}

class BillSeriesFetchedState extends BillsState{
  final String series;

  BillSeriesFetchedState({required this.series});
}