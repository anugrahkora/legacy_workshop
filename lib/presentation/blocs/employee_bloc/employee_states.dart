import 'package:equatable/equatable.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';

abstract class EmployeeState extends Equatable{
   @override

  List<Object?> get props => [];
}

class EmployeeInitialState extends EmployeeState{}

class EmployeesPageLoadingState extends EmployeeState{
  final bool isLoading;

  EmployeesPageLoadingState(this.isLoading);
}
class EmployeesPageErrorState extends EmployeeState {
  final String message;

  EmployeesPageErrorState(this.message);
}

class EmployeesListFetchedState extends EmployeeState{
 final List<Employee> employee;

  EmployeesListFetchedState({required this.employee});
}

class NewEmployeeCreatedState extends EmployeeState{
  final Employee newEmployee;

  NewEmployeeCreatedState({required this.newEmployee});
}

