

import 'package:flutter/material.dart';
import 'package:legacy_workshop/presentation/pages/employee/employee_page.dart';
import 'package:legacy_workshop/presentation/pages/home/home_page.dart';

class AppRoutes{
  static const String base = "/";
  static const String home = "/home";
  static const String employee = "/employee";
static Map<String, Widget Function(BuildContext)> routes = {
  home: (context)=> const HomePage(),
  employee:(context)=> const EmployeePage(),
};
}