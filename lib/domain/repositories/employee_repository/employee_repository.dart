import 'package:legacy_workshop/domain/entities/employee_entity.dart';

abstract class EmployeeRepository{
  Future<List<Employee>> fetchEmployee(String path);
    Future<bool> addEmployee(Employee employee, String path);
  Future<bool> updateEmployee(Employee employee, String path);
  Future<bool> deleteEmployee(Employee employee, String path);
}