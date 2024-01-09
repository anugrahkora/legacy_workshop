// ignore_for_file: prefer_final_fields
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/retry.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  late PartsBloc _partsBloc;
  final TextEditingController _partsSearchTextController =
      TextEditingController();
  int _partsTraversalIndex = 0;
  ScrollController _partsListScrollController = ScrollController();
  Item? _selectedItem;
  bool _isLoading = false;
  List<Item> _itemList = [];
  List<Item> _itemFilteredList = [];
  int _lowStockLimit = 10;
  int _lowStockItemCount = 0;
  double _stockValue = 0;

  @override
  void initState() {
    _partsBloc = BlocProvider.of<PartsBloc>(context);
    _partsBloc.add(FetchPartsListEvent());

    super.initState();
  }

  void _searchParts(String val) {
    _partsTraversalIndex = 0;
    _selectedItem = null;
    if (val.isEmpty) {
      _itemFilteredList = _itemList;
    }
    _itemFilteredList = _itemList
        .where((item) =>
            item.itemId.toLowerCase().startsWith(val.toLowerCase()) ||
            item.itemId.toLowerCase().contains(val.toLowerCase()) ||
            item.itemName.toLowerCase().startsWith(val.toLowerCase()) ||
            item.itemName.toLowerCase().contains(val.toLowerCase()))
        .toList();
    setState(() {});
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

  void _partsListener(BuildContext context, PartsState state) {
    if (state is PartsListFetchedState) {
      _itemList = state.parts;
      _itemFilteredList = _itemList;
      _lowStockItemCount = _getLowStockItemsCount(_itemList);
      _stockValue = _getStockValue(_itemList);
    }
    if (state is PartsLoadingState) {
      _isLoading = state.isLoading;
    }

    if (state is PartsErrorState) {
      SnackBarHelper.showError(context, state.message);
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
      body: BlocConsumer<PartsBloc, PartsState>(
        listener: _partsListener,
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
                      CardWidget(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Total No of items'),
                            Text(
                              _itemList.length.toString(),
                              style: const TextStyle(
                                  fontSize: 21, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      CardWidget(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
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
                      CardWidget(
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
                    ],
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  _buildAllPartsList(context)
                ],
              ),
            ),
          ));
        },
      ),
    );
  }

  Widget _buildAllPartsList(BuildContext context) {
    return Expanded(
      flex: 3,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                'All Parts List',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: TextFormField(
                controller: _partsSearchTextController,
                onChanged: _searchParts,
                decoration: const InputDecoration(hintText: AppStrings.search),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _partsListScrollController,
                shrinkWrap: true,
                itemCount: _itemFilteredList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: _selectedItem == _itemFilteredList[index]
                              ? primaryColor
                              : null,
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _itemFilteredList[index].itemName,
                              style: TextStyle(
                                color: _selectedItem == _itemFilteredList[index]
                                    ? Colors.white
                                    : null,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              _itemFilteredList[index].itemId,
                              style: TextStyle(
                                color: _selectedItem == _itemFilteredList[index]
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
