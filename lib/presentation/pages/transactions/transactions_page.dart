// ignore_for_file: prefer_final_fields

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final TextEditingController _billsSearchController = TextEditingController();
  late BillsBloc _billsBloc;

  bool _isLoading = false;

  List<Bill> _billsList = [];
  List<Bill> _billsFilteredList = [];
  Bill? _selectedBill;
  TextEditingController _fromDateController = TextEditingController();
  TextEditingController _toDateController = TextEditingController();
  String? _selectedTransactionType;
  List<Employee> _employeeList = [];
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;
  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(FetchAllBillEvent());
    _billsBloc.add(FetchAllEmployeeEvent());
    _selectedFromDate = DateTime.now();
    _selectedToDate = DateTime.now();
    _fromDateController.text =
        DateHelper.convertDateToString(_selectedFromDate);
    _toDateController.text = DateHelper.convertDateToString(_selectedToDate);
    super.initState();
  }

  void _searchBills(String val) {
    if (val.isEmpty) {
      _billsFilteredList = _billsList;
    }
    _billsFilteredList = _billsList
        .where((bill) =>
            DateHelper.convertDateToString(bill.invoiceDate).startsWith(val) ||
            DateHelper.convertDateToString(bill.invoiceDate).contains(val) ||
            bill.invoiceId.startsWith(val) ||
            bill.invoiceId.contains(val) ||
            bill.billGeneratedBy.startsWith(val) ||
            bill.billGeneratedBy.contains(val))
        .toList();
    setState(() {});
  }

  void _blocListener(BuildContext context, BillsState state) {
    if (state is BillsLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is BillsFetchedState) {
      _billsList = state.bills;

      _billsFilteredList = _billsList;
      if (_billsList.isNotEmpty) {
        _selectedBill = _billsList.first;
      }
    }
    if (state is EmployeeFetchedState) {
      _employeeList = state.employees;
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
          AppStrings.bills,
          style: TextStyle(
            color: primaryColor,
          ),
        ),
      ),
      body: BlocConsumer<BillsBloc, BillsState>(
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
                        _buildAllTransactions(context),
                        _buildTransactionDetails(context),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionDetails(BuildContext context) {
    return Expanded(
      flex: 3,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                "Bill Details",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Container(
              color: greyLightest,
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeadingText(
                        label: 'Invoice No',
                        value: Utils.parseString(_selectedBill?.invoiceId),
                      ),
                      _buildHeadingText(
                        label: 'Invoice Date',
                        value: DateHelper.convertDateToString(
                            _selectedBill?.invoiceDate),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeadingText(
                        label: 'Customer Name',
                        value: Utils.parseString(_selectedBill?.customerName),
                      ),
                      _buildHeadingText(
                        label: 'Billed By',
                        value:
                            Utils.parseString(_selectedBill?.billGeneratedBy),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildHeadingText(
                        label: 'Customer Mobile',
                        value: Utils.parseString(_selectedBill?.customerMobile),
                      ),
                    ],
                  ),
                  _buildHeadingText(
                    label: 'Vehicle Number',
                    value: Utils.parseString(_selectedBill?.vehicleNumber),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Row _buildHeadingText({required String label, required String value}) {
    return Row(
      children: [
        Container(
          width: 150,
          padding: const EdgeInsets.all(8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 15),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          child: Text(
            value,
            style: const TextStyle(fontSize: 17),
          ),
        ),
      ],
    );
  }

  Row _buildInvoiceNumber() {
    return Row(
      children: [
        Container(
          width: 150,
          padding: const EdgeInsets.all(8),
          child: const Text(
            'Invoice Number',
            style: TextStyle(fontSize: 15),
          ),
        ),
        Container(
          color: bgColor,
          padding: const EdgeInsets.all(8),
          child: Text(
            Utils.parseString(_selectedBill?.invoiceId),
            style: const TextStyle(fontSize: 17),
          ),
        ),
      ],
    );
  }

  Widget _buildAllTransactions(BuildContext context) {
    return Expanded(
      flex: 1,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                AppStrings.transactions,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                children: [
                  Expanded(
                    child: textFormField(
                        controller: _billsSearchController,
                        onChanged: _searchBills,
                        hintText: AppStrings.search,
                        suffixIcon: const Icon(Icons.search)),
                  ),
                  const SizedBox(
                    width: 8.0,
                  ),
                  TextButton(
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text(
                                'Sort By',
                              ),
                              content: SingleChildScrollView(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: <Widget>[
                                          _fromDateTextField(context),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          _toDateTextField(context),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 32,
                                    ),
                                    Expanded(
                                      child: Column(
                                        children: <Widget>[
                                          Row(
                                            children: [
                                              const SizedBox(
                                                width: 150,
                                                child: Text(
                                                  'Transaction Mode',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 8,
                                              ),
                                              Expanded(
                                                child: DropdownMenu(
                                                  hintText: 'Mode',
                                                  dropdownMenuEntries: AppLists
                                                      .tranctionType
                                                      .map((e) =>
                                                          DropdownMenuEntry(
                                                              value: e,
                                                              label: e))
                                                      .toList(),
                                                  onSelected: (transaction) {
                                                    _selectedTransactionType =
                                                        transaction;
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Row(
                                            children: [
                                              const SizedBox(
                                                width: 150,
                                                child: Text(
                                                  'Bill Generated By',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: 8,
                                              ),
                                              Expanded(
                                                child: DropdownMenu(
                                                  hintText: 'Staff',
                                                  dropdownMenuEntries: _employeeList
                                                      .map((e) =>
                                                          DropdownMenuEntry(
                                                              value:
                                                                  e.employeeId,
                                                              label: e
                                                                  .employeeName))
                                                      .toList(),
                                                  onSelected: (transaction) {
                                                    _selectedTransactionType =
                                                        transaction;
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              actions: <Widget>[
                                TextButton(
                                  child: const Text(
                                    AppStrings.cancel,
                                    style: TextStyle(color: greyLight),
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                ),
                                TextButton(
                                  child: const Text(
                                    AppStrings.sort,
                                    style: TextStyle(color: greyDark),
                                  ),
                                  onPressed: () {},
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: const Text(AppStrings.sort))
                ],
              ),
            ),
            const SizedBox(
              height: 16.0,
            ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _billsFilteredList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedBill = _billsFilteredList[index];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: _selectedBill == _billsFilteredList[index]
                              ? primaryColor
                              : null,
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _billsFilteredList[index].invoiceId,
                              style: TextStyle(
                                color:
                                    _selectedBill == _billsFilteredList[index]
                                        ? Colors.white
                                        : null,
                              ),
                            ),
                            Text(
                              DateHelper.convertDateToString(
                                  _billsFilteredList[index].invoiceDate),
                              style: TextStyle(
                                color:
                                    _selectedBill == _billsFilteredList[index]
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

  Row _toDateTextField(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 100,
          child: Text(
            'To Date',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(
          width: 8,
        ),
        Expanded(
          child: textFormField(
              hintText: AppStrings.toDate,
              controller: _toDateController,
              suffixIcon: const Icon(Icons.date_range),
              onTap: () async {
                FocusScope.of(context).requestFocus(FocusNode());

                _selectedToDate = await showDatePicker(
                    context: context,
                    initialDate: _selectedToDate ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100));
                _toDateController.text =
                    DateHelper.convertDateToString(_selectedToDate);
              }),
        ),
      ],
    );
  }

  Row _fromDateTextField(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 100,
          child: Text(
            'From Date',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(
          width: 8,
        ),
        Expanded(
          child: textFormField(
              hintText: AppStrings.fromDate,
              suffixIcon: const Icon(Icons.date_range),
              controller: _fromDateController,
              onTap: () async {
                FocusScope.of(context).requestFocus(FocusNode());

                _selectedFromDate = await showDatePicker(
                    context: context,
                    initialDate: _selectedFromDate ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100));
                _fromDateController.text =
                    DateHelper.convertDateToString(_selectedFromDate);
              }),
        ),
      ],
    );
  }
}
