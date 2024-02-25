import 'dart:convert';
import 'dart:io';

import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/api/employee_api/employee_api.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';

class EmployeeApiImpl extends EmployeeApi{
  @override
  Future<bool> addEmployee(Employee employee,String path) async{
     String fullPath = '';
    bool res=false;
    try {
      
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;
      } else {
        final Directory appDocDirNewFolder =
            await appDocDirFolder.create(recursive: true);
        fullPath = appDocDirNewFolder.path;
      }

      File file = File("$fullPath/$employeesFile");
      if (file.existsSync()) {
        final jsonData = json.decode(await file.readAsString());
        Employees employeesList = Employees.fromJson(jsonData);
        employeesList.employees?.add(employee);
        await file.writeAsString(
          json.encode(
            employeesList.toJson(),
          ),
        );
       res=true;
      } else {
        final emloyeesList = Employees(
          employees: [employee],
        );
        await file.writeAsString(
          json.encode(
            emloyeesList.toJson(),
          ),
        );
        res=true;
      }
      return res;
    } catch (e) {
      throw Exception(e);
    }
   
  }

  @override
  Future<bool> deleteEmployee(Employee employee,String path)async {
    String fullPath = '';
    bool res=false;
    try {
      
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;
      } 

      File file = File("$fullPath/$employeesFile");
      if (file.existsSync()) {
        final jsonData = json.decode(await file.readAsString());
        Employees employeesList = Employees.fromJson(jsonData);
        List<Employee> employees=employeesList.employees??[];
        final index=employees.indexWhere((element) => element.employeeId==employee.employeeId);
        if( !index.isNegative){
employees.removeAt(index);
        }
 
        await file.writeAsString(
          json.encode(
            Employees(employees: employees).toJson()
          ),
        );
       res=true;
      } 
      return res;
    } catch (e) {
      throw Exception(e);
    }
  }

  @override
  Future<List<Employee>> fetchEmployee(String path,)async {
    List<Employee> res=[];
   
    String fullPath = '';
    try {
      
   
      final Directory appDocDirFolder = Directory('$path/$appFolderName');
      if (await appDocDirFolder.exists()) {
        fullPath = appDocDirFolder.path;

        File file = File("$fullPath/$employeesFile");
        if (file.existsSync()) {
          final jsonData = json.decode(await file.readAsString());
          res = Employees.fromJson(jsonData).employees ?? [];
        
        }
      } 
      return res;
    }  catch (e) {
      throw Exception(e.toString());
    }
   
  }

  @override
  Future<bool> updateEmployee(Employee employee,String path) {
    // TODO: implement updateEmployee
    throw UnimplementedError();
  }
}