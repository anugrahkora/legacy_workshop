import 'package:equatable/equatable.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';

abstract class EmployeeEvent extends Equatable{
  @override
  List<Object?> get props => [];
}

class FetchEmployeesEvent extends EmployeeEvent{
  
}

class CreateNewEmployeeEvent extends EmployeeEvent{
  final Employee newEmployee;

  CreateNewEmployeeEvent({required this.newEmployee});
}

class DeleteEmployeeEvent extends EmployeeEvent{
  final Employee employee;

  DeleteEmployeeEvent({required this.employee});
}

class EmployeeDeletionSuccessState extends EmployeeEvent{
  
}