import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_events.dart';
import 'package:legacy_workshop/presentation/blocs/employee_bloc/employee_states.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:uuid/uuid.dart';

class EmployeePage extends StatefulWidget {
  const EmployeePage({super.key});

  @override
  State<EmployeePage> createState() => _EmployeePageState();
}

class _EmployeePageState extends State<EmployeePage> {
  final TextEditingController _employeeSearchController =
      TextEditingController();
  late EmployeeBloc _employeeBloc;
  var uuid = const Uuid();
  bool _isLoading = false;
  final _newEmployeeIdController = TextEditingController();
  final _newEmployeeNameController = TextEditingController();
  // ignore: prefer_final_fields
  List<Employee> _employeeList = [];
  List<Employee> _employeeFilteredList = [];
  Employee? _selectedEmployee;
  final repository = DisksRepository();
  List<Disk> disks = [];
  @override
  void initState() {
    _employeeBloc = BlocProvider.of<EmployeeBloc>(context);
    _employeeBloc.add(FetchEmployeesEvent());
    super.initState();
  }

  void _searchEmployees(String val) {
    if (val.isEmpty) {
      _employeeFilteredList = _employeeList;
    }
    _employeeFilteredList = _employeeList
        .where((employee) =>
            employee.employeeName.toLowerCase().startsWith(val.toLowerCase()) ||
            employee.employeeId.toLowerCase().startsWith(val.toLowerCase()))
        .toList();
    setState(() {});
  }

  void _blocListener(BuildContext context, EmployeeState state) {
    if (state is EmployeesPageLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is EmployeesListFetchedState) {
      _employeeList = state.employee;
      _employeeFilteredList = _employeeList;
      _selectedEmployee = _employeeList.isNotEmpty ? _employeeList.first : null;
    }
    if (state is NewEmployeeCreatedState) {
      context.pop();
      _newEmployeeIdController.clear();
      _newEmployeeNameController.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("New Employee Created")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          AppStrings.employees,
          style: TextStyle(
            color: primaryColor,
          ),
        ),
      ),
      body: BlocConsumer<EmployeeBloc, EmployeeState>(
        listener: _blocListener,
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAllEmployeeList(context),
                        _buildEmployeeDetails(context),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                scrollable: true,
                                title: const Text('Enter Employee Details'),
                                content: Form(
                                    child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _newEmployeeIdController,
                                      decoration: const InputDecoration(
                                          hintText: 'Employee ID'),
                                      onChanged: (id) {},
                                    ),
                                    TextFormField(
                                      controller: _newEmployeeNameController,
                                      decoration: const InputDecoration(
                                          hintText: 'Employee name'),
                                      onChanged: (name) {},
                                    ),
                                  ],
                                )),
                                actions: [
                                  TextButton(
                                      onPressed: () {
                                        _employeeBloc.add(CreateNewEmployeeEvent(
                                            newEmployee: Employee(
                                                employeeId:
                                                    _newEmployeeIdController
                                                        .text,
                                                employeeName:
                                                    _newEmployeeNameController
                                                        .text)));
                                      },
                                      child: const Text('Save'))
                                ],
                              ),
                            );
                          },
                          child: const PrimaryCard(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: 36,
                                ),
                                SizedBox(
                                  height: 16.0,
                                ),
                                Text(
                                  'Add Employee',
                                  style: TextStyle(
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmployeeDetails(BuildContext context) {
    return Expanded(
      flex: 3,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                "Employee Details",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              'Employee ID : ${_selectedEmployee?.employeeId ?? ''}',
            ),
            Text(
              'Name: ${_selectedEmployee?.employeeName ?? ''}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllEmployeeList(BuildContext context) {
    return Expanded(
      flex: 1,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                AppStrings.allEmployees,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: TextFormField(
                controller: _employeeSearchController,
                onChanged: _searchEmployees,
                decoration: const InputDecoration(hintText: AppStrings.search),
              ),
            ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _employeeFilteredList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedEmployee = _employeeFilteredList[index];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color:
                              _selectedEmployee == _employeeFilteredList[index]
                                  ? primaryColor
                                  : null,
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _employeeFilteredList[index].employeeId,
                              style: TextStyle(
                                color: _selectedEmployee ==
                                        _employeeFilteredList[index]
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                            Text(
                              _employeeFilteredList[index].employeeName,
                              style: TextStyle(
                                color: _selectedEmployee ==
                                        _employeeFilteredList[index]
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                          ]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
