// ignore_for_file: prefer_final_fields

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
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/pages/bills/widgets/heading_text_field.dart';
import 'package:legacy_workshop/presentation/pages/bills/widgets/table_text_field.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/input_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:searchfield/searchfield.dart';
import 'package:uuid/uuid.dart';
// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';

class BillsPage extends StatefulWidget {
  const BillsPage({super.key});

  @override
  State<BillsPage> createState() => _BillsPageState();
}

class _BillsPageState extends State<BillsPage> {
  late BillsBloc _billsBloc;
  var uuid = const Uuid();
  List<Bill> _bills = [];
  List<Widget> _tabs = [];
  List<Widget> _tabView = [];
  bool _isSaveLoading = false;
  bool _isLoading = false;
  bool _isPrinting = false;
  bool _amountReceived = false;
  bool _partialPayment = false;
  int _selectedBillIndex = 0;
  Bill? _selectedBill;
  List<Employee> _employeeList = [];
  List<List<TextEditingController>> _itemTotalControllers = [];
  List<TextEditingController> _partialAmountControllers = [];
  List<Item> _itemsList = [];
  String? _paymentMode;
  final FocusNode _customerNameFocus = FocusNode();
  final FocusNode _customerMobileFocus = FocusNode();
  final FocusNode _vehicleNumberFocus = FocusNode();
  final FocusNode _odometerFocus = FocusNode();
  int tapCount = 0;
  final List<String> _dataHeadings = [
    '',
    'Product Code',
    'Name',
    'Quantity',
    'Mrp $currency',
    'Discount %',
    'Item Total',
    ''
  ];
  List<PartialPayment> _partialPayments = [];
  Item? _selectedItemToAdd;
  final FocusNode _addItemFocusNode = FocusNode();
  final FocusNode _tenderCashFocusNode = FocusNode();
  final FocusNode _balanceDueFocusNode = FocusNode();
  Set<PhysicalKeyboardKey> _keyEvents = {};
  final TextEditingController _otherNameController = TextEditingController();
  final TextEditingController _roundOffController = TextEditingController();
  final TextEditingController _grandTotalController = TextEditingController();
  final TextEditingController _cashController = TextEditingController();
  final TextEditingController _tenderCashController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _balanceDueController = TextEditingController();
  final TextEditingController _partialBalanceController =
      TextEditingController();
  Employee? _selectedEmployee;
  List<Item?> _selectedItemsToAddList = [];
  String _itemTotal = '0';
  List<List<double>> _itemTotals = [];
  List<List<TableRow>> _dataRows = [];
  List<FocusNode> _focusNodes = [];
  bool _printerCheckLoading = false;
  bool _isPrinterConnected = false;
  String? _connectedPrinter;
  final FocusNode _keyBoardFocusNode = FocusNode();
  final TextEditingController _itemDetailsController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerMobileController =
      TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  final TextEditingController _odometerController = TextEditingController();
  final TextEditingController _invoiceDateController = TextEditingController();
  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(InitialiseBillsEvent());
    _billsBloc.add(ChangeSelectedBillIndex(index: 0));
    _billsBloc.add(FetchAllEmployeeEvent());
    _billsBloc.add(FetchDefaultBillGeneratorEvent());
    _billsBloc.add(FetchItemListEvent());
    _billsBloc.add(CheckDefaultPrinterAvailable());

