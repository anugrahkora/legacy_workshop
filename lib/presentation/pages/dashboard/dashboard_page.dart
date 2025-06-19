// ignore_for_file: unused_field, prefer_final_fields

import 'dart:developer';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_event.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/loader.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:uuid/uuid.dart';

class DashboadPage extends StatefulWidget {
  const DashboadPage({super.key});

  @override
  State<DashboadPage> createState() => _DashboadPageState();
}

class _DashboadPageState extends State<DashboadPage> {
  late DashBoardBloc _dashBoardBloc;
  final TextEditingController _cashTransactionSearchController =
      TextEditingController();
  Item? _selectedItem;
  final _addExpenseFormKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isEmployeesLoading = false;
  bool _isTransactionsLoading = false;
  bool _isPartsLoading = false;
  List<Item> _itemList = [];
  var uuid = const Uuid();
  List<Item> _itemFilteredList = [];
  int _lowStockLimit = 10;
  int _lowStockItemCount = 0;
  double _stockValue = 0;
  double _salesCash = 0;
  double _cashAdded = 0;
  double _cashReduced = 0;
  double _returnCash = 0;
  double _cashInHand = 0;
  double _expenses = 0;
  double _advancePayments = 0;
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now();
  double _maxCash = 0;
  DateTime _currentDateTime = DateTime.now();
  // bool _isCurrentYearSelected = false;
  // bool _isCurrentMonthSelected = true;
  bool _isDateRangeSelected = false;
  // bool _isLifeTimeSelected = false;
  // bool _isTodaySelected = false;
  bool _salesReportGenerationLoading = false;
  List<Bill> _transactionsList = [];
  List<Bill> _transactionsFilteredList = [];
  List<Bill> _transactionsCaluculationFilteredList = [];
  List<Bill> _recentTransactions = [];
  Bill? _selectedTransaction;
  double _cashTransactionAmount = 0;
  double _bankTransactionAmount = 0;
  double _profit = 0;
  double _pendingAmount = 0;
  double _payableAmount = 0;
  double _paidExpense = 0;
  List<Employee> _employeeList = [];
  final _newEmployeeIdController = TextEditingController();
  final _newEmployeeNameController = TextEditingController();
  final FocusNode _expenseNameFocusNode = FocusNode();
  final FocusNode _expenseAmount = FocusNode();
  String _sortByTimeZone = 'Current Month';
  SortTransBy _sortTransBy = SortTransBy.currentMonth;
  @override
  void initState() {
    _dashBoardBloc = BlocProvider.of<DashBoardBloc>(context);

    _dashBoardBloc.add(FetchPartsListEvent());
    _dashBoardBloc.add(FetchTransactionsListEvent());
    _dashBoardBloc.add(FetchEmployeesEvent());
    _dashBoardBloc.add(FetchRecentSalesTransactionsEvent());

    super.initState();
  }

  double _getAllExpenses(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionType == AppStrings.expenses &&
          bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  double _getPaidExpenses(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionType == AppStrings.expenses &&
          bill.transactionCompleted &&
          bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  // ignore: unused_element
  bool _validatePrices(Item item) {
    return item.mop != null &&
        item.mrp != null &&
        item.discountPercentage != null &&
        item.qty != null;
  }

  // ignore: unused_element
  bool _transactionValid(Bill bill) {
    return bill.transactionCompleted &&
        bill.items != null &&
        bill.grandTotal != null &&
        bill.items!.isNotEmpty;
  }

  bool _returnTransaction(Bill bill) =>
      bill.transactionType == AppStrings.returns;

  bool _advanceTransaction(Bill bill) =>
      bill.transactionType == AppStrings.advance;

  bool _cashTransaction(Bill bill) => bill.paymentMode == AppStrings.cash;

  bool _transactionCompleted(Bill bill) => bill.transactionCompleted;

  bool _notPartiallyPaid(Bill bill) =>
      (bill.isPartiallyPaid == null || !bill.isPartiallyPaid!);

  bool _notCashReduced(Bill bill) {
    return (bill.items != null &&
        bill.items!.isNotEmpty &&
        bill.items!.first.itemId != AppStrings.cashReduced);
  }

  double _getProfit(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted &&
          (bill.transactionType == AppStrings.sales ||
              bill.transactionType == AppStrings.returns) &&
          bill.items != null &&
          bill.grandTotal != null &&
          bill.items!.isNotEmpty) {
        for (var item in bill.items!) {
          if (item.mop != null &&
              item.mrp != null &&
              item.discountPercentage != null &&
              item.qty != null) {
            final purchasePrice = double.tryParse(item.mop!) ?? 0;
            final salePrice = double.tryParse(item.mrp!) ?? 0;
            final discount = double.tryParse(item.discountPercentage!) ?? 0;
            double gst = 0;
            if (item.gst != null) {
              gst = double.tryParse(item.gst!) ?? 0;
            }
            final discountedPrice =
                (salePrice - (salePrice * (discount / 100)));
            final profit = (discountedPrice -
                    (purchasePrice + (purchasePrice * (gst / 100)))) *
                item.qty!;
            if (bill.transactionType == AppStrings.sales) {
              res = res + profit;
            } else if (bill.transactionType == AppStrings.returns) {
              res = res - profit;
            }
          }
        }
      }
      final roundOff = double.tryParse(bill.roundoff ?? '0') ?? 0;
      final balanceDue = double.tryParse(bill.balanceDue ?? '0') ?? 0;

      res = res - balanceDue - roundOff;
    }

    return res;
  }

