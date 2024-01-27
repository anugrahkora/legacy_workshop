import 'dart:async';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_event.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';

class DashBoardBloc extends Bloc<DashBoardEvent, DashBoardState> {
  final PartsRepository partsRepository;
   final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final AdminRepository adminRepository;
  final PrefsRepo prefsRepo;
  DashBoardBloc(super.initialState, 
      {required this.partsRepository, required this.prefsRepo,
  required  this.billsRepository,
  required  this.employeeRepository,
   required this.adminRepository,
  }) {
    on<FetchPartsListEvent>(_fetchPartsList);
    on<FetchTransactionsListEvent>(_fetchTransactions);
    on<CreateExpenseEvent>(_createExpense);
    on<AdjustCashEvent>(_adjustCash);
  }
  FutureOr<void> _fetchPartsList(FetchPartsListEvent event, Emitter<DashBoardState> emit,) async{
     emit(DashBoardLoadingState(true));
         final repository = DisksRepository();
    List<Disk> disks = [];
    try {
        disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await partsRepository
          .getItems(path)
          .then((parts) => emit(PartsListFetchedState(parts: parts)));
    } catch (e) {
      emit(DashBoardErrorState(e.toString()));
    }
    emit(DashBoardLoadingState(false));
  }

  FutureOr<void> _fetchTransactions(FetchTransactionsListEvent event, Emitter<DashBoardState> emit,)async {
     try {
      emit(DashBoardLoadingState(true));
        final repository = DisksRepository();
      List<Disk> disks = [];
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await billsRepository.fetchBills(path).then((bills) async {
        
        emit(TransactionsFetchedState(bills: bills));
      });
    } catch (e) {
      emit(
          DashBoardErrorState("Failed To Fetch Transactions", ));
    }
    emit(DashBoardLoadingState(false));
  }

  FutureOr<void> _createExpense(CreateExpenseEvent event, Emitter<DashBoardState> emit)async {

    emit(ExpenseCreationLoadingState(true));
    
    try {
        final repository = DisksRepository();
      List<Disk> disks = [];
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
              await billsRepository
            .saveBill(event.bill, path)
            .then((success) async {
          if (success) {
          emit(ExpenseCreatedState());
        } else {
          emit(DashBoardErrorState("Failed To Add Expense"));
        }
        });
      
    } catch (e) {
      emit(DashBoardErrorState("Failed To Add Expense"));
      
    }
    emit(ExpenseCreationLoadingState(false));
  }

  FutureOr<void> _adjustCash(AdjustCashEvent event, Emitter<DashBoardState> emit)async {
     emit(CashAdjustmentLoadingState(true));
    
    try {
        final repository = DisksRepository();
      List<Disk> disks = [];
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
              await billsRepository
            .saveBill(event.bill, path)
            .then((success) async {
          if (success) {
          emit(CashAdjustmentCreatedState());
        } else {
          emit(DashBoardErrorState("Failed To Add Adjustment"));
        }
        });
      
    } catch (e) {
      emit(DashBoardErrorState("Failed To Add Adjustment"));
  }
  emit(CashAdjustmentLoadingState(false));
}}