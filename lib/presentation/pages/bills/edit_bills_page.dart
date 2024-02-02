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
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/input_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:searchfield/searchfield.dart';
import 'package:uuid/uuid.dart';
// ignore: depend_on_referenced_packages
import 'package:collection/collection.dart';

class EditBillsPage extends StatefulWidget {
  const EditBillsPage({super.key});

  @override
  State<EditBillsPage> createState() => _EditBillsPageState();
}

class _EditBillsPageState extends State<EditBillsPage> {
  late BillsBloc _billsBloc;
  var uuid = const Uuid();
  // ignore: unused_field
  bool _isSaveLoading = false;
  bool _isUpdateLoading = false;
  bool _isDeleteLoading = false;
  bool _isLoading = false;
  bool _isPrinting = false;
  bool _amountReceived = false;
  bool _partialPayment = false;
  int _selectedBillIndex = 0;
  Bill? _selectedBill;
  List<Employee> _employeeList = [];
  List<TextEditingController> _itemTotalControllers = [];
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
    'MRP',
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
  final TextEditingController _roundOffController = TextEditingController();
  final TextEditingController _grandTotalController = TextEditingController();
  final TextEditingController _cashController = TextEditingController();
  final TextEditingController _tenderCashController = TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _balanceDueController = TextEditingController();
  final TextEditingController _partialBalanceController =
      TextEditingController();
  Employee? _selectedEmployee;
  String? _selectedPaymentMode;
  List<double> _itemTotals = [];
  List<TableRow> _dataRows = [];
  final FocusNode _keyBoardFocusNode = FocusNode();
  final TextEditingController _itemDetailsController = TextEditingController();
  final TextEditingController _subTotalController = TextEditingController();
  final TextEditingController _receivedAmountController =
      TextEditingController();

  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);

    _billsBloc.add(FetchAllEmployeeEvent());
    _billsBloc.add(FetchDefaultBillGeneratorEvent());
    _billsBloc.add(FetchItemListEvent());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ModalRoute.of(context)!.settings.arguments != null) {
        final args =
            ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

        _selectedBill = args['bill'];
        if (_selectedBill != null) {
          _itemTotalControllers = _buildItemTotalTextFields(_selectedBill!);
          _itemTotals = _generateItemTotalsList(_selectedBill!);
          _dataRows = _buildDataRows(_selectedBill!);
          _receivedAmountController.text =
              Utils.parseString(_selectedBill?.paidAmount);
          _grandTotalController.text =
              Utils.parseString(_selectedBill?.grandTotal);
          _roundOffController.text = Utils.parseString(_selectedBill?.roundoff);

          _tenderCashController.text =
              Utils.parseString(_selectedBill?.tenderCash);
          _balanceController.text = Utils.parseString(_selectedBill?.balance);
          _subTotalController.text = Utils.parseString(_selectedBill?.subTotal);
          _balanceDueController.text =
              Utils.parseString(_selectedBill?.balanceDue);
          _selectedPaymentMode = _selectedBill?.paymentMode;
          _partialPayment = _selectedBill?.isPartiallyPaid ?? false;
          _partialPayments = _selectedBill?.partialPayments ?? [];
          if (_partialPayments.isNotEmpty) {
            for (var element in _partialPayments) {
              _partialAmountControllers
                  .add(TextEditingController(text: element.amount));
            }
          }
        }
      } else {}
      setState(() {});
    });
    super.initState();
  }

  List<double> _generateItemTotalsList(Bill bill) {
    if (bill.items != null && bill.items!.isNotEmpty) {
      return List.generate(
        bill.items!.length,
        (index) {
          return Utils.getItemTotalWithDiscountPercentageDouble(
              Utils.parseStringFromInt(bill.items![index].qty),
              bill.items![index].mrp,
              bill.items![index].discountPercentage);
        },
      );
    } else {
      return [];
    }
  }

  List<TextEditingController> _buildItemTotalTextFields(Bill bill) {
    if (bill.items != null && bill.items!.isNotEmpty) {
      return List.generate(
        bill.items!.length,
        (index) {
          return TextEditingController(
              text: Utils.getItemTotalWithDiscountPercentage(
                  Utils.parseStringFromInt(bill.items![index].qty),
                  bill.items![index].mrp,
                  bill.items![index].discountPercentage));
        },
      );
    } else {
      return [];
    }
  }

  List<TableRow> _buildDataRows(Bill bill) {
    if (bill.items != null && bill.items!.isNotEmpty) {
      return List.generate(bill.items!.length, (index) {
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
                    controller:
                        TextEditingController(text: bill.items![index].itemId),
                    autovalidateMode: AutovalidateMode.always,
                    searchInputDecoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                        border: InputBorder.none,
                        fillColor: bgColor,
                        filled: true),
                    onSuggestionTap: (searchItem) {
                      if (searchItem.item != null) {
                        // _billsBloc.add(UpdateAddedBillItem(
                        //     newItem: searchItem.item!,
                        //     oldItem: bill.items![index]));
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
                    controller: TextEditingController(
                        text: bill.items![index].itemName),
                    autovalidateMode: AutovalidateMode.always,
                    searchInputDecoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                        border: InputBorder.none,
                        fillColor: bgColor,
                        filled: true),
                    onSuggestionTap: (searchItem) {
                      if (searchItem.item != null) {
                        // _billsBloc.add(
                        //   UpdateAddedBillItem(
                        //       newItem: searchItem.item!,
                        //       oldItem: bill.items![index]),
                        // );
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
                textAlign: TextAlign.end,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                controller: TextEditingController(
                  text: Utils.parseStringFromInt(bill.items![index].qty),
                ),
                onChanged: (quantity) {
                  bill.items![index].qty = int.tryParse(quantity);
                  _saveBill(bill);
                },
                onEditingComplete: () {
                  _saveBill(bill);
                },
              ),
              tableTextField(
                textAlign: TextAlign.end,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
                ],
                controller: TextEditingController(text: bill.items![index].mrp),
                onChanged: (mrp) {
                  bill.items![index].mrp = mrp;
                  _saveBill(bill);
                },
                onEditingComplete: () {
                  _saveBill(bill);
                },
              ),
              tableTextField(
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r"[0-9.]")),
                ],
                textAlign: TextAlign.end,
                controller: TextEditingController(
                    text: bill.items![index].discountPercentage),
                onChanged: (discount) {
                  bill.items![index].discountPercentage = discount;
                  _saveBill(bill);
                },
                onEditingComplete: () {
                  _saveBill(bill);
                },
              ),
              tableTextField(
                textAlign: TextAlign.end,
                controller: _itemTotalControllers[index],
                onChanged: (total) {
                  // _saveBill(bill);
                },
                isReadOnly: true,
                onEditingComplete: () {
                  // _saveBill(bill);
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
                    if (_selectedBill != null && _selectedBill!.items != null) {
                      _selectedBill!.items!.removeAt(index);
                      _itemTotalControllers =
                          _buildItemTotalTextFields(_selectedBill!);
                      _itemTotals = _generateItemTotalsList(_selectedBill!);
                      _calculateItemTotal(_selectedBill!);
                      _saveBill(_selectedBill);
                      _subTotalController.text = Utils.getSubTotal(_itemTotals);

                      _selectedBill?.balanceDue = _balanceDueController.text;
                      double cash =
                          double.tryParse(_grandTotalController.text) ?? 0;
                      double tenderCash =
                          double.tryParse(_tenderCashController.text) ?? 0;

                      _balanceController.text =
                          (tenderCash - cash).toStringAsFixed(2);
                      _selectedBill?.balance = _balanceController.text;

                      _dataRows = _buildDataRows(_selectedBill!);
                    }

                    setState(() {});
                  },
                ),
              ))
            ]);
      });
    } else {
      return [];
    }
  }

  _calculateItemTotal(Bill bill) {
    if (bill.items != null &&
        bill.items!.isNotEmpty &&
        _itemTotals.isNotEmpty &&
        _itemTotalControllers.isNotEmpty) {
      for (var index = 0; index < bill.items!.length; ++index) {
        if (_itemTotalControllers.isNotEmpty) {
          _itemTotalControllers[index].text =
              Utils.getItemTotalWithDiscountPercentage(
                  Utils.parseStringFromInt(bill.items![index].qty),
                  bill.items![index].mrp,
                  bill.items![index].discountPercentage);
          _itemTotals[index] = Utils.getItemTotalWithDiscountPercentageDouble(
              Utils.parseStringFromInt(bill.items![index].qty),
              bill.items![index].mrp,
              bill.items![index].discountPercentage);
        }
      }
    }
    setState(() {});
  }

  _saveBill(Bill? bill) {
    if (bill != null) {
      _calculateItemTotal(bill);
      double cash = double.tryParse(
            _calculateGrandTotal(),
          ) ??
          0;
      double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;
      _balanceController.text = (tenderCash - cash).toStringAsFixed(2);
      _subTotalController.text = Utils.getSubTotal(_itemTotals);
      _selectedBill = bill.copyWith(
        billGeneratedBy: _selectedEmployee?.employeeName,
        items: _getItems(bill.items),
        subTotal: Utils.getSubTotal(_itemTotals),
        discountPercentage: bill.discountPercentage,
        grandTotal: _calculateGrandTotal(),
        roundoff: _roundOffController.text,
        cash: _grandTotalController.text,
        tenderCash: _tenderCashController.text,
        balance: _balanceController.text,
        paymentMode: _partialPayment ? "" : _selectedPaymentMode,
        transactionType: AppStrings.sales,
        balanceDue: _balanceDueController.text.trim(),
        paidAmount: _receivedAmountController.text.trim(),
        isPartiallyPaid: _partialPayment,
        partialPayments: _partialPayments,
        discount: _calculateTotalDiscount(bill.items),
      );
    }
  }

  String _calculateGrandTotal() {
    final subTotal = (double.tryParse(Utils.getSubTotal(_itemTotals)) ?? 0);
    _roundOffController.text =
        ((subTotal).floorToDouble() - subTotal).abs().toStringAsFixed(2);
    _grandTotalController.text =
        ((subTotal - ((double.tryParse(_roundOffController.text) ?? 0))))
            .toStringAsFixed(2);
    return _grandTotalController.text;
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
    setState(() {});
  }

  void _billsListener(BuildContext context, BillsState state) {
    if (state is NewBillAddedState) {}
    if (state is NewItemAddedToBillState) {
      _selectedBill = state.bill;
      _selectedItemToAdd = null;
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is BillsSavingLoadingState) {
      _isSaveLoading = state.isLoading;
    }
    if (state is BillDataSavedState) {}

    if (state is BillsErrorState) {
      SnackBarHelper.showErrorDynamic(context, state.message, state.error);
    }
    if (state is BillClearedState) {
      _selectedBillIndex = state.newBillIndex;

      _billsBloc.add(ChangeSelectedBillIndex(index: _selectedBillIndex));
      _clearValues();
      _grandTotalController.clear();
    }
    if (state is BillsInitialisedState) {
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
      _selectedBill = state.bill;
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
    if (state is BillItemRemovedState) {}
    if (state is ItemListFetchedState) {
      _itemsList = state.items;

      if (_itemsList
              .firstWhereOrNull((element) => element.itemId == 'Others') ==
          null) {
        _itemsList.add(Item(itemId: 'Others', itemName: 'Others'));
      }
    }
    if (state is NewItemAddedToBillState) {
      if (_selectedBill != null) {
        _dataRows = _buildDataRows(_selectedBill!);
      }

      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is AddedItemUpdatedState) {
      _selectedBill = state.updatedBill;
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is BillUpdateLoadingStateState) {
      _isUpdateLoading = state.isLoading;
    }
    if (state is BillUpdatedState) {
      SnackBarHelper.showSuccess(context, 'Transaction Has Been Updated');

      context.pop();
    }
    if (state is BillDeleteLoadingStateState) {
      _isDeleteLoading = state.isLoading;
    }
    if (state is BillDeletedState) {
      SnackBarHelper.showSuccess(context, 'Transaction Has Been Deleted');

      context.pop();
    }

    setState(() {});
  }

  void _calculateRoundOffs(Bill bill) {
    _roundOffController.text =
        ((double.tryParse(bill.subTotal ?? '0') ?? 0).floorToDouble() -
                (double.tryParse(bill.subTotal ?? '0') ?? 0))
            .abs()
            .toStringAsFixed(2);

    _grandTotalController.text =
        (((double.tryParse(bill.subTotal ?? '0') ?? 0) -
                ((double.tryParse(_roundOffController.text) ?? 0))))
            .toStringAsFixed(2);

    _cashController.text = _grandTotalController.text;
    _saveBill(bill);
  }

  void _calculateBalance(Bill? bill) {
    double cash = double.tryParse(_grandTotalController.text) ?? 0;
    double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;

    _balanceController.text = (tenderCash - cash).toStringAsFixed(2);
    _saveBill(bill);
  }

  void _settleDue(Bill? bill) {
    double dueAmount = double.tryParse(bill?.balanceDue ?? '0') ?? 0;
    _tenderCashController.text = '0';
    _balanceController.text = '0';
    _balanceDueController.text =
        ((double.tryParse(_balanceDueController.text) ?? 0) - dueAmount)
            .toStringAsFixed(2);
    _receivedAmountController.text = _grandTotalController.text;
    _selectedBill?.tenderCash = _receivedAmountController.text;
    _selectedBill?.balance = _balanceDueController.text;
    _selectedBill?.paidAmount = _receivedAmountController.text;
    _selectedBill?.balanceDue = _balanceDueController.text;
  }

  void _calculateBalanceDue(Bill? bill) {
    double cash = double.tryParse(_grandTotalController.text) ?? 0;
    double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;
    if ((cash - tenderCash).isNegative) {
      _balanceDueController.text = '0';
    } else {
      _balanceDueController.text = (cash - tenderCash).toStringAsFixed(2);
    }
    _saveBill(bill);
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
                if (_selectedBill != null && _selectedBill!.items == null ||
                    _selectedBill!.items!.isEmpty) {
                  SnackBarHelper.showWarning(context, 'No Items Added');
                  return;
                } else {
                  _calculateRoundOffs(_selectedBill!);
                  _clearValues();
                }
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
                        child: Scaffold(
                          bottomSheet: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16.0),
                                  color: primaryColor.withOpacity(0.1),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                          onPressed: () {
                                            context.pop();
                                          },
                                          child: const Text(
                                            'Discard',
                                            style: TextStyle(
                                              color: greyDark,
                                            ),
                                          )),
                                      const SizedBox(
                                        width: 16,
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          if (_selectedBill != null) {
                                            showDialog(
                                              context: context,
                                              barrierDismissible: false,
                                              builder: (context) {
                                                return AlertDialog(
                                                  title: const Text(
                                                      'This Process is Irreversible. Do you want to proceed?'),
                                                  content: Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            16),
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      color: greyLightest,
                                                    ),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          'Invoice ID  ${_selectedBill!.invoiceId}',
                                                          style:
                                                              const TextStyle(
                                                                  color:
                                                                      greyDark),
                                                        ),
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          'No of Items  ${_selectedBill!.items?.length}',
                                                          style:
                                                              const TextStyle(
                                                                  color:
                                                                      greyDark),
                                                        ),
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          'Grand Total  ${Utils.parseCash(_selectedBill!.grandTotal)}',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 17,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  actions: [
                                                    TextButton(
                                                        onPressed: () {
                                                          context.pop();
                                                        },
                                                        child: const Text(
                                                          AppStrings.cancel,
                                                          style: TextStyle(
                                                              color: greyLight),
                                                        )),
                                                    TextButton(
                                                        onPressed: () {
                                                          _billsBloc.add(
                                                              DeleteBillEvent(
                                                                  billToDelete:
                                                                      _selectedBill!));
                                                          context.pop();
                                                        },
                                                        child: const Text(
                                                          'Delete Transaction',
                                                          style: TextStyle(
                                                              color: Colors
                                                                  .redAccent),
                                                        )),
                                                  ],
                                                );
                                              },
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          child: _isDeleteLoading
                                              ? const SizedBox(
                                                  height: 25,
                                                  width: 25,
                                                  child: Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color: Colors
                                                                .redAccent),
                                                  ),
                                                )
                                              : const Text(
                                                  'Delete Transaction',
                                                  style: TextStyle(
                                                      color: Colors.redAccent),
                                                ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 16,
                                      ),
                                      TextButton(
                                        style: const ButtonStyle(
                                            backgroundColor:
                                                MaterialStatePropertyAll(
                                                    Colors.green)),
                                        onPressed: () {
                                          if (_selectedBill != null) {
                                            log(_selectedBill!
                                                .toJson()
                                                .toString());
                                            _billsBloc.add(UpdateBillEvent(
                                                billToUpdate: _selectedBill!));
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          child: _isUpdateLoading
                                              ? const SizedBox(
                                                  height: 25,
                                                  width: 25,
                                                  child: Center(
                                                    child:
                                                        CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            color:
                                                                Colors.white),
                                                  ),
                                                )
                                              : const Text(
                                                  'Update Transaction',
                                                  style: TextStyle(
                                                      color: Colors.white),
                                                ),
                                        ),
                                      ),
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
                            iconTheme: const IconThemeData(color: primaryColor),
                            title: Text(
                              Utils.parseString(_selectedBill?.customerName),
                              style: const TextStyle(
                                color: primaryColor,
                              ),
                            ),
                          ),
                          body: SafeArea(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _headingSection(context,
                                      customerName: TextEditingController(
                                          text: _selectedBill?.customerName),
                                      onCustomerNameChanged: (name) {
                                        _selectedBill?.customerName = name;
                                      },
                                      customerNumber: TextEditingController(
                                          text: _selectedBill?.customerMobile),
                                      onCustomerNumberChanged: (number) {
                                        _selectedBill?.customerMobile = number;
                                      },
                                      vehicleNumber: TextEditingController(
                                          text: _selectedBill?.vehicleNumber),
                                      onVehicleNumberChanged: (reg) {
                                        _selectedBill?.vehicleNumber = reg;
                                      },
                                      dateText: TextEditingController(
                                          text: DateHelper.convertDateToString(
                                              _selectedBill?.invoiceDate)),
                                      billNumber: TextEditingController(
                                          text: _selectedBill?.invoiceId),
                                      odometerReading: TextEditingController(
                                          text: _selectedBill?.odometerReading),
                                      onOdometerChanged: (odo) {
                                        _selectedBill?.odometerReading = odo;
                                      },
                                      onDateSelected: null),
                                  // _addItemSectionNew(
                                  //   context,
                                  // ),
                                  _buildBody(
                                    context,
                                    dataRows: _dataRows,
                                  ),
                                  Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        _showCashSplit(
                                          label: 'Sub Total',
                                          value: Utils.parseCash(
                                              _subTotalController.text),
                                        ),
                                        _showCashSplitEditable(
                                          controller: _roundOffController,
                                          onChanged: (val) {
                                            _grandTotalController
                                                .text = (((double.tryParse(
                                                            _selectedBill
                                                                    ?.subTotal ??
                                                                '0') ??
                                                        0)) -
                                                    ((double.tryParse(val) ??
                                                        0)))
                                                .toStringAsFixed(2);
                                            _selectedBill?.grandTotal =
                                                _grandTotalController.text;
                                            _selectedBill?.roundoff = val;
                                            _balanceController
                                                .text = (((double.tryParse(
                                                            _tenderCashController
                                                                .text) ??
                                                        0)) -
                                                    ((double.tryParse(
                                                            _grandTotalController
                                                                .text) ??
                                                        0)))
                                                .toStringAsFixed(2);
                                            _selectedBill?.balance =
                                                _balanceController.text;
                                            setState(() {});
                                          },
                                          label: 'Round Off (-)',
                                          value:
                                              "- ${Utils.parseCash(_selectedBill?.roundoff)}",
                                        ),
                                        _dashedLine(),
                                        _showCashSplitHeading(
                                          label: 'Grand Total',
                                          value: Utils.parseCash(
                                              _grandTotalController.text),
                                        ),
                                        _showCashSplitEditable(
                                          controller: _receivedAmountController,
                                          onChanged: (val) {
                                            double cash = double.tryParse(
                                                    _grandTotalController
                                                        .text) ??
                                                0;
                                            double received =
                                                double.tryParse(val) ?? 0;
                                            if ((cash - received).isNegative) {
                                              _balanceDueController.text = '0';
                                              _tenderCashController.text = '0';
                                            } else {
                                              _balanceDueController.text =
                                                  (cash - received)
                                                      .toStringAsFixed(2);
                                              _tenderCashController.text = val;
                                            }
                                            _selectedBill?.balanceDue =
                                                _balanceDueController.text;
                                            _selectedBill?.tenderCash = '0';
                                            _selectedBill?.balance = '0';
                                            // _tenderCashController.text = '0';
                                            _balanceController.clear();
                                            _saveBill(_selectedBill!);
                                            setState(() {});
                                          },
                                          label: 'Received Amount',
                                          value: Utils.parseCash(
                                              _selectedBill?.paidAmount),
                                        ),
                                        Row(
                                          children: [
                                            Checkbox(
                                              value: _partialPayment,
                                              side: const BorderSide(
                                                  color: greyLight),
                                              onChanged: (val) {
                                                _partialPayment = val!;
                                                if (!_partialPayment) {
                                                  _partialPayments = [];
                                                }
                                                setState(() {});
                                              },
                                            ),
                                            const SizedBox(
                                              width: 8,
                                            ),
                                            const Text(
                                              'Partial Payment',
                                              style: TextStyle(
                                                  color: appGreyMedium),
                                            ),
                                          ],
                                        ),
                                        if (_partialPayment) ...[
                                          DottedBorder(
                                            borderType: BorderType.RRect,
                                            color: greyLight,
                                            dashPattern: const [6, 6],
                                            radius: const Radius.circular(8),
                                            padding: const EdgeInsets.all(8),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                SizedBox(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.4,
                                                  child: ListView.builder(
                                                      shrinkWrap: true,
                                                      physics:
                                                          const NeverScrollableScrollPhysics(),
                                                      itemCount:
                                                          _partialPayments
                                                                  .length +
                                                              1,
                                                      itemBuilder:
                                                          (context, index) {
                                                        if (index ==
                                                            _partialPayments
                                                                .length) {
                                                          return TextButton(
                                                              onPressed: () {
                                                                _partialPayments
                                                                    .add(
                                                                        PartialPayment());
                                                                _partialAmountControllers
                                                                    .add(
                                                                        TextEditingController());
                                                                setState(() {});
                                                              },
                                                              child: const Text(
                                                                  'Add'));
                                                        }
                                                        return Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  vertical: 2),
                                                          child: Row(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceBetween,
                                                            children: [
                                                              Expanded(
                                                                child:
                                                                    AppDropdownInput<
                                                                        String?>(
                                                                  hintText:
                                                                      'Payment Mode',
                                                                  getLabel:
                                                                      (value) =>
                                                                          value ??
                                                                          "",
                                                                  options: AppLists
                                                                      .paymentMode,
                                                                  value: _partialPayments[
                                                                          index]
                                                                      .paymentMode,
                                                                  onChanged:
                                                                      (val) {
                                                                    setState(
                                                                        () {
                                                                      _partialPayments[
                                                                              index]
                                                                          .paymentMode = val;
                                                                    });
                                                                    _saveBill(
                                                                        _selectedBill);
                                                                  },
                                                                ),
                                                              ),
                                                              const Spacer(),
                                                              Expanded(
                                                                child:
                                                                    TextFormField(
                                                                  textAlign:
                                                                      TextAlign
                                                                          .end,
                                                                  controller:
                                                                      _partialAmountControllers[
                                                                          index],
                                                                  style:
                                                                      const TextStyle(
                                                                    color:
                                                                        greyDark,
                                                                    fontSize:
                                                                        19,
                                                                  ),
                                                                  decoration:
                                                                      const InputDecoration(
                                                                    isDense:
                                                                        true,
                                                                    enabledBorder:
                                                                        OutlineInputBorder(
                                                                            borderSide:
                                                                                BorderSide(color: greyLight)),
                                                                    border: OutlineInputBorder(
                                                                        borderSide:
                                                                            BorderSide(color: greyLight)),
                                                                    prefix:
                                                                        Text(
                                                                      currency,
                                                                      style: TextStyle(
                                                                          fontWeight: FontWeight
                                                                              .bold,
                                                                          fontSize:
                                                                              21),
                                                                    ),
                                                                  ),
                                                                  onChanged:
                                                                      (val) {
                                                                    _partialPayments[
                                                                            index]
                                                                        .amount = val;
                                                                    double
                                                                        paidAmount =
                                                                        0;
                                                                    if (_partialPayments
                                                                        .isNotEmpty) {
                                                                      for (var payment
                                                                          in _partialPayments) {
                                                                        paidAmount =
                                                                            paidAmount +
                                                                                (double.tryParse(payment.amount ?? '0') ?? 0);
                                                                      }
                                                                    }
                                                                    _partialBalanceController
                                                                        .text = ((double.tryParse(_tenderCashController.text) ??
                                                                                0) -
                                                                            paidAmount)
                                                                        .toStringAsFixed(
                                                                            2);
                                                                    _balanceDueController
                                                                            .text =
                                                                        _partialBalanceController
                                                                            .text;
                                                                    _saveBill(
                                                                        _selectedBill);
                                                                    setState(
                                                                        () {});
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
                                                  style: const TextStyle(
                                                      color: greyDark),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        // _showCashSplitEditableSub(
                                        //   controller: _tenderCashController,
                                        //   onChanged: (val) {
                                        //     _calculateBalance(_selectedBill);
                                        //   },
                                        //   label: 'Tender Cash',
                                        //   value: Utils.parseCash(
                                        //       _tenderCashController.text),
                                        // ),
                                        // _showCashSplitSub(
                                        //   label: 'Balance',
                                        //   value: Utils.parseCash(
                                        //       _balanceController.text),
                                        // ),
                                        _showCashSplit(
                                          label: 'Balance Due',
                                          value: Utils.parseCash(
                                              _balanceDueController.text),
                                        ),
                                        if (!_partialPayment)
                                          Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Expanded(
                                                  flex: 2,
                                                  child: Text(
                                                    'Payment Mode',
                                                    style: TextStyle(
                                                      color: appGrey,
                                                      fontSize: 17.0,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  child:
                                                      AppDropdownInput<String?>(
                                                    hintText: 'Payment Mode',
                                                    getLabel: (value) =>
                                                        value ?? "",
                                                    options:
                                                        AppLists.paymentMode,
                                                    value: _selectedPaymentMode,
                                                    onChanged: (val) {
                                                      _selectedPaymentMode =
                                                          val!;

                                                      setState(() {});
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        const SizedBox(
                                          height: 32,
                                        ),
                                        if (_checkIfPending())
                                          TextButton(
                                              onPressed: () {
                                                _settleDue(_selectedBill);
                                                setState(() {});
                                              },
                                              style: ButtonStyle(
                                                  backgroundColor:
                                                      MaterialStatePropertyAll(
                                                          Colors.green
                                                              .withOpacity(
                                                                  0.2))),
                                              child: Text(
                                                'Settle Due  ${Utils.parseCash(_selectedBill?.balanceDue)}',
                                                style: const TextStyle(
                                                    color: Colors.green),
                                              )),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 150,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  bool _checkIfPending() {
    return (double.tryParse(_selectedBill?.balanceDue ?? '0') ?? 0) > 0;
  }

  Row _dashedLine() {
    return Row(
      children: List.generate(
          71,
          (index) => Expanded(
                child: Container(
                  color: index % 2 == 0 ? Colors.transparent : greyLight,
                  height: 1,
                ),
              )),
    );
  }

  Widget _showCashSplitHeading({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: appGrey,
              fontWeight: FontWeight.bold,
              fontSize: 19.0,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: appGrey,
              fontWeight: FontWeight.bold,
              fontSize: 19.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _showCashSplitEditable({
    required String label,
    required String value,
    required TextEditingController controller,
    required Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                color: appGrey,
                fontSize: 17.0,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              decoration: const InputDecoration(
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.edit,
                  size: 16,
                ),
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _showCashSplitEditableSub({
    required String label,
    required String value,
    required TextEditingController controller,
    required Function(String)? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.only(left: 32, right: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                color: appGreyMedium,
                fontSize: 15.0,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                prefixIcon: Icon(
                  Icons.edit,
                  size: 16,
                ),
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _showCashSplit({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: appGrey,
              fontSize: 17.0,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: greyDark,
              fontSize: 17.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _showCashSplitSub({
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 32, right: 8, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: appGreyMedium,
              fontSize: 15.0,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: appGreyMedium,
              fontSize: 15.0,
            ),
          ),
        ],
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
                                                  _saveBill(_selectedBill);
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
                                                  _saveBill(_selectedBill);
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
                                  _saveBill(_selectedBill);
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
              "${_selectedBill?.items?.length ?? 0}",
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
              "$currency ${_selectedBill?.subTotal ?? 0}",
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
              _grandTotalController.text =
                  (((double.tryParse(_selectedBill?.subTotal ?? '0') ?? 0)) -
                          ((double.tryParse(val) ?? 0)))
                      .toStringAsFixed(2);
              _saveBill(_selectedBill);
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
              }
              _saveBill(_selectedBill);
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

              _calculateBalance(_selectedBill);
              _calculateBalanceDue(_selectedBill);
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
              _calculateBalance(_selectedBill);
              _calculateBalanceDue(_selectedBill);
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
    required List<TableRow> dataRows,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Table(
          columnWidths: const {
            0: FlexColumnWidth(0.5),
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
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        )),
                      )
                      .toList()
                ]),
            ...dataRows,
          ],
        ),
      ],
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
                      return option.itemId.toLowerCase().contains(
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
