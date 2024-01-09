import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_event.dart';
import 'package:legacy_workshop/presentation/blocs/dash_board_bloc/dash_board_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';

class DashboadPage extends StatefulWidget {
  const DashboadPage({super.key});

  @override
  State<DashboadPage> createState() => _DashboadPageState();
}

class _DashboadPageState extends State<DashboadPage> {
  late DashBoardBloc _dashBoardBloc;

  Item? _selectedItem;
  bool _isLoading = false;
  List<Item> _itemList = [];
  List<Item> _itemFilteredList = [];
  int _lowStockLimit = 10;
  int _lowStockItemCount = 0;
  double _stockValue = 0;
  double _cashInHand = 0;
  List<Bill> _transactions = [];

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
      if (bill.transactionCompleted && bill.grandTotal != null) {
        final amount = double.tryParse(bill.grandTotal!) ?? 0;

        res = res + amount;
      }
    }
    return res;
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
      _transactions = state.bills;
      _cashInHand = _getCashInHand(_transactions);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text(
          'Stock Summary',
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
                children: [
                  Row(
                    children: [
                      _buildItemQuantity(),
                      _buildLowStockItem(),
                      _buildStockValue(),
                      _buildCashInHand(),
                    ],
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                ],
              ),
            ),
          ));
        },
      ),
    );
  }

  Widget _buildCashInHand() {
    return GestureDetector(
      onTap: (){
        context.pushNamed(AppRoutes.cashCounter);
      },
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cash In Hand'),
            Row(
              children: [
                Text(
                  "$currency${_cashInHand.toStringAsFixed(2)}",
                  style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: secondaryColor1),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: greyDark,
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  CardWidget _buildStockValue() {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Stock Value'),
          Text(
            "$currency${_stockValue.toStringAsFixed(2)}",
            style: const TextStyle(
                fontSize: 21, fontWeight: FontWeight.bold, color: primaryColor),
          ),
        ],
      ),
    );
  }

  CardWidget _buildLowStockItem() {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('Items in Low Stock'),
          Text(
            _lowStockItemCount.toString(),
            style: const TextStyle(
                fontSize: 21, fontWeight: FontWeight.bold, color: Colors.red),
          ),
        ],
      ),
    );
  }

  CardWidget _buildItemQuantity() {
    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('Total No of items'),
          Text(
            _itemList.length.toString(),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
