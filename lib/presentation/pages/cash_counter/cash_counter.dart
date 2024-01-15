// ignore_for_file: prefer_final_fields

import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/transaction_entity.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_event.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';

class CashCounter extends StatefulWidget {
  const CashCounter({super.key});

  @override
  State<CashCounter> createState() => _CashCounterState();
}

class _CashCounterState extends State<CashCounter> {
  final TextEditingController _cashTransactionSearchController =
      TextEditingController();
  late CashCounterBloc _cashCounterBloc;

  bool _isLoading = false;

  List<Transaction> _transactionsList = [];
  List<Transaction> _transactionsFilteredList = [];
  double _cashInHand = 0;
  double _expenses = 0;
  Transaction? _selectedTransaction;

  @override
  void initState() {
    _cashCounterBloc = BlocProvider.of<CashCounterBloc>(context);
    _cashCounterBloc.add(FetchAllTransactionsEvent());
    super.initState();
  }

  void _searchCashTransaction(String val) {
    if (val.isEmpty) {
      _transactionsFilteredList = _transactionsList;
    }
    _transactionsFilteredList = _transactionsList
        .where((transaction) =>
            DateHelper.convertDateToString(transaction.date).startsWith(val) ||
            DateHelper.convertDateToString(transaction.date).contains(val))
        .toList();
    setState(() {});
  }

  double _getCashInHand(List<Transaction> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionType == AppStrings.sales && bill.amount != null) {
        final amount = double.tryParse(bill.amount!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  double _getExpenses(List<Transaction> bills) {
    double res = 0;
    for (var bill in bills) {
      if (bill.transactionType == AppStrings.expenses && bill.amount != null) {
        final amount = double.tryParse(bill.amount!) ?? 0;

        res = res + amount;
      }
    }
    return res;
  }

  void _blocListener(BuildContext context, CashCounterState state) {
    if (state is TransactionsFetchedState) {
      _transactionsList = state.transactions;
      _transactionsFilteredList = _transactionsList;
      _cashInHand = _getCashInHand(_transactionsList);
      _expenses = _getExpenses(_transactionsList);
    }
    if (state is CashCounterLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is CashCounterErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        iconTheme: const IconThemeData(color: primaryColor),
        elevation: 0,
        title: const Text(
          AppStrings.cashCounter,
          style: TextStyle(
            color: primaryColor,
          ),
        ),
      ),
      body: BlocConsumer<CashCounterBloc, CashCounterState>(
        listener: _blocListener,
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : _cashTransactionSection(context),
            ),
          );
        },
      ),
    );
  }

  Widget _cashTransactionSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              _buildCashInHand(),
              CardWidget(
                  color: Colors.purpleAccent.withOpacity(0.3),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.25,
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
                  )),
            ],
          ),
        ),
        const SizedBox(
          height: 16,
        ),
        Expanded(
          flex: 4,
          child: Row(
            children: [
              Expanded(
                child: Container(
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
                        child: TextFormField(
                          controller: _cashTransactionSearchController,
                          onChanged: _searchCashTransaction,
                          decoration: const InputDecoration(
                              hintText: AppStrings.search),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Transaction Details'),
                            Text('Amount'),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          separatorBuilder: (context, index) => const Divider(),
                          shrinkWrap: true,
                          itemCount: _transactionsFilteredList.length,
                          itemBuilder: (BuildContext context, int index) {
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedTransaction =
                                      _transactionsFilteredList[index];
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              _getIcon(
                                                  _transactionsFilteredList[
                                                          index]
                                                      .transactionType),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    _transactionsFilteredList[
                                                                index]
                                                            .description ??
                                                        "",
                                                    style: const TextStyle(
                                                        fontSize: 17),
                                                  ),
                                                  Text(
                                                    DateHelper.convertDateToString(
                                                        _transactionsFilteredList[
                                                                index]
                                                            .date),
                                                    style: const TextStyle(
                                                        color: greyDark,
                                                        fontSize: 13),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ]),
                                    Text(
                                      "$currency ${_transactionsFilteredList[index].amount ?? ""}",
                                      style: TextStyle(
                                        fontSize: 21,
                                        color: _getColor(
                                            _transactionsFilteredList[index]
                                                .transactionType),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Expanded(flex: 2, child: SizedBox())
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCashInHand() {
    return CardWidget(
        color: Colors.greenAccent.withOpacity(0.3),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.25,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cash In Hand',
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
                "Transaction Details",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              'Transaction ID : ${_selectedTransaction?.transactionId ?? ''}',
            ),
            Text(
              'Date : ${DateHelper.convertDateToString(_selectedTransaction?.date)}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashTransactionList(BuildContext context) {
    return Expanded(
      flex: 1,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                AppStrings.cashTransaction,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: TextFormField(
                controller: _cashTransactionSearchController,
                onChanged: _searchCashTransaction,
                decoration: const InputDecoration(hintText: AppStrings.search),
              ),
            ),
            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _transactionsFilteredList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedTransaction = _transactionsFilteredList[index];
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: _selectedTransaction ==
                                  _transactionsFilteredList[index]
                              ? primaryColor
                              : null,
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _transactionsFilteredList[index].transactionId ??
                                  '',
                              style: TextStyle(
                                color: _selectedTransaction ==
                                        _transactionsFilteredList[index]
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                            Text(
                              _transactionsFilteredList[index]
                                      .transactionType ??
                                  'Null',
                              style: TextStyle(
                                color: _selectedTransaction ==
                                        _transactionsFilteredList[index]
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