  double _getPendingAmount(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted &&
          bill.balance != null &&
          (double.tryParse(bill.balance!) ?? 0).isNegative &&
          bill.balanceDue != null &&
          (double.tryParse(bill.balanceDue!) ?? 0) > 0) {
        res = res + (double.tryParse(bill.balanceDue!) ?? 0);
      }
    }
    return res;
  }

  double _getPayableAmount(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionType == AppStrings.expenses &&
          !bill.transactionCompleted) {
        res = res + (double.tryParse(bill.grandTotal!) ?? 0);
      }
    }
    return res;
  }

  double _getBankTransactions(List<Bill> bills) {
    double res = 0;
    double expenses = 0;
    for (var bill in bills) {
      if (_bankTransaction(bill) &&
          !_expenseTransaction(bill) &&
          bill.transactionCompleted &&
          (bill.isPartiallyPaid == null || !bill.isPartiallyPaid!) &&
          bill.paidAmount != null &&
          !_returnTransaction(bill) &&
          (_notCashReduced(bill) || _advanceTransaction(bill))) {
        final amount = (double.tryParse(bill.paidAmount!) ?? 0);

        res = res + amount;
      } else if (_transactionCompleted(bill) &&
          _notPartiallyPaid(bill) &&
          _bankTransaction(bill) &&
          bill.paidAmount != null &&
          _returnTransaction(bill)) {
        final amount = (double.tryParse(bill.paidAmount!) ?? 0);

        res = res - amount;
      } else if (_bankTransaction(bill) &&
          bill.transactionCompleted &&
          (bill.isPartiallyPaid == null || !bill.isPartiallyPaid!) &&
          bill.paidAmount != null &&
          bill.items != null &&
          bill.items!.isNotEmpty &&
          bill.items!.first.itemId == AppStrings.cashReduced) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        res = res - amount;
      } else if (bill.transactionCompleted &&
          (bill.isPartiallyPaid != null && bill.isPartiallyPaid!) &&
          bill.paidAmount != null &&
          (bill.partialPayments != null && bill.partialPayments!.isNotEmpty)) {
        for (var payments in bill.partialPayments!) {
          if (payments.paymentMode == AppStrings.bank) {
            if (payments.amount != null) {
              final amount = double.tryParse(payments.amount!) ?? 0;

              res = res + amount;
            }
          }
        }
      } else if (_expenseTransaction(bill) &&
          bill.transactionCompleted &&
          bill.grandTotal != null &&
          _bankTransaction(bill)) {
        expenses = expenses + (double.tryParse(bill.grandTotal ?? '0') ?? 0);
      }
    }
    return res - expenses;
  }

  double _getCashTransactions(List<Bill> bills) {
    double res = 0;
    double expenses = 0;
    for (var bill in bills) {
      if (_transactionCompleted(bill) &&
          _notPartiallyPaid(bill) &&
          _cashTransaction(bill) &&
          bill.paidAmount != null &&
          !_returnTransaction(bill) &&
          !_expenseTransaction(bill) &&
          (_notCashReduced(bill) || _advanceTransaction(bill))) {
        final amount = (double.tryParse(bill.paidAmount!) ?? 0);

        res = res + amount;
      } else if (_transactionCompleted(bill) &&
          _notPartiallyPaid(bill) &&
          _cashTransaction(bill) &&
          bill.paidAmount != null &&
          _returnTransaction(bill)) {
        final amount = (double.tryParse(bill.paidAmount!) ?? 0);

        res = res - amount;
      } else if (_transactionCompleted(bill) &&
          _notPartiallyPaid(bill) &&
          _cashTransaction(bill) &&
          bill.paidAmount != null &&
          bill.items != null &&
          bill.items!.isNotEmpty &&
          bill.items!.first.itemId == AppStrings.cashReduced) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        res = res - amount;
      } else if (bill.transactionCompleted &&
          (bill.isPartiallyPaid != null && bill.isPartiallyPaid!) &&
          bill.paidAmount != null &&
          (bill.partialPayments != null && bill.partialPayments!.isNotEmpty)) {
        for (var payments in bill.partialPayments!) {
          if (payments.paymentMode == AppStrings.cash) {
            if (payments.amount != null) {
              final amount = double.tryParse(payments.amount!) ?? 0;
              log(amount.toString());
              res = res + amount;
            }
          }
        }
        final balance = double.tryParse(bill.balance ?? '0') ?? 0;

        res = res - balance;
      } else if (_expenseTransaction(bill) &&
          bill.transactionCompleted &&
          bill.paidAmount != null &&
          _cashTransaction(bill)) {
        expenses = expenses + (double.tryParse(bill.paidAmount ?? '0') ?? 0);
      }
    }
    return res - expenses;
  }

  bool _expenseTransaction(Bill bill) {
    return bill.transactionType == AppStrings.expenses;
  }

  bool _bankTransaction(Bill bill) {
    return (bill.paymentMode == AppStrings.bank);
  }

  int _getLowStockItemsCount(List<Item> items) {
    int res = 0;
    for (var item in items) {
      if (item.stock == null && item.minStock == null) {
        res = res + 1;
      } else if (item.stock != null &&
              item.minStock != null &&
              ((item.stock! <= item.minStock!)) ||
          (item.stock == 0)) {
        res = res + 1;
      }
    }
    return res;
  }

  double _getStockValue(List<Item> items) {
    double res = 0;
    for (var item in items) {
      if (item.stock != null && item.mop != null) {
        final qty = item.stock!;
        final price = double.tryParse(item.mop!) ?? 0;

        double gst = 0;
        if (item.gst != null) {
          gst = double.tryParse(item.gst!) ?? 0;
        }
        res = res + (qty * price) + ((price * qty) * (gst / 100));
      }
    }
    return res;
  }

  double _getAllAdvancePayments(List<Bill> bills) {
    double res = 0;

    for (var bill in bills) {
      if (bill.transactionType == AppStrings.advance &&
          bill.transactionCompleted &&
          bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  void _getAllSalesCash(List<Bill> bills) {
    double salesCash = 0;
    double cashAdded = 0;
    double cashReduced = 0;
    double returnCash = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted &&
          bill.paidAmount != null &&
          bill.transactionType == AppStrings.sales) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;
        final balance = double.tryParse(bill.balance ?? '0') ?? 0;

        salesCash = salesCash + amount - balance;
      } else if (bill.transactionCompleted &&
          bill.paidAmount != null &&
          bill.transactionType == AppStrings.cashAdjustment &&
          bill.items != null &&
          bill.items!.isNotEmpty &&
          bill.items!.first.itemId == AppStrings.cashAdded) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        cashAdded = cashAdded + amount;
      } else if (bill.transactionCompleted &&
          bill.paidAmount != null &&
          bill.transactionType == AppStrings.cashAdjustment &&
          bill.items != null &&
          bill.items!.isNotEmpty &&
          bill.items!.first.itemId == AppStrings.cashReduced) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        cashReduced = cashReduced + amount;
      } else if (bill.transactionCompleted &&
          bill.paidAmount != null &&
          bill.transactionType == AppStrings.returns) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        returnCash = returnCash + amount;
      }
    }

    _salesCash = salesCash;
    _cashAdded = cashAdded;
    _cashReduced = cashReduced;
    _returnCash = returnCash;
  }

  double _getCashAdded(List<Bill> bills) {
    double cashAdded = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted &&
          bill.paidAmount != null &&
          bill.transactionType == AppStrings.cashAdjustment &&
          bill.items != null &&
          bill.items!.isNotEmpty &&
          bill.items!.first.itemId == AppStrings.cashAdded) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        cashAdded = cashAdded + amount;
      }
    }
    return cashAdded;
  }

  double _getCashReduced(List<Bill> bills) {
    double cashReduced = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted &&
          bill.paidAmount != null &&
          bill.transactionType == AppStrings.cashAdjustment &&
          bill.items != null &&
          bill.items!.isNotEmpty &&
          bill.items!.first.itemId == AppStrings.cashReduced) {
        final amount = double.tryParse(bill.paidAmount!) ?? 0;

        cashReduced = cashReduced + amount;
      }
    }
    return cashReduced;
  }

  // ignore: unused_element
  void _searchCashTransaction(String val) {
    if (val.isEmpty) {
      _transactionsFilteredList = _transactionsList;
    }
    _transactionsFilteredList = _transactionsList
        .where((transaction) =>
            DateHelper.convertDateToString(transaction.invoiceDate)
                .startsWith(val) ||
            DateHelper.convertDateToString(transaction.invoiceDate)
                .contains(val))
        .toList();
    setState(() {});
  }

  void _dashBoardListener(BuildContext context, DashBoardState state) {
    if (state is PartsListFetchedState) {
      _itemList = state.parts;
      _itemFilteredList = _itemList;
      _lowStockItemCount = _getLowStockItemsCount(_itemList);
      _stockValue = _getStockValue(_itemList);
    }
    if (state is DashBoardLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is FetchEmployeesLoadingState) {
      _isEmployeesLoading = state.isLoading;
    }
    if (state is FetchItemsLoadingState) {
      _isPartsLoading = state.isLoading;
    }
    if (state is FetchTransactionLoadingState) {
      _isTransactionsLoading = state.isLoading;
    }

    if (state is DashBoardErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is TransactionsFetchedState) {
      _transactionsList = state.bills;
      _transactionsFilteredList = _transactionsList;

      _getAllTransactionsValue();
      // _filterTransactions();
    }
    if (state is EmployeesListFetchedState) {
      _employeeList = state.employees;
    }
    if (state is NewEmployeeCreatedState) {
      context.pop();
      _newEmployeeIdController.clear();
      _newEmployeeNameController.clear();
      SnackBarHelper.showSuccess(context, "New Employee Created");
    }
    if (state is SalesReportGenerationLoadingState) {
      _salesReportGenerationLoading = state.isLoading;
    }
    if (state is SalesReportCreatedState) {
      SnackBarHelper.showSuccess(context, "Sales Report saved at ${state.dir}");
      context.pop();
    }
    if (state is RecentTransactionsFetchedState) {
      _recentTransactions = state.bills;
    }
    if (state is EmployeeDeletedState) {
      SnackBarHelper.showSuccess(context, "Employee Deleted");
    }
  }

  void _getAllTransactionsValue() {
    _transactionsCaluculationFilteredList = _transactionsList;
    _getAllSalesCash(_transactionsFilteredList);

    _expenses = _getAllExpenses(_transactionsCaluculationFilteredList);
    _bankTransactionAmount = _getBankTransactions(_transactionsFilteredList);
    _cashTransactionAmount = _getCashTransactions(_transactionsFilteredList);
    _cashAdded = _getCashAdded(_transactionsFilteredList);
    _cashReduced = _getCashReduced(_transactionsFilteredList);
    _profit = _getProfit(_transactionsCaluculationFilteredList);
    _pendingAmount = _getPendingAmount(_transactionsFilteredList);
    _payableAmount = _getPayableAmount(_transactionsFilteredList);
    _paidExpense = _getPaidExpenses(_transactionsFilteredList);
    _advancePayments = _getAllAdvancePayments(_transactionsFilteredList);
    _cashInHand = (_salesCash + _cashAdded + _advancePayments) -
        (_paidExpense + _cashReduced + _returnCash);
  }

  String _getTotalAmount(Bill bill) {
    double total = 0;
    if (bill.hasAdvance != null && bill.hasAdvance!) {
      final advanceAmount = double.tryParse(bill.advanceTotal ?? '0') ?? 0;
      final paidAmount = double.tryParse(bill.paidAmount ?? '0') ?? 0;
      total = advanceAmount + paidAmount;
    } else {
      total = double.tryParse(bill.paidAmount ?? '0') ?? 0;
    }
    return total.toStringAsFixed(2);
  }

  Widget _buildRecentSalesTransaction(BuildContext context) {
    return CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Recent Sales",
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: appWhite),
                ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
            if (_recentTransactions.isEmpty) ...[
              const Text(
                'No Transactions Found',
                style: TextStyle(color: appGreyMedium),
              )
            ],
            ListView.separated(
              itemCount: _recentTransactions.length,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              separatorBuilder: (context, index) => const Divider(
                color: appGrey,
              ),
              itemBuilder: (BuildContext context, int index) {
                final profit =
                    Utils.calculateProfit(_recentTransactions[index]);
                return Container(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            Utils.parseString(
                                "#${_recentTransactions[index].invoiceId}"),
                            style: const TextStyle(
                                fontSize: 13, color: appGreyLight),
                          ),
                          Text(
                            Utils.parseString(
                                "Sales - ${Utils.parseString(_recentTransactions[index].customerName)}"),
                            style:
                                const TextStyle(fontSize: 17, color: appWhite),
                          ),
                          Text(
                            'No of Items ${_recentTransactions[index].items?.length ?? 0}',
                            style: const TextStyle(color: appGreyMedium),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text(
                            'Total ${_getTotalAmount(_recentTransactions[index])}',
                            style: const TextStyle(
                                color: appGreyLight,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                Utils.parseCash(profit),
                                style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(
                                width: 4,
                              ),
                              const Icon(
                                Icons.trending_up,
                                color: Colors.green,
                              )
                            ],
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          IconButton(
                              onPressed: () {
                                context
                                    .pushNamed(AppRoutes.editBill, argument: {
                                  'bill': _recentTransactions[index],
                                });
                              },
                              icon: const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: appGreyMedium,
                              ))
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ));
  }

  Widget _buildEmployeesSection(BuildContext context) {
    return CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Staff List",
                  style:
                      TextStyle(fontWeight: FontWeight.bold, color: appWhite),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: appWhite.withOpacity(0.1),
                  ),
                  child: Text(
                    _employeeList.length.toString(),
                    style: const TextStyle(color: greyLightest),
                  ),
                ),
              ],
            ),
            ListView.builder(
              itemCount: _employeeList.length,
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemBuilder: (BuildContext context, int index) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const CircleAvatar(
                        backgroundColor: greyLightest,
                        child: Icon(
                          Icons.person,
                          color: greyLight,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _employeeList[index].employeeName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                                color: appWhite),
                          ),
                          Text(
                            "#${_employeeList[index].employeeId}",
                            style: const TextStyle(color: appWhite),
                          ),
                        ],
                      ),
                      IconButton(
                          onPressed: () async {
                            final valid = await _showDeleteEmployeeDialog();
                            if (valid != null && valid) {
                              _dashBoardBloc.add(DeleteEmployeeEvent(
                                  employee: _employeeList[index]));
                            }
                          },
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ))
                    ],
                  ),
                );
              },
            ),
            const Spacer(),
            InkWell(
              onTap: () {
                showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: appBgColorLight,
                    scrollable: true,
                    title: const Text(
                      'Enter Staff Details',
                      style: TextStyle(color: appWhite),
                    ),
                    content: Form(
                        child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: textFormField(
                                controller: _newEmployeeIdController,
                                hintText: 'Staff ID',
                                style: const TextStyle(color: appWhite),
                                hintStyle:
                                    const TextStyle(color: appGreyMedium),
                                onChanged: (id) {},
                              ),
                            ),
                            TextButton(
                                onPressed: () {
                                  _newEmployeeIdController.text = uuid
                                      .v1()
                                      .substring(0, 5)
                                      .replaceAll('-', '')
                                      .toUpperCase();
                                },
                                child: const Text('Auto'))
                          ],
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        textFormField(
                          controller: _newEmployeeNameController,
                          hintText: 'Staff Name',
                          style: const TextStyle(color: appWhite),
                          hintStyle: const TextStyle(color: appGreyMedium),
                          onChanged: (name) {},
                        ),
                      ],
                    )),
                    actions: [
                      TextButton(
                          onPressed: () {
                            _newEmployeeIdController.clear();
                            _newEmployeeNameController.clear();
                            context.pop();
                          },
                          child: const Text('Cancel',
                              style: TextStyle(color: greyLight))),
                      TextButton(
                          onPressed: () {
                            _dashBoardBloc.add(CreateNewEmployeeEvent(
                                newEmployee: Employee(
                                    employeeId: _newEmployeeIdController.text,
                                    employeeName:
                                        _newEmployeeNameController.text)));
                          },
                          child: const Text('Add')),
                    ],
                  ),
                );
              },
              child: Row(
                children: [
                  Expanded(
                    child: DottedBorder(
                        borderType: BorderType.RRect,
                        color: primaryColor,
                        dashPattern: const [5, 5],
                        radius: const Radius.circular(8),
                        padding: const EdgeInsets.all(8),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.add,
                              color: primaryColor,
                            ),
                            Text(
                              'Add Staff',
                              style: TextStyle(color: primaryColor),
                            ),
                          ],
                        )),
                  ),
                ],
              ),
            )
          ],
        ));
  }

  bool _isDashboadLoading() => (_isLoading ||
      _isEmployeesLoading ||
      _isPartsLoading ||
      _isTransactionsLoading);

  // ignore: unused_element
  Widget _buildPendingBills() {
    return CardWidget(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pending Bills',
          style: TextStyle(color: greyDark),
        ),
        const SizedBox(
          height: 8,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              width: MediaQuery.of(context).size.width * 0.13,
              decoration: BoxDecoration(
                color: Colors.greenAccent.withOpacity(0.3),
                borderRadius: const BorderRadius.all(
                  Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Receivable'),
                      Text(
                        "$currency${_pendingAmount.toStringAsFixed(2)}",
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Colors.green),
                      ),
                    ],
                  ),
                  const Icon(
                    Icons.south_west,
                    color: Colors.green,
                  )
                ],
              ),
            ),
            const SizedBox(
              width: 8,
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              width: MediaQuery.of(context).size.width * 0.13,
              decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.3),
                borderRadius: const BorderRadius.all(
                  Radius.circular(8),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Payable'),
                      Text(
                        "$currency${_payableAmount.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                  const Icon(
                    Icons.north_east,
                    color: Colors.red,
                  )
                ],
              ),
            ),
            const SizedBox(
              width: 8,
            ),
          ],
        ),
      ],
    ));
  }

  Widget _buildReports() {
    return CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reports',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Sales Report',
                  style: TextStyle(color: appWhite),
                ),
                const SizedBox(
                  width: 32,
                ),
                TextButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStatePropertyAll(
                        Colors.blueAccent.withOpacity(0.1),
                      ),
                    ),
                    onPressed: () {
                      if (_salesReportGenerationLoading) {
                        return;
                      } else {
                        showDialog<bool>(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return BlocConsumer<DashBoardBloc, DashBoardState>(
                              listener: (context, state) {},
                              builder: (context, state) {
                                bool isFromDateHovering = false;
                                bool isToDateHovering = false;
                                DateTime selectedFromDate = DateTime.now();
                                DateTime selectedToDate = DateTime.now()
                                    .add(const Duration(days: 365));
                                bool isLoading = false;
                                return StatefulBuilder(
                                    builder: (context, setState) {
                                  return BlocConsumer<DashBoardBloc,
                                      DashBoardState>(
                                    listener: (context, state) {
                                      if (state
                                          is SalesReportGenerationLoadingState) {
                                        isLoading = state.isLoading;
                                      }
                                    },
                                    builder: (context, state) {
                                      return AlertDialog(
                                        backgroundColor: appBgColorLight,
                                        title: const Text(
                                          'Generate Sales Report',
                                          style: TextStyle(color: appWhite),
                                        ),
                                        content: SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.2,
                                          child: SingleChildScrollView(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                const Text(
                                                  'Select Duration',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
                                                const SizedBox(
                                                  height: 8,
                                                ),
                                                Row(
                                                  children: [
                                                    Container(
                                                      // width: MediaQuery.of(context).size.width * 0.2,
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      decoration: BoxDecoration(
                                                        color: appWhite
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            const BorderRadius
                                                                .all(
                                                          Radius.circular(8),
                                                        ),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              const Text(
                                                                'From',
                                                                style: TextStyle(
                                                                    color:
                                                                        greyDark),
                                                              ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              InkWell(
                                                                onHover:
                                                                    (hover) {
                                                                  isFromDateHovering =
                                                                      hover;
                                                                  setState(
                                                                      () {});
                                                                },
                                                                onTap:
                                                                    () async {
                                                                  DateTime?
                                                                      bufferDate =
                                                                      selectedFromDate;
                                                                  FocusScope.of(
                                                                          context)
                                                                      .requestFocus(
                                                                          FocusNode());

                                                                  selectedFromDate = await showDatePicker(
                                                                          context:
                                                                              context,
                                                                          initialDate:
                                                                              _fromDate,
                                                                          firstDate: DateTime(
                                                                              1900),
                                                                          lastDate: DateTime(
                                                                              2100)) ??
                                                                      DateTime
                                                                          .now();

                                                                  if (selectedFromDate
                                                                      .isAfter(
                                                                          selectedToDate)) {
                                                                    selectedFromDate =
                                                                        bufferDate;
                                                                    // ignore: use_build_context_synchronously
                                                                    SnackBarHelper.showWarning(
                                                                        context,
                                                                        'From Date cannot be after To date');
                                                                  }
                                                                },
                                                                child: Text(
                                                                  "${selectedFromDate.day}/${selectedFromDate.month}/${selectedFromDate.year}",
                                                                  style: TextStyle(
                                                                      color: isFromDateHovering
                                                                          ? greyLightest
                                                                          : appWhite,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            width: 32,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const Text(
                                                                'To',
                                                                style: TextStyle(
                                                                    color:
                                                                        greyDark),
                                                              ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              InkWell(
                                                                onHover:
                                                                    (hover) {
                                                                  isToDateHovering =
                                                                      hover;
                                                                  setState(
                                                                      () {});
                                                                },
                                                                onTap:
                                                                    () async {
                                                                  FocusScope.of(
                                                                          context)
                                                                      .requestFocus(
                                                                          FocusNode());
                                                                  DateTime?
                                                                      bufferDate =
                                                                      selectedToDate;
                                                                  selectedToDate = await showDatePicker(
                                                                          context:
                                                                              context,
                                                                          initialDate:
                                                                              _toDate,
                                                                          firstDate: DateTime(
                                                                              1900),
                                                                          lastDate: DateTime(
                                                                              2100)) ??
                                                                      DateTime
                                                                          .now();

                                                                  if (selectedToDate
                                                                      .isBefore(
                                                                          selectedFromDate)) {
                                                                    selectedToDate =
                                                                        bufferDate;
                                                                    // ignore: use_build_context_synchronously
                                                                    SnackBarHelper.showWarning(
                                                                        context,
                                                                        'To Date cannot be Before From Date date');
                                                                  }
                                                                },
                                                                child: Text(
                                                                  "${selectedToDate.day}/${selectedToDate.month}/${selectedToDate.year}",
                                                                  style: TextStyle(
                                                                      color: isToDateHovering
                                                                          ? appWhite
                                                                          : greyLightest,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                  ],
                                                ),
                                                const SizedBox(
                                                  height: 8,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        actions: <Widget>[
                                          TextButton(
                                            child: const Text(
                                              AppStrings.cancel,
                                              style: TextStyle(color: greyDark),
                                            ),
                                            onPressed: () {
                                              // _clearValues();
                                              Navigator.pop(context, false);
                                            },
                                          ),
                                          TextButton(
                                            child: isLoading
                                                ? const CircularProgressIndicator()
                                                : const Text(
                                                    AppStrings.generate,
                                                    style: TextStyle(
                                                        color: greyLight),
                                                  ),
                                            onPressed: () {
                                              if (isLoading) {
                                                return;
                                              }

                                              final fromDate = DateTime(
                                                  selectedFromDate.year,
                                                  selectedFromDate.month,
                                                  selectedFromDate.day);
                                              final toDate = DateTime(
                                                  selectedToDate.year,
                                                  selectedToDate.month,
                                                  selectedToDate.day);
                                              final reportList =
                                                  _transactionsList
                                                      .where((bill) {
                                                return ((bill.transactionType ==
                                                            AppStrings.sales ||
                                                        bill.transactionType ==
                                                            AppStrings
                                                                .returns) &&
                                                    (bill.invoiceDate.isAfter(
                                                            fromDate) ||
                                                        bill.invoiceDate
                                                            .isAtSameMomentAs(
                                                                fromDate)) &&
                                                    (bill.invoiceDate
                                                            .isBefore(toDate) ||
                                                        bill.invoiceDate
                                                            .isAtSameMomentAs(
                                                                toDate)));
                                              }).toList();

                                              _dashBoardBloc.add(
                                                  GenerateSalesReportEvent(
                                                      bills: reportList,
                                                      date: DateTime.now()));
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                });
                              },
                            );
                          },
                        );
                      }
                    },
                    child: _salesReportGenerationLoading
                        ? const CircularProgressIndicator()
                        : const Text(
                            AppStrings.generate,
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              color: Colors.blueAccent,
                            ),
                          ))
              ],
            ),
          ],
        ));
  }

  Widget _buildTransactionReports() {
    return CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reports',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.bold),
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Transactions Report',
                  style: TextStyle(color: appWhite),
                ),
                const SizedBox(
                  width: 32,
                ),
                TextButton(
                    style: ButtonStyle(
                      backgroundColor: MaterialStatePropertyAll(
                        Colors.blueAccent.withOpacity(0.1),
                      ),
                    ),
                    onPressed: () {
                      if (_salesReportGenerationLoading) {
                        return;
                      } else {
                        showDialog<bool>(
                          context: context,
                          barrierDismissible: false,
                          builder: (BuildContext context) {
                            return BlocConsumer<DashBoardBloc, DashBoardState>(
                              listener: (context, state) {},
                              builder: (context, state) {
                                bool isFromDateHovering = false;
                                bool isToDateHovering = false;
                                DateTime selectedFromDate = DateTime.now();
                                DateTime selectedToDate = DateTime.now()
                                    .add(const Duration(days: 365));
                                bool isLoading = false;
                                return StatefulBuilder(
                                    builder: (context, setState) {
                                  return BlocConsumer<DashBoardBloc,
                                      DashBoardState>(
                                    listener: (context, state) {
                                      if (state
                                          is SalesReportGenerationLoadingState) {
                                        isLoading = state.isLoading;
                                      }
                                    },
                                    builder: (context, state) {
                                      return AlertDialog(
                                        backgroundColor: appBgColorLight,
                                        title: const Text(
                                          'Generate Transactions Report',
                                          style: TextStyle(color: appWhite),
                                        ),
                                        content: SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.2,
                                          child: SingleChildScrollView(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                const Text(
                                                  'Select Duration',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
                                                const SizedBox(
                                                  height: 8,
                                                ),
                                                Row(
                                                  children: [
                                                    Container(
                                                      // width: MediaQuery.of(context).size.width * 0.2,
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      decoration: BoxDecoration(
                                                        color: appWhite
                                                            .withOpacity(0.1),
                                                        borderRadius:
                                                            const BorderRadius
                                                                .all(
                                                          Radius.circular(8),
                                                        ),
                                                      ),
                                                      child: Row(
                                                        children: [
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              const Text(
                                                                'From',
                                                                style: TextStyle(
                                                                    color:
                                                                        greyDark),
                                                              ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              InkWell(
                                                                onHover:
                                                                    (hover) {
                                                                  isFromDateHovering =
                                                                      hover;
                                                                  setState(
                                                                      () {});
                                                                },
                                                                onTap:
                                                                    () async {
                                                                  DateTime?
                                                                      bufferDate =
                                                                      selectedFromDate;
                                                                  FocusScope.of(
                                                                          context)
                                                                      .requestFocus(
                                                                          FocusNode());

                                                                  selectedFromDate = await showDatePicker(
                                                                          context:
                                                                              context,
                                                                          initialDate:
                                                                              _fromDate,
                                                                          firstDate: DateTime(
                                                                              1900),
                                                                          lastDate: DateTime(
                                                                              2100)) ??
                                                                      DateTime
                                                                          .now();

                                                                  if (selectedFromDate
                                                                      .isAfter(
                                                                          selectedToDate)) {
                                                                    selectedFromDate =
                                                                        bufferDate;
                                                                    // ignore: use_build_context_synchronously
                                                                    SnackBarHelper.showWarning(
                                                                        context,
                                                                        'From Date cannot be after To date');
                                                                  }
                                                                },
                                                                child: Text(
                                                                  "${selectedFromDate.day}/${selectedFromDate.month}/${selectedFromDate.year}",
                                                                  style: TextStyle(
                                                                      color: isFromDateHovering
                                                                          ? greyLightest
                                                                          : appWhite,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            width: 32,
                                                          ),
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              const Text(
                                                                'To',
                                                                style: TextStyle(
                                                                    color:
                                                                        greyDark),
                                                              ),
                                                              const SizedBox(
                                                                width: 8,
                                                              ),
                                                              InkWell(
                                                                onHover:
                                                                    (hover) {
                                                                  isToDateHovering =
                                                                      hover;
                                                                  setState(
                                                                      () {});
                                                                },
                                                                onTap:
                                                                    () async {
                                                                  FocusScope.of(
                                                                          context)
                                                                      .requestFocus(
                                                                          FocusNode());
                                                                  DateTime?
                                                                      bufferDate =
                                                                      selectedToDate;
                                                                  selectedToDate = await showDatePicker(
                                                                          context:
                                                                              context,
                                                                          initialDate:
                                                                              _toDate,
                                                                          firstDate: DateTime(
                                                                              1900),
                                                                          lastDate: DateTime(
                                                                              2100)) ??
                                                                      DateTime
                                                                          .now();

                                                                  if (selectedToDate
                                                                      .isBefore(
                                                                          selectedFromDate)) {
                                                                    selectedToDate =
                                                                        bufferDate;
                                                                    // ignore: use_build_context_synchronously
                                                                    SnackBarHelper.showWarning(
                                                                        context,
                                                                        'To Date cannot be Before From Date date');
                                                                  }
                                                                },
                                                                child: Text(
                                                                  "${selectedToDate.day}/${selectedToDate.month}/${selectedToDate.year}",
                                                                  style: TextStyle(
                                                                      color: isToDateHovering
                                                                          ? appWhite
                                                                          : greyLightest,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .bold),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                  ],
                                                ),
                                                const SizedBox(
                                                  height: 8,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        actions: <Widget>[
                                          TextButton(
                                            child: const Text(
                                              AppStrings.cancel,
                                              style: TextStyle(color: greyDark),
                                            ),
                                            onPressed: () {
                                              // _clearValues();
                                              Navigator.pop(context, false);
                                            },
                                          ),
                                          TextButton(
                                            child: isLoading
                                                ? const CircularProgressIndicator()
                                                : const Text(
                                                    AppStrings.generate,
                                                    style: TextStyle(
                                                        color: greyLight),
                                                  ),
                                            onPressed: () {
                                              if (isLoading) {
                                                return;
                                              }

                                              final fromDate = DateTime(
                                                  selectedFromDate.year,
                                                  selectedFromDate.month,
                                                  selectedFromDate.day);
                                              final toDate = DateTime(
                                                  selectedToDate.year,
                                                  selectedToDate.month,
                                                  selectedToDate.day);
                                              final reportList =
                                                  _transactionsList
                                                      .where((bill) {
                                                return ((bill.invoiceDate
                                                            .isAfter(
                                                                fromDate) ||
                                                        bill.invoiceDate
                                                            .isAtSameMomentAs(
                                                                fromDate)) &&
                                                    (bill.invoiceDate
                                                            .isBefore(toDate) ||
                                                        bill.invoiceDate
                                                            .isAtSameMomentAs(
                                                                toDate)));
                                              }).toList();

                                              _dashBoardBloc.add(
                                                  GenerateTransactionsReportEvent(
                                                      bills: reportList,
                                                      date: DateTime.now()));
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                });
                              },
                            );
                          },
                        );
                      }
                    },
                    child: _salesReportGenerationLoading
                        ? const CircularProgressIndicator()
                        : const Text(
                            AppStrings.generate,
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              color: Colors.blueAccent,
                            ),
                          ))
              ],
            ),
          ],
        ));
  }

  Widget _buildInventory() {
    return CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Inventory',
              style: TextStyle(color: greyDark),
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: appWhite.withOpacity(0.15),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stock Value',
                          style: TextStyle(color: appWhite),
                        ),
                        Text(
                          "$currency${_stockValue.toStringAsFixed(2)}",
                          style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: primaryColor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: appWhite.withOpacity(0.15),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No of items',
                        style: TextStyle(color: appWhite),
                      ),
                      Text(
                        _itemList.length.toString(),
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: appWhite),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: appWhite.withOpacity(0.15),
                    borderRadius: const BorderRadius.all(
                      Radius.circular(8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Items in Low Stock',
                        style: TextStyle(color: appWhite),
                      ),
                      Text(
                        _lowStockItemCount.toString(),
                        style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  Widget _buildProfit() {
    return Expanded(
      child: CardWidget(
          color: appWhite.withOpacity(0.1),
          child: SizedBox(
            // width: MediaQuery.of(context).size.width * 0.2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profit',
                      style: TextStyle(
                        fontSize: 13,
                        color: greyDark,
                      ),
                    ),
                    Text(
                      '$currency ${_profit.toStringAsFixed(2)}',
                      style: TextStyle(
                          color: _profit.isNegative
                              ? Colors.red.shade400
                              : Colors.green,
                          fontSize: 27,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Icon(
                  _profit.isNegative ? Icons.trending_down : Icons.trending_up,
                  size: 28,
                  color:
                      _profit.isNegative ? Colors.red.shade400 : Colors.green,
                )
              ],
            ),
          )),
    );
  }

  Widget _buildCashInHand() {
    return CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cash & Bank',
                        style: TextStyle(
                          fontSize: 13,
                          color: greyDark,
                        ),
                      ),
                      Text(
                        "$currency ${_cashInHand.toStringAsFixed(2)}",
                        style: const TextStyle(
                            fontSize: 27,
                            color: primaryColor,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () async {
                      final valid = await _showAdminPasswordDialog();

                      if (valid != null && valid) {
                        _showCashAdjustmentDialog();
                      }
                    },
                    child: const Text(
                      'Adjust',
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(
              height: 8,
            ),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: appWhite.withOpacity(0.15),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'In counter',
                          style: TextStyle(color: appWhite),
                        ),
                        Text(
                          "$currency${_cashTransactionAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  width: 8,
                ),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: appWhite.withOpacity(0.15),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(8),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'In bank',
                          style: TextStyle(color: appWhite),
                        ),
                        Text(
                          "$currency${_bankTransactionAmount.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ));
  }

  Future<dynamic> _showCashAdjustmentDialog() {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        String selectedPaymentMode = AppStrings.cash;

        DateTime date = DateTime.now();
        TextEditingController amountController = TextEditingController();
        TextEditingController dateText =
            TextEditingController(text: DateHelper.convertDateToString(date));
        // ignore: unused_local_variable
        List<String> expenseList = [
          'Electricty',
          'Petrol',
          'Water',
          'Wifi',
          'Salary'
        ];
        bool isAddCash = true;
        bool isLoading = false;
        FocusNode dateFocusNode = FocusNode();
        FocusNode amountFocusNode = FocusNode();
        FocusNode paymentTypeFocusNode = FocusNode();

        return AlertDialog(
          backgroundColor: appBgColorLight,
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return BlocListener<DashBoardBloc, DashBoardState>(
                listener: (context, state) {
                  if (state is CashAdjustmentLoadingState) {
                    isLoading = state.isLoading;
                  }
                  if (state is CashAdjustmentCreatedState) {
                    context.pop();
                    SnackBarHelper.showSuccess(context, 'Cash Adjusted');
                    _dashBoardBloc.add(FetchTransactionsListEvent());
                  }
                },
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.3,
                  padding: const EdgeInsets.all(8),
                  child: Form(
                    key: _addExpenseFormKey,
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Adjust Cash',
                            style: TextStyle(
                              color: appWhite,
                              fontSize: 21,
                            ),
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    if (isAddCash) {
                                      return;
                                    } else {
                                      isAddCash = !isAddCash;
                                    }
                                    setState(() {});
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 16),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: isAddCash
                                            ? Colors.green.shade500
                                            : appBgColorLight,
                                        border: !isAddCash
                                            ? Border.all(
                                                color: Colors.green.shade500)
                                            : null),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Add Cash',
                                          style: TextStyle(
                                              color: isAddCash
                                                  ? appWhite
                                                  : Colors.green.shade500),
                                        ),
                                        const SizedBox(
                                          width: 8,
                                        ),
                                        if (isAddCash)
                                          CircleAvatar(
                                            backgroundColor:
                                                Colors.green.shade50,
                                            radius: 12,
                                            child: const Icon(
                                              Icons.done_rounded,
                                              color: Colors.green,
                                              size: 16,
                                            ),
                                          )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 16,
                              ),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    isAddCash = !isAddCash;
                                    setState(() {});
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 16),
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        color: !isAddCash
                                            ? Colors.red.shade700
                                            : appBgColorLight,
                                        border: isAddCash
                                            ? Border.all(
                                                color: Colors.red.shade700)
                                            : null),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Reduce Cash',
                                          style: TextStyle(
                                              color: !isAddCash
                                                  ? appWhite
                                                  : Colors.red.shade700),
                                        ),
                                        const SizedBox(
                                          width: 8,
                                        ),
                                        if (!isAddCash)
                                          CircleAvatar(
                                            backgroundColor:
                                                Colors.green.shade50,
                                            radius: 12,
                                            child: const Icon(
                                              Icons.done_rounded,
                                              color: Colors.red,
                                              size: 16,
                                            ),
                                          )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          textFormField(
                              focusNode: amountFocusNode,
                              controller: amountController,
                              style: const TextStyle(color: appWhite),
                              hintStyle: const TextStyle(color: appGreyMedium),
                              maxLines: 1,
                              minLines: 1,
                              hintText:
                                  "Enter Amount to ${isAddCash ? "add" : "reduce"}",
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'^\d+\.?\d{0,2}')),
                              ],
                              onChanged: (val) {},
                              onEditingComplete: () {
                                amountFocusNode.nextFocus();
                              },
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return 'Mandatory';
                                }
                                return null;
                              }),
                          const SizedBox(
                            height: 16,
                          ),
                          TextFormField(
                            focusNode: dateFocusNode,
                            controller: dateText,
                            onTap: () async {
                              FocusScope.of(context).requestFocus(FocusNode());

                              date = await showDatePicker(
                                      context: context,
                                      initialDate: DateTime.now(),
                                      firstDate: DateTime(1900),
                                      lastDate: DateTime(2100)) ??
                                  DateTime.now();

                              dateText.text =
                                  DateHelper.convertDateToString(date);
                            },
                            onEditingComplete: () {
                              dateFocusNode.nextFocus();
                            },
                            cursorColor: appRed,
                            style: const TextStyle(color: appWhite),
                            decoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 8),
                                hintStyle: TextStyle(color: appGreyMedium),
                                border: OutlineInputBorder(),
                                focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: appWhite)),
                                enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(color: appGrey)),
                                hintText: 'Date'),
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          AppDropdownInput<String?>(
                            focusNode: paymentTypeFocusNode,
                            hintText: "Payment mode",
                            fillColor: appWhite.withOpacity(0.1),
                            style: const TextStyle(color: appWhite),
                            dropdownColor: appGrey,
                            options: AppLists.paymentMode,
                            value: selectedPaymentMode,
                            onChanged: (String? value) {
                              setState(() {
                                selectedPaymentMode = value!;
                              });
                              paymentTypeFocusNode.nextFocus();
                            },
                            getLabel: (String? value) => value ?? "",
                          ),
                          const SizedBox(
                            height: 16,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  context.pop();
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    AppStrings.cancel,
                                    style: TextStyle(color: greyLight),
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 8,
                              ),
                              TextButton(
                                style: ButtonStyle(
                                  backgroundColor:
                                      MaterialStateProperty.all<Color>(
                                          primaryColor),
                                  shape: MaterialStateProperty.all<
                                      RoundedRectangleBorder>(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5.0),
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  if (_addExpenseFormKey.currentState!
                                      .validate()) {
                                    final bill = Bill(
                                        invoiceDate: date,
                                        invoiceId: Utils.generateBillNumber(),
                                        billGeneratedBy: AppStrings.admin,
                                        transactionCompleted: true,
                                        paymentMode: selectedPaymentMode,
                                        transactionType:
                                            AppStrings.cashAdjustment,
                                        paidAmount: amountController.text,
                                        grandTotal: amountController.text,
                                        items: [
                                          Item(
                                            itemId: isAddCash
                                                ? AppStrings.cashAdded
                                                : AppStrings.cashReduced,
                                            itemName: isAddCash
                                                ? AppStrings.cashAdded
                                                : AppStrings.cashReduced,
                                          )
                                        ]);

                                    // log(bill.toJson().toString());

                                    _dashBoardBloc
                                        .add(AdjustCashEvent(bill: bill));
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: isLoading
                                      ? const CircularProgressIndicator()
                                      : const Text(
                                          'Adjust',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ]),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildExpensesWidget(BuildContext context) {
    return Expanded(
      child: CardWidget(
          color: appWhite.withOpacity(0.1),
          child: SizedBox(
            // width: MediaQuery.of(context).size.width * 0.2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Expenses',
                      style: TextStyle(
                        fontSize: 13,
                        color: greyDark,
                      ),
                    ),
                    Text(
                      '$currency ${_expenses.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: Colors.purple,
                          fontSize: 27,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                TextButton(
                    style: ButtonStyle(
                        backgroundColor: MaterialStatePropertyAll(
                            Colors.purple.withOpacity(0.2))),
                    onPressed: () {
                      _dashBoardBloc.add(GetExpenseNamesEvent());
                      showDialog(
                        barrierDismissible: false,
                        context: context,
                        builder: (context) {
                          String selectedPaymentMode = AppStrings.cash;
                          String? selectedExpense;

                          DateTime date = DateTime.now();
                          TextEditingController amountController =
                              TextEditingController();
                          TextEditingController dateText =
                              TextEditingController(
                                  text: DateHelper.convertDateToString(date));
                          // List<String> expenseList = [
                          //   'Electricty',
                          //   'Petrol',
                          //   'Water',
                          //   'Wifi',
                          //   'Salary'
                          // ];
                          bool isLoading = false;
                          FocusNode dateFocusNode = FocusNode();
                          FocusNode amountFocusNode = FocusNode();
                          FocusNode paymentTypeFocusNode = FocusNode();
                          List<String> expenseNames = [];
                          return AlertDialog(
                            backgroundColor: appBgColorLight,
                            content: StatefulBuilder(
                              builder:
                                  (BuildContext context, StateSetter setState) {
                                return BlocListener<DashBoardBloc,
                                    DashBoardState>(
                                  listener: (context, state) {
                                    if (state is ExpenseCreationLoadingState) {
                                      isLoading = state.isLoading;
                                    }
                                    if (state is ExpensesNamesLoadingState) {
                                      isLoading = state.isLoading;
                                    }
                                    if (state is ExpenseCreatedState) {
                                      context.pop();
                                      SnackBarHelper.showSuccess(
                                          context, 'Expense Added');
                                      _dashBoardBloc
                                          .add(FetchTransactionsListEvent());
                                    }
                                    if (state is ExpensesNamesLoadedState) {
                                      expenseNames = state.expensesNames;
                                      print(expenseNames.length);
                                    }
                                  },
                                  child: Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.2,
                                    padding: const EdgeInsets.all(8),
                                    child: Form(
                                      key: _addExpenseFormKey,
                                      child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Add Expense',
                                              style: TextStyle(
                                                color: appWhite,
                                                fontSize: 21,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 16,
                                            ),
                                            LayoutBuilder(builder:
                                                (context, constraints) {
                                              return RawAutocomplete<String>(
                                                fieldViewBuilder: (context,
                                                    textEditingController,
                                                    focusNode,
                                                    onFieldSubmitted) {
                                                  return TextFormField(
                                                      controller:
                                                          textEditingController,
                                                      focusNode: focusNode,
                                                      onEditingComplete: () {
                                                        onFieldSubmitted();
                                                        selectedExpense =
                                                            textEditingController
                                                                .text;
                                                        focusNode.nextFocus();
                                                      },
                                                      onChanged: (val) {
                                                        selectedExpense = val;
                                                      },
                                                      textInputAction:
                                                          TextInputAction.next,
                                                      cursorColor: appRed,
                                                      style: const TextStyle(
                                                          color: appWhite),
                                                      decoration: const InputDecoration(
                                                          contentPadding:
                                                              EdgeInsets.symmetric(
                                                                  vertical: 0,
                                                                  horizontal:
                                                                      8),
                                                          hintStyle: TextStyle(
                                                              color:
                                                                  appGreyMedium),
                                                          border:
                                                              OutlineInputBorder(),
                                                          focusedBorder:
                                                              OutlineInputBorder(
                                                                  borderSide:
                                                                      BorderSide(
                                                                          color:
                                                                              appWhite)),
                                                          enabledBorder:
                                                              OutlineInputBorder(
                                                                  borderSide:
                                                                      BorderSide(
                                                                          color:
                                                                              appGrey)),
                                                          hintText:
                                                              'Enter Expense Name'),
                                                      validator: (val) {
                                                        if (val == null ||
                                                            val.isEmpty) {
                                                          return 'Mandatory';
                                                        }
                                                        return null;
                                                      });
                                                },
                                                optionsBuilder: (TextEditingValue
                                                    expenseEditingTextValue) {
                                                  if (expenseEditingTextValue
                                                          .text ==
                                                      '') {
                                                    return const Iterable<
                                                        String>.empty();
                                                  }

                                                  return expenseNames
                                                      .where((option) {
                                                    return option
                                                        .toLowerCase()
                                                        .contains(
                                                            expenseEditingTextValue
                                                                .text
                                                                .toLowerCase());
                                                  });
                                                },
                                                optionsViewBuilder: (context,
                                                    onSelected, options) {
                                                  return Align(
                                                    alignment:
                                                        Alignment.topLeft,
                                                    child: Material(
                                                      elevation: 20,
                                                      child: SizedBox(
                                                        height: 52.0 *
                                                            options.length,
                                                        width: constraints
                                                            .biggest.width,
                                                        child: ListView.builder(
                                                          padding:
                                                              EdgeInsets.zero,
                                                          shrinkWrap: true,
                                                          itemCount:
                                                              options.length,
                                                          itemBuilder:
                                                              (context, index) {
                                                            final item = options
                                                                .elementAt(
                                                                    index);
                                                            return InkWell(
                                                              onTap: () {
                                                                onSelected(
                                                                    item);
                                                              },
                                                              child: Builder(builder:
                                                                  (BuildContext
                                                                      context) {
                                                                final bool
                                                                    highlight =
                                                                    AutocompleteHighlightedOption.of(
                                                                            context) ==
                                                                        index;
                                                                if (highlight) {
                                                                  SchedulerBinding
                                                                      .instance
                                                                      .addPostFrameCallback(
                                                                          (Duration
                                                                              timeStamp) {
                                                                    Scrollable.ensureVisible(
                                                                        context,
                                                                        alignment:
                                                                            0.5);
                                                                  });
                                                                }
                                                                return Container(
                                                                  color: highlight
                                                                      ? Theme.of(
                                                                              context)
                                                                          .focusColor
                                                                      : null,
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          16.0),
                                                                  child: Text(
                                                                      item),
                                                                );
                                                              }),
                                                            );
                                                          },
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                onSelected: (String value) {
                                                  selectedExpense = value;
                                                },
                                              );
                                            }),
                                            const SizedBox(
                                              height: 16,
                                            ),
                                            textFormField(
                                                focusNode: amountFocusNode,
                                                controller: amountController,
                                                maxLines: 1,
                                                minLines: 1,
                                                hintText: "Total Amount",
                                                style: const TextStyle(
                                                    color: appWhite),
                                                hintStyle: const TextStyle(
                                                    color: appGreyMedium),
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .allow(RegExp(
                                                          r'^\d+\.?\d{0,2}')),
                                                ],
                                                onChanged: (val) {},
                                                onEditingComplete: () {
                                                  amountFocusNode.nextFocus();
                                                },
                                                validator: (val) {
                                                  if (val == null ||
                                                      val.isEmpty) {
                                                    return 'Mandatory';
                                                  }
                                                  return null;
                                                }),
                                            const SizedBox(
                                              height: 16,
                                            ),
                                            TextFormField(
                                              focusNode: dateFocusNode,
                                              controller: dateText,
                                              onTap: () async {
                                                FocusScope.of(context)
                                                    .requestFocus(FocusNode());

                                                date = await showDatePicker(
                                                        context: context,
                                                        initialDate:
                                                            DateTime.now(),
                                                        firstDate:
                                                            DateTime(1900),
                                                        lastDate:
                                                            DateTime(2100)) ??
                                                    DateTime.now();

                                                dateText.text = DateHelper
                                                    .convertDateToString(date);
                                              },
                                              onEditingComplete: () {
                                                dateFocusNode.nextFocus();
                                              },
                                              textInputAction:
                                                  TextInputAction.next,
                                              cursorColor: appRed,
                                              style: const TextStyle(
                                                  color: appWhite),
                                              decoration: const InputDecoration(
                                                  contentPadding:
                                                      EdgeInsets.symmetric(
                                                          vertical: 0,
                                                          horizontal: 8),
                                                  hintStyle: TextStyle(
                                                      color: appGreyMedium),
                                                  border: OutlineInputBorder(),
                                                  focusedBorder:
                                                      OutlineInputBorder(
                                                          borderSide: BorderSide(
                                                              color: appWhite)),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                          borderSide:
                                                              BorderSide(
                                                                  color:
                                                                      appGrey)),
                                                  hintText: 'Date'),
                                            ),
                                            const SizedBox(
                                              height: 16,
                                            ),

                                            AppDropdownInput<String?>(
                                              focusNode: paymentTypeFocusNode,
                                              hintText: "Payment mode",
                                              fillColor:
                                                  appWhite.withOpacity(0.1),
                                              style: const TextStyle(
                                                  color: appWhite),
                                              options: AppLists.paymentMode,
                                              dropdownColor: appGrey,
                                              value: selectedPaymentMode,
                                              onChanged: (String? value) {
                                                setState(() {
                                                  selectedPaymentMode = value!;
                                                });
                                                paymentTypeFocusNode
                                                    .nextFocus();
                                              },
                                              getLabel: (String? value) =>
                                                  value ?? "",
                                            ),
                                            const SizedBox(
                                              height: 16,
                                            ),
                                            // CheckboxListTile(
                                            //     title: const Text('Paid'),
                                            //     value: isPaid,
                                            //     activeColor: Colors.purple,
                                            //     onChanged: (val) {
                                            //       isPaid = val!;
                                            //       setState(
                                            //         () {},
                                            //       );
                                            //     }),
                                            const SizedBox(
                                              height: 16,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                TextButton(
                                                  onPressed: () {
                                                    context.pop();
                                                  },
                                                  child: const Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 16),
                                                    child: Text(
                                                      AppStrings.cancel,
                                                      style: TextStyle(
                                                          color: greyLight),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 8,
                                                ),
                                                TextButton(
                                                  style: ButtonStyle(
                                                    backgroundColor:
                                                        MaterialStateProperty
                                                            .all<Color>(
                                                                Colors.purple),
                                                    shape: MaterialStateProperty
                                                        .all<
                                                            RoundedRectangleBorder>(
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5.0),
                                                      ),
                                                    ),
                                                  ),
                                                  onPressed: () {
                                                    if (_addExpenseFormKey
                                                            .currentState!
                                                            .validate() &&
                                                        selectedExpense !=
                                                            null) {
                                                      final bill = Bill(
                                                          invoiceDate: date,
                                                          invoiceId: Utils
                                                              .generateBillNumber(),
                                                          billGeneratedBy:
                                                              AppStrings.admin,
                                                          transactionCompleted:
                                                              true,
                                                          paymentMode:
                                                              selectedPaymentMode,
                                                          transactionType:
                                                              AppStrings
                                                                  .expenses,
                                                          grandTotal:
                                                              amountController
                                                                  .text,
                                                          paidAmount:
                                                              amountController
                                                                  .text,
                                                          items: [
                                                            Item(
                                                              itemId:
                                                                  selectedExpense!,
                                                              itemName:
                                                                  selectedExpense!,
                                                            )
                                                          ]);

                                                      _dashBoardBloc.add(
                                                          CreateExpenseEvent(
                                                              bill: bill));
                                                    }
                                                  },
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 16),
                                                    child: isLoading
                                                        ? const CircularProgressIndicator()
                                                        : const Text(
                                                            AppStrings.save,
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white),
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ]),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                    child: Text(
                      'Add Expense',
                      style: TextStyle(
                        color: Colors.purple.shade300,
                      ),
                    ))
              ],
            ),
          )),
    );
  }

  Future<bool?> _showDeleteEmployeeDialog() {
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;
    bool isPasswordVisible = false;
    return showDialog<bool?>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (BuildContext context, setState) {
          return BlocConsumer<DashBoardBloc, DashBoardState>(
            listener: (context, state) {
              if (state is AdminPasswordLoadingState) {
                if (state.isLoading) {
                  loading = state.isLoading;
                }
              }
              if (state is AdminPasswordState) {
                if (state.isValid) {
                  loading = false;
                  Navigator.pop(context, true);
                } else {
                  invalidState = true;
                  loading = false;
                }
              }
              if (state is DashBoardErrorState) {
                loading = false;
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'Delete Employee Record?',
                  style: TextStyle(color: appWhite),
                ),
                content: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: appWhite.withOpacity(0.1),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: loading
                        ? [
                            const AppLoader(),
                          ]
                        : [
                            const Text(
                              'Enter Password To Proceed',
                              style: TextStyle(color: appGreyMedium),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            textFormField(
                                autofocus: true,
                                controller: adminPasswordController,
                                hintText: AppStrings.adminPassword,
                                style: const TextStyle(color: appWhite),
                                hintStyle:
                                    const TextStyle(color: appGreyMedium),
                                obscureText: !isPasswordVisible,
                                suffixIcon: InkWell(
                                  onTap: () {
                                    isPasswordVisible = !isPasswordVisible;
                                    setState(() {});
                                  },
                                  child: Icon(
                                    isPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: appWhite,
                                  ),
                                ),
                                onChanged: (password) {},
                                onEditingComplete: () {
                                  if (adminPasswordController.text.isNotEmpty) {
                                    _dashBoardBloc.add(GetAdminPasswordEvent(
                                      adminPassword:
                                          adminPasswordController.text.trim(),
                                    ));
                                  }
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return ErrorMessages.requiredField;
                                  }

                                  return null;
                                }),
                            if (invalidState) ...[
                              const Text(
                                ErrorMessages.wrongPassword,
                                style: TextStyle(color: Colors.red),
                              ),
                            ]
                          ],
                  ),
                ),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      child: const Text(
                        AppStrings.cancel,
                        style: TextStyle(color: greyLight),
                      )),
                  TextButton(
                      onPressed: () {
                        if (adminPasswordController.text.isNotEmpty) {
                          _dashBoardBloc.add(GetAdminPasswordEvent(
                            adminPassword: adminPasswordController.text.trim(),
                          ));
                        }
                      },
                      child: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      )),
                ],
              );
            },
          );
        });
      },
    );
  }

  Future<bool?> _showAdminPasswordDialog() {
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;
    bool isPasswordVisible = false;
    return showDialog<bool?>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (BuildContext context, setState) {
          return BlocConsumer<DashBoardBloc, DashBoardState>(
            listener: (context, state) {
              if (state is AdminPasswordLoadingState) {
                if (state.isLoading) {
                  loading = state.isLoading;
                }
              }
              if (state is AdminPasswordState) {
                if (state.isValid) {
                  loading = false;
                  Navigator.pop(context, true);
                } else {
                  invalidState = true;
                  loading = false;
                }
              }
              if (state is DashBoardErrorState) {
                loading = false;
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'Allow Access?',
                  style: TextStyle(color: appWhite),
                ),
                content: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: appWhite.withOpacity(0.1),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: loading
                        ? [
                            const AppLoader(),
                          ]
                        : [
                            const Text(
                              'Enter Password To Proceed',
                              style: TextStyle(color: appGreyMedium),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            textFormField(
                                autofocus: true,
                                controller: adminPasswordController,
                                hintText: AppStrings.adminPassword,
                                style: const TextStyle(color: appWhite),
                                hintStyle:
                                    const TextStyle(color: appGreyMedium),
                                obscureText: !isPasswordVisible,
                                suffixIcon: InkWell(
                                  onTap: () {
                                    isPasswordVisible = !isPasswordVisible;
                                    setState(() {});
                                  },
                                  child: Icon(
                                    isPasswordVisible
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                    color: appWhite,
                                  ),
                                ),
                                onChanged: (password) {},
                                onEditingComplete: () {
                                  if (adminPasswordController.text.isNotEmpty) {
                                    _dashBoardBloc.add(GetAdminPasswordEvent(
                                      adminPassword:
                                          adminPasswordController.text.trim(),
                                    ));
                                  }
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return ErrorMessages.requiredField;
                                  }

                                  return null;
                                }),
                            if (invalidState) ...[
                              const Text(
                                ErrorMessages.wrongPassword,
                                style: TextStyle(color: Colors.red),
                              ),
                            ]
                          ],
                  ),
                ),
                actions: [
                  TextButton(
                      onPressed: () {
                        Navigator.pop(context, false);
                      },
                      child: const Text(
                        AppStrings.cancel,
                        style: TextStyle(color: greyLight),
                      )),
                  TextButton(
                      onPressed: () {
                        if (adminPasswordController.text.isNotEmpty) {
                          _dashBoardBloc.add(GetAdminPasswordEvent(
                            adminPassword: adminPasswordController.text.trim(),
                          ));
                        }
                      },
                      child: const Text(
                        'Allow Access',
                        style: TextStyle(color: Colors.amber),
                      )),
                ],
              );
            },
          );
        });
      },
    );
  }

  void _filterTransactions() {
    _transactionsCaluculationFilteredList = _transactionsList;
    switch (_sortTransBy) {
      case SortTransBy.today:
        _transactionsCaluculationFilteredList =
            _transactionsCaluculationFilteredList.where((bill) {
          final today = DateTime.now();
          return bill.invoiceDate.day == today.day &&
              bill.invoiceDate.month == today.month &&
              bill.invoiceDate.year == today.year;
        }).toList();
      case SortTransBy.currentYear:
        final currentDate = DateTime.now();
        _transactionsCaluculationFilteredList =
            _transactionsCaluculationFilteredList.where((bill) {
          return (bill.invoiceDate.year == currentDate.year);
        }).toList();
      case SortTransBy.currentMonth:
        final currentDate = DateTime.now();
        _transactionsCaluculationFilteredList =
            _transactionsCaluculationFilteredList.where((bill) {
          return (bill.invoiceDate.month == currentDate.month &&
              bill.invoiceDate.year == currentDate.year);
        }).toList();
      case SortTransBy.custom:
        final fromDate =
            DateTime(_fromDate.year, _fromDate.month, _fromDate.day);
        final toDate = DateTime(_toDate.year, _toDate.month, _toDate.day);
        _transactionsCaluculationFilteredList =
            _transactionsCaluculationFilteredList.where((bill) {
          return ((bill.invoiceDate.isAfter(fromDate) ||
                  bill.invoiceDate.isAtSameMomentAs(fromDate)) &&
              (bill.invoiceDate.isBefore(toDate) ||
                  bill.invoiceDate.isAtSameMomentAs(toDate)));
        }).toList();
      case SortTransBy.lifeTime:
        _transactionsCaluculationFilteredList = _transactionsFilteredList;
      default:
        _transactionsCaluculationFilteredList = _transactionsFilteredList;
    }

    _getAllTransactionsValue();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: appBgColor,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: appWhite,
          ),
        ),
      ),
      backgroundColor: appBgColor,
      body: BlocConsumer<DashBoardBloc, DashBoardState>(
        listener: _dashBoardListener,
        builder: (context, state) {
          return SafeArea(
              child: AnimatedSwitcher(
            duration: animatedSwitcherDuration,
            child: _isDashboadLoading()
                ? const AppLoader()
                : Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 4,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16.0),
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 8.0),
                                  decoration: BoxDecoration(
                                    color: appWhite.withOpacity(0.1),
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(15),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'Sort by',
                                        style: TextStyle(color: appGreyMedium),
                                      ),

                                      const SizedBox(
                                        width: 8,
                                      ),
                                      SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.1,
                                        child: AppDropdownInput<String>(
                                          fillColor: appWhite.withOpacity(0.1),
                                          iconEnabledColor: appWhite,
                                          labelStyle:
                                              const TextStyle(color: appWhite),
                                          dropdownColor: appGreyMedium,
                                          style:
                                              const TextStyle(color: appWhite),
                                          getLabel: (value) => value,
                                          options: AppLists.sortableTimesZones,
                                          value: _sortByTimeZone,
                                          onChanged: (val) {
                                            _sortByTimeZone = val!;
                                            _isDateRangeSelected = false;
                                            switch (_sortByTimeZone) {
                                              case 'Today':
                                                _dashBoardBloc.add(
                                                    FetchTransactionsListByTodayEvent());
                                                // _sortTransBy=SortTransBy.today;
                                                // _isTodaySelected = true;
                                                // _isCurrentYearSelected = false;
                                                // _isCurrentMonthSelected = false;
                                                // _isLifeTimeSelected = false;

                                                // setState(() {});
                                                break;
                                              case 'Current Month':
                                                final currentDate =
                                                    DateTime.now();
                                                final monthStartDate = DateHelper
                                                    .getMonthStartDateFromDateTime(
                                                        currentDate);
                                                final monthEndDate = DateHelper
                                                    .getMonthEndDateFromDateTime(
                                                        currentDate);

                                                _dashBoardBloc.add(
                                                    FetchTransactionListByDateRangeEvent(
                                                  fromDate: monthStartDate,
                                                  toDate: monthEndDate,
                                                ));
                                                // _isCurrentMonthSelected = true;
                                                // _isCurrentYearSelected = false;
                                                // _isTodaySelected = false;
                                                // _isLifeTimeSelected = false;
                                                // setState(() {});
                                                break;
                                              case 'Current Year':
                                                final currentDate =
                                                    DateTime.now();
                                                final year = currentDate.year;
                                                final yearStartDate =
                                                    DateTime(year, 1, 1);
                                                final yearEndDate =
                                                    DateTime(year, 12, 31);

                                                _dashBoardBloc.add(
                                                    FetchTransactionListByDateRangeEvent(
                                                  fromDate: yearStartDate,
                                                  toDate: yearEndDate,
                                                ));
                                                // _isCurrentYearSelected = true;
                                                // _isCurrentMonthSelected = false;
                                                // _isTodaySelected = false;
                                                // _isLifeTimeSelected = false;
                                                // setState(() {});
                                                break;
                                              case 'Life Time':
                                                _dashBoardBloc.add(
                                                    FetchTransactionsListEvent());
                                                // _isLifeTimeSelected = true;
                                                // _isCurrentYearSelected = false;
                                                // _isCurrentMonthSelected = false;
                                                // _isTodaySelected = false;
                                                // setState(() {});
                                                break;
                                              default:
                                                _dashBoardBloc.add(
                                                    FetchTransactionsListEvent());
                                            }
                                            // _filterTransactions();
                                            setState(() {});
                                          },
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      const Text(
                                        'OR',
                                        style: TextStyle(color: appWhite),
                                      ),
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      Container(
                                        // width: MediaQuery.of(context).size.width * 0.2,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16, horizontal: 8),
                                        decoration: BoxDecoration(
                                          color: appWhite.withOpacity(0.1),
                                          borderRadius: const BorderRadius.all(
                                            Radius.circular(5),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const SizedBox(
                                              width: 8,
                                            ),
                                            const Text(
                                              'From',
                                              style: TextStyle(color: appWhite),
                                            ),
                                            const SizedBox(
                                              width: 8,
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                DateTime bufferDate = _fromDate;
                                                FocusScope.of(context)
                                                    .requestFocus(FocusNode());

                                                _fromDate =
                                                    await showDatePicker(
                                                            context: context,
                                                            initialDate:
                                                                _fromDate,
                                                            firstDate:
                                                                DateTime(1900),
                                                            lastDate: DateTime(
                                                                2100)) ??
                                                        DateTime.now();

                                                if (_fromDate
                                                    .isAfter(_toDate)) {
                                                  _fromDate = bufferDate;
                                                  // ignore: use_build_context_synchronously
                                                  SnackBarHelper.showWarning(
                                                      context,
                                                      'From Date cannot be after To date');
                                                }
                                                if (_isDateRangeSelected) {
                                                  _dashBoardBloc.add(
                                                      FetchTransactionListByDateRangeEvent(
                                                          fromDate: _fromDate,
                                                          toDate: _toDate));
                                                }
                                              },
                                              child: Text(
                                                "${_fromDate.day}/${_fromDate.month}/${_fromDate.year}",
                                                style: const TextStyle(
                                                    color: appWhite,
                                                    fontWeight:
                                                        FontWeight.bold),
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
                                              style: TextStyle(color: appWhite),
                                            ),
                                            const SizedBox(
                                              width: 8,
                                            ),
                                            InkWell(
                                              onTap: () async {
                                                FocusScope.of(context)
                                                    .requestFocus(FocusNode());
                                                DateTime bufferDate = _toDate;
                                                _toDate = await showDatePicker(
                                                        context: context,
                                                        initialDate: _toDate,
                                                        firstDate:
                                                            DateTime(1900),
                                                        lastDate:
                                                            DateTime(2100)) ??
                                                    DateTime.now();

                                                if (_toDate
                                                    .isBefore(_fromDate)) {
                                                  _toDate = bufferDate;
                                                  // ignore: use_build_context_synchronously
                                                  SnackBarHelper.showWarning(
                                                      context,
                                                      'To Date cannot be Before From Date date');
                                                }
                                                if (_isDateRangeSelected) {
                                                  _dashBoardBloc.add(
                                                      FetchTransactionListByDateRangeEvent(
                                                          fromDate: _fromDate,
                                                          toDate: _toDate));
                                                }
                                              },
                                              child: Text(
                                                "${_toDate.day}/${_toDate.month}/${_toDate.year}",
                                                style: const TextStyle(
                                                    color: appWhite,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 8,
                                            ),
                                            InkWell(
                                              onTap: () {
                                                _isDateRangeSelected =
                                                    !_isDateRangeSelected;

                                                if (_isDateRangeSelected) {
                                                  _dashBoardBloc.add(
                                                      FetchTransactionListByDateRangeEvent(
                                                          fromDate: _fromDate,
                                                          toDate: _toDate));
                                                }
                                                setState(() {});
                                              },
                                              child: CircleAvatar(
                                                radius: 12,
                                                backgroundColor:
                                                    _isDateRangeSelected
                                                        ? Colors.green
                                                            .withOpacity(0.2)
                                                        : appWhite
                                                            .withOpacity(0.15),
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
                                ),
                                const SizedBox(
                                  height: 16,
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.4,
                                  child: Row(
                                    children: [
                                      _buildProfit(),
                                      _buildExpensesWidget(context),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 16,
                                ),
                                // _buildPendingBills(),
                                // const SizedBox(
                                //   height: 16,
                                // ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.4,
                                  child: _buildCashInHand(),
                                ),
                                const SizedBox(
                                  height: 16,
                                ),
                                // _searchBar(),
                                // Expanded(
                                //   child: _cashTransactionSection(context),
                                // ),
                                SizedBox(
                                    width:
                                        MediaQuery.of(context).size.width * 0.4,
                                    child: _buildInventory()),
                                const SizedBox(
                                  height: 16,
                                ),
                                Row(
                                  children: [
                                    _buildReports(),
                                    _buildTransactionReports(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: _buildRecentSalesTransaction(context),
                        ),
                        Expanded(
                          flex: 1,
                          child: _buildEmployeesSection(context),
                        ),
                      ],
                    ),
                  ),
          ));
        },
      ),
    );
  }
}
