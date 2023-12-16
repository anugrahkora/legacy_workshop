import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';

class PartsPage extends StatefulWidget {
  const PartsPage({super.key});

  @override
  State<PartsPage> createState() => _PartsPageState();
}

class _PartsPageState extends State<PartsPage> {
  late PartsBloc _partsBloc;
  Item? _selectedItem;
  bool _isLoading = false;
  List<Item> _itemList = [];
  List<Item> _itemFilteredList = [];

  final TextEditingController _itemIdTextController = TextEditingController();
  final TextEditingController _taxableTextController = TextEditingController();
  final TextEditingController _rateTextController = TextEditingController();
  final TextEditingController _itemNameTextController = TextEditingController();
  final TextEditingController _descriptionTextController =
      TextEditingController();
  final TextEditingController _qtyTextController = TextEditingController();
  final TextEditingController _tagsTextController = TextEditingController();
  final TextEditingController _discountPercentageTextController =
      TextEditingController();

  final TextEditingController _stockTextController = TextEditingController();
  final TextEditingController _brandTextController = TextEditingController();
  final TextEditingController _categoryTextController = TextEditingController();
  final TextEditingController _partsSearchTextController =
      TextEditingController();

  @override
  void initState() {
    _partsBloc = BlocProvider.of<PartsBloc>(context);
    _partsBloc.add(FetchPartsListEvent());
    super.initState();
  }

  void _searchParts(String val) {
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

  void _partsListener(BuildContext context, PartsState state) {
    if (state is PartsListFetchedState) {
      _itemList = state.parts;
      _itemFilteredList = _itemList;
      if (_itemList.isNotEmpty) {
        _selectedItem = _itemList.first;
      }
    }
    if (state is PartsLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is NewPartAddedState) {
      context.pop();
      _itemIdTextController.clear();
      _itemNameTextController.clear();
      _rateTextController.clear();
      _qtyTextController.clear();
      _discountPercentageTextController.clear();
      _taxableTextController.clear();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("New Part Added")));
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
      body: BlocConsumer<PartsBloc, PartsState>(
        listener: _partsListener,
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAllPartsList(context),
                        _buildPartsDetails(context),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                scrollable: true,
                                title: const Text('Enter Parts Details'),
                                content: Form(
                                    child: Column(
                                  children: [
                                    TextFormField(
                                      controller: _itemIdTextController,
                                      decoration: const InputDecoration(
                                          hintText: 'Part Code'),
                                      onChanged: (val) {},
                                    ),
                                    TextFormField(
                                      controller: _itemNameTextController,
                                      decoration: const InputDecoration(
                                          hintText: 'Part Name'),
                                      onChanged: (val) {},
                                    ),
                                    TextFormField(
                                      controller: _qtyTextController,
                                      decoration: const InputDecoration(
                                          hintText: 'Quantity'),
                                      onChanged: (val) {},
                                    ),
                                    TextFormField(
                                      controller: _rateTextController,
                                      decoration: const InputDecoration(
                                          hintText: 'MRP'),
                                      onChanged: (val) {},
                                    ),
                                    TextFormField(
                                      controller:
                                          _discountPercentageTextController,
                                      decoration: const InputDecoration(
                                          hintText: 'Discount %'),
                                      onChanged: (val) {},
                                    ),
                                    TextFormField(
                                      controller: _taxableTextController,
                                      decoration: const InputDecoration(
                                          hintText: 'Tax %'),
                                      onChanged: (val) {},
                                    ),
                                  ],
                                )),
                                actions: [
                                  TextButton(
                                      onPressed: () {
                                        _partsBloc.add(AddNewPartEvent(
                                            newItem: Item(
                                          itemId: _itemIdTextController.text
                                              .toUpperCase()
                                              .trim(),
                                          itemName: _itemNameTextController.text
                                              .trim(),
                                          stock: Utils.parseIntFromString(
                                              _qtyTextController.text.trim()),
                                          rate: _rateTextController.text.trim(),
                                          discountPercentage:
                                              _discountPercentageTextController
                                                  .text
                                                  .trim(),
                                          taxable: _taxableTextController.text
                                              .trim(),
                                        )));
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
                                  'Add Part',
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

  Widget _buildPartsDetails(BuildContext context) {
    return Expanded(
      flex: 3,
      child: CardWidget(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(4.0),
              child: Text(
                "Parts Details",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text(
              'Part Code : ${_selectedItem?.itemId ?? ''}',
            ),
            Text(
              'Name: ${_selectedItem?.itemName ?? ''}',
            ),
            Text(
              'Stock: ${_selectedItem?.stock ?? '0'}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllPartsList(BuildContext context) {
    return Expanded(
      flex: 1,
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
                shrinkWrap: true,
                itemCount: _itemFilteredList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedItem = _itemFilteredList[index];
                      });
                    },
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
                              _itemFilteredList[index].itemId,
                              style: TextStyle(
                                color: _selectedItem == _itemFilteredList[index]
                                    ? Colors.white
                                    : null,
                              ),
                            ),
                            Text(
                              _itemFilteredList[index].itemName,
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
