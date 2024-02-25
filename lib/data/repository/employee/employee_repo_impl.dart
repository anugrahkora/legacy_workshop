import 'package:legacy_workshop/domain/api/employee_api/employee_api.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';

class EmployeeRepoImpl extends EmployeeRepository {
  final EmployeeApi employeeApi;

  EmployeeRepoImpl({required this.employeeApi});
  @override
  Future<bool> addEmployee(Employee employee, String path) {
    return employeeApi.addEmployee(employee, path);
  }

  @override
  Future<bool> deleteEmployee(Employee employee, String path) {
    try {
      return employeeApi.deleteEmployee(employee, path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Employee>> fetchEmployee(String path) {
    try {
      return employeeApi.fetchEmployee(path);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool> updateEmployee(Employee employee, String path) {
    // TODO: implement updateEmployee
    throw UnimplementedError();
  }
}
