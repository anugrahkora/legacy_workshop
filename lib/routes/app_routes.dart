


import 'package:flutter/material.dart';
import 'package:legacy_workshop/presentation/pages/admin/admin_password_set_page.dart';
import 'package:legacy_workshop/presentation/pages/admin/setup_configurations_page.dart';
import 'package:legacy_workshop/presentation/pages/bills/edit_bills_page.dart';
import 'package:legacy_workshop/presentation/pages/cash_counter/cash_counter.dart';
import 'package:legacy_workshop/presentation/pages/employee/employee_page.dart';
import 'package:legacy_workshop/presentation/pages/home/home_page.dart';

class AppRoutes{
  static const String base = "/";
  static const String home = "/home";
  static const String employee = "/employee";
  static const String print='/print';
  static const String adminUpdatePassword='/admin_update_password';
  static const String adminSetupConfigs='/admin_setup_configs';
  static const String cashCounter='/cash_counter';
  static const String editBill='/edit_bill';
static Map<String, Widget Function(BuildContext)> routes = {
  home: (context)=> const HomePage(),
  employee:(context)=> const EmployeePage(),
  adminUpdatePassword:(context)=> const AdminPasswordSetPage(),
  adminSetupConfigs:(context)=> const SetupConfiguratonsPage(),
  cashCounter:(context)=> const CashCounter(),
editBill:(context)=> const EditBillsPage(),
};
}