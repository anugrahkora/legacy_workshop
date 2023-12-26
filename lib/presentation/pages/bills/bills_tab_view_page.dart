import 'dart:developer';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';
import 'package:legacy_workshop/presentation/pages/bills/widgets/heading_text_field.dart';
import 'package:legacy_workshop/presentation/pages/bills/widgets/table_text_field.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:searchfield/searchfield.dart';
import 'package:collection/collection.dart';

class BillsTabPage extends StatefulWidget {
  final Bill bill;

  const BillsTabPage({
    super.key,
    required this.bill,
  });

  @override
  State<BillsTabPage> createState() => _BillsTabPageState();
}

class _BillsTabPageState extends State<BillsTabPage> {
  late BillsBloc _billsBloc;
  FocusNode _addItemFocusNode = FocusNode();
  Bill? _bill;
  List<TableRow> _dataRows = [];
  List<Item> _itemsList = [];
  bool _itemsLoading = false;
  String? _userId;
  Key? _itemDropdownKey;
  DateTime? _selectedDate;
  Item? _selectedItemToAdd;
  late TextEditingController _dateTextEditingController;
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneNumberController =
      TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  final TextEditingController _billNumberController = TextEditingController();
  final TextEditingController _odometerReadingController =
      TextEditingController();
  final TextEditingController _itemDetailsController = TextEditingController();
  // ignore: prefer_final_fields
  List<double> _itemTotals = [];
  final List<String> _dataHeadings = [
    '',
    'Product Code',
    'Name',
    'Quantity',
    'MRP',
    'Discount %',
    'Item Total',
  ];
  List<List<TextEditingController>> _textEditingControllers = [[]];

  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(FetchItemListEvent());
    _bill = widget.bill;
    log(_bill!.toJson().toString());
    _selectedDate = _bill?.invoiceDate;
    _dateTextEditingController = TextEditingController(
        text: DateHelper.convertDateToString(_selectedDate));
    _billNumberController.text = Utils.parseString(_bill?.invoiceId);
    _customerNameController.text = Utils.parseString(_bill?.customerName);
    _customerPhoneNumberController.text =
        Utils.parseString(_bill?.customerMobile);
    _odometerReadingController.text = Utils.parseString(_bill?.odometerReading);
    _vehicleNumberController.text = Utils.parseString(_bill?.vehicleNumber);
    _buildDataRows();
    super.initState();
  }

  Bill? _fetchBillFromBloc(Bill bill) {
    return _billsBloc.bills
        .firstWhereOrNull((element) => element.invoiceId == bill.invoiceId);
  }

  _generateTextControllers() {
    final bill = _fetchBillFromBloc(widget.bill);
    if (bill != null && bill.items != null) {
      _textEditingControllers = List.generate(bill.items!.length, (index) {
        _itemTotals.add(0);
        return [
          TextEditingController(text: bill.items![index].itemId),
          TextEditingController(text: bill.items![index].itemName),
          TextEditingController(
              text: Utils.parseStringFromInt(bill.items![index].qty)),
          TextEditingController(text: bill.items![index].mrp),
          TextEditingController(text: bill.items![index].discountPercentage),
          TextEditingController(
              text: Utils.getItemTotal(
                  bill.items![index].qty, bill.items![index].mrp)),
        ];
      });
    }
    _calculateItemTotal();
  }

  _saveBill() {
    _calculateItemTotal();
    if (_bill != null) {
      // log(Utils.getSubTotal(_itemTotals));
      final billToSave = _bill!.copyWith(
        userId: _userId,
        invoiceDate: _selectedDate,
        customerMobile: _customerPhoneNumberController.text.trim(),
        vehicleNumber: _vehicleNumberController.text.trim(),
        customerName: _customerNameController.text.trim(),
        odometerReading: _odometerReadingController.text.trim(),
        billGeneratedBy: _userId,
        items: _getItems(_bill!.items),
        subTotal: Utils.getSubTotal(_itemTotals),
        transactionType: 'Cash',
        grandTotal: Utils.getSubTotal(_itemTotals),
      );

      _billsBloc.add(SaveBillDataEvent(
        bill: billToSave,
      ));
    }
  }

  _calculateItemTotal() {
    if (_textEditingControllers.isNotEmpty && _itemTotals.isNotEmpty) {
      _textEditingControllers.forEachIndexed((index, textEditingControllers) {
        textEditingControllers[5].text =
            Utils.getItemTotalWithDiscountPercentage(
                textEditingControllers[2].text,
                textEditingControllers[3].text,
                textEditingControllers[4].text);
        _itemTotals[index] =
            double.tryParse(textEditingControllers[5].text) ?? 0;
      });
    }
  }

  List<Item> _getItems(List<Item>? items) {
    List<Item> data = [];

    if (items != null && items.isNotEmpty) {
      for (var index = 0; index < items.length; ++index) {
        data.add(
          Item(
              itemId: _textEditingControllers[index][0].text,
              itemName: _textEditingControllers[index][1].text,
              qty: Utils.parseIntFromString(
                  _textEditingControllers[index][2].text),
              mrp: double.tryParse(_textEditingControllers[index][3].text) !=
                      null
                  ? double.tryParse(_textEditingControllers[index][3].text)!
                      .toStringAsFixed(2)
                  : _textEditingControllers[index][3].text,
              discountPercentage: _textEditingControllers[index][4].text),
        );
      }
    }

    return data;
  }

  _buildDataRows() {
    _generateTextControllers();

    _itemTotals.add(0);

    final bill = _fetchBillFromBloc(widget.bill);

    if (bill != null && bill.items != null) {
      _dataRows = List.generate(bill.items!.length, (index) {
        return TableRow(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: Color.fromARGB(255, 196, 196, 196),
                ),
              ),
            ),
            children: [
              TableCell(
                  verticalAlignment: TableCellVerticalAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8),
                    child: SizedBox(
                      child: Text(
                        "${index + 1}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  )),
              TableCell(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                  child: SearchField<Item>(
                    searchStyle: const TextStyle(fontWeight: FontWeight.w500),
                    controller: _textEditingControllers[index][0],
                    autovalidateMode: AutovalidateMode.always,
                    searchInputDecoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                        border: InputBorder.none,
                        fillColor: bgColor,
                        filled: true),
                    onSuggestionTap: (searchItem) {
                      if (searchItem.item != null) {
                        _billsBloc.add(UpdateAddedBillItem(
                            newItem: searchItem.item!,
                            oldItem: bill.items![index]));
                      }
                    },
                    maxSuggestionsInViewPort: 7,
                    onSearchTextChanged: (searchEntry) {
                      return _itemsList
                          .where((element) =>
                              element.itemName
                                  .toLowerCase()
                                  .contains(searchEntry) ||
                              element.itemId
                                  .toLowerCase()
                                  .contains(searchEntry))
                          .map((e) => SearchFieldListItem<Item>(
                                e.itemName,
                                item: e,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.itemId,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList();
                    },
                    itemHeight: 72,
                    suggestions: _itemsList
                        .map(
                          (e) => SearchFieldListItem<Item>(
                            e.itemName,
                            item: e,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.itemId,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              TableCell(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                  child: SearchField<Item>(
                    searchStyle: const TextStyle(fontWeight: FontWeight.w500),
                    controller: _textEditingControllers[index][1],
                    autovalidateMode: AutovalidateMode.always,
                    searchInputDecoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                        border: InputBorder.none,
                        fillColor: bgColor,
                        filled: true),
                    onSuggestionTap: (searchItem) {
                      if (searchItem.item != null) {
                        _billsBloc.add(UpdateAddedBillItem(
                            newItem: searchItem.item!,
                            oldItem: bill.items![index]));
                      }
                    },
                    maxSuggestionsInViewPort: 7,
                    onSearchTextChanged: (searchEntry) {
                      return _itemsList
                          .where((element) =>
                              element.itemName
                                  .toLowerCase()
                                  .contains(searchEntry) ||
                              element.itemId
                                  .toLowerCase()
                                  .contains(searchEntry))
                          .map((e) => SearchFieldListItem<Item>(
                                e.itemName,
                                item: e,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.itemName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ))
                          .toList();
                    },
                    itemHeight: 72,
                    suggestions: _itemsList
                        .map(
                          (e) => SearchFieldListItem<Item>(
                            e.itemName,
                            item: e,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.itemName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              tableTextField(
                controller: _textEditingControllers[index][2],
                onChanged: (quantity) {
                  _saveBill();
                },
                onEditingComplete: () {
                  _saveBill();
                },
              ),
              tableTextField(
                controller: _textEditingControllers[index][3],
                onChanged: (price) {
                  _saveBill();
                },
                onEditingComplete: () {
                  _saveBill();
                },
              ),
              tableTextField(
                controller: _textEditingControllers[index][4],
                onChanged: (discount) {
                  _saveBill();
                },
                onEditingComplete: () {
                  _saveBill();
                },
              ),
              tableTextField(
                controller: _textEditingControllers[index][5],
                onChanged: (total) {
                  _saveBill();
                },
                isReadOnly: true,
                onEditingComplete: () {
                  _saveBill();
                },
              ),
              // TableCell(
              //     child: Padding(
              //   padding: const EdgeInsets.symmetric(vertical: 8),
              //   child: IconButton(
              //     icon: const Icon(
              //       Icons.close,
              //       color: greyLight,
              //     ),
              //     onPressed: () {
              //       _billsBloc.add(OnDeleteItemEvent(
              //         item: bill.items![index],
              //       ));
              //     },
              //   ),
              // ))
            ]);
      });
    }
    _saveBill();
  }

  void _billsListener(BuildContext context, BillsState state) {
    if (state is NewItemAddedToBillState) {
      _bill = state.bill;
      _buildDataRows();
      _selectedItemToAdd = null;
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is BillDataSavedState) {
      _bill = state.bill;
      _selectedItemToAdd = null;
      _calculateItemTotal();
    }
    if (state is ItemListFetchedState) {
      _itemsList = state.items;

      if (_itemsList
              .firstWhereOrNull((element) => element.itemId == 'Others') ==
          null) {
        _itemsList.add(Item(itemId: 'Others', itemName: 'Others'));
      }
    }
    if (state is ItemListLoadingState) {
      _itemsLoading = state.isLoading;
    }
    if (state is BillClearedState) {
      _bill = state.bill;
      _dataRows = [];
      _itemTotals = [];
      _selectedItemToAdd = null;
    }

    if (state is BillsSavedState) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const CircleAvatar(
                backgroundColor: secondaryColor1,
                radius: 56,
                child: Icon(
                  Icons.done,
                  size: 36,
                  color: secondaryColor,
                )),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text(
                    AppMessages.clearSavedBillMessages[1],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(AppMessages.clearSavedBillMessages[2]),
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
                  AppStrings.clear,
                  style: TextStyle(color: greyDark),
                ),
                onPressed: () {
                  _billsBloc.add(ClearBillEvent());
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }
    if (state is AddedItemUpdatedState) {
      _bill = state.updatedBill;
      _buildDataRows();
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is BillItemRemovedState) {
      _bill = state.bill;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BillsBloc, BillsState>(
      listener: _billsListener,
      bloc: _billsBloc,
      builder: (context, state) {
        return _buildBody(context);
      },
    );
  }

  void _onEnterPressed() {
    if (_selectedItemToAdd != null) {
      _billsBloc.add(AddNewItemToBillEvent(bill: _bill!, items: [
        Item(
          itemId: _selectedItemToAdd!.itemId,
          itemName: _selectedItemToAdd!.itemName,
          mrp: _selectedItemToAdd!.mrp,
          qty: 1,
          gst: _selectedItemToAdd!.gst,
          discountPercentage: _selectedItemToAdd!.discountPercentage,
        )
      ]));
    } else {
      if (_itemDetailsController.text.isNotEmpty) {
        _selectedItemToAdd = _itemsList.firstWhereOrNull((element) =>
            element.itemName
                .toLowerCase()
                .contains(_itemDetailsController.text) ||
            element.itemId.toLowerCase().contains(_itemDetailsController.text));
        _itemDetailsController.text = _selectedItemToAdd?.itemName ?? '';
      }
    }
  }

  Widget _buildBody(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            () {
          _onEnterPressed();
        },
        const SingleActivator(LogicalKeyboardKey.keyP, control: true):
            () async {
          await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext context) {
              return StatefulBuilder(builder: (context, snapshot) {
                return AlertDialog(
                  title: const Text('Print Receipt?'),
                  content: const SingleChildScrollView(
                    child: ListBody(
                      children: <Widget>[
                        Text("This Action Will Save and Print The bill"),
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
                        Navigator.pop(context, false);
                      },
                    ),
                    TextButton(
                      child: const Text(
                        AppStrings.print,
                        style: TextStyle(color: greyDark),
                      ),
                      onPressed: () {
                        Navigator.pop(context, true);
                      },
                    ),
                  ],
                );
              });
            },
          ).then((print) {
            if (print != null && print) {
              _billsBloc.add(PrintBillEvent());
            }
          });
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: secondaryColor,
          bottomSheet: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  color: primaryColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(
                            color: secondaryColor,
                            fontSize: 27.0,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(
                        width: 16.0,
                      ),
                      Text(
                          Utils.getSubTotal(
                            _itemTotals,
                          ),
                          style: const TextStyle(
                              color: secondaryColor,
                              fontSize: 27.0,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            // physics: const NeverScrollableScrollPhysics(),
            children: [
              _headingSection(context),
              _addItemSection(context),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Table(
                        columnWidths: const {
                          0: FlexColumnWidth(0.2),
                          1: FlexColumnWidth(2),
                          2: FlexColumnWidth(2),
                          3: FlexColumnWidth(0.7),
                        },
                        children: [
                          TableRow(
                              decoration: const BoxDecoration(
                                color: bgColor,
                              ),
                              children: [
                                ..._dataHeadings
                                    .map(
                                      (headings) => TableCell(
                                          child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          headings,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w500),
                                        ),
                                      )),
                                    )
                                    .toList()
                              ]),
                          ..._dataRows,
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                            "$currency ${Utils.getSubTotal(_itemTotals)}",
                            style: const TextStyle(
                                fontSize: 21.0, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 72.0,
              )
            ],
          ),
        ),
      ),
    );
  }

  Container _addItemSection(BuildContext context) {
    return Container(
      color: bgColor,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          const SizedBox(
            width: 72.0,
            child: Text(
              'Item',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: SearchField<Item>(
                autofocus: true,
                focusNode: _addItemFocusNode,
                controller: _itemDetailsController,
                autovalidateMode: AutovalidateMode.always,
                searchInputDecoration: InputDecoration(
                  hintText: AppStrings.itemCodeName,
                  isDense: true,
                  fillColor: Colors.white,
                  filled: true,
                  focusColor: Colors.white,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      8,
                    ),
                  ),
                ),
                onSuggestionTap: (searchItem) {
                  _selectedItemToAdd = searchItem.item;
                },
                maxSuggestionsInViewPort: 7,
                onSearchTextChanged: (searchEntry) {
                  return _itemsList
                      .where((element) =>
                          element.itemName
                              .toLowerCase()
                              .contains(searchEntry) ||
                          element.itemId.toLowerCase().contains(searchEntry))
                      .map((e) => SearchFieldListItem<Item>(
                            e.itemName,
                            item: e,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    e.itemName,
                                    style: const TextStyle(
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    e.itemId,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ))
                      .toList();
                },
                suggestionItemDecoration:
                    const BoxDecoration(color: greyLightest),
                itemHeight: 72,
                suggestions: _itemsList
                    .map(
                      (e) => SearchFieldListItem<Item>(
                        e.itemName,
                        item: e,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e.itemName,
                                style: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                e.itemId,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          MaterialButton(
            padding: const EdgeInsets.all(16.0),
            color: primaryColor,
            onPressed: () {
              if (_selectedItemToAdd != null) {
                _billsBloc.add(AddNewItemToBillEvent(bill: _bill!, items: [
                  Item(
                    itemId: _selectedItemToAdd!.itemId,
                    itemName: _selectedItemToAdd!.itemName,
                    mrp: _selectedItemToAdd!.mrp,
                    qty: 1,
                    gst: _selectedItemToAdd!.gst,
                    discountPercentage: _selectedItemToAdd!.discountPercentage,
                  )
                ]));
              }
            },
            child: const Row(
              children: [
                Icon(
                  Icons.add,
                  color: secondaryColor,
                ),
                Text(
                  'Add',
                  style: TextStyle(color: secondaryColor),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Row _headingSection(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              headingTextField(
                  label: 'Customer',
                  hintText: 'Name',
                  controller: _customerNameController,
                  onChanged: (val) {
                    _saveBill();
                  },
                  onEditingComplete: () {
                    _saveBill();
                  }),
              headingTextField(
                  label: 'Customer',
                  hintText: 'Mobile Number',
                  controller: _customerPhoneNumberController,
                  onChanged: (val) {
                    _saveBill();
                  },
                  onEditingComplete: () {
                    _saveBill();
                  }),
              headingTextField(
                  label: 'Vehicle',
                  hintText: 'Reg Number',
                  controller: _vehicleNumberController,
                  onChanged: (val) {
                    _saveBill();
                  },
                  onEditingComplete: () {
                    _saveBill();
                  }),
            ],
          ),
        ),
        const SizedBox(
          width: 56.0,
        ),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(
                    width: 8.0,
                  ),
                  const SizedBox(
                    width: 72.0,
                    child: Text(
                      'Date',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        controller: _dateTextEditingController,
                        onChanged: (val) {
                          _saveBill();
                        },
                        onEditingComplete: () {
                          _saveBill();
                        },
                        onTap: () async {
                          FocusScope.of(context).requestFocus(FocusNode());

                          _selectedDate = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate ?? DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime(2100));
                          _dateTextEditingController.text =
                              DateHelper.convertDateToString(_selectedDate);
                          _saveBill();
                        },
                        decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8),
                            border: OutlineInputBorder(),
                            hintText: 'Date'),
                      ),
                    ),
                  ),
                ],
              ),
              headingTextField(
                  isReadOnly: true,
                  label: 'Bill Number',
                  hintText: 'Bill Number',
                  controller: _billNumberController),
              headingTextField(
                label: 'Odometer Reading',
                hintText: 'Kms',
                controller: _odometerReadingController,
                onChanged: (val) {
                  _saveBill();
                },
                onEditingComplete: () {
                  _saveBill();
                },
              ),
            ],
          ),
        )
      ],
    );
  }
}
