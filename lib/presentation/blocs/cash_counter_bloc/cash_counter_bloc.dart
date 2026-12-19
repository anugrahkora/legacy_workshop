import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/transaction_entity.dart';
import 'package:legacy_workshop/utils/disk_helper.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_event.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_state.dart';

class CashCounterBloc extends Bloc<CashCounterEvent, CashCounterState> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final AdminRepository adminRepository;
  final PrefsRepo prefsRepo;
  CashCounterBloc(
    super.initialState, {
    required this.partsRepository,
    required this.prefsRepo,
    required this.billsRepository,
    required this.employeeRepository,
    required this.adminRepository,
  }) {
    on<FetchAllTransactionsEvent>(_fetchTransactions);
  }

  FutureOr<void> _fetchTransactions(
    FetchAllTransactionsEvent event,
    Emitter<CashCounterState> emit,
  ) async {
    try {
      emit(CashCounterLoadingState(true));
      final path = await DiskHelper.getConfigBasePath();
      if (path == null) {
        emit(CashCounterErrorState(AppStrings.failedToFetchDefaultDirectory));
        emit(CashCounterLoadingState(false));
        return;
      }
      await billsRepository.fetchBills(path).then((bills) async {
        List<Transaction> transactions = [];
        for (var bill in bills) {
          transactions.add(
            Transaction(
              invoiceId: bill.invoiceId,
              amount: bill.grandTotal,
              date: bill.invoiceDate,
              description: "${bill.transactionType} ${bill.customerName ?? ''}",
              transactionId: bill.invoiceId,
              transactionType: bill.transactionType,
            ),
          );
        }

        emit(TransactionsFetchedState(transactions: transactions));
      });
    } catch (e) {
      emit(CashCounterErrorState(
        "Failed To Fetch Transactions",
      ));
    }
    emit(CashCounterLoadingState(false));
  }
}
