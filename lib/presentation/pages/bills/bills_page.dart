import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/pages/bills/bills_tab_view_page.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:uuid/uuid.dart';

class BillsPage extends StatefulWidget {
  const BillsPage({super.key});

  @override
  State<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends State<BillsPage> {
  late BillsBloc _billsBloc;
  var uuid = const Uuid();
  List<Bill> _bills = [];
  List<Widget> _tabs = [];
  List<Widget> _tabView = [];
  bool _isSaveLoading = false;
  bool _isLoading = false;
  List<Employee> _employeeList = [];
  Employee? _selectedEmployee;
  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(InitialiseBillsEvent());
    _billsBloc.add(ChangeSelectedBillIndex(index: 0));
    _billsBloc.add(FetchAllEmployeeEvent());

    super.initState();
  }

  _generateTabs() {
    _tabs = List.generate(
      _bills.length,
      (index) {
        if (index == _bills.length) {
          return GestureDetector(
            onTap: () {
              _billsBloc.add(
                AddNewBillsEvent(),
              );
            },
            child: const Tab(
              child: Icon(Icons.add, color: primaryColor),
            ),
          );
        }

        return Tab(
            icon: Text(
          "Bill ${(index + 1).toString()}",
          style: const TextStyle(color: primaryColor),
        ));
      },
    );
    setState(() {});
  }

  _generateTabView() {
    _tabView = List.generate(
      _bills.length,
      (index) {
        if (index == _bills.length) {
          return TextButton(
              onPressed: () {
                _billsBloc.add(
                  AddNewBillsEvent(),
                );
              },
              child: const Text(
                'Add New Bill',
                style: TextStyle(color: primaryColor),
              ));
        }
        return BillsTabPage(
          bill: _bills[index],
        );
      },
    );
    setState(() {});
  }

  void _billsListener(BuildContext context, BillsState state) {
    if (state is NewBillAddedState) {
      _bills = state.bills;
      _generateTabs();
      _generateTabView();
    }
    if (state is BillIndexChangedState) {}
    if (state is BillsSavingLoadingState) {
      _isSaveLoading = state.isLoading;
    }
    if (state is BillDataSavedState) {
      _bills = state.bills;
    }

    if (state is BillsErrorState) {
      SnackBarHelper.showErrorDynamic(context, state.message, state.error);
    }
    if (state is BillClearedState) {
      _bills = state.bills;

      _generateTabs();
      _generateTabView();
      Navigator.popAndPushNamed(context, AppRoutes.home);
    }
    if (state is BillsInitialisedState) {
      _bills = state.bills;

      _generateTabs();
      _generateTabView();
      _isLoading = false;
    }
    if (state is BillsLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is EmployeeFetchedState) {
      _employeeList = state.employees;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BillsBloc, BillsState>(
      listener: _billsListener,
      bloc: _billsBloc,
      builder: (context, state) {
        return _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Row(
                children: [
                  Expanded(
                    child: DefaultTabController(
                      length: _bills.length,
                      child: Scaffold(
                        backgroundColor: secondaryColor,
                        appBar: AppBar(
                          backgroundColor: secondaryColor,
                          elevation: 0,
                          title: const Text(
                            AppStrings.bills,
                            style: TextStyle(
                              color: primaryColor,
                            ),
                          ),
                          bottom: TabBar(
                            tabs: _tabs,
                            onTap: (index) {
                              _billsBloc
                                  .add(ChangeSelectedBillIndex(index: index));
                            },
                            padding: const EdgeInsets.all(0),
                          ),
                        ),
                        body: SafeArea(
                          child: TabBarView(
                            children: _tabView,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.1,
                    color: secondaryColor,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(bottom: 8, left: 16.0),
                              child: Text('Bill Generated By'),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  contentPadding: EdgeInsets.all(8),
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: greyLight),
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(4.0)),
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<Employee>(
                                    
                                    hint: const Text("Select "),
                                    alignment: Alignment.center,
                                    value: _selectedEmployee,
                                    elevation: 16,
                                    onChanged: (value) {
                                      _selectedEmployee = value;
                                      setState(() {});
                                    },
                                    items: _employeeList
                                        .map((emp) => DropdownMenuItem(
                                              value: emp,
                                              child: Text(emp.employeeName,
                                                  style: const TextStyle()),
                                            ))
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 36,
                        ),
                        GestureDetector(
                          onTap: () async {
                            _billsBloc.add(
                              AddNewBillsEvent(),
                            );
                          },
                          child: const PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor4,
                            child: Text(
                              'Add Bill',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () {
                            showDialog<void>(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  title: Text(AppMessages.clearBillMessages[0]),
                                  content: SingleChildScrollView(
                                    child: ListBody(
                                      children: <Widget>[
                                        Text(AppMessages.clearBillMessages[1]),
                                        Text(AppMessages.clearBillMessages[2]),
                                      ],
                                    ),
                                  ),
                                  actions: <Widget>[
                                    TextButton(
                                      child: const Text(
                                        AppStrings.cancel,
                                        style:
                                            TextStyle(color: secondaryColor1),
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                    TextButton(
                                      child: const Text(
                                        AppStrings.clear,
                                        style:
                                            TextStyle(color: secondaryColor2),
                                      ),
                                      onPressed: () {
                                        _billsBloc.add(ClearBillEvent());
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          child: const PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor2,
                            child: Text(
                              AppStrings.clear,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () {
                            _billsBloc.add(SaveBillEvent());
                          },
                          child: PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor1,
                            child: _isSaveLoading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : const Text(
                                    'Save',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () async {},
                          child: const PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor3,
                            child: Text(
                              'Print',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ],
              );
      },
    );
  }
}
