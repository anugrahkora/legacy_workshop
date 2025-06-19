// ignore_for_file: prefer_final_fields


import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/loader.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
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
  final _partsFormkey = GlobalKey<FormState>();
  final TextEditingController _itemIdTextController = TextEditingController();
  final TextEditingController _additionalStockController =
      TextEditingController();
  final TextEditingController _existingStockController =
      TextEditingController();
  final TextEditingController _taxableTextController = TextEditingController();
  final TextEditingController _mrpTextController = TextEditingController();
  final TextEditingController _itemNameTextController = TextEditingController();
  final TextEditingController _descriptionTextController =
      TextEditingController();
  final TextEditingController _discountPercentageTextController =
      TextEditingController();
  final TextEditingController _stockTextController = TextEditingController();
  final TextEditingController _itemTotalPriceController =
      TextEditingController();
  final TextEditingController _stockTotalPriceController =
      TextEditingController();
  final TextEditingController _minStockTextController = TextEditingController();
  final TextEditingController _brandTextController = TextEditingController();
  final TextEditingController _categoryTextController = TextEditingController();
  final TextEditingController _hsnTextController = TextEditingController();
  final TextEditingController _mopTextController = TextEditingController();
  final TextEditingController _marginTextController = TextEditingController();
  final TextEditingController _locationTextController = TextEditingController();

  final TextEditingController _itemIdEditTextController =
      TextEditingController();
  final TextEditingController _taxableEditTextController =
      TextEditingController();
  final TextEditingController _mrpEditTextController = TextEditingController();
  final TextEditingController _itemNameEditTextController =
      TextEditingController();
  final TextEditingController _descriptionEditTextController =
      TextEditingController();
  final TextEditingController _discountEditPercentageTextController =
      TextEditingController();
  final TextEditingController _stockEditTextController =
      TextEditingController();
  final TextEditingController _brandEditTextController =
      TextEditingController();
  final TextEditingController _categoryEditTextController =
      TextEditingController();
  final TextEditingController _hsnEditTextController = TextEditingController();
  final TextEditingController _mopEditTextController = TextEditingController();
  final TextEditingController _minStockEditTextController =
      TextEditingController();
  final TextEditingController _marginEditTextController =
      TextEditingController();
  final TextEditingController _locationEditTextController =
      TextEditingController();

  final TextEditingController _partsSearchTextController =
      TextEditingController();
  final TextEditingController _lowStockItemLimitTextController =
      TextEditingController();
  final FocusNode _itemIdFocus = FocusNode();
  final FocusNode _itemNameFocus = FocusNode();
  final FocusNode _taxFocus = FocusNode();
  final FocusNode _descFocus = FocusNode();
  final FocusNode _mrpFocus = FocusNode();
  final FocusNode _discountFocus = FocusNode();
  final FocusNode _stockFocus = FocusNode();
  final FocusNode _minStockFocus = FocusNode();
  final FocusNode _brandFocus = FocusNode();
  final FocusNode _categoryFocus = FocusNode();
  final FocusNode _hsnFocus = FocusNode();
  final FocusNode _mopFocus = FocusNode();
  final FocusNode _locationFocus = FocusNode();
  ScrollController _partsListScrollController = ScrollController();
  bool _isViewLowStocks = false;
  bool _itemExists = false;
  bool _itemCheckLoading = false;
  int _partsTraversalIndex = 0;
  bool _canEdit = false;
  bool _hasEdited = false;
  bool _isPurchasePriceVisible = false;
  bool _isPurchaseTotalPriceVisible = false;
  bool _updateLoading = false;
  bool _deleteLoading = false;
  List<String> _discountTypes = ['%', 'Price'];
  List<String> _brands = [];
  List<String> _category = [];
  String? _selectedDiscountPercentage = '%';
  int _lowStockLimit = 0;
  int _lowStockItemCount = 0;
  double _stockValue = 0;
  int _allItemsCount = 0;
  final ScrollController _itemDetailsScrollBar = ScrollController();
  @override
  void initState() {
    _partsBloc = BlocProvider.of<PartsBloc>(context);
    _partsBloc.add(FetchPartsListEvent());
    _partsBloc.add(GetBrandsListEvent());
    _partsBloc.add(GetCatrgoryListEvent());
    _taxableTextController.text = defaultGst;
    _lowStockLimit = lowStockItemLimit;

    _lowStockItemLimitTextController.text = _lowStockLimit.toString();
    super.initState();
  }

  void _setSelectedItem(Item? item) {
    _selectedItem = item;
    if (item != null) {
      _itemIdEditTextController.text = item.itemId;
      _itemNameEditTextController.text = item.itemName;
      _taxableEditTextController.text = Utils.parseString(item.gst);
      _mrpEditTextController.text = Utils.parseString(item.mrp);
      _mopEditTextController.text = Utils.parseString(item.mop);
      _marginEditTextController.text = Utils.parseString(item.margin);
      _descriptionEditTextController.text = Utils.parseString(item.description);
      _stockEditTextController.text = Utils.parseStringFromInt(item.stock);
      _hsnEditTextController.text = Utils.parseString(item.hsnCode);
      _discountEditPercentageTextController.text =
          Utils.parseString(item.discountPercentage);
      _brandEditTextController.text = Utils.parseString(item.brand);
      _categoryEditTextController.text = Utils.parseString(item.category);
      _locationEditTextController.text = Utils.parseString(item.location);
      _minStockEditTextController.text =
          Utils.parseStringFromInt(item.minStock);
    } else {
      _itemIdEditTextController.clear();
      _itemNameEditTextController.clear();
      _taxableEditTextController.clear();
      _mrpEditTextController.clear();
      _mopEditTextController.clear();
      _marginEditTextController.clear();
      _descriptionEditTextController.clear();
      _stockEditTextController.clear();
      _hsnEditTextController.clear();
      _discountEditPercentageTextController.clear();
      _brandEditTextController.clear();
      _categoryEditTextController.clear();
      _locationEditTextController.clear();
    }

    setState(() {});
  }

  void _searchParts(String val) {
    _partsTraversalIndex = 0;
    _selectedItem = null;
    if (val.isEmpty) {
      _itemFilteredList = _itemList;
    }
    _itemFilteredList = _itemList.where((item) {
   
      final contains = checkItemName(val, item.itemName);

      return contains ||
          (item.itemId.toLowerCase().startsWith(val.toLowerCase()) ||
              item.itemName.toLowerCase().startsWith(val.toLowerCase()) ||
              (item.brand != null &&
                  item.brand!.toLowerCase().startsWith(val.toLowerCase())) ||
              (item.category != null &&
                  item.category!.toLowerCase().startsWith(val.toLowerCase())) ||
              item.itemId.toLowerCase().contains(val.toLowerCase()) ||
              item.itemName.toLowerCase().contains(val.toLowerCase()));
    }).toList();
    setState(() {});
  }

  bool checkItemName(String queryName, String name) {
    bool exists = false;
    final queryList = queryName.toLowerCase().split(' ');
    for (int index = 0; index < queryList.length; ++index) {
      if (name.toLowerCase().contains(queryList[index])) {
        exists = true;
      } else {
        exists = false;
        break;
      }
    }
    return exists;
  }

  void _setAsEdited() {
    _hasEdited = true;
    setState(() {});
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

  void _onAddPressed() {
    if (_partsFormkey.currentState!.validate()) {
      final partToAdd = Item(
        itemId: _itemIdTextController.text.toUpperCase().trim(),
        itemName: _itemNameTextController.text.trim(),
        stock: Utils.parseIntFromString(_stockTextController.text.trim()),
        mrp: _mrpTextController.text.trim(),
        discountPercentage: _selectedDiscountPercentage == '%'
            ? _discountPercentageTextController.text.trim()
            : _getDiscountPercentageFromRate(
                _discountPercentageTextController.text.trim(),
                _mrpTextController.text.trim(),
              ),
        gst: _taxableTextController.text.trim(),
        margin: _marginTextController.text.trim(),
        mop: _mopTextController.text.trim(),
        description: _descriptionTextController.text.trim(),
        hsnCode: _hsnTextController.text.trim(),
        brand: _brandTextController.text.trim(),
        category: _categoryTextController.text.trim(),
        location: _locationTextController.text.trim(),
        minStock: Utils.parseIntFromString(_minStockTextController.text.trim()),
      );

      _partsBloc.add(
        AddNewPartEvent(newItem: partToAdd),
      );
    }
  }

  String _getDiscountPercentageFromRate(String rateString, String mrpString) {
    final rate = double.tryParse(rateString) ?? 0;
    final mrp = double.tryParse(mrpString) ?? 0;

    final discount = (100 * (mrp - (mrp - rate))) / mrp;

    return discount.toStringAsFixed(4);
  }

  void _onCancelPressed(BuildContext context) {
    context.pop();
    _clearFields();
  }

  void _clearFields() {
    _itemIdTextController.clear();
    _itemNameTextController.clear();
    _mrpTextController.clear();
    _mopTextController.clear();
    _marginTextController.clear();
    _descriptionTextController.clear();
    _hsnTextController.clear();
    _itemTotalPriceController.clear();
    _stockTotalPriceController.clear();
    _stockTextController.clear();
    _minStockTextController.clear();
    _discountPercentageTextController.clear();
    _brandTextController.clear();
    _categoryTextController.clear();
    _locationTextController.clear();
  }

  void _onUpdate() {
    if (_selectedItem != null) {
      final newItem = Item(
        itemId: _itemIdEditTextController.text.trim(),
        itemName: _itemNameEditTextController.text.trim(),
        gst: _taxableEditTextController.text.trim(),
        mrp: _mrpEditTextController.text.trim(),
        mop: _mopEditTextController.text.trim(),
        margin: _marginEditTextController.text.trim(),
        description: _descriptionEditTextController.text.trim(),
        hsnCode: _hsnEditTextController.text.trim(),
        discountPercentage: _discountEditPercentageTextController.text.trim(),
        stock: Utils.parseIntFromString(_stockEditTextController.text.trim()),
        brand: _brandEditTextController.text.trim(),
        category: _categoryEditTextController.text.trim(),
        location: _locationEditTextController.text.trim(),
        minStock:
            Utils.parseIntFromString(_minStockEditTextController.text.trim()),
      );

      _partsBloc
          .add(UpdateItemEvent(item: newItem, itemId: _selectedItem!.itemId));
    }
  }

  void _partsListener(BuildContext context, PartsState state) {
    if (state is PartsListFetchedState) {
      _itemList = state.parts;

      _itemFilteredList = _itemList;
      _allItemsCount = _itemList.length;
      if (_itemList.isNotEmpty && _selectedItem == null) {
        _setSelectedItem(_itemList.first);
      } else if (_itemList.isEmpty && _selectedItem != null) {
        _setSelectedItem(null);
      } else if (_itemList.isNotEmpty && _selectedItem != null) {
        final item = _itemList.firstWhereOrNull(
            (element) => element.itemId == _selectedItem!.itemId);
        if (item != null) {
          _setSelectedItem(item);
        }
      }
      // } else if(_selectedItem!=null) {
      //   _setSelectedItem(_selectedItem);
      // }else{
      //   _setSelectedItem(null);
      // }
      _lowStockItemCount = _getLowStockItemsCount(_itemList);

      _stockValue = Utils.getStockValue(_itemList);
      _isPurchasePriceVisible = false;
      _isPurchaseTotalPriceVisible = false;
    }
    if (state is PartsLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is NewPartAddedState) {
      context.pop();
      _clearFields();
      SnackBarHelper.showSuccess(context, "Item Added");
    }
    if (state is ItemUpdatingState) {
      _updateLoading = state.isLoading;
    }
    if (state is ItemUpdatedState) {
      SnackBarHelper.showSuccess(context, "Item Updated");
    }
    if (state is PartsErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is LowStockPartsListFetchedState) {
      _itemList = state.parts;
      _itemFilteredList = _itemList;
      if (_itemList.isNotEmpty) {
        _setSelectedItem(_itemList.first);
      } else {
        _setSelectedItem(null);
      }
    }
    if (state is BrandsListFetchedState) {
      _brands = state.brands;
    }
    if (state is CateogryListFetchedState) {
      _category = state.category;
    }
    if (state is PartsDeleteLoadingState) {
      _deleteLoading = state.isLoading;
    }
    if (state is PartDeleteSuccessState) {
      SnackBarHelper.showSuccess(context, "Item Deleted");
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      body: BlocConsumer<PartsBloc, PartsState>(
        listener: _partsListener,
        builder: (context, state) {
          return SafeArea(
            child: CallbackShortcuts(
              bindings: <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.enter,
                    includeRepeats: false): () {
                  if (!_canEdit && !_hasEdited) {
                    if (_itemFilteredList.isNotEmpty && _selectedItem == null) {
                      _setSelectedItem(_itemFilteredList.first);

                      // _partsSearchTextController.text = _selectedItem!.itemName;
                      setState(() {});
                    } else {
                      _partsTraversalIndex = 0;
                    }
                  }
                },
                const SingleActivator(LogicalKeyboardKey.arrowDown): () async {
                  if (!_canEdit && !_hasEdited) {
                    if (_itemFilteredList.isNotEmpty) {
                      final maxIndex = _itemFilteredList.length;

                      if (_partsTraversalIndex < maxIndex - 1) {
                        _partsTraversalIndex = _partsTraversalIndex + 1;

                        _setSelectedItem(
                            _itemFilteredList[_partsTraversalIndex]);
                        // _partsSearchTextController.text =
                        //     _selectedItem!.itemName;

                        setState(() {});
                      }
                    }
                  }
                },
                const SingleActivator(LogicalKeyboardKey.arrowUp): () async {
                  if (_hasNotEdited) {
                    if (_itemFilteredList.isNotEmpty) {
                      if (_partsTraversalIndex > 0) {
                        _partsTraversalIndex = _partsTraversalIndex - 1;
                        _setSelectedItem(
                            _itemFilteredList[_partsTraversalIndex]);
                        // _partsSearchTextController.text =
                        //     _selectedItem!.itemName;

                        setState(() {});
                      }
                    } else {
                      _partsTraversalIndex = 0;
                    }
                  }
                }
              },
              child: Focus(
                autofocus: true,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // _buildStockTypeSelection(),
                      // const SizedBox(
                      //   height: 8,
                      // ),
                      _headingBar(context),
                      const SizedBox(
                        height: 16,
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: animatedSwitcherDuration,
                          child: _isLoading
                              ? const AppLoader()
                              : Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildAllPartsList(context),
                                    _buildPartsDetails(context),
                                    // _rightSection(context),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ignore: unused_element
  Container _buildStockTypeSelection() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: appWhite.withOpacity(0.1),
        borderRadius: const BorderRadius.all(
          Radius.circular(15),
        ),
      ),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: const BoxDecoration(
            color: appBgColor,
            borderRadius: BorderRadius.all(
              Radius.circular(18),
            ),
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  _isViewLowStocks = !_isViewLowStocks;
                  if (_isViewLowStocks) {
                    _partsBloc.add(FetchLowStockItemsListEvent(
                        lowStockItemLimit: lowStockItemLimit));
                  } else {
                    _partsBloc.add(FetchPartsListEvent());
                  }
                  _partsSearchTextController.clear();
                  setState(() {});
                },
                child: AnimatedContainer(
                  width: 134,
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.symmetric(horizontal: 8.0),
                  decoration: BoxDecoration(
                    color: _isViewLowStocks ? appBgColor : appGrey,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(15),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "All Stocks",
                      style: TextStyle(
                          fontWeight:
                              !_isViewLowStocks ? FontWeight.bold : null,
                          color: _isViewLowStocks ? appGreyMedium : appWhite),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  _isViewLowStocks = !_isViewLowStocks;
                  if (_isViewLowStocks) {
                    _partsBloc.add(FetchLowStockItemsListEvent(
                        lowStockItemLimit: lowStockItemLimit));
                  } else {
                    _partsBloc.add(FetchPartsListEvent());
                  }
                  _partsSearchTextController.clear();
                  setState(() {});
                },
                child: AnimatedContainer(
                  width: 134,
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.symmetric(horizontal: 8.0),
                  decoration: BoxDecoration(
                    color: !_isViewLowStocks ? appBgColor : appGrey,
                    // boxShadow: !_isViewLowStocks
                    //     ? null
                    //     : [
                    //         BoxShadow(
                    //           color: shadowColor
                    //               .withOpacity(0.6),
                    //           offset: const Offset(16, 8),
                    //           blurRadius: 28,
                    //           spreadRadius: 10,
                    //         ),
                    //       ],
                    borderRadius: const BorderRadius.all(
                      Radius.circular(15),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      "Low Stocks",
                      style: TextStyle(
                          fontWeight: _isViewLowStocks ? FontWeight.bold : null,
                          color: !_isViewLowStocks ? appGreyMedium : appWhite),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: unused_element
  Column _rightSection(BuildContext context) {
    return Column(
      children: [
        _buildAddPartsButton(context),
        const SizedBox(
          height: 16,
        ),
        GestureDetector(
          onTap: () {
            _isViewLowStocks = !_isViewLowStocks;
            if (_isViewLowStocks) {
              _partsBloc.add(FetchLowStockItemsListEvent(
                  lowStockItemLimit: lowStockItemLimit));
            } else {
              _partsBloc.add(FetchPartsListEvent());
            }

            setState(() {});
          },
          child: PrimaryCard(
            color: Colors.white,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isViewLowStocks)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        const Text(
                          'Limit',
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Expanded(
                          child: TextFormField(
                            textAlign: TextAlign.end,
                            decoration: const InputDecoration(
                              fillColor: greyLightest,
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(10.0),
                                ),
                                borderSide: BorderSide(
                                  width: 0,
                                  style: BorderStyle.none,
                                ),
                              ),
                            ),
                            controller: _lowStockItemLimitTextController,
                            onChanged: (val) {
                              _lowStockLimit =
                                  int.tryParse(val) ?? lowStockItemLimit;
                              _lowStockItemCount =
                                  _getLowStockItemsCount(_itemList);
                              setState(() {});
                            },
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Text(
                  !_isViewLowStocks ? 'Low Stocks Found' : 'View All Stocks',
                  style: const TextStyle(),
                ),
                const SizedBox(
                  height: 16.0,
                ),
                Text(
                  !_isViewLowStocks
                      ? _lowStockItemCount.toString()
                      : _allItemsCount.toString(),
                  style: TextStyle(
                      fontSize: 21,
                      color: !_isViewLowStocks ? Colors.red : Colors.green),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Container _headingBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: appWhite.withOpacity(0.1),
        borderRadius: const BorderRadius.all(
          Radius.circular(15),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: _partsSearchTextController,
              onChanged: _searchParts,
              cursorColor: appRed,
              style: const TextStyle(color: appWhite),
              decoration: InputDecoration(
                  hintText: 'Search Parts',
                  hintStyle: const TextStyle(color: appGreyMedium),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderSide: BorderSide.none,
                    borderRadius: BorderRadius.circular(24.0),
                  ),
                  fillColor: appWhite.withOpacity(0.1),
                  filled: true,
                  suffixIcon: const Icon(
                    Icons.search,
                    color: greyLight,
                  )),
            ),
          ),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                ),
                _itemsInStockCount(),
                const SizedBox(
                  width: 16,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Low Stock',
                      style: TextStyle(fontSize: 13, color: greyDark),
                    ),
                    Text(
                      _lowStockItemCount.toString(),
                      style: const TextStyle(
                          fontSize: 21, color: Colors.redAccent),
                    ),
                  ],
                ),
                const SizedBox(
                  width: 16,
                ),
                _stockValueInfo(),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: const BoxDecoration(
                color: appBgColor,
                borderRadius: BorderRadius.all(
                  Radius.circular(18),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _isViewLowStocks = !_isViewLowStocks;
                        if (_isViewLowStocks) {
                          _partsBloc.add(FetchLowStockItemsListEvent(
                              lowStockItemLimit: lowStockItemLimit));
                        } else {
                          _partsBloc.add(FetchPartsListEvent());
                        }
                        _partsSearchTextController.clear();
                        setState(() {});
                      },
                      child: AnimatedContainer(
                        // width: 134,
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.symmetric(horizontal: 8.0),
                        decoration: BoxDecoration(
                          color: _isViewLowStocks ? appBgColor : appGrey,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(15),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            "All Stocks",
                            style: TextStyle(
                                fontWeight:
                                    !_isViewLowStocks ? FontWeight.bold : null,
                                color: _isViewLowStocks
                                    ? appGreyMedium
                                    : appWhite),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        _isViewLowStocks = !_isViewLowStocks;
                        if (_isViewLowStocks) {
                          _partsBloc.add(FetchLowStockItemsListEvent(
                              lowStockItemLimit: lowStockItemLimit));
                        } else {
                          _partsBloc.add(FetchPartsListEvent());
                        }
                        _partsSearchTextController.clear();
                        setState(() {});
                      },
                      child: AnimatedContainer(
                        // width: 134,
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.symmetric(horizontal: 8.0),
                        decoration: BoxDecoration(
                          color: !_isViewLowStocks ? appBgColor : appGrey,
                          // boxShadow: !_isViewLowStocks
                          //     ? null
                          //     : [
                          //         BoxShadow(
                          //           color: shadowColor
                          //               .withOpacity(0.6),
                          //           offset: const Offset(16, 8),
                          //           blurRadius: 28,
                          //           spreadRadius: 10,
                          //         ),
                          //       ],
                          borderRadius: const BorderRadius.all(
                            Radius.circular(15),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            "Low Stocks",
                            style: TextStyle(
                                fontWeight:
                                    _isViewLowStocks ? FontWeight.bold : null,
                                color: !_isViewLowStocks
                                    ? appGreyMedium
                                    : appWhite),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Expanded(
            child: TextButton(
              onPressed: () {
                _itemExists = false;
                _showAddStockDialog(context);
              },
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(
                    Colors.purple.withOpacity(0.4)),
                shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Stock In',
                  style: TextStyle(color: Colors.purple.shade100),
                ),
              ),
            ),
          ),
          const SizedBox(
            width: 8,
          ),
          TextButton(
            onPressed: () {
              _taxableTextController.text = defaultGst;

              _itemExists = false;
              _showAddPartsDialog(context);
            },
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.all<Color>(
                  primaryColor.withOpacity(0.3)),
              shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.0),
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Add New Part',
                style: TextStyle(color: Colors.blue.shade100),
              ),
            ),
          ),
          const SizedBox(
            width: 8,
          ),
        ],
      ),
    );
  }

  Column _stockValueInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Stock Value',
          style: TextStyle(fontSize: 13, color: greyDark),
        ),
        Text(
          "$currency${_stockValue.toStringAsFixed(2)}",
          style: const TextStyle(fontSize: 21, color: secondaryColor1),
        ),
      ],
    );
  }

  Column _itemsInStockCount() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Items in stock',
          style: TextStyle(fontSize: 13, color: greyDark),
        ),
        Text(
          _allItemsCount.toString(),
          style: const TextStyle(fontSize: 21, color: primaryColor),
        ),
      ],
    );
  }

  GestureDetector _buildAddPartsButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _taxableTextController.text = defaultGst;
        _itemExists = false;
        _showAddPartsDialog(context);
      },
      child: const PrimaryCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.build,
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
    );
  }

  Future<dynamic> _showAddStockDialog(BuildContext context) {
    Item? selectedItemToAdd;
    int tapCount = 0;
    bool addStockLoading = false;
    _existingStockController.clear();
    _additionalStockController.clear();
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          StatefulBuilder(builder: (context, StateSetter setInnerState) {
        return BlocConsumer<PartsBloc, PartsState>(
          listener: (context, state) {
            if (state is ItemExistsStatusState) {
              _itemExists = state.itemExists;
            }
            if (state is ItemCheckLoadingState) {
              _itemCheckLoading = state.isLoading;
            }
            if (state is AddStockLoadingState) {
              addStockLoading = state.isLoading;
            }
            if (state is StockAddedState) {
              context.pop();
              SnackBarHelper.showSuccess(context, 'Stock Added Successfully');
            }
            setInnerState(() {});
          },
          builder: (context, state) {
            return StatefulBuilder(builder: (context, innerState) {
              return AlertDialog(
                title: const Text(
                  'Add Stock',
                  style: TextStyle(color: appWhite),
                ),
                backgroundColor: appBgColorLight,
                content: Container(
                  width: MediaQuery.of(context).size.width * 0.3,
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _partsFormkey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: LayoutBuilder(
                                  builder: (context, constraints) {
                                return RawAutocomplete(
                                  displayStringForOption: (option) {
                                    return option.itemName;
                                  },
                                  fieldViewBuilder: (context,
                                      textEditingController,
                                      focusNode,
                                      onFieldSubmitted) {
                                    return TextField(
                                      autofocus: true,
                                      controller: textEditingController,
                                      style: const TextStyle(color: appWhite),
                                      focusNode: focusNode,
                                      onEditingComplete: () {
                                        onFieldSubmitted();
                                        if (tapCount == 0) {
                                          tapCount = tapCount + 1;
                                        } else if (tapCount == 1) {
                                          if (selectedItemToAdd != null) {
                                            _existingStockController.text =
                                                selectedItemToAdd!.stock
                                                    .toString();
                                          }
                                          tapCount = 0;
                                        }
                                      },
                                      decoration: InputDecoration(
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 0, horizontal: 8),
                                          fillColor: appWhite.withOpacity(0.1),
                                          filled: true,
                                          focusedBorder:
                                              const OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                      color: appRed)),
                                          border: OutlineInputBorder(
                                              borderSide: BorderSide(
                                            color: appWhite.withOpacity(0.3),
                                          )),
                                          enabledBorder: OutlineInputBorder(
                                              borderSide: BorderSide(
                                            color: appWhite.withOpacity(0.3),
                                          )),
                                          hintText: 'Enter Part No/Name',
                                          hintStyle: TextStyle(
                                              color:
                                                  appWhite.withOpacity(0.6))),
                                    );
                                  },
                                  optionsViewBuilder:
                                      (context, onSelected, options) {
                                    return Align(
                                      alignment: Alignment.topLeft,
                                      child: Material(
                                        color: appBgColorLight,
                                        elevation: 20,
                                        child: SizedBox(
                                          height: 72.0 * (options.length + 1),
                                          width: constraints.biggest.width,
                                          child: ListView.builder(
                                            padding: EdgeInsets.zero,
                                            shrinkWrap: true,
                                            itemCount: options.length,
                                            itemBuilder: (context, index) {
                                              final item =
                                                  options.elementAt(index);
                                              return InkWell(
                                                onTap: () {
                                                  onSelected(item);
                                                },
                                                child: Builder(builder:
                                                    (BuildContext context) {
                                                  final bool highlight =
                                                      AutocompleteHighlightedOption
                                                              .of(context) ==
                                                          index;
                                                  if (highlight) {
                                                    SchedulerBinding.instance
                                                        .addPostFrameCallback(
                                                            (Duration
                                                                timeStamp) {
                                                      Scrollable.ensureVisible(
                                                          context,
                                                          alignment: 0.5);
                                                    });
                                                  }
                                                  return Container(
                                                    color: highlight
                                                        ? appRed
                                                            .withOpacity(0.6)
                                                        : null,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            16.0),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item.itemName,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 17,
                                                                  color:
                                                                      appWhite),
                                                        ),
                                                        Text(
                                                          item.itemId,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 15,
                                                                  color:
                                                                      appWhite),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  optionsBuilder: (TextEditingValue
                                      expenseEditingTextValue) {
                                    if (expenseEditingTextValue.text == '') {
                                      return const Iterable<Item>.empty();
                                    }

                                    return _itemList.where((option) {
                                      return option.itemName
                                              .toLowerCase()
                                              .startsWith(
                                                  expenseEditingTextValue.text
                                                      .toLowerCase()) ||
                                          option.itemId
                                              .toLowerCase()
                                              .startsWith(
                                                  expenseEditingTextValue.text
                                                      .toLowerCase()) ||
                                          option.itemId.toLowerCase().contains(
                                              expenseEditingTextValue.text
                                                  .toLowerCase()) ||
                                          option.itemName
                                              .toLowerCase()
                                              .contains(expenseEditingTextValue
                                                  .text
                                                  .toLowerCase());
                                    });
                                  },
                                  onSelected: (Item value) {
                                    selectedItemToAdd = value;
                                    if (selectedItemToAdd != null) {
                                      _existingStockController.text =
                                          selectedItemToAdd!.stock.toString();
                                    }
                                    setInnerState(() {});
                                    setState(() {});
                                  },
                                );
                              }),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 16,
                        ),
                        _dialogTextField(
                          readOnly: true,
                          focusNode: _stockFocus,
                          label: 'Available Stock',
                          controller: _existingStockController,
                          textAlign: TextAlign.end,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          hintText: 'Stock',
                          onChanged: (val) {},
                          onEditingComplete: () {
                            _stockFocus.nextFocus();
                          },
                        ),
                        const SizedBox(
                          height: 16,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _minStockFocus,
                                label: 'Stock To Add',
                                textAlign: TextAlign.end,
                                controller: _additionalStockController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                hintText: 'Stock',
                                onChanged: (val) {
                                  setState(() {});
                                  setInnerState(() {});
                                },
                                onEditingComplete: () {
                                  _minStockFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Stock Quantity is Mandatory";
                                  } else if (selectedItemToAdd == null) {
                                    return 'Please Select The product';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Column(
                              children: [
                                InkWell(
                                  onTap: () {
                                    int count = int.tryParse(
                                            _additionalStockController.text) ??
                                        0;
                                    count = count + 1;
                                    _additionalStockController.text =
                                        count.toString();
                                    setState(() {});
                                    setInnerState(() {});
                                  },
                                  child: const Icon(
                                    Icons.expand_less,
                                    color: appWhite,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    int count = int.tryParse(
                                            _additionalStockController.text) ??
                                        0;
                                    if (count > 0) {
                                      count = count - 1;
                                      _additionalStockController.text =
                                          count.toString();
                                    }
                                    setState(() {});
                                    setInnerState(() {});
                                  },
                                  child: const Icon(
                                    Icons.expand_more,
                                    color: appWhite,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 16,
                        ),
                        if (selectedItemToAdd != null &&
                            selectedItemToAdd!.stock != null &&
                            _additionalStockController.text.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              color: Colors.green.withOpacity(0.15),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total New Stock',
                                  style: TextStyle(
                                      color: Colors.green, fontSize: 17),
                                ),
                                Text(
                                  (selectedItemToAdd!.stock! +
                                          (int.tryParse(
                                                  _additionalStockController
                                                      .text) ??
                                              0))
                                      .toString(),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                      fontSize: 17),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      _onCancelPressed(context);
                    },
                    child: const Text(
                      AppStrings.cancel,
                      style: TextStyle(color: greyDark),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (selectedItemToAdd == null) {
                        SnackBarHelper.showWarning(
                            context, 'No Part Selected/Invalid Part');
                      } else {
                        final totalStock = (selectedItemToAdd!.stock! +
                            (int.tryParse(_additionalStockController.text) ??
                                0));
                        _partsBloc.add(AddStockEvent(
                            item: selectedItemToAdd!, totalStock: totalStock));
                      }
                    },
                    child: addStockLoading
                        ? const CircularProgressIndicator(
                            color: appRed,
                          )
                        : const Text(
                            'Add Stock',
                            style: TextStyle(color: appRed),
                          ),
                  ),
                ],
              );
            });
          },
        );
      }),
    );
  }

  String _calculateItemTotal(String mrp, String discount, String gst) {
    return Utils.getItemDiscountedPriceWithGST(mrp, discount, gst);
  }

  String _calculateItemTotalStockValue(
      String mrp, String discount, int quantity) {
    return (((double.tryParse(Utils.getItemDiscountedPrice(
                  mrp,
                  discount,
                ))) ??
                0) *
            quantity)
        .toString();
  }

  String _calculatePurchaseTotal(String mrp, String gst) {
    return Utils.getItemPurchaseTotal(mrp, gst);
  }

  String _calculateStockTotal(
      String mrp, String discount, String quantity, String gst) {
    return ((double.tryParse(
                    Utils.getItemDiscountedPriceWithGST(mrp, discount, gst)) ??
                0) *
            (double.tryParse(quantity) ?? 0))
        .toStringAsFixed(2);
  }

  Future<dynamic> _showAddPartsDialog(BuildContext context) {
    _selectedDiscountPercentage = '%';
    String? selectedBrand;
    String? selectedCategory;
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          StatefulBuilder(builder: (context, StateSetter setInnerState) {
        return BlocConsumer<PartsBloc, PartsState>(
          listener: (context, state) {
            if (state is ItemExistsStatusState) {
              _itemExists = state.itemExists;
            }
            if (state is ItemCheckLoadingState) {
              _itemCheckLoading = state.isLoading;
            }
            setInnerState(() {});
          },
          builder: (context, state) {
            return StatefulBuilder(builder: (context, innerState) {
              return AlertDialog(
                title: const Text(
                  'Add New Part',
                  style: TextStyle(color: appWhite),
                ),
                backgroundColor: appBgColorLight,
                content: Container(
                  width: MediaQuery.of(context).size.width * 0.5,
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _partsFormkey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                autofocus: true,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                focusNode: _itemIdFocus,
                                label: 'Part Number',
                                controller: _itemIdTextController,
                                hintText: 'Part Number',
                                onChanged: (val) {
                                  _partsBloc.add(CheckIfItemExists(
                                    itemId: val,
                                  ));
                                },
                                onEditingComplete: () {
                                  _itemIdFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Product Code is Mandatory";
                                  }
                                  if (_itemExists) {
                                    return 'Product ID already Exists';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: _itemCheckLoading
                                  ? const CircularProgressIndicator(
                                      color: primaryColor,
                                      strokeWidth: 2,
                                    )
                                  : null,
                            ),
                            const SizedBox(
                              width: 8,
                            ),
                            Focus(
                              descendantsAreFocusable: false,
                              canRequestFocus: false,
                              child: TextButton(
                                autofocus: false,
                                onPressed: () {
                                  _itemIdTextController.text =
                                      Utils.generateProductId();
                                },
                                child: const Text(
                                  'Auto Generate',
                                  style: TextStyle(color: appRed),
                                ),
                              ),
                            )
                          ],
                        ),
                        _dialogTextField(
                          focusNode: _itemNameFocus,
                          label: 'Part Name',
                          controller: _itemNameTextController,
                          hintText: 'Part Name',
                          onChanged: (val) {},
                          onEditingComplete: () {
                            _itemNameFocus.nextFocus();
                          },
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return "Product Name is Mandatory";
                            }
                            return null;
                          },
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 125,
                                    child: Text(
                                      'Brand',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: appWhite),
                                    ),
                                  ),
                                  Expanded(
                                    child: LayoutBuilder(
                                        builder: (context, constraints) {
                                      return RawAutocomplete<String>(
                                        fieldViewBuilder: (context,
                                            textEditingController,
                                            focusNode,
                                            onFieldSubmitted) {
                                          return TextFormField(
                                            controller: textEditingController,
                                            focusNode: focusNode,
                                            onEditingComplete: () {
                                              onFieldSubmitted();
                                              selectedBrand =
                                                  textEditingController.text;
                                              _brandTextController.text =
                                                  Utils.parseString(
                                                      selectedBrand);
                                              focusNode.nextFocus();
                                            },
                                            onChanged: (val) {
                                              selectedBrand = val;
                                              _brandTextController.text =
                                                  Utils.parseString(
                                                      selectedBrand);
                                            },
                                            textInputAction:
                                                TextInputAction.next,
                                            cursorColor: appRed,
                                            style: const TextStyle(
                                                color: appWhite),
                                            decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 0,
                                                        horizontal: 8),
                                                hintStyle: const TextStyle(
                                                    color: appGreyMedium),
                                                border: OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: appWhite
                                                        .withOpacity(0.15),
                                                  ),
                                                ),
                                                focusedBorder:
                                                    const OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: appWhite,
                                                  ),
                                                ),
                                                fillColor:
                                                    appWhite.withOpacity(0.1),
                                                filled: true,
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: appWhite
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                                hintText: 'Enter Brand'),
                                          );
                                        },
                                        optionsBuilder: (TextEditingValue
                                            expenseEditingTextValue) {
                                          if (expenseEditingTextValue.text ==
                                              '') {
                                            return const Iterable<
                                                String>.empty();
                                          }

                                          return _brands.where((option) {
                                            return option
                                                .toLowerCase()
                                                .contains(
                                                    expenseEditingTextValue.text
                                                        .toLowerCase());
                                          });
                                        },
                                        optionsViewBuilder:
                                            (context, onSelected, options) {
                                          return Align(
                                            alignment: Alignment.topLeft,
                                            child: Material(
                                              elevation: 20,
                                              child: SizedBox(
                                                height: 52.0 * options.length,
                                                width:
                                                    constraints.biggest.width,
                                                child: ListView.builder(
                                                  padding: EdgeInsets.zero,
                                                  shrinkWrap: true,
                                                  itemCount: options.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    final item = options
                                                        .elementAt(index);
                                                    return InkWell(
                                                      onTap: () {
                                                        onSelected(item);
                                                      },
                                                      child: Builder(builder:
                                                          (BuildContext
                                                              context) {
                                                        final bool highlight =
                                                            AutocompleteHighlightedOption
                                                                    .of(context) ==
                                                                index;
                                                        if (highlight) {
                                                          SchedulerBinding
                                                              .instance
                                                              .addPostFrameCallback(
                                                                  (Duration
                                                                      timeStamp) {
                                                            Scrollable
                                                                .ensureVisible(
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
                                                                  .all(16.0),
                                                          child: Text(item),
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
                                          selectedBrand = value;
                                          _brandTextController.text =
                                              Utils.parseString(selectedBrand);
                                        },
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                            // Expanded(
                            //   child: _dialogTextField(
                            //     focusNode: _brandFocus,
                            //     label: 'Brand',
                            //     controller: _brandTextController,
                            //     hintText: 'Brand',
                            //     onChanged: (val) {},
                            //     onEditingComplete: () {
                            //       _brandFocus.nextFocus();
                            //     },
                            //   ),
                            // ),
                            const SizedBox(
                              width: 16,
                            ),
                            // Expanded(
                            //   child: _dialogTextField(
                            //     focusNode: _categoryFocus,
                            //     label: 'Category',
                            //     controller: _categoryTextController,
                            //     hintText: 'Category',
                            //     onEditingComplete: () {
                            //       _categoryFocus.nextFocus();
                            //     },
                            //     onChanged: (val) {},
                            //   ),
                            // ),
                            Expanded(
                              child: Row(
                                children: [
                                  const SizedBox(
                                    width: 125,
                                    child: Text(
                                      'Category',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: appWhite),
                                    ),
                                  ),
                                  Expanded(
                                    child: LayoutBuilder(
                                        builder: (context, constraints) {
                                      return RawAutocomplete<String>(
                                        fieldViewBuilder: (context,
                                            textEditingController,
                                            focusNode,
                                            onFieldSubmitted) {
                                          return TextFormField(
                                            controller: textEditingController,
                                            focusNode: focusNode,
                                            onEditingComplete: () {
                                              onFieldSubmitted();
                                              selectedCategory =
                                                  textEditingController.text;
                                              _categoryTextController.text =
                                                  Utils.parseString(
                                                      selectedCategory);
                                              focusNode.nextFocus();
                                            },
                                            onChanged: (val) {
                                              selectedCategory = val;
                                              _categoryTextController.text =
                                                  Utils.parseString(
                                                      selectedCategory);
                                            },
                                            textInputAction:
                                                TextInputAction.next,
                                            cursorColor: appRed,
                                            style: const TextStyle(
                                                color: appWhite),
                                            decoration: InputDecoration(
                                                contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 0,
                                                        horizontal: 8),
                                                hintStyle: const TextStyle(
                                                    color: appGreyMedium),
                                                border: OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: appWhite
                                                        .withOpacity(0.15),
                                                  ),
                                                ),
                                                focusedBorder:
                                                    const OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: appWhite,
                                                  ),
                                                ),
                                                fillColor:
                                                    appWhite.withOpacity(0.1),
                                                filled: true,
                                                enabledBorder:
                                                    OutlineInputBorder(
                                                  borderSide: BorderSide(
                                                    color: appWhite
                                                        .withOpacity(0.2),
                                                  ),
                                                ),
                                                hintText: 'Enter Category'),
                                          );
                                        },
                                        optionsBuilder: (TextEditingValue
                                            expenseEditingTextValue) {
                                          if (expenseEditingTextValue.text ==
                                              '') {
                                            return const Iterable<
                                                String>.empty();
                                          }

                                          return _category.where((option) {
                                            return option
                                                .toLowerCase()
                                                .contains(
                                                    expenseEditingTextValue.text
                                                        .toLowerCase());
                                          });
                                        },
                                        optionsViewBuilder:
                                            (context, onSelected, options) {
                                          return Align(
                                            alignment: Alignment.topLeft,
                                            child: Material(
                                              elevation: 20,
                                              child: SizedBox(
                                                height: 52.0 * options.length,
                                                width:
                                                    constraints.biggest.width,
                                                child: ListView.builder(
                                                  padding: EdgeInsets.zero,
                                                  shrinkWrap: true,
                                                  itemCount: options.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    final item = options
                                                        .elementAt(index);
                                                    return InkWell(
                                                      onTap: () {
                                                        onSelected(item);
                                                      },
                                                      child: Builder(builder:
                                                          (BuildContext
                                                              context) {
                                                        final bool highlight =
                                                            AutocompleteHighlightedOption
                                                                    .of(context) ==
                                                                index;
                                                        if (highlight) {
                                                          SchedulerBinding
                                                              .instance
                                                              .addPostFrameCallback(
                                                                  (Duration
                                                                      timeStamp) {
                                                            Scrollable
                                                                .ensureVisible(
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
                                                                  .all(16.0),
                                                          child: Text(item),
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
                                          selectedCategory = value;
                                          _categoryTextController.text =
                                              Utils.parseString(
                                                  selectedCategory);
                                        },
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        _dialogTextField(
                          focusNode: _descFocus,
                          label: 'Description',
                          controller: _descriptionTextController,
                          hintText: 'Description',
                          onChanged: (val) {},
                          onEditingComplete: () {
                            _descFocus.nextFocus();
                          },
                          minLines: 3,
                          maxLines: 3,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _stockFocus,
                                label: 'Opening Stock',
                                controller: _stockTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                hintText: 'Stock',
                                onChanged: (val) {
                                  _stockTotalPriceController.text =
                                      _calculateStockTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    val.trim(),
                                    _taxableTextController.text.trim(),
                                  );
                                  innerState(() {});
                                },
                                onEditingComplete: () {
                                  _stockFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Stock Quantity is Mandatory";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _minStockFocus,
                                label: 'Minimum Stock',
                                controller: _minStockTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                hintText: 'Stock',
                                onChanged: (val) {},
                                onEditingComplete: () {
                                  _minStockFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Min Stock is Mandatory";
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _mopFocus,
                                label: 'Purchase Price',
                                controller: _mopTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                hintText: '$currency Rate',
                                onChanged: (val) {},
                                onEditingComplete: () {
                                  _mopFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Purchase Price is Mandatory";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _hsnFocus,
                                label: 'HSN Code',
                                controller: _hsnTextController,
                                hintText: 'Code',
                                onEditingComplete: () {
                                  _hsnFocus.nextFocus();
                                },
                                onChanged: (val) {},
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _taxFocus,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                label: 'Purchase GST',
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                controller: _taxableTextController,
                                suffixIcon: const Icon(
                                  Icons.percent,
                                  size: 15,
                                  color: appRed,
                                ),
                                onChanged: (gst) {
                                  _itemTotalPriceController.text =
                                      _calculateItemTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                            .trim()
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    gst.trim(),
                                  );
                                  _stockTotalPriceController.text =
                                      _calculateStockTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                            .trim()
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    _stockTextController.text,
                                    gst.trim(),
                                  );
                                  setState(() {});
                                },
                                onEditingComplete: () {
                                  _taxFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val != null &&
                                      val.isNotEmpty &&
                                      (double.tryParse(val) ?? 0) > 100) {
                                    return "Maximum is 100%";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Expanded(
                              child: _dialogTextFieldWithDropDown(
                                focusNode: _discountFocus,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                label: 'Discount',
                                suffixIcon: const Icon(
                                  Icons.percent,
                                  size: 15,
                                  color: appRed,
                                ),
                                onEditingComplete: () {
                                  FocusScope.of(context)
                                      .requestFocus(_mrpFocus);
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                controller: _discountPercentageTextController,
                                dropdownValue: _selectedDiscountPercentage,
                                onDropDownSelected: (val) {
                                  _selectedDiscountPercentage = val;
                                  _itemTotalPriceController.text =
                                      _calculateItemTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                            .trim()
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    _taxableTextController.text.trim(),
                                  );
                                  _stockTotalPriceController.text =
                                      _calculateStockTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    _stockTextController.text,
                                    _taxableTextController.text.trim(),
                                  );
                                  innerState(() {});
                                  setState(() {});
                                },
                                onChanged: (val) {
                                  _itemTotalPriceController.text =
                                      _calculateItemTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? val
                                        : _getDiscountPercentageFromRate(
                                            val.trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    _taxableTextController.text.trim(),
                                  );
                                  _stockTotalPriceController.text =
                                      _calculateStockTotal(
                                    _mrpTextController.text.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? val
                                        : _getDiscountPercentageFromRate(
                                            val.trim(),
                                            _mrpTextController.text.trim(),
                                          ),
                                    _stockTextController.text,
                                    _taxableTextController.text.trim(),
                                  );
                                  setState(() {});
                                },
                                validator: (val) {
                                  if (val != null &&
                                      val.isNotEmpty &&
                                      _selectedDiscountPercentage == '%' &&
                                      (double.tryParse(val) ?? 0) > 100) {
                                    return "Maximum is 100%";
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _mrpFocus,
                                label: 'MRP',
                                controller: _mrpTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                hintText: '$currency Rate',
                                onChanged: (val) {
                                  _itemTotalPriceController.text =
                                      _calculateItemTotal(
                                    val.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            val.trim(),
                                          ),
                                    _taxableTextController.text.trim(),
                                  );
                                  _stockTotalPriceController.text =
                                      _calculateStockTotal(
                                    val.trim(),
                                    _selectedDiscountPercentage == '%'
                                        ? _discountPercentageTextController.text
                                        : _getDiscountPercentageFromRate(
                                            _discountPercentageTextController
                                                .text
                                                .trim(),
                                            val.trim(),
                                          ),
                                    _stockTextController.text,
                                    _taxableTextController.text.trim(),
                                  );
                                  innerState(() {});
                                  setState(() {});
                                },
                                onEditingComplete: () {
                                  _mrpFocus.nextFocus();
                                },
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "MRP is Mandatory";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Expanded(
                              child: _dialogTextField(
                                focusNode: _locationFocus,
                                label: 'Location',
                                controller: _locationTextController,
                                onChanged: (val) {},
                                onEditingComplete: () {},
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _dialogTextField(
                                textAlign: TextAlign.end,
                                readOnly: true,
                                label: 'Item Price',
                                controller: _itemTotalPriceController,
                                hintText: 'Item Price',
                                onChanged: (val) {},
                                onEditingComplete: () {},
                              ),
                            ),
                            const SizedBox(
                              width: 16,
                            ),
                            Expanded(
                              child: _dialogTextField(
                                textAlign: TextAlign.end,
                                readOnly: true,
                                label: 'Total Price',
                                controller: _stockTotalPriceController,
                                hintText: 'Total Price',
                                onChanged: (val) {},
                                onEditingComplete: () {},
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      _onCancelPressed(context);
                    },
                    child: const Text(
                      AppStrings.cancel,
                      style: TextStyle(color: greyDark),
                    ),
                  ),
                  TextButton(
                    onPressed: _onAddPressed,
                    child: const Text(
                      'Save',
                      style: TextStyle(color: appRed),
                    ),
                  ),
                ],
              );
            });
          },
        );
      }),
    );
  }

  bool get _hasNotEdited => !_canEdit && !_hasEdited;

  Widget _dialogTextField(
      {bool autofocus = true,
      FocusNode? focusNode,
      required String label,
      required TextEditingController controller,
      String? hintText,
      Function(String)? onChanged,
      Function()? onEditingComplete,
      AutovalidateMode? autovalidateMode,
      int? minLines,
      int? maxLines,
      Widget? suffixIcon,
      bool readOnly = false,
      List<TextInputFormatter>? inputFormatters,
      String? Function(String?)? validator,
      TextAlign textAlign = TextAlign.start}) {
    return Row(
      children: [
        SizedBox(
          width: 125,
          child: Text(
            label,
            style:
                const TextStyle(fontWeight: FontWeight.bold, color: appWhite),
          ),
        ),
        Expanded(
            child: TextFormField(
          textInputAction: TextInputAction.next,
          autovalidateMode: autovalidateMode,
          autofocus: autofocus,
          focusNode: focusNode,
          controller: controller,
          onChanged: onChanged,
          readOnly: readOnly,
          textAlign: textAlign,
          // minLines: minLines,
          // maxLines: maxLines,
          onEditingComplete: onEditingComplete,
          style: const TextStyle(color: appWhite),
          cursorColor: appRed,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: appGreyMedium),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: appWhite.withOpacity(0.15),
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(
                color: appWhite,
              ),
            ),
            fillColor: appWhite.withOpacity(0.1),
            filled: true,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: appWhite.withOpacity(0.2),
              ),
            ),
          ),
          inputFormatters: inputFormatters,
          validator: validator,
        )),
      ],
    );
  }

  Widget _dialogTextFieldWithDropDown({
    bool autofocus = true,
    FocusNode? focusNode,
    required String label,
    required TextEditingController controller,
    String? hintText,
    Function(String)? onChanged,
    Function()? onEditingComplete,
    AutovalidateMode? autovalidateMode,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    Function(String?)? onDropDownSelected,
    String? dropdownValue,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 125,
          child: Text(
            label,
            style:
                const TextStyle(fontWeight: FontWeight.bold, color: appWhite),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  textInputAction: TextInputAction.next,
                  autovalidateMode: autovalidateMode,
                  autofocus: autofocus,
                  focusNode: focusNode,
                  controller: controller,
                  onChanged: onChanged,

                  // minLines: minLines,
                  // maxLines: maxLines,
                  style: const TextStyle(color: appWhite),
                  onEditingComplete: onEditingComplete,
                  decoration: InputDecoration(
                    hintText: hintText,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: appWhite.withOpacity(0.15),
                      ),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(
                        color: appWhite,
                      ),
                    ),
                    fillColor: appWhite.withOpacity(0.1),
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: appWhite.withOpacity(0.2),
                      ),
                    ),
                  ),
                  inputFormatters: inputFormatters,
                  validator: validator,
                ),
              ),
              Expanded(
                child: AppDropdownInput<String?>(
                  getLabel: (val) => Utils.parseString(val),
                  fillColor: appBgColorLight,
                  hintText: 'Select',
                  iconEnabledColor: appWhite,
                  labelStyle: const TextStyle(color: appWhite),
                  dropdownColor: appGreyMedium,
                  style: const TextStyle(color: appWhite),
                  value: dropdownValue,
                  onChanged: onDropDownSelected,
                  options: _discountTypes,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPartsDetails(BuildContext context) {
    return Expanded(
      flex: 3,
      child: CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              Scrollbar(
                controller: _itemDetailsScrollBar,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _itemDetailsScrollBar,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _partDetailTextField(
                          readOnly: !_canEdit,
                          onChanged: (val) {
                            _setAsEdited();
                          },
                          controller: _itemIdEditTextController,
                          label: 'Part Number',
                          value: _selectedItem?.itemId),
                      _partDetailTextField(
                          readOnly: !_canEdit,
                          onChanged: (val) {
                            _setAsEdited();
                          },
                          controller: _itemNameEditTextController,
                          label: 'Part Name',
                          value: _selectedItem?.itemName),
                      Row(
                        children: [
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _brandEditTextController,
                                label: 'Brand',
                                value: _selectedItem?.brand),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _categoryEditTextController,
                                label: 'Category',
                                value: _selectedItem?.category),
                          ),
                        ],
                      ),
                      _partDetailTextField(
                          readOnly: !_canEdit,
                          onChanged: (val) {
                            _setAsEdited();
                          },
                          controller: _descriptionEditTextController,
                          label: 'Description',
                          value: _selectedItem?.description),
                      Row(
                        children: [
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: true,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _stockEditTextController,
                                label: 'Stock',
                                color: getStockColor(_selectedItem?.stock,
                                    _selectedItem?.minStock),
                                value: Utils.parseStringFromInt(
                                    _selectedItem?.stock)),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _minStockEditTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                label: 'Min Stock',
                                value: _selectedItem?.minStock.toString()),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _hsnEditTextController,
                                label: 'HSN Code',
                                value: _selectedItem?.hsnCode),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                controller: _mopEditTextController,
                                label: 'Purchase Price',
                                obscureText: !_isPurchasePriceVisible,
                                suffixIcon: IconButton(
                                    onPressed: () {
                                      _isPurchasePriceVisible =
                                          !_isPurchasePriceVisible;
                                      setState(() {});
                                    },
                                    icon: _isPurchasePriceVisible
                                        ? const Icon(
                                            Icons.visibility,
                                            color: appWhite,
                                          )
                                        : const Icon(Icons.visibility_off,
                                            color: appWhite)),
                                value: _selectedItem?.mop),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _taxableEditTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                label: 'Purchase GST %',
                                value: _selectedItem?.gst),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: true,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: TextEditingController(
                                    text: _calculatePurchaseTotal(
                                        _mopEditTextController.text,
                                        _taxableEditTextController.text
                                            .trim())),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                label: 'Purchase Total (incl GST)',
                                value: _selectedItem?.gst,
                                obscureText: !_isPurchaseTotalPriceVisible,
                                suffixIcon: IconButton(
                                    onPressed: () {
                                      _isPurchaseTotalPriceVisible =
                                          !_isPurchaseTotalPriceVisible;
                                      setState(() {});
                                    },
                                    icon: _isPurchaseTotalPriceVisible
                                        ? const Icon(
                                            Icons.visibility,
                                            color: appWhite,
                                          )
                                        : const Icon(Icons.visibility_off,
                                            color: appWhite))),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                controller: _mrpEditTextController,
                                label: 'MRP',
                                value: _selectedItem?.mrp),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller:
                                    _discountEditPercentageTextController,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r"[0-9.]")),
                                ],
                                label: 'Discount %',
                                value: _selectedItem?.discountPercentage),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: !_canEdit,
                                onChanged: (val) {
                                  _setAsEdited();
                                },
                                controller: _locationEditTextController,
                                label: 'Location',
                                value: _selectedItem?.location),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: true,
                                onChanged: (val) {},
                                controller: TextEditingController(
                                    text: _calculateItemTotal(
                                        _mrpEditTextController.text,
                                        _discountEditPercentageTextController
                                            .text,
                                        _taxableEditTextController.text
                                            .trim())),
                                label: 'Item Price',
                                value: _calculateItemTotal(
                                    _selectedItem?.mrp ?? '0',
                                    _selectedItem?.discountPercentage ?? '0',
                                    _selectedItem?.gst ?? '0')),
                          ),
                          Expanded(
                            child: _partDetailTextField(
                                readOnly: true,
                                onChanged: (val) {},
                                controller: TextEditingController(
                                    text: _calculateItemTotalStockValue(
                                        _mrpEditTextController.text,
                                        _discountEditPercentageTextController
                                            .text,
                                        _selectedItem?.stock ?? 0)),
                                label: 'Total Price',
                                value: _calculateItemTotalStockValue(
                                    _mrpEditTextController.text,
                                    _discountEditPercentageTextController.text,
                                    _selectedItem?.stock ?? 0)),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (_selectedItem != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    FloatingActionButton.extended(
                      backgroundColor: Colors.redAccent.shade200,
                      onPressed: () async {
                        final valid = await _showDeletePartDialog();
                        if (valid != null && valid && _selectedItem != null) {
                          _partsBloc
                              .add(DeletePartsEvent(item: _selectedItem!));
                        }
                        setState(() {});
                      },
                      icon: _canEdit
                          ? const Icon(Icons.done)
                          : const Icon(Icons.delete,color: Colors.white,),
                      label: _deleteLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text('Delete',style: TextStyle(color: Colors.white),),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    FloatingActionButton.extended(
                      backgroundColor:
                          _canEdit ? secondaryColor1 : primaryColor,
                      onPressed: () async {
                        if (_canEdit && _hasEdited) {
                          _canEdit = false;
                          _hasEdited = false;
                          _onUpdate();
                        } else if (_canEdit && !_hasEdited) {
                          _canEdit = false;
                          _hasEdited = false;
                        } else if (!_canEdit && !_hasEdited) {
                          final valid = await _showEditTransactionDialog();
                          if (valid != null && valid) {
                            _canEdit = true;
                          }
                        }
                        setState(() {});
                      },
                      icon: _canEdit
                          ? const Icon(Icons.done)
                          : const Icon(Icons.edit,color: Colors.white,),
                      label: _updateLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : _canEdit
                              ? const Text('Save')
                              : const Text('Edit',style: TextStyle(color: Colors.white)),
                    ),
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _showEditTransactionDialog() {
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
          return BlocConsumer<PartsBloc, PartsState>(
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
              if (state is PartsErrorState) {
                loading = false;
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'Edit This part?',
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
                                    _partsBloc.add(GetAdminPasswordEvent(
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
                          _partsBloc.add(GetAdminPasswordEvent(
                            adminPassword: adminPasswordController.text.trim(),
                          ));
                        }
                      },
                      child: const Text(
                        'Allow Edit',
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

  Future<bool?> _showDeletePartDialog() {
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
          return BlocConsumer<PartsBloc, PartsState>(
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
              if (state is PartsErrorState) {
                loading = false;
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'Delete This part?',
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
                          _partsBloc.add(GetAdminPasswordEvent(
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

  Color? getStockColor(int? stock, int? minStock) {
    if (stock != null && minStock != null && stock < minStock) {
      return Colors.red.withOpacity(0.2);
    } else {
      return null;
    }
  }

  Widget _partDetailTextField({
    required String label,
    required String? value,
    Color? color,
    bool readOnly = false,
    Function(String)? onChanged,
    required TextEditingController controller,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    bool obscureText = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: _formTextField(
        obscureText: obscureText,
        readOnly: readOnly,
        label: label,
        color: color,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        controller: controller,
        suffixIcon: suffixIcon,
      ),
    );
  }

  Widget _formTextField({
    bool autofocus = true,
    FocusNode? focusNode,
    required String label,
    required TextEditingController controller,
    String? hintText,
    Function(String)? onChanged,
    Function()? onEditingComplete,
    AutovalidateMode? autovalidateMode,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    Color? color,
    bool obscureText = false,
    required bool readOnly,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, color: appWhite),
        ),
        const SizedBox(
          height: 8,
        ),
        TextFormField(
          readOnly: readOnly,
          textInputAction: TextInputAction.next,
          autovalidateMode: autovalidateMode,
          autofocus: autofocus,
          focusNode: focusNode,
          controller: controller,
          obscureText: obscureText,
          onChanged: onChanged,
          style: const TextStyle(color: appWhite),
          // minLines: minLines,
          // maxLines: maxLines,
          onEditingComplete: onEditingComplete,
          decoration: InputDecoration(
            hintText: hintText,
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderSide: BorderSide(
                color: appWhite.withOpacity(0.15),
              ),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(
                color: appWhite,
              ),
            ),
            fillColor: color ?? appWhite.withOpacity(0.1),
            filled: true,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: appWhite.withOpacity(0.2),
              ),
            ),
          ),

          inputFormatters: inputFormatters,
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildAllPartsList(BuildContext context) {
    return Expanded(
      flex: 1,
      child: CardWidget(
        color: appWhite.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(4.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Parts List',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, color: appWhite),
                  ),
                  Row(
                    children: [
                      IconButton(
                          onPressed: () {
                            _partsListScrollController.animateTo(
                                _partsListScrollController
                                    .position.minScrollExtent,
                                curve: Curves.linear,
                                duration: const Duration(seconds: 1));
                          },
                          icon: const Icon(
                            Icons.arrow_drop_up,
                            color: appGreyLight,
                          )),
                      IconButton(
                          onPressed: () {
                            _partsListScrollController.animateTo(
                                _partsListScrollController
                                    .position.maxScrollExtent,
                                curve: Curves.linear,
                                duration: const Duration(seconds: 1));
                          },
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: appGreyLight,
                          ))
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                key: const PageStorageKey<String>('partsScrollPosition'),
                controller: _partsListScrollController,
                shrinkWrap: true,
                itemCount: _itemFilteredList.length,
                itemBuilder: (BuildContext context, int index) {
                  return GestureDetector(
                    onTap: () {
                      if (!_canEdit && !_hasEdited) {
                        _setSelectedItem(_itemFilteredList[index]);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: _selectedItem?.itemId ==
                                  _itemFilteredList[index].itemId
                              ? appWhite.withOpacity(0.1)
                              : null,
                          borderRadius: BorderRadius.circular(5)),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _itemFilteredList[index].itemName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: appWhite),
                            ),
                            Text(
                              _itemFilteredList[index].itemId,
                              style: const TextStyle(color: appWhite),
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
