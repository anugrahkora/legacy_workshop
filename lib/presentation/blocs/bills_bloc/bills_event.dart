import 'package:equatable/equatable.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

abstract class BillsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AddNewBillsEvent extends BillsEvent {}

class InitialiseBillsEvent extends BillsEvent {}

class AddNewItemToBillEvent extends BillsEvent {
  final Bill bill;
  final List<Item> items;

  AddNewItemToBillEvent({required this.bill, required this.items});
}

class SaveBillDataEvent extends BillsEvent {
  final Bill bill;

  SaveBillDataEvent({required this.bill});
}

class FetchItemListEvent extends BillsEvent {}

class SaveBillEvent extends BillsEvent {}

class ChangeSelectedBillIndex extends BillsEvent {
  final int index;

  ChangeSelectedBillIndex({required this.index});
}

class ClearBillEvent extends BillsEvent {}

class FetchAllBillEvent extends BillsEvent {}

class FetchAllEmployeeEvent extends BillsEvent {}

class FetchDefaultBillGeneratorEvent extends BillsEvent {}

class UpdateBillGeneratorEvent extends BillsEvent {
  final Employee employee;

  UpdateBillGeneratorEvent({required this.employee});
}

class UpdateAddedBillItem extends BillsEvent {
  final Item oldItem;
  final Item newItem;

  UpdateAddedBillItem({required this.oldItem, required this.newItem});
}

class PrintBillEvent extends BillsEvent {}

class OnDeleteItemEvent extends BillsEvent {
  final Item item;

  OnDeleteItemEvent({required this.item});
}

class CheckDefaultPrinterAvailable extends BillsEvent {}

class SetTransactionAsCompleteEvent extends BillsEvent {
  final Bill bill;

  SetTransactionAsCompleteEvent({required this.bill});
}

class PrintOtherBillEvent extends BillsEvent {
  final Bill bill;

  PrintOtherBillEvent({required this.bill});
}

class UpdateBillEvent extends BillsEvent{
  final Bill billToUpdate;

  UpdateBillEvent({required this.billToUpdate});
}
class DeleteBillEvent extends BillsEvent{
  final Bill billToDelete;

  DeleteBillEvent({required this.billToDelete});
}
class DeleteSelectedBillEvent extends BillsEvent{
  final Set<String> selectedBills;

  DeleteSelectedBillEvent({required this.selectedBills});
}

class ReturnInvoiceItemEvent extends BillsEvent{
  final Bill invoice;
  final List<Item> itemsToReturn;
  final String returnTotal;
  final String returnPaymentMode;

  ReturnInvoiceItemEvent({required this.invoice, required this.itemsToReturn,required this.returnTotal,required this.returnPaymentMode});
}
class GetAdminPasswordEvent extends BillsEvent{
final String adminPassword;

  GetAdminPasswordEvent({required this.adminPassword});
}

class SaveBillPdfAndTransactionEvent extends BillsEvent{
  
}

class CreateAdvancePaymentEvent extends BillsEvent{
  final Bill advancePayment;
final String advanceAmount;
  CreateAdvancePaymentEvent( {required this.advancePayment,required this.advanceAmount});
}

class GetAdvancePaymentsOfInvoiceEvent extends BillsEvent{
  final String invoiceId;

  GetAdvancePaymentsOfInvoiceEvent({required this.invoiceId});
}

class FetchBillEvent extends BillsEvent{
  final String invoiceId;

  FetchBillEvent({required this.invoiceId});

}

class GetReturnedQuantityEvent extends BillsEvent{
  final String invoiceId;
  final String itemId;

  GetReturnedQuantityEvent({required this.invoiceId, required this.itemId});
}

class GetTransactionCountEvent extends BillsEvent{

}

class SaveBillSeriesEvent extends BillsEvent{
  final String series;

  SaveBillSeriesEvent({required this.series});
}

class GetBillSeriesEvent extends BillsEvent{}