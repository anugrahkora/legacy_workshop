// ignore_for_file: unused_field, prefer_final_fields

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/entities/sales_data.dart';
import 'package:legacy_workshop/domain/entities/transaction_entity.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_event.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';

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
  bool _isLoading = false;
  List<Item> _itemList = [];
  List<Item> _itemFilteredList = [];
  int _lowStockLimit = 10;
  int _lowStockItemCount = 0;
  double _stockValue = 0;
  double _cashInHand = 0;
  double _expenses = 0;
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now();
  double _maxCash = 0;
  DateTime _currentDateTime = DateTime.now();
  bool _isCurrentYearSelected = true;
  bool _isCurrentMonthSelected = false;
  bool _isDateRangeSelected = false;
  bool _isLifeTimeSelected = false;
  List<Bill> _transactionsList = [];
  List<Bill> _transactionsFilteredList = [];
  Bill? _selectedTransaction;
  double _cashTransactionAmount=0;
  double _bankTransactionAmount=0;

  @override
  void initState() {
    _dashBoardBloc = BlocProvider.of<DashBoardBloc>(context);
    _dashBoardBloc.add(FetchPartsListEvent());
    _dashBoardBloc.add(FetchTransactionsListEvent());

    super.initState();
  }

  void _updateLowStockLimit(int val) {
    _lowStockLimit = val;
    setState(() {});
  }

  double _getExpenses(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (
          bill.transactionCompleted &&
          bill.transactionType == AppStrings.expenses &&
          bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }
  double _getCashTransactions(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (
          bill.transactionCompleted &&
          bill.transactionType == AppStrings.sales &&
          bill.paymentMode=='Cash'&&
          bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }
  double _getBankTransactions(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (
          bill.transactionCompleted &&
          bill.transactionType == AppStrings.expenses &&
          (bill.paymentMode == 'Card'||
          bill.paymentMode == 'Online') &&
          bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  int _getLowStockItemsCount(List<Item> items) {
    int res = 0;
    for (var item in items) {
      if (item.stock == null) {
        res = res + 1;
      } else if (item.stock != null && item.stock! < _lowStockLimit) {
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

        res = res + (qty * price);
      }
    }
    return res;
  }

  double _getCashInHand(List<Bill> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionCompleted  &&
      
          bill.grandTotal != null &&
          bill.transactionType == AppStrings.sales) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  void _searchCashTransaction(String val) {
    if (val.isEmpty) {
      _transactionsFilteredList = _transactionsList;
    }
    _transactionsFilteredList = _transactionsList
        .where((transaction) =>
            DateHelper.convertDateToString(transaction.invoiceDate).startsWith(val) ||
            DateHelper.convertDateToString(transaction.invoiceDate).contains(val))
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

    if (state is DashBoardErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is TransactionsFetchedState) {
      _transactionsList = state.bills;
      _transactionsFilteredList = _transactionsList;
      _cashInHand = _getCashInHand(_transactionsList);
      _expenses = _getExpenses(_transactionsFilteredList);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Dashboard',
          style: TextStyle(
            color: primaryColor,
          ),
        ),
      ),
      backgroundColor: bgColor,
      body: BlocConsumer<DashBoardBloc, DashBoardState>(
        listener: _dashBoardListener,
        builder: (context, state) {
          return SafeArea(
              child: Visibility(
            visible: !_isLoading,
            replacement: const CircularProgressIndicator(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfit(),
                  const SizedBox(
                    height: 16,
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCashInHand(),
                        _buildExpensesWidget(context),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  // _searchBar(),
                  // Expanded(
                  //   child: _cashTransactionSection(context),
                  // ),
                  _buildInventory()
                ],
              ),
            ),
          ));
        },
      ),
    );
  }

  CardWidget _buildInventory() {
    return CardWidget(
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
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: greyLightest,
                borderRadius: BorderRadius.all(
                  Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Stock Value'),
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
            const SizedBox(
              width: 8,
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: greyLightest,
                borderRadius: BorderRadius.all(
                  Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('No of items'),
                  Text(
                    _itemList.length.toString(),
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: greyDark),
                  ),
                ],
              ),
            ),
            const SizedBox(
              width: 8,
            ),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: const BoxDecoration(
                color: greyLightest,
                borderRadius: BorderRadius.all(
                  Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Items in Low Stock'),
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
              controller: _cashTransactionSearchController,
              onChanged: _searchCashTransaction,
              decoration: InputDecoration(
                  hintText: 'Search Transactions',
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
          _currentYearWidget(),
          const SizedBox(
            width: 8,
          ),
          _currentMonthWidget(),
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
                Text(
                  "${_fromDate.day}/${_fromDate.month}/${_fromDate.year}",
                  style: const TextStyle(
                      color: greyDark, fontWeight: FontWeight.bold),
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
                Text(
                  "${_toDate.day}/${_toDate.month}/${_toDate.year}",
                  style: const TextStyle(
                      color: greyDark, fontWeight: FontWeight.bold),
                ),
                const SizedBox(
                  width: 8,
                ),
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
          const SizedBox(
            width: 8,
          ),
          _lifeTime(),
        ],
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
          SizedBox(
            width: 8,
          ),
          Icon(
            Icons.filter_alt_rounded,
            color: greyDark,
          ),
          SizedBox(
            width: 8,
          ),
          Text(
            'Filter',
            style: TextStyle(color: greyDark),
          ),
          SizedBox(
            width: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildProfit() {
    return CardWidget(
        color: Colors.greenAccent.withOpacity(0.3),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.2,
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
                    '$currency $_cashInHand',
                    style: const TextStyle(
                        color: Colors.green,
                        fontSize: 27,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const Icon(
                Icons.trending_up,
                size: 28,
                color: Colors.green,
              )
            ],
          ),
        ));
  }

  Widget _buildCashInHand() {
    return CardWidget(
        child: SizedBox(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cash & Bank',
                    style: TextStyle(
                      fontSize: 13,
                      color: greyDark,
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: const BoxDecoration(
                          color: greyLightest,
                          borderRadius: BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total'),
                            Text(
                              '$currency $_cashInHand',
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: const BoxDecoration(
                          color: greyLightest,
                          borderRadius: BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('No of items'),
                            Text(
                              _itemList.length.toString(),
                              style: const TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.bold,
                                  color: greyDark),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        width: 8,
                      ),
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: const BoxDecoration(
                          color: greyLightest,
                          borderRadius: BorderRadius.all(
                            Radius.circular(8),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Items in Low Stock'),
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
              ),
              TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Adjust',
                    style: TextStyle(
                      color: Colors.green,
                    ),
                  ))
            ],
          ),
        ],
      ),
    ));
  }

 

  Widget _buildExpensesWidget(BuildContext context) {
    return CardWidget(
        color: Colors.purpleAccent.withOpacity(0.3),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.2,
          child: Row(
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
                    '$currency $_expenses',
                    style: const TextStyle(
                        color: Colors.purple,
                        fontSize: 27,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ));
  }

  Widget _getIcon(String? transactionType) {
    if (transactionType == AppStrings.sales) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: CircleAvatar(
          backgroundColor: Colors.greenAccent.withOpacity(0.2),
          child: const Icon(
            Icons.arrow_upward_rounded,
            color: Colors.green,
          ),
        ),
      );
    } else if (transactionType == AppStrings.expenses) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: CircleAvatar(
          backgroundColor: Colors.redAccent.withOpacity(0.5),
          child: const Icon(
            Icons.arrow_downward_rounded,
            color: Colors.red,
          ),
        ),
      );
    } else {
      return const SizedBox();
    }
  }

  Color? _getColor(String? transactionType) {
    if (transactionType == AppStrings.sales) {
      return Colors.green;
    } else if (transactionType == AppStrings.expenses) {
      return Colors.purple;
    } else {
      return null;
    }
  }
}
