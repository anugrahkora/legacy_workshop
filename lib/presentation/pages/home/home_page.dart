import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/presentation/pages/bills/bills_page.dart';
import 'package:legacy_workshop/presentation/pages/cash_counter/cash_counter.dart';
import 'package:legacy_workshop/presentation/pages/customer/customer_page.dart';
import 'package:legacy_workshop/presentation/pages/employee/employee_page.dart';
import 'package:legacy_workshop/presentation/pages/parts/parts_page.dart';
import 'package:legacy_workshop/presentation/pages/printing.dart';
import 'package:legacy_workshop/presentation/pages/settings/settings_page.dart';
import 'package:legacy_workshop/presentation/pages/stock/stock_page.dart';
import 'package:legacy_workshop/presentation/pages/transactions/transactions_page.dart';
import 'package:legacy_workshop/presentation/pages/work/work_page.dart';
import 'package:side_navigation/side_navigation.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Widget> views = const [
    Center(child: PrintingPage()),
    Center(child: BillsPage()),
    Center(
      child: EmployeePage(),
    ),
    Center(child: WorkPage()),
    Center(child: StockPage()),
    Center(child: PartsPage()),
    Center(child: CustomerPage()),
      Center(child: CashCounter()),
    Center(child: TransactionsPage()),
    Center(child: SettingsPage()),
  
  ];
  int selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Row(
        children: [
          SideNavigationBar(
            header: const SideNavigationBarHeader(
                image: SizedBox(),
                title: Text(
                  'Legacy Garage',
                  style: TextStyle(
                      color: primaryColor,
                      fontSize: 21.0,
                      fontWeight: FontWeight.bold),
                ),
                subtitle: SizedBox()),
            selectedIndex: selectedIndex,
            items: const [
              SideNavigationBarItem(
                icon: Icons.print,
                label: 'Printing',
              ),
              SideNavigationBarItem(
                icon: Icons.assignment,
                label: 'Bills',
              ),
              SideNavigationBarItem(
                icon: Icons.supervisor_account,
                label: AppStrings.employees,
              ),
              SideNavigationBarItem(
                icon: Icons.motorcycle,
                label: 'Work',
              ),
              SideNavigationBarItem(
                icon: Icons.home,
                label: 'Stock',
              ),
              SideNavigationBarItem(
                icon: Icons.build,
                label: 'Parts',
              ),
              SideNavigationBarItem(
                icon: Icons.person,
                label: 'Customer',
              ),
              SideNavigationBarItem(
                icon: Icons.monetization_on,
                label: 'Cash Counter',
              ),
              SideNavigationBarItem(
                icon: Icons.file_copy,
                label: 'Transactions',
              ),
              SideNavigationBarItem(
                icon: Icons.settings,
                label: 'Settings',
              ),
            ],
            onTap: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
            theme: SideNavigationBarTheme(
              backgroundColor: secondaryColor,
              togglerTheme: SideNavigationBarTogglerTheme.standard(),
              itemTheme: SideNavigationBarItemTheme.standard(),
              dividerTheme: SideNavigationBarDividerTheme.standard(),
            ),
          ),
          Expanded(
            child: views.elementAt(selectedIndex),
          ),
        ],
      )),
    );
  }
}
