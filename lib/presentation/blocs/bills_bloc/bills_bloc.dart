// ignore_for_file: prefer_final_fields

import 'dart:async';
import 'dart:developer';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/utils/utils.dart';

class BillsBloc extends Bloc<BillsEvent, BillsState> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final PrefsRepo prefsRepo;
  BillsBloc(super.initialState,
      {required this.partsRepository,
      required this.billsRepository,
      required this.prefsRepo,
      required this.employeeRepository}) {
    on<InitialiseBillsEvent>(_initialiseBills);
    on<ChangeSelectedBillIndex>(_changeBillIndex);
    on<AddNewBillsEvent>(_addNewBill);
    on<AddNewItemToBillEvent>(_addNewItem);
    on<SaveBillDataEvent>(_saveBillData);
    on<FetchItemListEvent>(_fetchItemList);
    on<SaveBillEvent>(_saveBill);
    on<ClearBillEvent>(_clearBill);
    on<FetchAllBillEvent>(_fetchAllBills);
    on<FetchAllEmployeeEvent>(_fetchAllEmployee);
    on<FetchDefaultBillGeneratorEvent>(_fetchDefaultBillGenerator);
  }
  final repository = DisksRepository();
  List<Disk> disks = [];
  List<Bill> _bills = [];
  int _selectedBillIndex = 0;

  int get selectedBill => _selectedBillIndex;
  List<Bill> get bills => _bills;

  FutureOr<void> _initialiseBills(
      InitialiseBillsEvent event, Emitter<BillsState> emit) async {
    emit(BillsLoadingState(true));
    final savedBills = prefsRepo.getSavedBills();
    if (savedBills != null && savedBills.isNotEmpty) {
      _bills = savedBills;
      // _bills.forEach((element) {
      //   log(element.toJson().toString());
      // });
    } else {
      _bills = [
        Bill(
            invoiceId: Utils.generateBillNumber(),
            invoiceDate: DateTime.now(),
            items: [],
            billGeneratedBy: 'Admin'),
      ];
    }
    emit(BillsInitialisedState(
      bills: _bills,
    ));
  }

  FutureOr<void> _changeBillIndex(
      ChangeSelectedBillIndex event, Emitter<BillsState> emit) {
    if (event.index < _bills.length) {
      _selectedBillIndex = event.index;

      emit(BillIndexChangedState(index: _selectedBillIndex));
    }
  }

  FutureOr<void> _addNewBill(AddNewBillsEvent event, Emitter<BillsState> emit) {
    final prevLength = _bills.length;
    if (prevLength < 10) {
      _bills.add(
        Bill(
            invoiceId: Utils.generateBillNumber(),
            invoiceDate: DateTime.now(),
            items: [],
            billGeneratedBy: 'Admin'),
      );
      if (_bills.length > prevLength) {
        emit(NewBillAddedState(bills: _bills));
      }
    }
  }

  FutureOr<void> _addNewItem(
      AddNewItemToBillEvent event, Emitter<BillsState> emit) {
    final index =
        _bills.indexWhere((bill) => bill.invoiceId == event.bill.invoiceId);
    if (!index.isNegative) {
      List<Item>? items = _bills[index].items;
      if (items != null) {
        final existingIndex =
            items.indexWhere((item) => item.itemId == event.items.first.itemId);
        if (!existingIndex.isNegative) {
          int quantity = items[existingIndex].qty ?? 0;
          quantity = quantity + 1;
          items[existingIndex] = items[existingIndex].copyWith(
            qty: quantity,
          );
        } else {
          items.addAll(event.items);
        }
      } else {
        items ??= event.items;
      }
      _bills[index] = _bills[index].copyWith(items: items);

      emit(NewItemAddedToBillState(bill: _bills[index], items: items));
    }
  }

  FutureOr<void> _saveBillData(
    SaveBillDataEvent event,
    Emitter<BillsState> emit,
  ) async {
    final index =
        _bills.indexWhere((bill) => bill.invoiceId == event.bill.invoiceId);

    if (!index.isNegative) {
      _bills[index] = _bills[index].copyWith(
        userId: event.bill.userId,
        clientId: event.bill.clientId,
        invoiceDate: event.bill.invoiceDate,
        billGeneratedBy: event.bill.billGeneratedBy,
        invoiceId: event.bill.invoiceId,
        paid: event.bill.paid,
        subTotal: event.bill.subTotal,
        comment: event.bill.comment,
        transactionType: event.bill.transactionType,
        items: event.bill.items,
        customerMobile: event.bill.customerMobile,
        customerName: event.bill.customerName,
        vehicleNumber: event.bill.vehicleNumber,
        odometerReading: event.bill.odometerReading,
      );
      final billToSave = Bills(
        bills: _bills,
      );

      final saved = await prefsRepo.saveBill(
        billToSave,
      );
      if (saved) {
        emit(BillDataSavedState(bills: _bills,bill: _bills[index]));
      }
    }
  }

  FutureOr<void> _fetchItemList(
    FetchItemListEvent event,
    Emitter<BillsState> emit,
  ) async {
    emit(ItemListLoadingState(true));
    try {
      const path = 'path';
      await partsRepository.getItems(path).then((items) {
        final filteredItems = items.where(
          (item) {
            final stock = item.stock ?? 0;
            return stock > 0;
          },
        ).toList();
        filteredItems.where(
          (item) {
            return true;
          },
        );
        emit(ItemListFetchedState(items: filteredItems));
      });
    } catch (e) {
      emit(BillsErrorState(e.toString(), ErrorType.error));
    }
    emit(ItemListLoadingState(false));
  }

  FutureOr<void> _saveBill(
    SaveBillEvent event,
    Emitter<BillsState> emit,
  ) async {
    bool res = true;
    try {
      emit(BillsSavingLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      if (_bills[_selectedBillIndex].items != null &&
          _bills[_selectedBillIndex].items!.isEmpty) {
        emit(BillsErrorState("No Items Added", ErrorType.info));
      } else {
        await billsRepository
            .saveBill(_bills[_selectedBillIndex], path)
            .then((success) async {
          if (success) {
            for (Item item in _bills[_selectedBillIndex].items!) {
              bool decremented = await partsRepository
                  .decrementItemQuantityFromStock(path, item.itemId);
              if (!decremented) {
                res = false;
                break;
              }
            }

            if (res) {
              emit(BillsSavedState());
            } else {
              emit(BillsErrorState("Failed To Save Bill", ErrorType.error));
            }
          }
        });
      }
    } catch (e) {
      emit(BillsErrorState("Failed To Save Bill", ErrorType.error));
    }
    emit(BillsSavingLoadingState(false));
  }

  FutureOr<void> _clearBill(
      ClearBillEvent event, Emitter<BillsState> emit) async {
   
   emit(BillsLoadingState(true));
    try {
      final cleared = await prefsRepo.clearBill(_bills[_selectedBillIndex]);
      if (cleared) {
        _bills[_selectedBillIndex] = Bill(
            items: [],
            invoiceId: Utils.generateBillNumber(),
            invoiceDate: DateTime.now(),
            billGeneratedBy: 'Admin');

        emit(
          BillClearedState(
            bill: _bills[_selectedBillIndex],
            bills: _bills,
          ),
        );
      } else {
        emit(BillsErrorState('Failed To Clear', ErrorType.error));
      }
    } catch (e) {
      emit(BillsErrorState('Error Occured', ErrorType.error));
    }
    emit(BillsLoadingState(false));
      }

  FutureOr<void> _fetchAllBills(
    FetchAllBillEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(BillsLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await billsRepository.fetchBills(path).then((bills) async {
        emit(BillsFetchedState(bills: bills));
      });
    } catch (e) {
      emit(BillsErrorState("Failed To Fetch Transactions", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _fetchAllEmployee(
    FetchAllEmployeeEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(BillsLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await employeeRepository.fetchEmployee(path).then((value) {
        List<Employee> employees = value;
        employees.add(
          Employee(employeeId: '0', employeeName: 'ADMIN'),
        );
        emit(
          EmployeeFetchedState(employees: employees),
        );
      });
    } catch (e) {
      emit(BillsErrorState("Failed To Fetch Employees", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _fetchDefaultBillGenerator(FetchDefaultBillGeneratorEvent event, Emitter<BillsState> emit,)async {
 emit(BillsLoadingState(true));
    try {
      final employee =  prefsRepo.getBillGenerator();
      if (employee!=null) {
       
        emit(
          DefaultEmployeeFetchedState(
          employee: employee
          ),
        );
      } else {
        emit(BillsErrorState('Failed To Fetch Default Employee', ErrorType.error));
      }
    } catch (e) {
      emit(BillsErrorState('Error Occured', ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }
}
