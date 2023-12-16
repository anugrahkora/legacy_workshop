import 'package:disks_desktop/disks_desktop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/transaction_entity.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/cash_counter_bloc/cash_counter_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/utils/date_helper.dart';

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

  // ignore: prefer_final_fields
  List<Transaction> _transactionsList = [];
  List<Transaction> _transactionsFilteredList = [];
  List<Transaction> _cashTransactioList = [];
  List<Transaction> _cardTransactioList = [];
  List<Transaction> _onlineTransactioList = [];
  Transaction? _selectedTransaction;
  final repository = DisksRepository();
  List<Disk> disks = [];
  @override
  void initState() {
    _cashCounterBloc = BlocProvider.of<CashCounterBloc>(context);

    super.initState();
  }

  void _searchCashTransaction(String val) {
    if (val.isEmpty) {
      _transactionsFilteredList = _transactionsList;
    }
    _transactionsFilteredList = _transactionsList
        .where((transaction) =>
            DateHelper.convertDateToString(transaction.transactionDate)
                .startsWith(val) ||
            DateHelper.convertDateToString(transaction.transactionDate)
                .contains(val))
        .toList();
    setState(() {});
  }

  void _blocListener(BuildContext context, CashCounterState state) {}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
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
                  : Row(
                      children: [
                        _cashTransactionSection(context),
                        _cashTransactionSection(context),
                        _cashTransactionSection(context),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

  Expanded _cashTransactionSection(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            PrimaryCard(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppLists.tranctionType[0],
                  style: const TextStyle(color: Colors.white, fontSize: 17),
                ),
                const Text(
                  '$currency 12344.0',
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
              ],
            )),
            Container(
              height: MediaQuery.of(context).size.height * 0.8,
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
                      AppStrings.cashTransaction,
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: TextFormField(
                      controller: _cashTransactionSearchController,
                      onChanged: _searchCashTransaction,
                      decoration:
                          const InputDecoration(hintText: AppStrings.search),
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
                              _selectedTransaction =
                                  _transactionsFilteredList[index];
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
                                    _transactionsFilteredList[index]
                                        .transactionId,
                                    style: TextStyle(
                                      color: _selectedTransaction ==
                                              _transactionsFilteredList[index]
                                          ? Colors.white
                                          : null,
                                    ),
                                  ),
                                  Text(
                                    _transactionsFilteredList[index]
                                            .transactionMode ??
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
          ],
        ),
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
                "Transaction Details",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              'Transaction ID : ${_selectedTransaction?.transactionId ?? ''}',
            ),
            Text(
              'Date : ${DateHelper.convertDateToString(_selectedTransaction?.transactionDate)}',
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
                              _transactionsFilteredList[index].transactionId,
                              style: TextStyle(
                                color: _selectedTransaction ==
                                        _transactionsFilteredList[index]
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                            Text(
                              _transactionsFilteredList[index]
                                      .transactionMode ??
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
