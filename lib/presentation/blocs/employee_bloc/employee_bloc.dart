import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/utils/disk_helper.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_events.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_states.dart';

class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final EmployeeRepository employeeRepository;
  final PrefsRepo prefsRepo;
  EmployeeBloc(super.initialState,
      {required this.employeeRepository, required this.prefsRepo}) {
    on<FetchEmployeesEvent>(_fetchEmployees);
    on<CreateNewEmployeeEvent>(_createNewEmployee);
    on<DeleteEmployeeEvent>(_deleteEmployee);
  }
  FutureOr<void> _fetchEmployees(
    FetchEmployeesEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeesPageLoadingState(true));

    try {
      final path = await DiskHelper.getConfigBasePath();
      if (path == null) {
        emit(EmployeesPageErrorState(AppStrings.failedToFetchDefaultDirectory));
        emit(EmployeesPageLoadingState(false));
        return;
      }

      await employeeRepository.fetchEmployee(path).then((employeeList) =>
          emit(EmployeesListFetchedState(employee: employeeList)));
    } catch (e) {
      emit(EmployeesPageErrorState(e.toString()));
    }
    emit(EmployeesPageLoadingState(false));
  }

  FutureOr<void> _createNewEmployee(
    CreateNewEmployeeEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeesPageLoadingState(true));
    try {
      final path = await DiskHelper.getConfigBasePath();
      if (path == null) {
        emit(EmployeesPageErrorState(AppStrings.failedToFetchDefaultDirectory));
        emit(EmployeesPageLoadingState(false));
        return;
      }

      await employeeRepository
          .addEmployee(event.newEmployee, path)
          .then((added) {
        if (added) {
          emit(NewEmployeeCreatedState(newEmployee: event.newEmployee));
          add(FetchEmployeesEvent());
        } else {
          emit(EmployeesPageErrorState(AppStrings.failed));
        }
      });
    } catch (e) {
      emit(EmployeesPageErrorState(e.toString()));
    }
    emit(EmployeesPageLoadingState(false));
  }

  FutureOr<void> _deleteEmployee(DeleteEmployeeEvent event, Emitter<EmployeeState> emit)async {
    
  }
}