    super.initState();
  }

  _generateTabs() {
    _tabs = List.generate(
      _bills.length,
      (index) {
        return Tab(
            icon: Text(
          "Bill ${(index + 1).toString()}",
          style: const TextStyle(color: primaryColor),
        ));
      },
    );
    setState(() {});
  }

  _generateTabView() {
    // _bills.forEach((element) {
    //   log(element.toJson().toString());
    // });
    _itemTotalControllers = _buildItemTotalTextFields();
    _itemTotals = _generateItemTotalsList();

    _dataRows = _buildDataRows();

    _tabView = List.generate(
      _bills.length,
      (index) {
        if (_bills[index].transactionCompleted) {
          return Padding(
            padding:
                const EdgeInsets.only(left: 64, right: 64, top: 12, bottom: 72),
            child: DottedBorder(
              borderType: BorderType.RRect,
              color: primaryColor,
              dashPattern: const [6, 6],
              radius: const Radius.circular(8),
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(12)),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.4,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Previous Bill',
                        style: TextStyle(
                          fontSize: 21,
                          color: primaryColor,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Bill Amount',
                            style: TextStyle(
                              fontSize: 24,
                              color: greyDark,
                            ),
                          ),
                          Text(
                            Utils.parseString(
                              _bills[index].grandTotal,
                            ),
                            style: const TextStyle(
                                fontSize: 24,
                                color: greyDark,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tender Cash',
                            style: TextStyle(
                              fontSize: 24,
                              color: greyDark,
                            ),
                          ),
                          Text(
                            Utils.parseString(
                              _bills[index].tenderCash,
                            ),
                            style: const TextStyle(
                                fontSize: 24,
                                color: greyDark,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(
                        thickness: 2,
                      ),
                      if (_bills[index].balanceDue != null &&
                          (double.tryParse(_bills[index].balanceDue!) ?? 0) >
                              0) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Balance Due',
                              style: TextStyle(
                                fontSize: 24,
                                color: greyDark,
                              ),
                            ),
                            Text(
                              Utils.parseString(
                                _bills[index].balanceDue,
                              ),
                              style: const TextStyle(
                                  fontSize: 24,
                                  color: greyDark,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                      if (_bills[index].balance != null &&
                          !(double.tryParse(_bills[index].balance!) ?? 0)
                              .isNegative)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Balance',
                              style: TextStyle(
                                fontSize: 27,
                                color: greyDark,
                              ),
                            ),
                            Text(
                              Utils.parseString(
                                _bills[index].balance,
                              ),
                              style: const TextStyle(
                                  fontSize: 24,
                                  color: greyDark,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        )
                    ],
                  ),
                ),
              ),
            ),
          );
        } else {
          return _buildBody(
            context,
            itemTotal: index.toString(),
            dataRows: _dataRows[index],
          );
        }
      },
    );
    _saveBill();
    setState(() {});
  }

  List<List<double>> _generateItemTotalsList() {
    return List.generate(_bills.length, (billIndex) {
      if (_bills[billIndex].items != null &&
          _bills[billIndex].items!.isNotEmpty) {
        return List.generate(
          _bills[billIndex].items!.length,
          (index) {
            return Utils.getItemTotalWithDiscountPercentageDouble(
                Utils.parseStringFromInt(_bills[billIndex].items![index].qty),
                _bills[billIndex].items![index].mrp,
                _bills[billIndex].items![index].discountPercentage);
          },
        );
      } else {
        return [];
      }
    });
  }

  List<List<TextEditingController>> _buildItemTotalTextFields() {
    return List.generate(
      _bills.length,
      (billIndex) {
        if (_bills[billIndex].items != null &&
            _bills[billIndex].items!.isNotEmpty) {
          return List.generate(
            _bills[billIndex].items!.length,
            (index) {
              return TextEditingController(
                  text: Utils.getItemTotalWithDiscountPercentage(
                      Utils.parseStringFromInt(
                          _bills[billIndex].items![index].qty),
                      _bills[billIndex].items![index].mrp,
                      _bills[billIndex].items![index].discountPercentage));
            },
          );
        } else {
          return [];
        }
      },
    );
  }

  List<List<TableRow>> _buildDataRows() {
    return List.generate(_bills.length, (billIndex) {
      if (_bills[billIndex].items != null &&
          _bills[billIndex].items!.isNotEmpty) {
        return List.generate(_bills[billIndex].items!.length, (index) {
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
                _bills[billIndex].items?[index].itemId == AppStrings.others
                    ? tableTextField(
                        isReadOnly: true,
                        controller: TextEditingController(
                            text: _bills[billIndex].items?[index].itemId),
                        onChanged: null,
                        onEditingComplete: null,
                      )
                    : TableCell(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8),
                          child: SearchField<Item>(
                            searchStyle:
                                const TextStyle(fontWeight: FontWeight.w500),
                            controller: TextEditingController(
                                text: _bills[billIndex].items![index].itemId),
                            autovalidateMode: AutovalidateMode.always,
                            searchInputDecoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 8),
                                border: InputBorder.none,
                                fillColor: bgColor,
                                filled: true),
                            onSuggestionTap: (searchItem) {
                              if (searchItem.item != null) {
                                _billsBloc.add(UpdateAddedBillItem(
                                    newItem: searchItem.item!,
                                    oldItem: _bills[billIndex].items![index]));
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
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                e.itemId,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                _bills[billIndex].items?[index].itemId == AppStrings.others
                    ? tableTextField(
                        controller: _otherNameController,
                        onChanged: (name) {
                          _bills[billIndex].items![index].itemName = name;
                          _saveBill();
                        },
                        onEditingComplete: () {
                          _saveBill();
                        },
                      )
                    : TableCell(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8),
                          child: SearchField<Item>(
                            searchStyle:
                                const TextStyle(fontWeight: FontWeight.w500),
                            controller: TextEditingController(
                                text: _bills[billIndex].items![index].itemName),
                            autovalidateMode: AutovalidateMode.always,
                            searchInputDecoration: const InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0, horizontal: 8),
                                border: InputBorder.none,
                                fillColor: bgColor,
                                filled: true),
                            onSuggestionTap: (searchItem) {
                              if (searchItem.item != null) {
                                _billsBloc.add(
                                  UpdateAddedBillItem(
                                      newItem: searchItem.item!,
                                      oldItem: _bills[billIndex].items![index]),
                                );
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
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                e.itemName,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                tableTextField(
                  textAlign: TextAlign.end,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  controller: TextEditingController(
                    text: Utils.parseStringFromInt(
                        _bills[billIndex].items![index].qty),
                  ),
                  onChanged: (quantity) {
                    _bills[billIndex].items![index].qty =
                        int.tryParse(quantity);
                    _saveBill();
                  },
                  onEditingComplete: () {
                    _saveBill();
                  },
                ),
                tableTextField(
                  textAlign: TextAlign.end,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
                  ],
                  controller: TextEditingController(
                      text: _bills[billIndex].items![index].mrp),
                  onChanged: (mrp) {
                    _bills[billIndex].items![index].mrp = mrp;
                    _saveBill();
                  },
                  onEditingComplete: () {
                    _saveBill();
                  },
                ),
                tableTextField(
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
                  ],
                  textAlign: TextAlign.end,
                  controller: TextEditingController(
                      text: _bills[billIndex].items![index].discountPercentage),
                  onChanged: (discount) {
                    if ((double.tryParse(discount) ?? 0) > 100) {
                      SnackBarHelper.showWarning(
                          context, 'Discount cannot be greater than 100%');
                    } else {
                      _bills[billIndex].items![index].discountPercentage =
                          discount;
                      _saveBill();
                    }
                  },
                  onEditingComplete: () {
                    _saveBill();
                  },
                ),
                tableTextField(
                  textAlign: TextAlign.end,
                  controller: _itemTotalControllers[billIndex][index],
                  onChanged: (total) {
                    // _saveBill();
                  },
                  isReadOnly: true,
                  onEditingComplete: () {
                    // _saveBill();
                  },
                ),
                TableCell(
                    child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: greyLight,
                    ),
                    onPressed: () {
                      _billsBloc.add(OnDeleteItemEvent(
                        item: _bills[billIndex].items![index],
                      ));
                    },
                  ),
                ))
              ]);
        });
      } else {
        return [];
      }
    });
  }

  _calculateItemTotal() {
    if (_bills[_selectedBillIndex].items != null &&
        _bills[_selectedBillIndex].items!.isNotEmpty &&
        _itemTotals.isNotEmpty &&
        _itemTotalControllers.isNotEmpty) {
      for (var index = 0;
          index < _bills[_selectedBillIndex].items!.length;
          ++index) {
        if (_itemTotalControllers[_selectedBillIndex].isNotEmpty) {
          _itemTotalControllers[_selectedBillIndex][index].text =
              Utils.getItemTotalWithDiscountPercentage(
                  Utils.parseStringFromInt(
                      _bills[_selectedBillIndex].items![index].qty),
                  _bills[_selectedBillIndex].items![index].mrp,
                  _bills[_selectedBillIndex].items![index].discountPercentage);
          _itemTotals[_selectedBillIndex][index] =
              Utils.getItemTotalWithDiscountPercentageDouble(
                  Utils.parseStringFromInt(
                      _bills[_selectedBillIndex].items![index].qty),
                  _bills[_selectedBillIndex].items![index].mrp,
                  _bills[_selectedBillIndex].items![index].discountPercentage);
        }
      }
    }
    setState(() {});
  }

  _saveBill() {
    _calculateItemTotal();

    final billToSave = _bills[_selectedBillIndex].copyWith(
      billGeneratedBy: _selectedEmployee?.employeeName,
      items: _getItems(_bills[_selectedBillIndex].items),
      subTotal: Utils.getSubTotal(_itemTotals[_selectedBillIndex]),
      discountPercentage: _bills[_selectedBillIndex].discountPercentage,
      grandTotal: _grandTotalController.text,
      roundoff: _roundOffController.text,
      cash: _grandTotalController.text,
      tenderCash: _tenderCashController.text,
      balance: _balanceController.text,
      paymentMode: _partialPayment ? null : _paymentMode,
      transactionType: AppStrings.sales,
      balanceDue: _balanceDueController.text.trim(),
      paidAmount: _calculatePaidAmount(_tenderCashController.text.trim()),
      isPartiallyPaid: _partialPayment,
      partialPayments: _partialPayments,
      discount: _calculateTotalDiscount(_bills[_selectedBillIndex].items),
    );
    // log(billToSave.toJson().toString());

    _billsBloc.add(SaveBillDataEvent(
      bill: billToSave,
    ));
  }

  String _calculateTotalDiscount(List<Item>? items) {
    double discount = 0;
    if (items != null) {
      for (var item in items) {
        final actualPrice = double.tryParse(item.mrp ?? '0') ?? 0;

        final discountedPrice = double.tryParse(Utils.getItemDiscountedPrice(
                item.mrp, item.discountPercentage)) ??
            0;
        if (actualPrice > discountedPrice) {
          final diff = actualPrice - discountedPrice;

          discount = discount + diff;
        }
      }
    }
    return discount.toStringAsFixed(2);
  }

  String _calculatePaidAmount(String amount) {
    String res = amount;
    double tenderCash = double.tryParse(amount) ?? 0;
    double grandTotal = double.tryParse(_grandTotalController.text) ?? 0;

    if (tenderCash > grandTotal) {
      res = _grandTotalController.text;
    }
    return res;
  }

  List<Item> _getItems(List<Item>? items) {
    List<Item> data = [];

    if (items != null && items.isNotEmpty) {
      for (var index = 0; index < items.length; ++index) {
        data.add(
          Item(
            itemId: items[index].itemId,
            itemName: items[index].itemName,
            qty: items[index].qty,
            mrp: items[index].mrp,
            mop: items[index].mop,
            hsnCode: items[index].hsnCode,
            discountPercentage: items[index].discountPercentage,
          ),
        );
      }
    }

    return data;
  }

  void _onEnterPressed() {
    if (_selectedItemToAdd != null && _selectedBill != null) {
      if (_selectedItemToAdd!.itemId == AppStrings.others) {
        _billsBloc.add(AddNewItemToBillEvent(bill: _selectedBill!, items: [
          Item(
            itemId: AppStrings.others,
            itemName: _otherNameController.text,
            mrp: _selectedItemToAdd!.mrp,
            qty: 1,
            mop: _selectedItemToAdd!.mop,
            gst: _selectedItemToAdd!.gst,
            discountPercentage: _selectedItemToAdd!.discountPercentage,
            hsnCode: _selectedItemToAdd!.hsnCode,
          )
        ]));
      } else {
        _billsBloc.add(AddNewItemToBillEvent(bill: _selectedBill!, items: [
          Item(
            itemId: _selectedItemToAdd!.itemId,
            itemName: _selectedItemToAdd!.itemName,
            mrp: _selectedItemToAdd!.mrp,
            qty: 1,
            mop: _selectedItemToAdd!.mop,
            gst: _selectedItemToAdd!.gst,
            discountPercentage: _selectedItemToAdd!.discountPercentage,
            hsnCode: _selectedItemToAdd!.hsnCode,
          )
        ]));
      }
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
    _otherNameController.clear();
    setState(() {});
  }

  void _billsListener(BuildContext context, BillsState state) {
    if (state is NewBillAddedState) {
      _bills = state.bills;

      _generateTabs();
      _generateTabView();
    }
    if (state is NewItemAddedToBillState) {
      _bills = state.bills;
      _selectedBill = state.bill;
      _customerNameController.text =
          Utils.parseString(_selectedBill?.customerName);
      _customerMobileController.text =
          Utils.parseString(_selectedBill?.customerMobile);
      _vehicleNumberController.text =
          Utils.parseString(_selectedBill?.vehicleNumber);
      _invoiceDateController.text =
          DateHelper.convertDateToString(_selectedBill?.invoiceDate);
      _odometerController.text =
          Utils.parseString(_selectedBill?.odometerReading);
      _generateTabView();
      _selectedItemToAdd = null;
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is BillIndexChangedState) {
      _selectedBill = state.bill;
      _customerNameController.text =
          Utils.parseString(_selectedBill?.customerName);
      _customerMobileController.text =
          Utils.parseString(_selectedBill?.customerMobile);
      _vehicleNumberController.text =
          Utils.parseString(_selectedBill?.vehicleNumber);
      _invoiceDateController.text =
          DateHelper.convertDateToString(_selectedBill?.invoiceDate);
      _odometerController.text =
          Utils.parseString(_selectedBill?.odometerReading);
    }
    if (state is BillsSavingLoadingState) {
      _isSaveLoading = state.isLoading;
    }
    if (state is BillDataSavedState) {
      _bills = state.bills;
    }

    if (state is BillsErrorState) {
      SnackBarHelper.showErrorDynamic(context, state.message, state.error);
    }
    if (state is BillClearedState) {
      _selectedBillIndex = state.newBillIndex;
      _bills = state.bills;
      _billsBloc.add(ChangeSelectedBillIndex(index: _selectedBillIndex));
      _clearValues();
      _grandTotalController.clear();
      _generateTabs();
      _generateTabView();
    }
    if (state is BillsInitialisedState) {
      _bills = state.bills;

      if (_bills.isNotEmpty) {
        _selectedBill = _bills.first;
        _customerNameController.text =
            Utils.parseString(_selectedBill?.customerName);
        _customerMobileController.text =
            Utils.parseString(_selectedBill?.customerMobile);
        _vehicleNumberController.text =
            Utils.parseString(_selectedBill?.vehicleNumber);
        _invoiceDateController.text =
            DateHelper.convertDateToString(_selectedBill?.invoiceDate);
        _odometerController.text =
            Utils.parseString(_selectedBill?.odometerReading);
        _grandTotalController.text =
            Utils.parseString(_selectedBill?.grandTotal);
        _tenderCashController.text =
            Utils.parseString(_selectedBill?.tenderCash);
        _balanceController.text = Utils.parseString(_selectedBill?.balance);
        _balanceDueController.text =
            Utils.parseString(_selectedBill?.balanceDue);
      }

      _generateTabs();
      _generateTabView();
      _isLoading = false;
    }
    if (state is BillsLoadingState) {
      _isLoading = state.isLoading;
    }
    if (state is EmployeeFetchedState) {
      _employeeList = state.employees;
      _selectedEmployee = _employeeList.firstWhereOrNull(
          (element) => element.employeeId == state.defaultEmployee.employeeId);
    }
    if (state is BillGeneratorSetState) {
      _selectedEmployee = state.employee;
    }
    if (state is DefaultEmployeeFetchedState) {
      _selectedEmployee = _employeeList.firstWhereOrNull(
          (element) => element.employeeId == state.employee.employeeId);
    }
    if (state is BillPrintedSuccessState) {
      _bills = state.bills;
      _selectedBill = state.bill;
      _generateTabView();
      _billsBloc.add(SaveBillEvent());
      // context.pop();
    }
    if (state is PrintingLoadingState) {
      _isPrinting = state.isLoading;
      if (_isPrinting) {
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return const AlertDialog(
              title: CircleAvatar(
                backgroundColor: secondaryColor,
                radius: 56,
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              ),
            );
          },
        );
      }
      if (!_isPrinting) {
        context.pop();
      }
    }
    if (state is BillItemRemovedState) {
      _bills = state.bills;
      _generateTabs();
      _generateTabView();
    }
    if (state is ItemListFetchedState) {
      _itemsList = state.items;

      if (_itemsList
              .firstWhereOrNull((element) => element.itemId == 'Others') ==
          null) {
        _itemsList.add(Item(itemId: 'Others', itemName: 'Others'));
      }
    }
    if (state is NewItemAddedToBillState) {
      _buildDataRows();

      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is AddedItemUpdatedState) {
      _selectedBill = state.updatedBill;
      _generateTabView();
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is DefaultPrinterAvailableCheckingState) {
      _printerCheckLoading = state.isLoading;
    }
    if (state is DefaultPrinterStatusState) {
      _isPrinterConnected = state.isAvailable;
      _connectedPrinter = state.name;
    }

    setState(() {});
  }

  void _calculateRoundOffs() {
    _roundOffController.text =
        ((double.tryParse(_bills[_selectedBillIndex].subTotal ?? '0') ?? 0)
                    .floorToDouble() -
                (double.tryParse(_bills[_selectedBillIndex].subTotal ?? '0') ??
                    0))
            .abs()
            .toStringAsFixed(2);

    _grandTotalController.text =
        (((double.tryParse(_bills[_selectedBillIndex].subTotal ?? '0') ?? 0) -
                ((double.tryParse(_roundOffController.text) ?? 0))))
            .toStringAsFixed(2);

    _cashController.text = _grandTotalController.text;
    _saveBill();
  }

  void _calculateBalance() {
    double cash = double.tryParse(_grandTotalController.text) ?? 0;
    double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;

    _balanceController.text = (tenderCash - cash).toStringAsFixed(2);
    _saveBill();
  }

  void _calculateBalanceDue() {
    double cash = double.tryParse(_grandTotalController.text) ?? 0;
    double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;
    if ((cash - tenderCash).isNegative) {
      _balanceDueController.text = '0';
    } else {
      _balanceDueController.text = (cash - tenderCash).toStringAsFixed(2);
    }
    _saveBill();
  }

  void _clearValues() {
    _cashController.clear();

    _tenderCashController.clear();
    _balanceController.clear();
    _balanceDueController.clear();
    _partialBalanceController.clear();
    _partialAmountControllers.clear();
    _partialPayments = [];
    _amountReceived = false;
    _partialPayment = false;
    _paymentMode = 'Cash';
  }

  List<String> _getPartialPaymentModes() {
    List<String> res = [];
    res.addAll(AppLists.paymentMode);
    if (_partialPayments.isNotEmpty) {
      for (var element in _partialPayments) {
        res.remove(element.paymentMode);
      }
    }
    return res;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_keyBoardFocusNode);
      },
      child: KeyboardListener(
        autofocus: true,
        focusNode: _keyBoardFocusNode,
        onKeyEvent: (keyEvent) async {
          if (keyEvent is KeyDownEvent) {
            if (keyEvent.physicalKey == PhysicalKeyboardKey.controlLeft) {
              _keyEvents.add(PhysicalKeyboardKey.controlLeft);
            } else if (keyEvent.physicalKey ==
                PhysicalKeyboardKey.controlRight) {
              _keyEvents.add(PhysicalKeyboardKey.controlRight);
            } else if (keyEvent.physicalKey == PhysicalKeyboardKey.keyP) {
              if (_keyEvents.contains(PhysicalKeyboardKey.controlLeft) ||
                  _keyEvents.contains(PhysicalKeyboardKey.controlRight)) {
                if (_bills[_selectedBillIndex].items == null ||
                    _bills[_selectedBillIndex].items!.isEmpty) {
                  SnackBarHelper.showWarning(context, 'No Items Added');
                  return;
                }
                _calculateRoundOffs();
                _clearValues();
                await _showPrintPopup(context).then((print) {
                  if (print != null && print) {
                    _billsBloc.add(PrintBillEvent());
                  }
                });
                _keyEvents.clear();
              }
            }
          }
        },
        child: BlocConsumer<BillsBloc, BillsState>(
          listener: _billsListener,
          bloc: _billsBloc,
          builder: (context, state) {
            return _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Row(
                    children: [
                      Expanded(
                        child: DefaultTabController(
                          length: _bills.length,
                          child: Scaffold(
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
                                                _itemTotals.isNotEmpty
                                                    ? _itemTotals[
                                                        _selectedBillIndex]
                                                    : []),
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
                            backgroundColor: secondaryColor,
                            appBar: AppBar(
                              backgroundColor: secondaryColor,
                              elevation: 0,
                              title: const Text(
                                AppStrings.bills,
                                style: TextStyle(
                                  color: primaryColor,
                                ),
                              ),
                              bottom: TabBar(
                                tabs: _tabs,
                                onTap: (index) {
                                  _billsBloc.add(
                                      ChangeSelectedBillIndex(index: index));
                                  _selectedBillIndex = index;
                                  setState(() {});
                                },
                                padding: const EdgeInsets.all(0),
                              ),
                            ),
                            body: SafeArea(
                              child: Column(
                                children: [
                                  _headingSection(
                                    context,
                                    customerName: _customerNameController,
                                    onCustomerNameChanged: (name) {
                                      _bills[_selectedBillIndex].customerName =
                                          name;
                                      _saveBill();
                                    },
                                    customerNumber: _customerMobileController,
                                    onCustomerNumberChanged: (number) {
                                      _bills[_selectedBillIndex]
                                          .customerMobile = number;
                                      _saveBill();
                                    },
                                    vehicleNumber: _vehicleNumberController,
                                    onVehicleNumberChanged: (reg) {
                                      _bills[_selectedBillIndex].vehicleNumber =
                                          reg;
                                      _saveBill();
                                    },
                                    dateText: _invoiceDateController,
                                    billNumber: TextEditingController(
                                        text: _selectedBill?.invoiceId),
                                    odometerReading: _odometerController,
                                    onOdometerChanged: (odo) {
                                      _bills[_selectedBillIndex]
                                          .odometerReading = odo;
                                      _saveBill();
                                    },
                                    onDateSelected: () async {
                                      FocusScope.of(context)
                                          .requestFocus(FocusNode());

                                      _bills[_selectedBillIndex].invoiceDate =
                                          await showDatePicker(
                                                  context: context,
                                                  initialDate: DateTime.now(),
                                                  firstDate: DateTime(1900),
                                                  lastDate: DateTime(2100)) ??
                                              DateTime.now();
                                      _invoiceDateController.text =
                                          DateHelper.convertDateToString(
                                              _bills[_selectedBillIndex]
                                                  .invoiceDate);
                                      _saveBill();
                                    },
                                  ),
                                  _addItemSectionNew(
                                    context,
                                  ),
                                  if (_tabView.isNotEmpty)
                                    Expanded(
                                      child: _tabView[_selectedBillIndex],
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.1,
                        color: secondaryColor,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 8, left: 16),
                                  child: Text('Bill Generated By'),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.all(8),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide:
                                            BorderSide(color: greyLight),
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(4.0)),
                                      ),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<Employee>(
                                        hint: const Text("Select"),
                                        alignment: Alignment.center,
                                        value: _selectedEmployee,
                                        elevation: 16,
                                        onChanged: (value) {
                                          _selectedEmployee = value;
                                          if (_selectedEmployee != null) {
                                            _billsBloc.add(
                                                UpdateBillGeneratorEvent(
                                                    employee:
                                                        _selectedEmployee!));
                                          }
                                          setState(() {});
                                        },
                                        items: _employeeList
                                            .map((emp) => DropdownMenuItem(
                                                  value: emp,
                                                  child: Text(emp.employeeName,
                                                      style: const TextStyle()),
                                                ))
                                            .toList(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 36,
                            ),
                            GestureDetector(
                              onTap: () async {
                                _billsBloc.add(
                                  AddNewBillsEvent(),
                                );
                              },
                              child: const PrimaryCard(
                                height: 100,
                                width: 100,
                                color: secondaryColor4,
                                child: Text(
                                  'Add Bill',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            GestureDetector(
                              onTap: () {
                                showDialog<void>(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text(
                                          AppMessages.clearBillMessages[0]),
                                      content: SingleChildScrollView(
                                        child: ListBody(
                                          children: <Widget>[
                                            Text(AppMessages
                                                .clearBillMessages[1]),
                                            Text(AppMessages
                                                .clearBillMessages[2]),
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
                              },
                              child: const PrimaryCard(
                                height: 100,
                                width: 100,
                                color: secondaryColor2,
                                child: Text(
                                  AppStrings.clear,
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            GestureDetector(
                              onTap: () async {
                                if (_bills[_selectedBillIndex].items == null ||
                                    _bills[_selectedBillIndex].items!.isEmpty) {
                                  SnackBarHelper.showWarning(
                                      context, 'No Items Added');
                                  return;
                                }
                                _calculateRoundOffs();
                                _clearValues();
                                await _showPrintPopup(context).then((print) {
                                  if (print != null && print) {
                                    _billsBloc.add(PrintBillEvent());
                                  }
                                });
                              },
                              child: const PrimaryCard(
                                height: 100,
                                width: 100,
                                color: secondaryColor3,
                                child: Text(
                                  'Print',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  Future<bool?> _showPrintPopup(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, innerState) {
          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.keyP,
                  includeRepeats: false, control: true): () async {
                _billsBloc.add(PrintBillEvent());
                context.pop();
              },
            },
            child: AlertDialog(
              title: const Text('Bill Details'),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.4,
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      // _buildItemCount(),
                      // const SizedBox(
                      //   height: 4,
                      // ),
                      _buildSubTotal(),
                      const SizedBox(
                        height: 8,
                      ),
                      _buildRoundOff(),
                      const SizedBox(
                        height: 8,
                      ),
                      _buildGrandTotal(),
                      const SizedBox(
                        height: 8,
                      ),

                      _buildTenderCash(innerState),
                      _partialPaymentCheckBox(innerState),
                      if (_partialPayment) ...[
                        DottedBorder(
                          borderType: BorderType.RRect,
                          color: greyLight,
                          dashPattern: const [6, 6],
                          radius: const Radius.circular(8),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.4,
                                child: ListView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    itemCount: _partialPayments.length + 1,
                                    itemBuilder: (context, index) {
                                      if (index == _partialPayments.length) {
                                        return TextButton(
                                            onPressed: () {
                                              _partialPayments
                                                  .add(PartialPayment());
                                              _partialAmountControllers
                                                  .add(TextEditingController());
                                              innerState(() {});
                                            },
                                            child: const Text('Add'));
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 2),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: AppDropdownInput<String?>(
                                                hintText: 'Payment Mode',
                                                getLabel: (value) =>
                                                    value ?? "",
                                                options: AppLists.paymentMode,
                                                value: _partialPayments[index]
                                                    .paymentMode,
                                                onChanged: (val) {
                                                  innerState(() {
                                                    _partialPayments[index]
                                                        .paymentMode = val;
                                                  });
                                                  _saveBill();
                                                },
                                              ),
                                            ),
                                            const Spacer(),
                                            Expanded(
                                              child: TextFormField(
                                                textAlign: TextAlign.end,
                                                controller:
                                                    _partialAmountControllers[
                                                        index],
                                                style: const TextStyle(
                                                  color: greyDark,
                                                  fontSize: 19,
                                                ),
                                                decoration:
                                                    const InputDecoration(
                                                  isDense: true,
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                          borderSide: BorderSide(
                                                              color:
                                                                  greyLight)),
                                                  border: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                          color: greyLight)),
                                                  prefix: Text(
                                                    currency,
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 21),
                                                  ),
                                                ),
                                                onChanged: (val) {
                                                  _partialPayments[index]
                                                      .amount = val;
                                                  double paidAmount = 0;
                                                  if (_partialPayments
                                                      .isNotEmpty) {
                                                    for (var payment
                                                        in _partialPayments) {
                                                      paidAmount = paidAmount +
                                                          (double.tryParse(payment
                                                                      .amount ??
                                                                  '0') ??
                                                              0);
                                                    }
                                                  }

                                                  _partialBalanceController
                                                      .text = ((double.tryParse(
                                                                  _tenderCashController
                                                                      .text) ??
                                                              0) -
                                                          paidAmount)
                                                      .toStringAsFixed(2);
                                                  _balanceDueController.text =
                                                      _partialBalanceController
                                                          .text;
                                                  _saveBill();
                                                  innerState(() {});
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                              ),
                              Text(
                                "Balance ${_partialBalanceController.text}",
                                style: const TextStyle(color: greyDark),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(child: Text("Balance Due")),
                          const Spacer(),
                          Expanded(
                            child: TextFormField(
                              focusNode: _balanceDueFocusNode,
                              autofocus: true,
                              textAlign: TextAlign.end,
                              controller: _balanceDueController,
                              style: const TextStyle(
                                color: greyDark,
                                // fontWeight: FontWeight.bold,
                                fontSize: 19,
                              ),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                prefix: Text(
                                  currency,
                                  style:
                                      TextStyle(color: greyDark, fontSize: 21),
                                ),
                              ),
                              onChanged: (val) {},
                            ),
                          ),
                        ],
                      ),
                      if (!_partialPayment)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Payment Mode"),
                            const SizedBox(
                              width: 16,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.08,
                              child: AppDropdownInput<String?>(
                                getLabel: (value) => value ?? "",
                                options: AppLists.paymentMode,
                                value: _paymentMode,
                                onChanged: (val) {
                                  innerState(() {
                                    _paymentMode = val;
                                  });
                                  _saveBill();
                                },
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(
                        height: 8,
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
                    style: TextStyle(color: greyLight),
                  ),
                  onPressed: () {
                    // _clearValues();
                    Navigator.pop(context, false);
                  },
                ),
                TextButton(
                  child: const Text(
                    AppStrings.print,
                    style: TextStyle(color: greyDark),
                  ),
                  onPressed: () {
                    // _clearValues();
                    Navigator.pop(context, true);
                  },
                ),
              ],
            ),
          );
        });
      },
    );
  }

  Container _buildItemCount() {
    return Container(
      color: bgColor,
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("No of Items: "),
          Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              "${_bills[_selectedBillIndex].items?.length ?? 0}",
              style: const TextStyle(
                  color: primaryColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Container _buildSubTotal() {
    return Container(
      color: bgColor,
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("Sub Total: "),
          Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              "$currency ${_bills[_selectedBillIndex].subTotal ?? 0}",
              style: const TextStyle(
                  color: primaryColor, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Row _buildRoundOff() {
    return Row(
      children: [
        const SizedBox(width: 100, child: Text("Round Off")),
        Expanded(
          child: TextFormField(
            controller: _roundOffController,
            textAlign: TextAlign.end,
            decoration: const InputDecoration(
              hintText: 'Round Off',
              isDense: true,
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: greyLight,
                ),
              ),
              prefix: Text(
                '-$currency',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(
                  color: greyLight,
                ),
              ),
            ),
            onChanged: (val) {
              _grandTotalController.text = (((double.tryParse(
                              _bills[_selectedBillIndex].subTotal ?? '0') ??
                          0)) -
                      ((double.tryParse(val) ?? 0)))
                  .toStringAsFixed(2);
              _saveBill();
            },
          ),
        ),
      ],
    );
  }

  Row _partialPaymentCheckBox(StateSetter innerState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Partial Payment'),
        Checkbox(
            side: const BorderSide(
              color: greyLight,
            ),
            value: _partialPayment,
            onChanged: (val) {
              _partialPayment = val!;
              if (_partialPayment) {
                _partialPayments.add(PartialPayment());
                _partialAmountControllers.add(TextEditingController());
                _partialBalanceController.text = _tenderCashController.text;
              } else {
                _partialPayments.clear();
                _partialBalanceController.text = '0';
                _partialAmountControllers.clear();
                _balanceDueController.clear();
              }
              _saveBill();
              innerState(() {});
            }),
      ],
    );
  }

  Row _buildTenderCash(StateSetter innerState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Checkbox(
            side: const BorderSide(
              color: greyLight,
            ),
            value: _amountReceived,
            onChanged: (val) {
              _amountReceived = val!;
              if (_amountReceived) {
                _tenderCashController.text = _grandTotalController.text;
              } else {
                _tenderCashController.text = '0';
              }
              _calculateBalance();
              _calculateBalanceDue();
              innerState(() {});
            }),
        const SizedBox(child: Text("Received")),
        const Spacer(),
        Expanded(
          child: TextFormField(
            focusNode: _tenderCashFocusNode,
            autofocus: true,
            textAlign: TextAlign.end,
            controller: _tenderCashController,
            style: const TextStyle(
              color: greyDark,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefix: Text(
                currency,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
              ),
            ),
            onChanged: (val) {
              _calculateBalance();
              _calculateBalanceDue();
            },
          ),
        ),
      ],
    );
  }

  Container _buildGrandTotal() {
    return Container(
      color: secondaryColor1.withOpacity(0.1),
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(child: Text("Grand Total")),
          const Spacer(),
          Expanded(
            child: TextFormField(
              readOnly: true,
              textAlign: TextAlign.end,
              controller: _grandTotalController,
              style: const TextStyle(
                  color: secondaryColor1,
                  fontWeight: FontWeight.bold,
                  fontSize: 21),
              decoration: const InputDecoration(
                  hintText: 'Grand Total',
                  prefix: Text(
                    currency,
                    style: TextStyle(
                        color: secondaryColor1,
                        fontWeight: FontWeight.bold,
                        fontSize: 21),
                  ),
                  border: InputBorder.none),
              onChanged: null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required String itemTotal,
    required List<TableRow> dataRows,
  }) {
    return Scaffold(
      backgroundColor: secondaryColor,
      body: Column(
        // physics: const NeverScrollableScrollPhysics(),
        children: [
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
                      7: FlexColumnWidth(0.4),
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
                      ...dataRows,
                    ],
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
    );
  }

  Widget _addItemSectionNew(
    BuildContext context,
  ) {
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
              child: LayoutBuilder(builder: (context, constraints) {
                return RawAutocomplete(
                  displayStringForOption: (option) {
                    return option.itemName;
                  },
                  fieldViewBuilder: (context, textEditingController, focusNode,
                      onFieldSubmitted) {
                    return TextField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      onEditingComplete: () {
                        onFieldSubmitted();
                        if (tapCount == 0) {
                          tapCount = tapCount + 1;
                        } else if (tapCount == 1) {
                          _onEnterPressed();
                          tapCount = 0;
                          textEditingController.clear();
                        }
                      },
                      decoration: const InputDecoration(
                          contentPadding:
                              EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                          fillColor: Colors.white,
                          filled: true,
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: greyLight)),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: greyLight)),
                          hintText: 'Part Code/Name'),
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 20,
                        child: SizedBox(
                          height: 52.0 * options.length,
                          width: constraints.biggest.width,
                          child: ListView.builder(
                            padding: EdgeInsets.zero,
                            shrinkWrap: true,
                            itemCount: options.length,
                            itemBuilder: (context, index) {
                              final item = options.elementAt(index);
                              return InkWell(
                                onTap: () {
                                  onSelected(item);
                                },
                                child: Builder(builder: (BuildContext context) {
                                  final bool highlight =
                                      AutocompleteHighlightedOption.of(
                                              context) ==
                                          index;
                                  if (highlight) {
                                    SchedulerBinding.instance
                                        .addPostFrameCallback(
                                            (Duration timeStamp) {
                                      Scrollable.ensureVisible(context,
                                          alignment: 0.5);
                                    });
                                  }
                                  return Container(
                                    color: highlight
                                        ? Theme.of(context).focusColor
                                        : null,
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.itemName,
                                          style: const TextStyle(
                                            fontSize: 17,
                                          ),
                                        ),
                                        Text(
                                          item.itemId,
                                          style: const TextStyle(
                                            fontSize: 15,
                                          ),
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
                  optionsBuilder: (TextEditingValue expenseEditingTextValue) {
                    if (expenseEditingTextValue.text == '') {
                      return const Iterable<Item>.empty();
                    }

                    return _itemsList.where((option) {
                      return option.itemName.toLowerCase().startsWith(
                              expenseEditingTextValue.text.toLowerCase()) ||
                          option.itemId.toLowerCase().startsWith(
                              expenseEditingTextValue.text.toLowerCase()) ||
                          option.itemId.toLowerCase().contains(
                              expenseEditingTextValue.text.toLowerCase()) ||
                          option.itemName.toLowerCase().contains(
                              expenseEditingTextValue.text.toLowerCase());
                    });
                  },
                  onSelected: (Item value) {
                    _selectedItemToAdd = value;
                  },
                );
              }),
            ),
          ),
          MaterialButton(
            padding: const EdgeInsets.all(16.0),
            color: primaryColor,
            onPressed: () {
              if (_selectedItemToAdd != null) {
                _billsBloc
                    .add(AddNewItemToBillEvent(bill: _selectedBill!, items: [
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

  Widget _addItemSection(
    BuildContext context,
  ) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.enter, includeRepeats: false):
            () {
          _onEnterPressed();
        },
        const SingleActivator(LogicalKeyboardKey.keyP, control: true):
            () async {},
      },
      child: Focus(
        autofocus: false,
        onFocusChange: (hasFocus) {
          if (!hasFocus) {
            FocusScope.of(context).requestFocus(_keyBoardFocusNode);
          }
        },
        child: Container(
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
                    suggestionAction: SuggestionAction.next,
                    enabled: true,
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
                    _billsBloc.add(
                        AddNewItemToBillEvent(bill: _selectedBill!, items: [
                      Item(
                        itemId: _selectedItemToAdd!.itemId,
                        itemName: _selectedItemToAdd!.itemName,
                        mrp: _selectedItemToAdd!.mrp,
                        qty: 1,
                        gst: _selectedItemToAdd!.gst,
                        discountPercentage:
                            _selectedItemToAdd!.discountPercentage,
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
        ),
      ),
    );
  }

  Row _headingSection(
    BuildContext context, {
    required TextEditingController customerName,
    required Function(String)? onCustomerNameChanged,
    required TextEditingController customerNumber,
    required Function(String)? onCustomerNumberChanged,
    required TextEditingController vehicleNumber,
    required Function(String)? onVehicleNumberChanged,
    required TextEditingController dateText,
    required TextEditingController billNumber,
    required TextEditingController odometerReading,
    required Function(String)? onOdometerChanged,
    required Function()? onDateSelected,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            children: [
              headingTextField(
                  focusNode: _customerNameFocus,
                  label: 'Customer',
                  hintText: 'Name',
                  controller: customerName,
                  onChanged: onCustomerNameChanged,
                  onEditingComplete: () {
                    FocusScope.of(context).requestFocus(_customerMobileFocus);
                  }),
              headingTextField(
                  focusNode: _customerMobileFocus,
                  label: 'Customer',
                  hintText: 'Mobile Number',
                  controller: customerNumber,
                  onChanged: onCustomerNumberChanged,
                  onEditingComplete: () {
                    FocusScope.of(context).requestFocus(_vehicleNumberFocus);
                  }),
              headingTextField(
                  focusNode: _vehicleNumberFocus,
                  label: 'Vehicle',
                  hintText: 'Reg Number',
                  textCapitalization: TextCapitalization.characters,
                  controller: vehicleNumber,
                  onChanged: onVehicleNumberChanged,
                  inputFormatters: [
                    UpperCaseTextFormatter(),
                  ],
                  onEditingComplete: () {
                    FocusScope.of(context).requestFocus(_odometerFocus);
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
                        controller: dateText,
                        onTap: onDateSelected,
                        decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8),
                            border: OutlineInputBorder(),
                            enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: greyLight)),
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
                controller: billNumber,
              ),
              headingTextField(
                focusNode: _odometerFocus,
                label: 'Odometer Reading',
                hintText: 'Kms',
                controller: odometerReading,
                onChanged: onOdometerChanged,
                onEditingComplete: () {},
              ),
            ],
          ),
        )
      ],
    );
  }
}
