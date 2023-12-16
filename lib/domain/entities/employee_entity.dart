import 'dart:convert';

Employees employeesFromJson(String str) => Employees.fromJson(json.decode(str));

String employeesToJson(Employees data) => json.encode(data.toJson());

class Employees {
  List<Employee>? employees;

  Employees({
    this.employees,
  });

  Employees copyWith({
    List<Employee>? employees,
  }) =>
      Employees(
        employees: employees ?? this.employees,
      );

  factory Employees.fromJson(Map<String, dynamic> json) => Employees(
        employees: json["employees"] == null
            ? []
            : List<Employee>.from(
                json["employees"]!.map((x) => Employee.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "employees": employees == null
            ? []
            : List<dynamic>.from(employees!.map((x) => x.toJson())),
      };
}

class Employee {
  String employeeId;
  String employeeName;
  String? dob;
  String? mobileNumber;
  String? email;
  String? address;
  String? salary;

  Employee({
  required   this.employeeId,
  required  this.employeeName,
    this.dob,
    this.mobileNumber,
    this.email,
    this.address,
    this.salary,
  });

  Employee copyWith({
    String? employeeId,
    String? employeeName,
    String? dob,
    String? mobileNumber,
    String? email,
    String? address,
    String? salary,
  }) =>
      Employee(
        employeeId: employeeId ?? this.employeeId,
        employeeName: employeeName ?? this.employeeName,
        dob: dob ?? this.dob,
        mobileNumber: mobileNumber ?? this.mobileNumber,
        email: email ?? this.email,
        address: address ?? this.address,
        salary: salary ?? this.salary,
      );

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
        employeeId: json["employeeId"],
        employeeName: json["employeeName"],
        dob: json["dob"],
        mobileNumber: json["mobileNumber"],
        email: json["email"],
        address: json["address"],
        salary: json["salary"],
      );

  Map<String, dynamic> toJson() => {
        "employeeId": employeeId,
        "employeeName": employeeName,
        "dob": dob,
        "mobileNumber": mobileNumber,
        "email": email,
        "address": address,
        "salary": salary,
      };
}
