// ignore_for_file: prefer_final_fields

import 'dart:developer';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/pages/bills/widgets/table_text_field.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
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
  bool _isPrinting = false;
  bool _isDeleteLoading = false;
  bool _enableExpenseEditing = false;
  bool _enableCashAdjustmentEditing = false;
  bool _expenseUpdateLoading = false;
  List<Bill> _billsList = [];
  List<Bill> _billsFilteredList = [];
  Bill? _selectedBill;
  TextEditingController _fromDateController = TextEditingController();
  TextEditingController _toDateController = TextEditingController();
  String? _selectedTransactionType;
  List<Employee> _employeeList = [];
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now().add(const Duration(days: 1));
  bool _isCurrentYearSelected = false;
  bool _isCurrentMonthSelected = true;
  bool _isDateRangeSelected = false;
  bool _isLifeTimeSelected = false;
  bool _isTodaySelected = false;
  String _filterTransactionType = AppStrings.all;
  String _sortBy = 'Newest First';
  String _sortByTimeZone = 'Current Month';
  String _sortByPaymentMode = 'Cash';
  bool _isFromDateHovering = false;
  bool _isToDateHovering = false;
  final _expenseEditFormKey = GlobalKey<FormState>();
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
            bill.invoiceId.startsWith(val) ||
            bill.billGeneratedBy.toLowerCase().startsWith(val.toLowerCase()) ||
            (bill.vehicleNumber != null &&
                bill.vehicleNumber!.startsWith(val)) ||
            (bill.customerName != null &&
                bill.customerName!
                    .toLowerCase()
                    .startsWith(val.toLowerCase())) ||
            (bill.customerMobile != null &&
                bill.customerMobile!.startsWith(val)) ||
            (bill.grandTotal != null && bill.grandTotal!.startsWith(val)))
        .toList();
    setState(() {});
  }

  String _getTotalAmount(List<Bill> transactions) {
    double res = 0;

    for (var transaction in transactions) {
      res = res + (double.tryParse(transaction.grandTotal ?? '0') ?? 0);
    }
    return res.toStringAsFixed(2);
  }

  Widget _getIcon(String? transactionType, String? itemId) {
    if (transactionType == AppStrings.sales) {
      return _buildIcon(
        icon: Icons.arrow_upward_rounded,
        backgroundColor: Colors.greenAccent.withOpacity(0.2),
        color: Colors.green,
      );
    } else if (transactionType == AppStrings.expenses ||
        transactionType == AppStrings.returns) {
      return _buildIcon(
        icon: Icons.arrow_downward_rounded,
        backgroundColor: Colors.redAccent.withOpacity(0.2),
        color: Colors.red,
      );
    } else if (transactionType == AppStrings.cashAdjustment) {
      if (itemId == AppStrings.cashAdded) {
        return _buildIcon(
          icon: Icons.arrow_upward_rounded,
          backgroundColor: Colors.greenAccent.withOpacity(0.2),
          color: Colors.green,
        );
      } else if (itemId == AppStrings.cashReduced) {
        return _buildIcon(
          icon: Icons.arrow_downward_rounded,
          backgroundColor: Colors.redAccent.withOpacity(0.2),
          color: Colors.red,
        );
      }
    }
    return const SizedBox();
  }

  Widget _buildIcon({
    IconData? icon,
    Color? backgroundColor,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: CircleAvatar(
        backgroundColor: backgroundColor,
        child: Icon(
          icon,
          color: color,
        ),
      ),
    );
  }

  void _filterTransactions() {
    if (_sortBy == 'Newest First') {
      _billsList.sort(
        (a, b) => b.invoiceDate.compareTo(a.invoiceDate),
      );
    } else if (_sortBy == 'Oldest First') {
      _billsList.sort(
        (a, b) => a.invoiceDate.compareTo(b.invoiceDate),
      );
    }

    _billsFilteredList = _billsList;
    if (_filterTransactionType == AppStrings.all) {
      _billsFilteredList = _billsList;
      if (_isTodaySelected) {
        _billsFilteredList = _billsFilteredList.where((bill) {
          final today = DateTime.now();
          return bill.invoiceDate.day == today.day &&
              bill.invoiceDate.month == today.month &&
              bill.invoiceDate.year == today.year;
        }).toList();
      } else if (_isCurrentYearSelected) {
        final currentDate = DateTime.now();
        _billsFilteredList = _billsFilteredList.where((bill) {
          return (bill.invoiceDate.year == currentDate.year);
        }).toList();
      } else if (_isCurrentMonthSelected) {
        final currentDate = DateTime.now();
        _billsFilteredList = _billsFilteredList.where((bill) {
          return (bill.invoiceDate.month == currentDate.month &&
              bill.invoiceDate.year == currentDate.year);
        }).toList();
      } else if (_isDateRangeSelected) {
        final fromDate =
            DateTime(_fromDate.year, _fromDate.month, _fromDate.day);
        final toDate = DateTime(_toDate.year, _toDate.month, _toDate.day);
        _billsFilteredList = _billsFilteredList.where((bill) {
          return ((bill.invoiceDate.isAfter(fromDate) ||
                  bill.invoiceDate.isAtSameMomentAs(fromDate)) &&
              (bill.invoiceDate.isBefore(toDate) ||
                  bill.invoiceDate.isAtSameMomentAs(toDate)));
        }).toList();
      } else if (_isLifeTimeSelected) {
        _billsFilteredList = _billsFilteredList;
      }
    } else {
      _billsFilteredList = _billsList
          .where((bill) => bill.transactionType == _filterTransactionType)
          .toList();

      if (_isTodaySelected) {
        _billsFilteredList = _billsFilteredList.where((bill) {
          final today = DateTime.now();
          return bill.invoiceDate.day == today.day &&
              bill.invoiceDate.month == today.month &&
              bill.invoiceDate.year == today.year;
        }).toList();
      } else if (_isCurrentYearSelected) {
        final currentDate = DateTime.now();
        _billsFilteredList = _billsFilteredList.where((bill) {
          return (bill.invoiceDate.year == currentDate.year);
        }).toList();
      } else if (_isCurrentMonthSelected) {
        final currentDate = DateTime.now();
        _billsFilteredList = _billsFilteredList.where((bill) {
          return (bill.invoiceDate.month == currentDate.month &&
              bill.invoiceDate.year == currentDate.year);
        }).toList();
      } else if (_isDateRangeSelected) {
        final fromDate =
            DateTime(_fromDate.year, _fromDate.month, _fromDate.day);
        final toDate = DateTime(_toDate.year, _toDate.month, _toDate.day);
        _billsFilteredList = _billsFilteredList.where((bill) {
          return ((bill.invoiceDate.isAfter(fromDate) ||
                  bill.invoiceDate.isAtSameMomentAs(fromDate)) &&
              (bill.invoiceDate.isBefore(toDate) ||
                  bill.invoiceDate.isAtSameMomentAs(toDate)));
        }).toList();
      } else if (_isLifeTimeSelected) {
        _billsFilteredList = _billsList
            .where((bill) => bill.transactionType == _filterTransactionType)
            .toList();
      }
    }

    if (_sortByPaymentMode == AppStrings.all) {
      _billsFilteredList = _billsFilteredList;
    } else {
      _billsFilteredList = _billsFilteredList.where((bill) {
        return bill.paymentMode == _sortByPaymentMode;
      }).toList();
    }
    if (_billsFilteredList.isNotEmpty && _selectedBill == null) {
      _selectedBill = _billsFilteredList.first;
    } else if (_billsFilteredList.isEmpty) {
      _selectedBill = null;
    } else if (_selectedBill != null) {
      _selectedBill = _billsFilteredList.firstWhereOrNull(
          (element) => element.invoiceId == _selectedBill!.invoiceId);
    }

    setState(() {});
  }

  void _removeFilters() {
    if (_filterTransactionType == AppStrings.all) {
      _billsFilteredList = _billsList;
    } else {
      _billsFilteredList = _billsList
          .where((bill) => bill.transactionType == _filterTransactionType)
          .toList();
    }
    setState(() {});
  }

  void _blocListener(BuildContext context, BillsState state) {
    if (state is BillsLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is BillsFetchedState) {
      _billsList = state.bills;

      _billsFilteredList = _billsList;

      _filterTransactions();
    }
    if (state is EmployeeFetchedState) {
      _employeeList = state.employees;
    }
    if (state is PrintedSuccessState) {
      SnackBarHelper.showSuccess(context, 'Print Success');
    }
    if (state is BillsErrorState) {
      SnackBarHelper.showErrorDynamic(context, state.message, state.error);
    }
    if (state is PrintingLoadingState) {
      _isPrinting = state.isLoading;
      if (_isPrinting) {
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const AlertDialog(
              title: CircleAvatar(
                backgroundColor: secondaryColor,
                radius: 56,
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              ),
            );
          },
        );
      }
      if (!_isPrinting) {
        context.pop();
      }
    }
    if (state is BillDeleteLoadingStateState) {
      _isDeleteLoading = state.isLoading;
    }
    if (state is BillDeletedState) {
      SnackBarHelper.showSuccess(context, 'Transaction Has Been Deleted');
    }
    if (state is BillUpdatedState) {
      SnackBarHelper.showSuccess(context, 'Transaction Has Been Updated');
      _enableCashAdjustmentEditing = false;
      _enableExpenseEditing = false;
    }
    if (state is BillUpdateLoadingStateState) {
      _expenseUpdateLoading = state.isLoading;
    }
  }

  List<DataRow> _buildItemRows(List<Item> items) {
    return List.generate(
        items.length,
        (index) => DataRow(cells: [
              DataCell(Text((index + 1).toString())),
              DataCell(Text(items[index].itemId)),
              DataCell(Text(items[index].itemName)),
              DataCell(Text(Utils.parseStringFromInt(items[index].qty))),
              DataCell(Text(Utils.parseString(items[index].mrp))),
              DataCell(
                  Text(Utils.parseString(items[index].discountPercentage))),
              DataCell(Text(Utils.getItemTotalWithDiscountPercentage(
                  Utils.parseStringFromInt(items[index].qty),
                  Utils.parseString(items[index].mrp),
                  Utils.parseString(items[index].discountPercentage)))),
            ]));
  }

  Widget _buildInvoiceDetails(String? transactionType) {
    if (transactionType == AppStrings.sales) {
      return _buildSalesDetails();
    } else if (transactionType == AppStrings.expenses) {
      return _buildExpenseDetails();
    } else if (transactionType == AppStrings.cashAdjustment) {
      return _buildCashAdjustmentDetails();
    } else if (transactionType == AppStrings.returns) {
      return _buildReturnDetails();
    }
    return const SizedBox();
  }

  Widget _buildTransactionDetails(BuildContext context) {
    return Expanded(
        flex: 3, child: _buildInvoiceDetails(_selectedBill?.transactionType));
  }

  Widget _buildReturnDetails() {
    return CardWidget(
      child: Container(
        constraints: const BoxConstraints.expand(),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Form(
                key: _expenseEditFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Return Details",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      color: greyLightest,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildHeadingText(
                                    label: 'Transaction Number',
                                    value: Utils.parseString(
                                        _selectedBill?.invoiceId),
                                  ),
                                  IconButton(
                                      onPressed: () async {
                                        await Clipboard.setData(ClipboardData(
                                          text: Utils.parseString(
                                              _selectedBill?.invoiceId),
                                        ));
                                        // ignore: use_build_context_synchronously
                                        SnackBarHelper.showSuccess(context,
                                            'Transaction Number copied');
                                      },
                                      icon: const Icon(
                                        Icons.copy,
                                        color: appGreyMedium,
                                        size: 16,
                                      ))
                                ],
                              ),
                              Row(
                                children: [
                                  _buildHeadingText(
                                    label: 'Invoice Number',
                                    value: Utils.parseString(
                                        _selectedBill?.returnInvoiceId),
                                  ),
                                  IconButton(
                                      onPressed: () async {
                                        await Clipboard.setData(ClipboardData(
                                          text: Utils.parseString(
                                              _selectedBill?.returnInvoiceId),
                                        ));
                                        // ignore: use_build_context_synchronously
                                        SnackBarHelper.showSuccess(
                                            context, 'Invoice Number copied');
                                      },
                                      icon: const Icon(
                                        Icons.copy,
                                        color: appGreyMedium,
                                        size: 16,
                                      ))
                                ],
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildHeadingText(
                                label: 'Transaction Date',
                                value: DateHelper.convertDateToString(
                                    _selectedBill?.invoiceDate),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: DataTable(
                            columns: const [
                              DataColumn(
                                label: Text('No'),
                              ),
                              DataColumn(
                                label: Text('Part Code'),
                              ),
                              DataColumn(
                                label: Text('Part Name'),
                              ),
                              DataColumn(
                                label: Text('Qty'),
                              ),
                              DataColumn(
                                label: Text('Total Amount(Inc. Disc)'),
                              ),
                            ],
                            rows: List.generate(
                                _selectedBill?.items?.length ?? 0, (index) {
                              final itemName = Utils.parseString(
                                  _selectedBill?.items?[index].itemName);
                              final grandTotal =
                                  Utils.parseString(_selectedBill?.grandTotal);
                              final itemNameController =
                                  TextEditingController(text: itemName);
                              final itemAmountController =
                                  TextEditingController(text: grandTotal);

                              return DataRow(cells: [
                                DataCell(Text((index + 1).toString())),
                                DataCell(Text(Utils.parseString(
                                    _selectedBill?.invoiceId))),
                                DataCell(textFormField(
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    isReadOnly: true,
                                    controller: itemNameController,
                                    onChanged: (val) {
                                      if (_selectedBill != null &&
                                          _selectedBill!.items != null) {
                                        _selectedBill!.items![index] =
                                            _selectedBill!.items![index]
                                                .copyWith(itemName: val);
                                      }
                                    },
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return ErrorMessages.requiredField;
                                      } else {
                                        return null;
                                      }
                                    })),
                                DataCell(Text(Utils.parseStringFromInt(
                                    _selectedBill!.items![index].qty))),
                                DataCell(textFormField(
                                  isReadOnly: true,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  controller: itemAmountController,
                                  onChanged: (val) {
                                    if (_selectedBill != null) {
                                      _selectedBill = _selectedBill!
                                          .copyWith(grandTotal: val);
                                    }
                                  },
                                )),
                              ]);
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 56,
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: CardWidget(
                color: primaryColor.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (_selectedBill != null) {
                          _showDeleteTransactionDialog();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: _isDeleteLoading
                            ? const SizedBox(
                                height: 25,
                                width: 25,
                                child: Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.redAccent),
                                ),
                              )
                            : const Text(
                                'Delete Transaction',
                                style: TextStyle(color: Colors.redAccent),
                              ),
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (_enableCashAdjustmentEditing)
                      InkWell(
                        onTap: () {
                          if (_expenseEditFormKey.currentState!.validate()) {
                            if (_selectedBill != null) {
                              _billsBloc.add(UpdateBillEvent(
                                  billToUpdate: _selectedBill!));

                              setState(() {});
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          child: _expenseUpdateLoading
                              ? const SizedBox(
                                  height: 25,
                                  width: 25,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.green),
                                  ),
                                )
                              : const Text(
                                  'Update Transaction',
                                  style: TextStyle(color: Colors.green),
                                ),
                        ),
                      ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (_selectedBill != null &&
                        !_selectedBill!.transactionCompleted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.shade200,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          'Due',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    const SizedBox(
                      width: 16,
                    ),
                    Row(
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Text(
                          "$currency${Utils.parseString(_selectedBill?.grandTotal)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashAdjustmentDetails() {
    return CardWidget(
      child: Container(
        constraints: const BoxConstraints.expand(),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Form(
                key: _expenseEditFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Transaction Details",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {
                              if (_selectedBill != null) {
                                _enableCashAdjustmentEditing =
                                    !_enableCashAdjustmentEditing;
                                if (_enableCashAdjustmentEditing) {
                                  SnackBarHelper.showInfo(
                                      context, 'Editing Enabled');
                                }
                                setState(() {});
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  'Edit',
                                  style: TextStyle(
                                      color: _enableCashAdjustmentEditing
                                          ? secondaryColor1
                                          : secondaryColor2),
                                ),
                                const SizedBox(
                                  width: 8,
                                ),
                                Icon(
                                  Icons.edit_document,
                                  color: _enableCashAdjustmentEditing
                                      ? secondaryColor1
                                      : secondaryColor2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      color: greyLightest,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildHeadingText(
                                    label: 'Transaction Number',
                                    value: Utils.parseString(
                                        _selectedBill?.invoiceId),
                                  ),
                                  IconButton(
                                      onPressed: () async {
                                        await Clipboard.setData(ClipboardData(
                                          text: Utils.parseString(
                                              _selectedBill?.invoiceId),
                                        ));
                                        // ignore: use_build_context_synchronously
                                        SnackBarHelper.showSuccess(
                                            context, 'Invoice ID copied');
                                      },
                                      icon: const Icon(
                                        Icons.copy,
                                        color: appGreyMedium,
                                        size: 16,
                                      ))
                                ],
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildHeadingText(
                                label: 'Transaction Date',
                                value: DateHelper.convertDateToString(
                                    _selectedBill?.invoiceDate),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: DataTable(
                            columns: const [
                              DataColumn(
                                label: Text('Action'),
                              ),
                              DataColumn(
                                label: Text('Total Amount'),
                              ),
                            ],
                            rows: List.generate(
                                _selectedBill?.items?.length ?? 0, (index) {
                              final itemName = Utils.parseString(
                                  _selectedBill?.items?[index].itemName);
                              final grandTotal =
                                  Utils.parseString(_selectedBill?.grandTotal);
                              final itemNameController =
                                  TextEditingController(text: itemName);
                              final itemAmountController =
                                  TextEditingController(text: grandTotal);

                              return DataRow(cells: [
                                DataCell(textFormField(
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    isReadOnly: !_enableCashAdjustmentEditing,
                                    controller: itemNameController,
                                    onChanged: (val) {
                                      if (_selectedBill != null &&
                                          _selectedBill!.items != null) {
                                        _selectedBill!.items![index] =
                                            _selectedBill!.items![index]
                                                .copyWith(itemName: val);
                                      }
                                    },
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return ErrorMessages.requiredField;
                                      } else {
                                        return null;
                                      }
                                    })),
                                DataCell(textFormField(
                                  isReadOnly: !_enableCashAdjustmentEditing,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  controller: itemAmountController,
                                  onChanged: (val) {
                                    if (_selectedBill != null) {
                                      _selectedBill = _selectedBill!
                                          .copyWith(grandTotal: val);
                                    }
                                  },
                                )),
                              ]);
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 56,
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: CardWidget(
                color: primaryColor.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (_selectedBill != null) {
                          _showDeleteTransactionDialog();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: _isDeleteLoading
                            ? const SizedBox(
                                height: 25,
                                width: 25,
                                child: Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.redAccent),
                                ),
                              )
                            : const Text(
                                'Delete Transaction',
                                style: TextStyle(color: Colors.redAccent),
                              ),
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (_enableCashAdjustmentEditing)
                      InkWell(
                        onTap: () {
                          if (_expenseEditFormKey.currentState!.validate()) {
                            if (_selectedBill != null) {
                              _billsBloc.add(UpdateBillEvent(
                                  billToUpdate: _selectedBill!));

                              setState(() {});
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          child: _expenseUpdateLoading
                              ? const SizedBox(
                                  height: 25,
                                  width: 25,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.green),
                                  ),
                                )
                              : const Text(
                                  'Update Transaction',
                                  style: TextStyle(color: Colors.green),
                                ),
                        ),
                      ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (_selectedBill != null &&
                        !_selectedBill!.transactionCompleted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.shade200,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          'Due',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    const SizedBox(
                      width: 16,
                    ),
                    Row(
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Text(
                          "$currency${Utils.parseString(_selectedBill?.grandTotal)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseDetails() {
    return CardWidget(
      child: Container(
        constraints: const BoxConstraints.expand(),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Form(
                key: _expenseEditFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Invoice Details",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () {
                              if (_selectedBill != null) {
                                _enableExpenseEditing = !_enableExpenseEditing;
                                if (_enableExpenseEditing) {
                                  SnackBarHelper.showInfo(
                                      context, 'Editing Enabled');
                                }
                                setState(() {});
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  'Edit',
                                  style: TextStyle(
                                      color: _enableExpenseEditing
                                          ? secondaryColor1
                                          : secondaryColor2),
                                ),
                                const SizedBox(
                                  width: 8,
                                ),
                                Icon(
                                  Icons.edit_document,
                                  color: _enableExpenseEditing
                                      ? secondaryColor1
                                      : secondaryColor2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      color: greyLightest,
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildHeadingText(
                                    label: 'Invoice No',
                                    value: Utils.parseString(
                                        _selectedBill?.invoiceId),
                                  ),
                                  IconButton(
                                      onPressed: () async {
                                        await Clipboard.setData(ClipboardData(
                                          text: Utils.parseString(
                                              _selectedBill?.invoiceId),
                                        ));
                                        // ignore: use_build_context_synchronously
                                        SnackBarHelper.showSuccess(
                                            context, 'Invoice ID copied');
                                      },
                                      icon: const Icon(
                                        Icons.copy,
                                        color: appGreyMedium,
                                        size: 16,
                                      ))
                                ],
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildHeadingText(
                                label: 'Invoice Date',
                                value: DateHelper.convertDateToString(
                                    _selectedBill?.invoiceDate),
                              ),
                              _buildHeadingText(
                                label: 'Billed By',
                                value: Utils.parseString(
                                    _selectedBill?.billGeneratedBy),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        'Billed Items',
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: DataTable(
                            columns: const [
                              DataColumn(
                                label: Text(''),
                              ),
                              DataColumn(
                                label: Text('Name of Expense'),
                              ),
                              DataColumn(
                                label: Text('Total Amount'),
                              ),
                            ],
                            rows: List.generate(
                                _selectedBill?.items?.length ?? 0, (index) {
                              final itemName = Utils.parseString(
                                  _selectedBill?.items?[index].itemName);
                              final grandTotal =
                                  Utils.parseString(_selectedBill?.grandTotal);
                              final itemNameController =
                                  TextEditingController(text: itemName);
                              final itemAmountController =
                                  TextEditingController(text: grandTotal);

                              return DataRow(cells: [
                                DataCell(Text((index + 1).toString())),
                                DataCell(textFormField(
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    isReadOnly: !_enableExpenseEditing,
                                    controller: itemNameController,
                                    onChanged: (val) {
                                      if (_selectedBill != null &&
                                          _selectedBill!.items != null) {
                                        _selectedBill!.items![index] =
                                            _selectedBill!.items![index]
                                                .copyWith(itemName: val);
                                      }
                                    },
                                    validator: (val) {
                                      if (val == null || val.isEmpty) {
                                        return ErrorMessages.requiredField;
                                      } else {
                                        return null;
                                      }
                                    })),
                                DataCell(textFormField(
                                  isReadOnly: !_enableExpenseEditing,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  controller: itemAmountController,
                                  onChanged: (val) {
                                    if (_selectedBill != null) {
                                      _selectedBill = _selectedBill!
                                          .copyWith(grandTotal: val);
                                    }
                                  },
                                )),
                              ]);
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 56,
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: CardWidget(
                color: primaryColor.withOpacity(0.1),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        if (_selectedBill != null) {
                          _showDeleteTransactionDialog();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        child: _isDeleteLoading
                            ? const SizedBox(
                                height: 25,
                                width: 25,
                                child: Center(
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.redAccent),
                                ),
                              )
                            : const Text(
                                'Delete Transaction',
                                style: TextStyle(color: Colors.redAccent),
                              ),
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (_enableExpenseEditing)
                      InkWell(
                        onTap: () {
                          if (_expenseEditFormKey.currentState!.validate()) {
                            if (_selectedBill != null) {
                              _billsBloc.add(UpdateBillEvent(
                                  billToUpdate: _selectedBill!));

                              setState(() {});
                            }
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          child: _expenseUpdateLoading
                              ? const SizedBox(
                                  height: 25,
                                  width: 25,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.green),
                                  ),
                                )
                              : const Text(
                                  'Update Transaction',
                                  style: TextStyle(color: Colors.green),
                                ),
                        ),
                      ),
                    const SizedBox(
                      width: 16,
                    ),
                    if (_selectedBill != null &&
                        !_selectedBill!.transactionCompleted)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.shade200,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: const Text(
                          'Due',
                          style: TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    const SizedBox(
                      width: 16,
                    ),
                    Row(
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Text(
                          "$currency${Utils.parseString(_selectedBill?.grandTotal)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            fontSize: 17,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<dynamic> _showDeleteTransactionDialog() {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text(
              'This Process is Irreversible. Do you want to proceed?'),
          content: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: greyLightest,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invoice ID  ${_selectedBill!.invoiceId}',
                  style: const TextStyle(color: greyDark),
                ),
                const SizedBox(
                  height: 8,
                ),
                Text(
                  'No of Items  ${_selectedBill!.items?.length}',
                  style: const TextStyle(color: greyDark),
                ),
                const SizedBox(
                  height: 8,
                ),
                Text(
                  'Grand Total  ${Utils.parseCash(_selectedBill!.grandTotal)}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  context.pop();
                },
                child: const Text(
                  AppStrings.cancel,
                  style: TextStyle(color: greyLight),
                )),
            TextButton(
                onPressed: () {
                  _billsBloc.add(DeleteBillEvent(billToDelete: _selectedBill!));
                  context.pop();
                },
                child: const Text(
                  'Delete Transaction',
                  style: TextStyle(color: Colors.redAccent),
                )),
          ],
        );
      },
    );
  }

  Widget _buildSalesDetails() {
    return CardWidget(
      child: Container(
        constraints: const BoxConstraints.expand(),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Invoice Details",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            if (_selectedBill != null) {
                              context.pushNamed(AppRoutes.editBill, argument: {
                                'bill': _selectedBill,
                              }).then((value) {
                                _billsBloc.add(FetchAllBillEvent());
                                _billsBloc.add(FetchAllEmployeeEvent());
                              });
                            }
                          },
                          child: const Row(
                            children: [
                              Text(
                                'Edit',
                                style: TextStyle(color: secondaryColor2),
                              ),
                              SizedBox(
                                width: 8,
                              ),
                              Icon(
                                Icons.edit_document,
                                color: secondaryColor2,
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            if (_selectedBill != null) {
                              _billsBloc.add(
                                  PrintOtherBillEvent(bill: _selectedBill!));
                            }
                          },
                          child: const Row(
                            children: [
                              Text('Print'),
                              SizedBox(
                                width: 8,
                              ),
                              Icon(Icons.print),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  _billDetailsHeadingSection(),
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'Billed Items',
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: DataTable(columns: const [
                          DataColumn(
                            label: Text(''),
                          ),
                          DataColumn(
                            label: Text('Part Code'),
                          ),
                          DataColumn(
                            label: Text('Part Name'),
                          ),
                          DataColumn(
                            label: Text('Quantity'),
                          ),
                          DataColumn(
                            label: Text('MRP'),
                          ),
                          DataColumn(
                            label: Text('Discount %'),
                          ),
                          DataColumn(
                            label: Text('Item Total'),
                          ),
                        ], rows: _buildItemRows(_selectedBill?.items ?? [])),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 72,
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: ClipRRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                  child: CardWidget(
                    color: primaryColor.withOpacity(0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const SizedBox(
                          width: 16,
                        ),
                        Row(
                          children: [
                            const Text(
                              'Paid Amount:',
                              style: TextStyle(color: Colors.green),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Text(
                              "$currency${Utils.parseString(_selectedBill?.paidAmount)}",
                              style: const TextStyle(color: Colors.green),
                            ),
                          ],
                        ),
                        const SizedBox(
                          width: 16,
                        ),
                        if (_selectedBill?.balanceDue != null &&
                            (double.tryParse(
                                        _selectedBill?.balanceDue ?? '0') ??
                                    0) >
                                0)
                          Row(
                            children: [
                              const Text(
                                'Balance Due:',
                                style: TextStyle(color: Colors.red),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              Text(
                                "$currency${Utils.parseString(_selectedBill?.balanceDue)}",
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        const SizedBox(
                          width: 16,
                        ),
                        Row(
                          children: [
                            const Text(
                              'Round off:',
                              style: TextStyle(color: Colors.purple),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Text(
                              "$currency${Utils.parseString(_selectedBill?.roundoff)}",
                              style: const TextStyle(color: Colors.purple),
                            ),
                          ],
                        ),
                        const SizedBox(
                          width: 16,
                        ),
                        Row(
                          children: [
                            const Text(
                              'Total:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Text(
                              "$currency${Utils.parseString(_selectedBill?.grandTotal)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: primaryColor,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _billDetailsHeadingSection() {
    return Container(
      color: greyLightest,
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildHeadingText(
                    label: 'Invoice No',
                    value: Utils.parseString(_selectedBill?.invoiceId),
                  ),
                  IconButton(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(
                          text: Utils.parseString(_selectedBill?.invoiceId),
                        ));
                        // ignore: use_build_context_synchronously
                        SnackBarHelper.showSuccess(
                            context, 'Invoice ID copied');
                      },
                      icon: const Icon(
                        Icons.copy,
                        color: appGreyMedium,
                        size: 16,
                      ))
                ],
              ),
              _buildHeadingText(
                label: 'Customer Name',
                value: Utils.parseString(_selectedBill?.customerName),
              ),
              _buildHeadingText(
                label: 'Customer Mobile',
                value: Utils.parseString(_selectedBill?.customerMobile),
              ),
              _buildHeadingText(
                label: 'Vehicle Number',
                value: Utils.parseString(_selectedBill?.vehicleNumber),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildHeadingText(
                label: 'Invoice Date',
                value:
                    DateHelper.convertDateToString(_selectedBill?.invoiceDate),
              ),
              _buildHeadingText(
                label: 'Billed By',
                value: Utils.parseString(_selectedBill?.billGeneratedBy),
              ),
              _buildHeadingText(
                label: 'Odometer',
                value: Utils.parseString(_selectedBill?.odometerReading),
              ),
            ],
          )
        ],
      ),
    );
  }

  Row _buildHeadingText({required String label, required String value}) {
    return Row(
      children: [
        Container(
          width: 150,
          padding: const EdgeInsets.all(4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 15),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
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

  Widget _today() {
    return GestureDetector(
      onTap: () {
        _isTodaySelected = !_isTodaySelected;

        if (_isTodaySelected) {
          _isCurrentYearSelected = false;
          _isCurrentMonthSelected = false;
          _isDateRangeSelected = false;
          _isLifeTimeSelected = false;
          _filterTransactions();
        } else {
          _removeFilters();
        }
        setState(() {});
      },
      child: Container(
        // width: MediaQuery.of(context).size.width * 0.2,
        padding: const EdgeInsets.all(8.0),
        decoration: const BoxDecoration(
          color: greyLightest,
          borderRadius: BorderRadius.all(
            Radius.circular(32),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 8,
            ),
            const Text(
              'Today',
              style: TextStyle(color: greyDark),
            ),
            const SizedBox(
              width: 8,
            ),
            if (_isTodaySelected)
              CircleAvatar(
                radius: 12,
                backgroundColor: Colors.green.withOpacity(0.2),
                child: const Icon(
                  Icons.done,
                  color: Colors.green,
                  size: 12,
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _lifeTime() {
    return GestureDetector(
      onTap: () {
        _isLifeTimeSelected = !_isLifeTimeSelected;

        if (_isLifeTimeSelected) {
          _isCurrentYearSelected = false;
          _isCurrentMonthSelected = false;
          _isDateRangeSelected = false;
          _isTodaySelected = false;
          _filterTransactions();
        } else {
          _removeFilters();
        }
        setState(() {});
      },
      child: Container(
        // width: MediaQuery.of(context).size.width * 0.2,
        padding: const EdgeInsets.all(8.0),
        decoration: const BoxDecoration(
          color: greyLightest,
          borderRadius: BorderRadius.all(
            Radius.circular(32),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 8,
            ),
            const Text(
              'Life Time',
              style: TextStyle(color: greyDark),
            ),
            const SizedBox(
              width: 8,
            ),
            if (_isLifeTimeSelected)
              CircleAvatar(
                radius: 12,
                backgroundColor: Colors.green.withOpacity(0.2),
                child: const Icon(
                  Icons.done,
                  color: Colors.green,
                  size: 12,
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _currentMonthWidget() {
    return GestureDetector(
      onTap: () {
        _isCurrentMonthSelected = !_isCurrentMonthSelected;

        if (_isCurrentMonthSelected) {
          _isCurrentYearSelected = false;
          _isDateRangeSelected = false;
          _isLifeTimeSelected = false;
          _isTodaySelected = false;
          _filterTransactions();
        } else {
          _removeFilters();
        }
        setState(() {});
      },
      child: Container(
        // width: MediaQuery.of(context).size.width * 0.2,
        padding: const EdgeInsets.all(8.0),
        decoration: const BoxDecoration(
          color: greyLightest,
          borderRadius: BorderRadius.all(
            Radius.circular(32),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 8,
            ),
            const Text(
              'Current Month',
              style: TextStyle(color: greyDark),
            ),
            const SizedBox(
              width: 8,
            ),
            if (_isCurrentMonthSelected)
              CircleAvatar(
                radius: 12,
                backgroundColor: Colors.green.withOpacity(0.2),
                child: const Icon(
                  Icons.done,
                  color: Colors.green,
                  size: 12,
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _currentYearWidget() {
    return GestureDetector(
      onTap: () {
        _isCurrentYearSelected = !_isCurrentYearSelected;

        if (_isCurrentYearSelected) {
          _isCurrentMonthSelected = false;
          _isDateRangeSelected = false;
          _isLifeTimeSelected = false;
          _isTodaySelected = false;
          _filterTransactions();
        } else {
          _removeFilters();
        }
        setState(() {});
      },
      child: Container(
        // width: MediaQuery.of(context).size.width * 0.2,
        padding: const EdgeInsets.all(8.0),
        decoration: const BoxDecoration(
          color: greyLightest,
          borderRadius: BorderRadius.all(
            Radius.circular(32),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 8,
            ),
            const Text(
              'Current Year',
              style: TextStyle(color: greyDark),
            ),
            const SizedBox(
              width: 8,
            ),
            if (_isCurrentYearSelected)
              CircleAvatar(
                radius: 12,
                backgroundColor: Colors.green.withOpacity(0.2),
                child: const Icon(
                  Icons.done,
                  color: Colors.green,
                  size: 12,
                ),
              )
          ],
        ),
      ),
    );
  }

  Container _filterWidget() {
    return Container(
      // width: MediaQuery.of(context).size.width * 0.2,
      padding: const EdgeInsets.all(8.0),

      child: const Row(
        children: [
          Icon(
            Icons.filter_alt_rounded,
            color: greyDark,
          ),
        ],
      ),
    );
  }

  Container _searchBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: secondaryColor,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.6),
            offset: const Offset(16, 8),
            blurRadius: 28,
            spreadRadius: 10,
          ),
        ],
        borderRadius: const BorderRadius.all(
          Radius.circular(15),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: TextFormField(
              controller: _billsSearchController,
              onChanged: _searchBills,
              decoration: InputDecoration(
                  hintText: 'Search transactions',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(24.0),
                  ),
                  fillColor: greyLightest,
                  filled: true,
                  suffixIcon: const Icon(
                    Icons.search,
                    color: greyLight,
                  )),
            ),
          ),
          _filterWidget(),
          const SizedBox(
            width: 8,
          ),
          const Text(
            'Sort by',
            style: TextStyle(color: greyDark),
          ),
          const SizedBox(
            width: 8,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.1,
            child: AppDropdownInput<String>(
              getLabel: (value) => value,
              options: AppLists.sortTypes,
              value: _sortBy,
              onChanged: (val) {
                _sortBy = val!;
                _filterTransactions();
                setState(() {});
              },
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          const Text(
            'Type',
            style: TextStyle(color: greyDark),
          ),
          const SizedBox(
            width: 8,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.12,
            child: AppDropdownInput<String>(
              getLabel: (value) => value,
              options: AppLists.transactionTypes,
              value: _filterTransactionType,
              onChanged: (val) {
                _filterTransactionType = val!;
                _filterTransactions();
                setState(() {});
              },
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.1,
            child: AppDropdownInput<String>(
              getLabel: (value) => value,
              options: AppLists.sortableTimesZones,
              value: _sortByTimeZone,
              onChanged: (val) {
                _sortByTimeZone = val!;

                switch (_sortByTimeZone) {
                  case 'Today':
                    _isTodaySelected = true;
                    _isCurrentYearSelected = false;
                    _isCurrentMonthSelected = false;
                    _isLifeTimeSelected = false;

                    setState(() {});
                    break;
                  case 'Current Month':
                    _isCurrentMonthSelected = true;
                    _isCurrentYearSelected = false;
                    _isTodaySelected = false;
                    _isLifeTimeSelected = false;
                    setState(() {});
                    break;
                  case 'Current Year':
                    _isCurrentYearSelected = true;
                    _isCurrentMonthSelected = false;
                    _isTodaySelected = false;
                    _isLifeTimeSelected = false;
                    setState(() {});
                    break;
                  case 'Life Time':
                    _isLifeTimeSelected = true;
                    _isCurrentYearSelected = false;
                    _isCurrentMonthSelected = false;
                    _isTodaySelected = false;
                    setState(() {});
                    break;
                  default:
                    _isLifeTimeSelected = true;
                    _isCurrentYearSelected = false;
                    _isCurrentMonthSelected = false;
                    _isTodaySelected = false;
                }
                _filterTransactions();
                setState(() {});
              },
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.08,
            child: AppDropdownInput<String>(
              getLabel: (value) => value,
              options: AppLists.sortablePaymentModes,
              value: _sortByPaymentMode,
              onChanged: (val) {
                _sortByPaymentMode = val!;

                _filterTransactions();
                setState(() {});
              },
            ),
          ),
          // _today(),
          // const SizedBox(
          //   width: 8,
          // ),
          // _currentYearWidget(),
          // const SizedBox(
          //   width: 8,
          // ),
          // _currentMonthWidget(),
          const SizedBox(
            width: 8,
          ),
          Container(
            // width: MediaQuery.of(context).size.width * 0.2,
            padding: const EdgeInsets.all(8.0),
            decoration: const BoxDecoration(
              color: greyLightest,
              borderRadius: BorderRadius.all(
                Radius.circular(32),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 8,
                ),
                const Text(
                  'From',
                  style: TextStyle(color: greyDark),
                ),
                const SizedBox(
                  width: 8,
                ),
                InkWell(
                  onHover: (hover) {
                    _isFromDateHovering = hover;
                    setState(() {});
                  },
                  onTap: () async {
                    DateTime bufferDate = _fromDate;
                    FocusScope.of(context).requestFocus(FocusNode());

                    _fromDate = await showDatePicker(
                            context: context,
                            initialDate: _fromDate,
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2100)) ??
                        DateTime.now();

                    if (_fromDate.isAfter(_toDate)) {
                      _fromDate = bufferDate;
                      // ignore: use_build_context_synchronously
                      SnackBarHelper.showWarning(
                          context, 'From Date cannot be after To date');
                    }
                    if (_isDateRangeSelected) {
                      _filterTransactions();
                    }
                  },
                  child: Text(
                    "${_fromDate.day}/${_fromDate.month}/${_fromDate.year}",
                    style: TextStyle(
                        color: _isFromDateHovering ? null : greyDark,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                const SizedBox(
                  width: 8,
                ),
                const Text(
                  'To',
                  style: TextStyle(color: greyDark),
                ),
                const SizedBox(
                  width: 8,
                ),
                InkWell(
                  onHover: (hover) {
                    _isToDateHovering = hover;
                    setState(() {});
                  },
                  onTap: () async {
                    FocusScope.of(context).requestFocus(FocusNode());
                    DateTime bufferDate = _toDate;
                    _toDate = await showDatePicker(
                            context: context,
                            initialDate: _toDate,
                            firstDate: DateTime(1900),
                            lastDate: DateTime(2100)) ??
                        DateTime.now();

                    if (_toDate.isBefore(_fromDate)) {
                      _toDate = bufferDate;
                      // ignore: use_build_context_synchronously
                      SnackBarHelper.showWarning(
                          context, 'To Date cannot be Before From Date date');
                    }
                    if (_isDateRangeSelected) {
                      _filterTransactions();
                    }
                  },
                  child: Text(
                    "${_toDate.day}/${_toDate.month}/${_toDate.year}",
                    style: const TextStyle(
                        color: greyDark, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                InkWell(
                  onTap: () {
                    _isDateRangeSelected = !_isDateRangeSelected;

                    if (_isDateRangeSelected) {
                      _isCurrentYearSelected = false;
                      _isCurrentMonthSelected = false;
                      _isLifeTimeSelected = false;
                      _isTodaySelected = false;
                      _filterTransactions();
                    } else {
                      _removeFilters();
                    }
                    setState(() {});
                  },
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: _isDateRangeSelected
                        ? Colors.green.withOpacity(0.2)
                        : greyLight,
                    child: _isDateRangeSelected
                        ? const Icon(
                            Icons.done,
                            color: Colors.green,
                            size: 12,
                          )
                        : const SizedBox(),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          // _lifeTime(),
        ],
      ),
    );
  }

  String _getLabel(
      String? transactionType, String? customerName, String? itemId) {
    String label = '';
    if (transactionType == AppStrings.sales) {
      label = '${AppStrings.sales} - ${Utils.parseString(customerName)}';
    } else if (transactionType == AppStrings.expenses) {
      label = AppStrings.expenses;
    } else if (transactionType == AppStrings.cashAdjustment) {
      if (itemId != null) {
        if (itemId == AppStrings.cashAdded) {
          label = AppStrings.cashAdded;
        } else if (itemId == AppStrings.cashReduced) {
          label = AppStrings.cashReduced;
        }
      }
    } else if (transactionType == AppStrings.returns) {
      label = AppStrings.returns;
    }

    return label;
  }

  Color? _getColor(String? transactionType, String? itemId) {
    if (transactionType == AppStrings.sales) {
      return Colors.green;
    } else if (transactionType == AppStrings.expenses) {
      return Colors.red;
    } else if (transactionType == AppStrings.cashAdjustment) {
      if (itemId == AppStrings.cashAdded) {
        return Colors.green;
      } else {
        return Colors.red;
      }
    } else if (transactionType == AppStrings.returns) {
      return Colors.red;
    } else {
      return null;
    }
  }

  Widget _buildAllTransactions(BuildContext context) {
    return Expanded(
      flex: 1,
      child: CardWidget(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Row(
                    children: [
                      const Text(
                        AppStrings.transactions,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      InkWell(
                          onTap: () {
                            _billsBloc.add(FetchAllBillEvent());
                          },
                          child: const Icon(
                            Icons.refresh,
                            color: appGreyMedium,
                          )),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: greyLightest,
                        ),
                        child: Text(
                          _billsFilteredList.length.toString(),
                          style: const TextStyle(color: greyDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 16.0,
                ),
                if (_billsFilteredList.isEmpty)
                  const Text(
                    'No Transactions history',
                    style: TextStyle(color: greyDark),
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
                                  ? primaryColor.withOpacity(0.1)
                                  : null,
                              borderRadius: BorderRadius.circular(5)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _getIcon(
                                _billsFilteredList[index].transactionType,
                                (_billsFilteredList[index].items != null &&
                                        _billsFilteredList[index]
                                            .items!
                                            .isNotEmpty)
                                    ? _billsFilteredList[index]
                                        .items
                                        ?.first
                                        .itemId
                                    : null,
                              ),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width *
                                          0.08,
                                      child: Text(
                                        _getLabel(
                                          _billsFilteredList[index]
                                              .transactionType,
                                          _billsFilteredList[index]
                                              .customerName,
                                          (_billsFilteredList[index].items !=
                                                      null &&
                                                  _billsFilteredList[index]
                                                      .items!
                                                      .isNotEmpty)
                                              ? _billsFilteredList[index]
                                                  .items
                                                  ?.first
                                                  .itemId
                                              : null,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      DateHelper.convertDateToString(
                                          _billsFilteredList[index]
                                              .invoiceDate),
                                      style: const TextStyle(
                                          fontSize: 11, color: greyDark),
                                    ),
                                  ]),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.06,
                                    child: Text(
                                      "$currency ${Utils.parseString(_billsFilteredList[index].grandTotal)}",
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                          fontSize: 15,
                                          color: _getColor(
                                            _billsFilteredList[index]
                                                .transactionType,
                                            (_billsFilteredList[index].items !=
                                                        null &&
                                                    _billsFilteredList[index]
                                                        .items!
                                                        .isNotEmpty)
                                                ? _billsFilteredList[index]
                                                    .items
                                                    ?.first
                                                    .itemId
                                                : null,
                                          )),
                                    ),
                                  ),
                                  if (!_billsFilteredList[index]
                                      .transactionCompleted)
                                    Text(
                                      'Due',
                                      style: TextStyle(
                                          color: Colors.redAccent.shade200,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  if ((double.tryParse(_billsFilteredList[index]
                                                  .balanceDue ??
                                              '0') ??
                                          0) >
                                      0)
                                    const Text(
                                      'Pending',
                                      style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(
                  height: 56,
                ),
              ],
            ),
            Align(
              alignment: Alignment.bottomRight,
              child: CardWidget(
                color: primaryColor.withOpacity(0.14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Text(
                      "$currency${_getTotalAmount(_billsFilteredList)}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> showSortByPopup(BuildContext context) {
    return showDialog<void>(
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
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Expanded(
                            child: DropdownMenu(
                              hintText: 'Mode',
                              dropdownMenuEntries: AppLists.paymentMode
                                  .map((e) =>
                                      DropdownMenuEntry(value: e, label: e))
                                  .toList(),
                              onSelected: (transaction) {
                                _selectedTransactionType = transaction;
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
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Expanded(
                            child: DropdownMenu(
                              hintText: 'Staff',
                              dropdownMenuEntries: _employeeList
                                  .map((e) => DropdownMenuEntry(
                                      value: e.employeeId,
                                      label: e.employeeName))
                                  .toList(),
                              onSelected: (transaction) {
                                _selectedTransactionType = transaction;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          AppStrings.transactions,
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
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _searchBar(),
                  const SizedBox(
                    height: 16,
                  ),
                  _isLoading
                      ? const CircularProgressIndicator()
                      : Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildAllTransactions(context),
                              _buildTransactionDetails(context),
                            ],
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
}
