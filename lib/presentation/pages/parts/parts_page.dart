// ignore_for_file: prefer_final_fields

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_event.dart';
import 'package:legacy_workshop/presentation/blocs/parts_bloc/parts_state.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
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
  final TextEditingController _taxableTextController = TextEditingController();
  final TextEditingController _mrpTextController = TextEditingController();
  final TextEditingController _itemNameTextController = TextEditingController();
  final TextEditingController _descriptionTextController =
      TextEditingController();
  final TextEditingController _discountPercentageTextController =
      TextEditingController();
  final TextEditingController _stockTextController = TextEditingController();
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
  final TextEditingController _marginEditTextController =
      TextEditingController();
  final TextEditingController _locationEditTextController =
      TextEditingController();

  final TextEditingController _partsSearchTextController =
      TextEditingController();
  final FocusNode _itemIdFocus = FocusNode();
  final FocusNode _itemNameFocus = FocusNode();
  final FocusNode _taxFocus = FocusNode();
  final FocusNode _descFocus = FocusNode();
  final FocusNode _mrpFocus = FocusNode();
  final FocusNode _discountFocus = FocusNode();
  final FocusNode _stockFocus = FocusNode();
  final FocusNode _brandFocus = FocusNode();
  final FocusNode _categoryFocus = FocusNode();
  final FocusNode _hsnFocus = FocusNode();
  final FocusNode _mopFocus = FocusNode();
  final FocusNode _marginFocus = FocusNode();
  final FocusNode _locationFocus = FocusNode();
  ScrollController _partsListScrollController = ScrollController();
  bool _itemExists = false;
  bool _itemCheckLoading = false;
  int _partsTraversalIndex = 0;
  bool _canEdit = false;
  bool _hasEdited = false;
  bool _updateLoading = false;
  String? _selectedDiscountPercentage;
  List<String> _discountTypes = ['Percentage', 'Amount'];
  @override
  void initState() {
    _partsBloc = BlocProvider.of<PartsBloc>(context);
    _partsBloc.add(FetchPartsListEvent());
    _taxableTextController.text = defaultGst;

    super.initState();
  }

  void _setSelectedItem(Item item) {
    _selectedItem = item;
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
    setState(() {});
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

  void _partsListener(BuildContext context, PartsState state) {
    if (state is PartsListFetchedState) {
      _itemList = state.parts;
      _itemFilteredList = _itemList;
      if (_itemList.isNotEmpty) {
        _setSelectedItem(_itemList.first);
      }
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
  }

  void _setAsEdited() {
    _hasEdited = true;
    setState(() {});
  }

  void _onAddPressed() {
    if (_partsFormkey.currentState!.validate()) {
      _partsBloc.add(
        AddNewPartEvent(
          newItem: Item(
            itemId: _itemIdTextController.text.toUpperCase().trim(),
            itemName: _itemNameTextController.text.trim(),
            stock: Utils.parseIntFromString(_stockTextController.text.trim()),
            mrp: _mrpTextController.text.trim(),
            discountPercentage: _discountPercentageTextController.text.trim(),
            gst: _taxableTextController.text.trim(),
            margin: _marginTextController.text.trim(),
            mop: _mopTextController.text.trim(),
            description: _descriptionTextController.text.trim(),
            hsnCode: _hsnTextController.text.trim(),
            brand: _brandTextController.text.trim(),
            category: _categoryTextController.text.trim(),
            location: _locationTextController.text.trim(),
          ),
        ),
      );
    }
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

    _stockTextController.clear();
    _discountPercentageTextController.clear();
    _brandTextController.clear();
    _categoryTextController.clear();
    _locationTextController.clear();
  }

  void _onUpdate() {
    if (_selectedItem != null) {
      final newItem = Item(
        itemId: _selectedItem!.itemId,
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
      );
      _partsBloc.add(UpdateItemEvent(item: newItem));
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
          'Parts',
          style: TextStyle(
            color: primaryColor,
          ),
        ),
      ),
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

                      _partsSearchTextController.text = _selectedItem!.itemName;
                      setState(() {});
                    } else {
                      _partsTraversalIndex = 0;
                    }
                  }
                },
                const SingleActivator(LogicalKeyboardKey.arrowDown): () async {
                  log('1');
                  if (!_canEdit && !_hasEdited) {
                    if (_itemFilteredList.isNotEmpty) {
                      final maxIndex = _itemFilteredList.length;
                      log('Max index $maxIndex');
                      log('Traversal index $_partsTraversalIndex');

                      if (_partsTraversalIndex < maxIndex - 1) {
                        _partsTraversalIndex = _partsTraversalIndex + 1;
                        log('Traversal index updated $_partsTraversalIndex');
                        _setSelectedItem(
                            _itemFilteredList[_partsTraversalIndex]);
                        _partsSearchTextController.text =
                            _selectedItem!.itemName;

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
                        _partsSearchTextController.text =
                            _selectedItem!.itemName;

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
                                _taxableTextController.text = defaultGst;
                                _itemExists = false;
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => StatefulBuilder(builder:
                                      (context, StateSetter setInnerState) {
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
                                        return StatefulBuilder(
                                            builder: (context, innerState) {
                                          return Dialog(
                                            child: Container(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.5,
                                              padding: const EdgeInsets.all(16),
                                              child: Form(
                                                  key: _partsFormkey,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceEvenly,
                                                    children: [
                                                      const Text(
                                                        'Add New Part',
                                                        style: TextStyle(
                                                            fontSize: 21),
                                                      ),
                                                      const SizedBox(
                                                        height: 16,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child:
                                                                _dialogTextField(
                                                              autofocus: true,
                                                              autovalidateMode:
                                                                  AutovalidateMode
                                                                      .onUserInteraction,
                                                              focusNode:
                                                                  _itemIdFocus,
                                                              label:
                                                                  'Part Code',
                                                              controller:
                                                                  _itemIdTextController,
                                                              hintText:
                                                                  'Part Code',
                                                              onChanged: (val) {
                                                                _partsBloc.add(
                                                                    CheckIfItemExists(
                                                                  itemId: val,
                                                                ));
                                                              },
                                                              onEditingComplete:
                                                                  () {
                                                                _itemIdFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val ==
                                                                        null ||
                                                                    val.isEmpty) {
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
                                                                    color:
                                                                        primaryColor,
                                                                    strokeWidth:
                                                                        2,
                                                                  )
                                                                : null,
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Focus(
                                                            descendantsAreFocusable:
                                                                false,
                                                            canRequestFocus:
                                                                false,
                                                            child: TextButton(
                                                              autofocus: false,
                                                              onPressed: () {
                                                                _itemIdTextController
                                                                        .text =
                                                                    Utils
                                                                        .generateProductId();
                                                              },
                                                              child: const Text(
                                                                'Auto Generate',
                                                                style: TextStyle(
                                                                    color:
                                                                        primaryColor),
                                                              ),
                                                            ),
                                                          )
                                                        ],
                                                      ),
                                                      _dialogTextField(
                                                        focusNode:
                                                            _itemNameFocus,
                                                        label: 'Part Name',
                                                        controller:
                                                            _itemNameTextController,
                                                        hintText: 'Part Name',
                                                        onChanged: (val) {},
                                                        onEditingComplete: () {
                                                          _itemNameFocus
                                                              .nextFocus();
                                                        },
                                                        validator: (val) {
                                                          if (val == null ||
                                                              val.isEmpty) {
                                                            return "Product Name is Mandatory";
                                                          }
                                                          return null;
                                                        },
                                                      ),
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _brandFocus,
                                                              label: 'Brand',
                                                              controller:
                                                                  _brandTextController,
                                                              hintText: 'Brand',
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _brandFocus
                                                                    .nextFocus();
                                                              },
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 16,
                                                          ),
                                                          Expanded(
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _categoryFocus,
                                                              label: 'Category',
                                                              controller:
                                                                  _categoryTextController,
                                                              hintText:
                                                                  'Category',
                                                              onEditingComplete:
                                                                  () {
                                                                _categoryFocus
                                                                    .nextFocus();
                                                              },
                                                              onChanged:
                                                                  (val) {},
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      _dialogTextField(
                                                        focusNode: _descFocus,
                                                        label: 'Description',
                                                        controller:
                                                            _descriptionTextController,
                                                        hintText: 'Description',
                                                        onChanged: (val) {},
                                                        onEditingComplete: () {
                                                          _descFocus
                                                              .nextFocus();
                                                        },
                                                        minLines: 3,
                                                        maxLines: 3,
                                                      ),
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _stockFocus,
                                                              label:
                                                                  'Opening Stock',
                                                              controller:
                                                                  _stockTextController,
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .digitsOnly
                                                              ],
                                                              hintText: 'Stock',
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _stockFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val ==
                                                                        null ||
                                                                    val.isEmpty) {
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
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _hsnFocus,
                                                              label: 'HSN Code',
                                                              controller:
                                                                  _hsnTextController,
                                                              hintText: 'Code',
                                                              onEditingComplete:
                                                                  () {
                                                                _hsnFocus
                                                                    .nextFocus();
                                                              },
                                                              onChanged:
                                                                  (val) {},
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _mopFocus,
                                                              label:
                                                                  'Purchase Price',
                                                              controller:
                                                                  _mopTextController,
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .digitsOnly
                                                              ],
                                                              hintText:
                                                                  '$currency Rate',
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _mopFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val ==
                                                                        null ||
                                                                    val.isEmpty) {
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
                                                            child:
                                                                _dialogTextField(
                                                              autovalidateMode:
                                                                  AutovalidateMode
                                                                      .onUserInteraction,
                                                              focusNode:
                                                                  _marginFocus,
                                                              label: 'Margin',
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .digitsOnly
                                                              ],
                                                              controller:
                                                                  _marginTextController,
                                                              suffixIcon:
                                                                  const Icon(
                                                                Icons.percent,
                                                                size: 15,
                                                                color:
                                                                    primaryColor,
                                                              ),
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _marginFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val !=
                                                                        null &&
                                                                    val
                                                                        .isNotEmpty &&
                                                                    double.parse(
                                                                            val) >
                                                                        100) {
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
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _mrpFocus,
                                                              label:
                                                                  'Sale Price',
                                                              controller:
                                                                  _mrpTextController,
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .digitsOnly
                                                              ],
                                                              hintText:
                                                                  '$currency Rate',
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _mrpFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val ==
                                                                        null ||
                                                                    val.isEmpty) {
                                                                  return "Sale Price is Mandatory";
                                                                }
                                                                return null;
                                                              },
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 16,
                                                          ),
                                                          Expanded(
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _discountFocus,
                                                              autovalidateMode:
                                                                  AutovalidateMode
                                                                      .onUserInteraction,
                                                              label: 'Discount',
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .digitsOnly
                                                              ],
                                                              suffixIcon:
                                                                  const Icon(
                                                                Icons.percent,
                                                                size: 15,
                                                                color:
                                                                    primaryColor,
                                                              ),
                                                              controller:
                                                                  _discountPercentageTextController,
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _discountFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val !=
                                                                        null &&
                                                                    val
                                                                        .isNotEmpty &&
                                                                    double.parse(
                                                                            val) >
                                                                        100) {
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
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _taxFocus,
                                                              autovalidateMode:
                                                                  AutovalidateMode
                                                                      .onUserInteraction,
                                                              label: 'GST',
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .digitsOnly
                                                              ],
                                                              controller:
                                                                  _taxableTextController,
                                                              suffixIcon:
                                                                  const Icon(
                                                                Icons.percent,
                                                                size: 15,
                                                                color:
                                                                    primaryColor,
                                                              ),
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {
                                                                _taxFocus
                                                                    .nextFocus();
                                                              },
                                                              validator: (val) {
                                                                if (val !=
                                                                        null &&
                                                                    val
                                                                        .isNotEmpty &&
                                                                    double.parse(
                                                                            val) >
                                                                        100) {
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
                                                            child:
                                                                _dialogTextField(
                                                              focusNode:
                                                                  _locationFocus,
                                                              label: 'Location',
                                                              controller:
                                                                  _locationTextController,
                                                              onChanged:
                                                                  (val) {},
                                                              onEditingComplete:
                                                                  () {},
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Align(
                                                        alignment: Alignment
                                                            .centerRight,
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .end,
                                                          children: [
                                                            TextButton(
                                                              onPressed: () {
                                                                _onCancelPressed(
                                                                    context);
                                                              },
                                                              child: const Text(
                                                                AppStrings
                                                                    .cancel,
                                                                style: TextStyle(
                                                                    color:
                                                                        greyLight),
                                                              ),
                                                            ),
                                                            TextButton(
                                                              onPressed:
                                                                  _onAddPressed,
                                                              child: const Text(
                                                                  'Save'),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  )),
                                            ),
                                          );
                                        });
                                      },
                                    );
                                  }),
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
              ),
            ),
          );
        },
      ),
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
      List<TextInputFormatter>? inputFormatters,
      String? Function(String?)? validator}) {
    return Row(
      children: [
        SizedBox(
          width: 125,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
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
          // minLines: minLines,
          // maxLines: maxLines,
          onEditingComplete: onEditingComplete,
          decoration: InputDecoration(
              hintText: hintText,
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              fillColor: bgColor,
              filled: true),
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
  }) {
    return Row(
      children: [
        SizedBox(
          width: 125,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold),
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
          // minLines: minLines,
          // maxLines: maxLines,
          onEditingComplete: onEditingComplete,
          decoration: InputDecoration(
            hintText: hintText,
            border: InputBorder.none,
            fillColor: bgColor,
            filled: true,
            suffixIcon: DropdownButtonHideUnderline(
              child: DropdownButton(
                alignment: Alignment.centerRight,
                value: _selectedDiscountPercentage,
                onChanged: onDropDownSelected,
                items: _discountTypes
                    .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        value,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          inputFormatters: inputFormatters,
          validator: validator,
        )),
      ],
    );
  }

  Widget _buildPartsDetails(BuildContext context) {
    return Expanded(
      flex: 3,
      child: CardWidget(
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _partDetailTextField(
                        readOnly: true,
                        controller: _itemIdEditTextController,
                        label: 'Part Code',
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
                              readOnly: !_canEdit,
                              onChanged: (val) {
                                _setAsEdited();
                              },
                              controller: _stockEditTextController,
                              label: 'Stock',
                              color: getStockColor(_selectedItem?.stock),
                              value: Utils.parseStringFromInt(
                                  _selectedItem?.stock)),
                        ),
                        Expanded(
                          child: _partDetailTextField(
                              readOnly: !_canEdit,
                              onChanged: (val) {
                                _setAsEdited();
                              },
                              controller: _locationEditTextController,
                              label: 'Shelf Number',
                              value: _selectedItem?.location),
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
                              controller: _mopEditTextController,
                              label: 'MOP',
                              value: _selectedItem?.mop),
                        ),
                        Expanded(
                          child: _partDetailTextField(
                              readOnly: !_canEdit,
                              onChanged: (val) {
                                _setAsEdited();
                              },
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
                              controller: _marginEditTextController,
                              label: 'Margin',
                              value: _selectedItem?.margin),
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
                              controller: _discountEditPercentageTextController,
                              label: 'Discount %',
                              value: _selectedItem?.discountPercentage),
                        ),
                        Expanded(
                          child: _partDetailTextField(
                              readOnly: !_canEdit,
                              onChanged: (val) {
                                _setAsEdited();
                              },
                              controller: _taxableEditTextController,
                              label: 'GST %',
                              value: _selectedItem?.gst),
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
                  ],
                ),
              ),
              FloatingActionButton(
                backgroundColor: _canEdit ? secondaryColor1 : primaryColor,
                onPressed: () {
                  if (_canEdit && _hasEdited) {
                    _canEdit = false;
                    _hasEdited = false;
                    _onUpdate();
                  } else if (_canEdit && !_hasEdited) {
                    _canEdit = false;
                    _hasEdited = false;
                  } else if (!_canEdit && !_hasEdited) {
                    _canEdit = true;
                  }
                  setState(() {});
                },
                child: _updateLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                    : Icon(_hasEdited ? Icons.done : Icons.edit),
              )
            ],
          ),
        ),
      ),
    );
  }

  Color getStockColor(int? stock) {
    if (stock != null && stock < 3) {
      return Colors.red.withOpacity(0.2);
    } else if (stock != null && stock > 3 && stock < 15) {
      return Colors.amber.withOpacity(0.2);
    } else if (stock != null && stock > 15) {
      return Colors.green.withOpacity(0.2);
    } else {
      return bgColor;
    }
  }

  Widget _partDetailTextField({
    required String label,
    required String? value,
    Color? color,
    bool readOnly = false,
    Function(String)? onChanged,
    required TextEditingController controller,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: _formTextField(
        readOnly: readOnly,
        label: label,
        color: color,
        onChanged: onChanged,
        controller: controller,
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
    required bool readOnly,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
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
          onChanged: onChanged,
          // minLines: minLines,
          // maxLines: maxLines,
          onEditingComplete: onEditingComplete,
          decoration: InputDecoration(
              hintText: hintText,
              suffixIcon: suffixIcon,
              border: InputBorder.none,
              fillColor: color ?? bgColor,
              filled: true),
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
                    onTap: () {
                      if (!_canEdit && !_hasEdited) {
                        _setSelectedItem(_itemFilteredList[index]);
                      }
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
