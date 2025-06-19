import 'dart:async';
import 'dart:developer';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_event.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/encrypt_decrypt.dart';
import 'package:legacy_workshop/utils/report_helpers.dart';

class DashBoardBloc extends Bloc<DashBoardEvent, DashBoardState> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final AdminRepository adminRepository;
  final PrefsRepo prefsRepo;
  List<Bill> billBuffer = [];
  List<Item> partsBuffer = [];
  DashBoardBloc(
    super.initialState, {
    required this.partsRepository,
    required this.prefsRepo,
    required this.billsRepository,
    required this.employeeRepository,
    required this.adminRepository,
  }) {
    on<FetchPartsListEvent>(_fetchPartsList);
    on<FetchTransactionsListEvent>(_fetchTransactions);
    on<CreateExpenseEvent>(_createExpense);
    on<AdjustCashEvent>(_adjustCash);
    on<FetchEmployeesEvent>(_fetchEmployees);
    on<CreateNewEmployeeEvent>(_createEmployee);
    on<DeleteEmployeeEvent>(_deleteEmployee);
    on<GenerateSalesReportEvent>(_generateSalesReport);
    on<FetchRecentSalesTransactionsEvent>(_fetchRecentSalesTransaction);
    on<GetAdminPasswordEvent>(_getAdminPassword);
    on<GenerateTransactionsReportEvent>(_generateTransactionReport);
    on<GetExpenseNamesEvent>(_getExpenseNames);
    on<FetchTransactionsListByTodayEvent>(_fetchTodaysTransactions);
    on<FetchTransactionListByDateRangeEvent>(_fetchTransactionListByDateRange);
    billBuffer = [];
    partsBuffer = [];
  }

  Future<String?> _fetchPrimaryDirectory() async {
    final repository = DisksRepository();
    List<Disk> disks = [];

    disks = await repository.query;
    final path = disks.last.mountpoints.first.path;
    return await adminRepository.getDefaultPrimaryDir(path);
  }

  FutureOr<void> _fetchPartsList(
    FetchPartsListEvent event,
    Emitter<DashBoardState> emit,
  ) async {
    emit(FetchItemsLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository.getItems(path).then((parts) {
          partsBuffer = parts;
          emit(PartsListFetchedState(parts: parts));
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState(e.toString()));
    }
    emit(FetchItemsLoadingState(false));
  }

  FutureOr<void> _fetchTransactions(
    FetchTransactionsListEvent event,
    Emitter<DashBoardState> emit,
  ) async {
    try {
      emit(FetchTransactionLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.fetchBills(path).then((bills) async {
          billBuffer = bills;

          emit(TransactionsFetchedState(bills: bills));
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState(
        "Failed To Fetch Transactions",
      ));
    }
    emit(FetchTransactionLoadingState(false));
  }

  FutureOr<void> _createExpense(
      CreateExpenseEvent event, Emitter<DashBoardState> emit) async {
    emit(ExpenseCreationLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.saveBill(event.bill, path).then((success) async {
          if (success) {
            emit(ExpenseCreatedState());
          } else {
            emit(DashBoardErrorState("Failed To Add Expense"));
          }
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState("Failed To Add Expense"));
    }
    emit(ExpenseCreationLoadingState(false));
  }

  FutureOr<void> _adjustCash(
      AdjustCashEvent event, Emitter<DashBoardState> emit) async {
    emit(CashAdjustmentLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.saveBill(event.bill, path).then((success) async {
          if (success) {
            emit(CashAdjustmentCreatedState());
          } else {
            emit(DashBoardErrorState("Failed To Add Adjustment"));
          }
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState("Failed To Add Adjustment"));
    }
    emit(CashAdjustmentLoadingState(false));
  }

  FutureOr<void> _fetchEmployees(
      FetchEmployeesEvent event, Emitter<DashBoardState> emit) async {
    emit(FetchEmployeesLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await employeeRepository.fetchEmployee(path).then((employeeList) =>
            emit(EmployeesListFetchedState(employees: employeeList)));
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState(e.toString()));
    }
    emit(FetchEmployeesLoadingState(false));
  }

  FutureOr<void> _createEmployee(
      CreateNewEmployeeEvent event, Emitter<DashBoardState> emit) async {
    emit(DashBoardLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await employeeRepository
            .addEmployee(event.newEmployee, path)
            .then((added) {
          if (added) {
            emit(NewEmployeeCreatedState());
            add(FetchEmployeesEvent());
          } else {
            emit(DashBoardErrorState(AppStrings.failed));
          }
        });
      }
    } catch (e) {
      emit(DashBoardErrorState(e.toString()));
    }
    emit(DashBoardLoadingState(false));
  }

  FutureOr<void> _generateSalesReport(
      GenerateSalesReportEvent event, Emitter<DashBoardState> emit) async {
    emit(SalesReportGenerationLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        final bytes = generateSalesReport(event.bills, event.date);

        await adminRepository
            .generateSalesReport(
          bytes,
          "${DateHelper.convertDateToString(event.date)}${event.date.hour}-${event.date.minute}-${event.date.second}",
          path,
        )
            .then((savedPath) {
          emit(SalesReportCreatedState(dir: savedPath));
        });
      }
    } catch (e) {
      emit(DashBoardErrorState(e.toString()));
    }
    emit(SalesReportGenerationLoadingState(false));
  }

  FutureOr<void> _fetchRecentSalesTransaction(
      FetchRecentSalesTransactionsEvent event,
      Emitter<DashBoardState> emit) async {
    try {
      emit(FetchTransactionLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository
            .fetchRecentSalesTransactions(path)
            .then((bills) async {
          billBuffer = bills;

          emit(RecentTransactionsFetchedState(bills: bills));
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState(
        "Failed To Fetch Transactions",
      ));
    }
    emit(FetchTransactionLoadingState(false));
  }

  FutureOr<void> _deleteEmployee(
      DeleteEmployeeEvent event, Emitter<DashBoardState> emit) async {
    emit(DashBoardLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await employeeRepository
            .deleteEmployee(event.employee, path)
            .then((deleted) {
          if (deleted) {
            emit(EmployeeDeletedState());
            add(FetchEmployeesEvent());
          } else {
            emit(DashBoardErrorState(AppStrings.failed));
          }
        });
      }
    } catch (e) {
      emit(DashBoardErrorState(e.toString()));
    }
    emit(DashBoardLoadingState(false));
  }

  FutureOr<void> _getAdminPassword(event, Emitter<DashBoardState> emit) async {
    try {
      emit(AdminPasswordLoadingState(true));
      final repository = DisksRepository();
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.getAdminPassword(path).then((password) async {
        if (password != null) {
          Encrypted encrypted = encrypt(securityKey, event.adminPassword);
          if (encrypted.base64 == password) {
            emit(AdminPasswordState(isValid: true));
          } else {
            emit(AdminPasswordState(isValid: false));
          }
          // emit(AdminPasswordFetchState(adminPassword: password));
        }
      });
    } catch (e) {
      emit(DashBoardErrorState(
        "Failed To Check Admin Password",
      ));
    }
    emit(AdminPasswordLoadingState(false));
  }

  FutureOr<void> _generateTransactionReport(
      GenerateTransactionsReportEvent event,
      Emitter<DashBoardState> emit) async {
    emit(SalesReportGenerationLoadingState(true));

    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        final bytes = generateTransactionsReport(event.bills, event.date);

        await adminRepository
            .generateTransactionsReport(
          bytes,
          "${DateHelper.convertDateToString(event.date)}${event.date.hour}-${event.date.minute}-${event.date.second}",
          path,
        )
            .then((savedPath) {
          emit(SalesReportCreatedState(dir: savedPath));
        });
      }
    } catch (e) {
      log(e.toString());
      emit(DashBoardErrorState(e.toString()));
    }
    emit(SalesReportGenerationLoadingState(false));
  }

  FutureOr<void> _getExpenseNames(
      GetExpenseNamesEvent event, Emitter<DashBoardState> emit) async {
    emit(ExpensesNamesLoadingState(true));
    try {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.getExpensesName(path).then((expenseNames) {
           expenseNames.remove('');
           emit(ExpensesNamesLoadedState(expensesNames: expenseNames));
        });
      } else {
        emit(DashBoardErrorState(
          AppStrings.failedToFetchDefaultDirectory,
        ));
      }
    } catch (e) {
      log(e.toString());
      emit(DashBoardErrorState('Failed To fetch expenses Name'));
    }
    emit(DashBoardLoadingState(false));
  }

  FutureOr<void> _fetchTodaysTransactions(FetchTransactionsListByTodayEvent event, Emitter<DashBoardState> emit) async{
    try {
      emit(FetchTransactionLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.fetchBillsByDate(path,DateTime.now()).then((bills) async {
          billBuffer = bills;

          emit(TransactionsFetchedState(bills: bills));
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState(
        "Failed To Fetch Transactions",
      ));
    }
    emit(FetchTransactionLoadingState(false));
  }

  FutureOr<void> _fetchTransactionListByDateRange(FetchTransactionListByDateRangeEvent event, Emitter<DashBoardState> emit)async {
    try {
      emit(FetchTransactionLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.fetchBillsByDateRange(path,event.fromDate,event.toDate).then((bills) async {
          billBuffer = bills;

          emit(TransactionsFetchedState(bills: bills));
        });
      } else {
        emit(DashBoardErrorState(AppStrings.failedToFetchDefaultDirectory));
      }
    } catch (e) {
      emit(DashBoardErrorState(
        "Failed To Fetch Transactions",
      ));
    }
    emit(FetchTransactionLoadingState(false));
  }
}
