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
import 'package:legacy_workshop/presentation/widgets/dashed_line.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/loader.dart';
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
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

class _BillsPageState extends State<BillsPage> with TickerProviderStateMixin {
  late BillsBloc _billsBloc;
  var _itemSectionKey = UniqueKey();
  var uuid = const Uuid();
  List<Bill> _bills = [];
  List<Widget> _tabs = [];
  List<String> _tabHeadings = [];
  List<Widget> _tabView = [];
  bool _isSaveLoading = false;
  bool _isLoading = false;
  bool _isPrinting = false;
  bool _amountReceived = false;
  bool _partialPayment = true;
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
    'Part Number',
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
  final FocusNode _advancePaymentFocusNode = FocusNode();
  final FocusNode _balanceDueFocusNode = FocusNode();
  Set<PhysicalKeyboardKey> _keyEvents = {};
  final TextEditingController _otherNameController = TextEditingController();
  final TextEditingController _roundOffController = TextEditingController();
  final TextEditingController _grandTotalController = TextEditingController();
  final TextEditingController _cashController = TextEditingController();
  final TextEditingController _tenderCashController = TextEditingController();
  final TextEditingController _advanceReceivedController =
      TextEditingController();
  final TextEditingController _advanceReceivedTotalController =
      TextEditingController();
  final TextEditingController _balanceReceivableController =
      TextEditingController();
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _balanceDueController = TextEditingController();
  final TextEditingController _advancePaymentAmount = TextEditingController();
  final TextEditingController _partialBalanceController =
      TextEditingController();
  Employee? _selectedEmployee;
  List<List<double>> _itemTotals = [];
  List<List<TableRow>> _dataRows = [];
  final _printFormKey = GlobalKey<FormState>();
  final _saveFormKey = GlobalKey<FormState>();
  final FocusNode _keyBoardFocusNode = FocusNode();
  final TextEditingController _itemDetailsController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerMobileController =
      TextEditingController();
  final TextEditingController _vehicleNumberController =
      TextEditingController();
  final TextEditingController _odometerController = TextEditingController();
  final TextEditingController _invoiceDateController = TextEditingController();
  String? _selectedSeries;
  TabController? _tabController;
  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(InitialiseBillsEvent());
    _billsBloc.add(ChangeSelectedBillIndex(index: 0));
    _billsBloc.add(GetTransactionCountEvent());
    // _billsBloc.add(GetBillSeriesEvent());
    _billsBloc.add(FetchAllEmployeeEvent());
    _billsBloc.add(FetchDefaultBillGeneratorEvent());
    _billsBloc.add(FetchItemListEvent());
    _billsBloc.add(CheckDefaultPrinterAvailable());

    super.initState();
  }

  _generateTabs() {
    _tabController = TabController(
        initialIndex: _selectedBillIndex, length: _bills.length, vsync: this);
    _tabs = List.generate(
      _bills.length,
      (index) {
        return Tab(
            icon: Text(
          (_bills[index].vehicleNumber != null &&
                  _bills[index].vehicleNumber!.isNotEmpty)
              ? "${_bills[index].vehicleNumber}"
              : "Bill ${(index + 1).toString()}",
          style: const TextStyle(color: appWhite),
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
              color: appWhite.withOpacity(0.5),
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
                          color: appWhite,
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
                                color: appWhite,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      if (_bills[index].hasAdvance != null &&
                          _bills[index].hasAdvance! &&
                          _bills[index].advanceTotal != null) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Advance Paid',
                              style: TextStyle(
                                fontSize: 24,
                                color: greyDark,
                              ),
                            ),
                            Text(
                              Utils.parseString(
                                _bills[index].advanceTotal,
                              ),
                              style: const TextStyle(
                                  fontSize: 24,
                                  color: appWhite,
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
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
                                color: appWhite,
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
                                color: appWhite,
                              ),
                            ),
                            Text(
                              Utils.parseString(
                                _bills[index].balanceDue,
                              ),
                              style: const TextStyle(
                                  fontSize: 24,
                                  color: appWhite,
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
                                  color: appWhite,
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
          // log((_bills[billIndex].items![index].toJson().toString()));
          return TableRow(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: appGreyMedium.withOpacity(0.5)),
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
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, color: appWhite),
                        ),
                      ),
                    )),
                tableTextField(
                  isReadOnly: true,
                  controller: TextEditingController(
                      text: _bills[billIndex].items?[index].itemId),
                  onChanged: null,
                  onEditingComplete: null,
                ),
                tableTextField(
                  isReadOnly: true,
                  controller: TextEditingController(
                      text: _bills[billIndex].items?[index].itemName),
                  onChanged: null,
                  onEditingComplete: null,
                ),
                // _bills[billIndex].items?[index].itemId == AppStrings.others
                //     ? tableTextField(
                //         isReadOnly: true,
                //         controller: TextEditingController(
                //             text: _bills[billIndex].items?[index].itemId),
                //         onChanged: null,
                //         onEditingComplete: null,
                //       )
                //     : TableCell(
                //         child: Padding(
                //           padding: const EdgeInsets.symmetric(
                //               horizontal: 16.0, vertical: 8),
                //           child: SearchField<Item>(
                //             searchStyle: const TextStyle(
                //                 fontWeight: FontWeight.w500, color: appWhite),
                //             controller: TextEditingController(
                //                 text: _bills[billIndex].items![index].itemId),
                //             autovalidateMode: AutovalidateMode.always,
                //             searchInputDecoration: const InputDecoration(
                //               contentPadding: EdgeInsets.symmetric(
                //                   vertical: 0, horizontal: 8),
                //               border: OutlineInputBorder(),
                //               focusedBorder: OutlineInputBorder(
                //                   borderSide: BorderSide(color: appWhite)),
                //               enabledBorder: OutlineInputBorder(
                //                   borderSide: BorderSide(color: appGrey)),
                //             ),
                //             onSuggestionTap: (searchItem) {
                //               if (searchItem.item != null) {
                //                 _billsBloc.add(UpdateAddedBillItem(
                //                     newItem: searchItem.item!,
                //                     oldItem: _bills[billIndex].items![index]));
                //               }
                //             },
                //             maxSuggestionsInViewPort: 7,
                //             onSearchTextChanged: (searchEntry) {
                //               return _itemsList
                //                   .where((element) =>
                //                       element.itemName
                //                           .toLowerCase()
                //                           .contains(searchEntry) ||
                //                       element.itemId
                //                           .toLowerCase()
                //                           .contains(searchEntry))
                //                   .map((e) => SearchFieldListItem<Item>(
                //                         e.itemName,
                //                         item: e,
                //                         child: Padding(
                //                           padding: const EdgeInsets.all(8.0),
                //                           child: Column(
                //                             mainAxisAlignment:
                //                                 MainAxisAlignment.center,
                //                             crossAxisAlignment:
                //                                 CrossAxisAlignment.start,
                //                             children: [
                //                               Text(
                //                                 e.itemId,
                //                                 style: const TextStyle(
                //                                     fontWeight:
                //                                         FontWeight.bold),
                //                               ),
                //                             ],
                //                           ),
                //                         ),
                //                       ))
                //                   .toList();
                //             },
                //             itemHeight: 72,
                //             suggestions: _itemsList
                //                 .map(
                //                   (e) => SearchFieldListItem<Item>(
                //                     e.itemName,
                //                     item: e,
                //                     child: Padding(
                //                       padding: const EdgeInsets.all(8.0),
                //                       child: Column(
                //                         mainAxisAlignment:
                //                             MainAxisAlignment.center,
                //                         crossAxisAlignment:
                //                             CrossAxisAlignment.start,
                //                         children: [
                //                           Text(
                //                             e.itemId,
                //                             style: const TextStyle(
                //                                 fontWeight: FontWeight.bold),
                //                           ),
                //                         ],
                //                       ),
                //                     ),
                //                   ),
                //                 )
                //                 .toList(),
                //           ),
                //         ),
                //       ),
                // _bills[billIndex].items?[index].itemId == AppStrings.others
                //     ? tableTextField(
                //         controller: _otherNameController,
                //         onChanged: (name) {
                //           _bills[billIndex].items![index].itemName = name;
                //           _saveBill();
                //         },
                //         onEditingComplete: () {
                //           _saveBill();
                //         },
                //       )
                //     : TableCell(
                //         child: Padding(
                //           padding: const EdgeInsets.symmetric(
                //               horizontal: 16.0, vertical: 8),
                //           child: SearchField<Item>(
                //             searchStyle: const TextStyle(
                //                 fontWeight: FontWeight.w500, color: appWhite),
                //             controller: TextEditingController(
                //                 text: _bills[billIndex].items![index].itemName),
                //             autovalidateMode: AutovalidateMode.always,
                //             searchInputDecoration: const InputDecoration(
                //                 contentPadding: EdgeInsets.symmetric(
                //                     vertical: 0, horizontal: 8),
                //                 border: OutlineInputBorder(),
                //                 focusedBorder: OutlineInputBorder(
                //                     borderSide: BorderSide(color: appWhite)),
                //                 enabledBorder: OutlineInputBorder(
                //                     borderSide: BorderSide(color: appGrey))),
                //             onSuggestionTap: (searchItem) {
                //               if (searchItem.item != null) {
                //                 _billsBloc.add(
                //                   UpdateAddedBillItem(
                //                       newItem: searchItem.item!,
                //                       oldItem: _bills[billIndex].items![index]),
                //                 );
                //               }
                //             },
                //             maxSuggestionsInViewPort: 7,
                //             onSearchTextChanged: (searchEntry) {
                //               return _itemsList
                //                   .where((element) =>
                //                       element.itemName
                //                           .toLowerCase()
                //                           .contains(searchEntry) ||
                //                       element.itemId
                //                           .toLowerCase()
                //                           .contains(searchEntry))
                //                   .map((e) => SearchFieldListItem<Item>(
                //                         e.itemName,
                //                         item: e,
                //                         child: Padding(
                //                           padding: const EdgeInsets.all(8.0),
                //                           child: Column(
                //                             mainAxisAlignment:
                //                                 MainAxisAlignment.center,
                //                             crossAxisAlignment:
                //                                 CrossAxisAlignment.start,
                //                             children: [
                //                               Text(
                //                                 e.itemName,
                //                                 style: const TextStyle(
                //                                     fontWeight:
                //                                         FontWeight.bold),
                //                               ),
                //                             ],
                //                           ),
                //                         ),
                //                       ))
                //                   .toList();
                //             },
                //             itemHeight: 72,
                //             suggestions: _itemsList
                //                 .map(
                //                   (e) => SearchFieldListItem<Item>(
                //                     e.itemName,
                //                     item: e,
                //                     child: Padding(
                //                       padding: const EdgeInsets.all(8.0),
                //                       child: Column(
                //                         mainAxisAlignment:
                //                             MainAxisAlignment.center,
                //                         crossAxisAlignment:
                //                             CrossAxisAlignment.start,
                //                         children: [
                //                           Text(
                //                             e.itemName,
                //                             style: const TextStyle(
                //                                 fontWeight: FontWeight.bold),
                //                           ),
                //                         ],
                //                       ),
                //                     ),
                //                   ),
                //                 )
                //                 .toList(),
                //           ),
                //         ),
                //       ),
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
                    if ((int.tryParse(quantity) ?? 0) >
                        (_bills[billIndex].items![index].stock ?? 0)) {
                      SnackBarHelper.showWarning(context,
                          'Stock Item is Less than the quantity entered');
                    } else {
                      _bills[billIndex].items![index].qty =
                          int.tryParse(quantity) ?? 0;
                      _saveBill();
                    }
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
                  isReadOnly: _bills[billIndex].items?[index].itemId ==
                          AppStrings.others
                      ? false
                      : true,
                  onChanged: _bills[billIndex].items?[index].itemId ==
                          AppStrings.others
                      ? (val) {
                          _bills[billIndex].items?[index].mrp = val;
                          _saveBill();
                        }
                      : null,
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
      invoiceDate: DateTime.now(),
      billGeneratedBy: _selectedEmployee?.employeeName != null
          ? _selectedEmployee!.employeeName
          : AppStrings.noUser,
      items: _getItems(_bills[_selectedBillIndex].items),
      subTotal: Utils.getSubTotal(_itemTotals[_selectedBillIndex]),
      discountPercentage: _bills[_selectedBillIndex].discountPercentage,
      grandTotal: _grandTotalController.text,
      roundoff: _roundOffController.text,
      cash: _grandTotalController.text,
      tenderCash: _tenderCashController.text,
      balance: _balanceController.text,
      paymentMode: _partialPayment ? '' : _paymentMode,
      transactionType: AppStrings.sales,
      balanceDue: _balanceDueController.text.trim(),
      paidAmount: _calculatePaidAmount(
          _tenderCashController.text.trim(),
          _bills[_selectedBillIndex].balance ?? '0',
          _bills[_selectedBillIndex].hasAdvance != null &&
              _bills[_selectedBillIndex].hasAdvance!),
      isPartiallyPaid: true,
      partialPayments: _partialPayments,
      discount: _calculateTotalDiscount(_bills[_selectedBillIndex].items),
    );
    // log(billToSave.toJson().toString());

    _billsBloc.add(SaveBillDataEvent(
      bill: billToSave,
    ));
  }

  _saveAdvancePayment() {
    final advanceToSave = Bill(
      invoiceId: Utils.generateBillNumber(),
      invoiceDate: DateTime.now(),
      transactionCompleted: true,
      advanceInvoiceId: _bills[_selectedBillIndex].invoiceId,
      billGeneratedBy: _selectedEmployee?.employeeName != null
          ? _selectedEmployee!.employeeName
          : AppStrings.noUser,
      items: [],
      discountPercentage: null,
      grandTotal: _tenderCashController.text.trim(),
      tenderCash: _tenderCashController.text.trim(),
      balance: '0',
      paymentMode: null,
      transactionType: AppStrings.advance,
      balanceDue: '0',
      paidAmount: _tenderCashController.text.trim(),
      isPartiallyPaid: true,
      partialPayments: _partialPayments,
    );

    _billsBloc.add(CreateAdvancePaymentEvent(
      advancePayment: advanceToSave,
      advanceAmount: _tenderCashController.text.trim(),
    ));
  }

  String _calculateTotalDiscount(List<Item>? items) {
    double discount = 0;
    if (items != null) {
      for (var item in items) {
        final mrp = double.tryParse(item.mrp ?? '0') ?? 0;
        final quantity = item.qty ?? 0;
        final actualPrice = mrp * quantity;
        final discountedPrice = double.tryParse(
                Utils.getItemTotalWithDiscountPercentage(
                    quantity.toString(), item.mrp, item.discountPercentage)) ??
            0;
        if (actualPrice > discountedPrice) {
          final diff = actualPrice - discountedPrice;

          discount = discount + diff;
        }
      }
    }
    return discount.toStringAsFixed(2);
  }

  String _calculatePaidAmount(
      String amount, String balanceAmount, bool hasAdvance) {
    double res = double.tryParse(amount) ?? 0;
    double tenderCash = double.tryParse(amount) ?? 0;
    double grandTotal = double.tryParse(_grandTotalController.text) ?? 0;

    double advanceTotal = 0;
    if (hasAdvance) {
      advanceTotal = double.tryParse(_advanceReceivedTotalController.text) ?? 0;
    }
    if (tenderCash > grandTotal) {
      res = grandTotal;
    }
    return (res + advanceTotal).toStringAsFixed(2);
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
            stock: items[index].stock,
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
            stock: _selectedItemToAdd!.stock,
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
            stock: _selectedItemToAdd!.stock,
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
    if (state is BillSeriesFetchedState) {
      _selectedSeries = AppLists.alphabets
          .firstWhereOrNull((element) => element == state.series);
    }
    if (state is NewItemAddedToBillState) {
      _bills = state.bills;
      _selectedBill = state.bill;
      // log(_selectedBill!.toJson().toString());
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
      _generateTabs();
      _generateTabView();
      _selectedItemToAdd = null;
      _itemDetailsController.clear();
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
      _tabController!.animateTo(_selectedBillIndex);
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
        _showLoading(context);
      } else if (!_isPrinting) {
        context.pop();
      }
    }
    if (state is SavingLoadingState) {
      if (state.isLoading) {
        _showLoading(context);
      } else if (!state.isLoading) {
        context.pop();
      }
    }
    if (state is BillPdfTransactionSavedState) {
      _bills = state.bills;
      _selectedBill = state.bill;
      _generateTabView();
      _billsBloc.add(SaveBillEvent());
      SnackBarHelper.showSuccess(context, "Bill Saved SuccessFully");
    }
    if (state is BillItemRemovedState) {
      _bills = state.bills;
      _generateTabs();
      _generateTabView();
    }
    if (state is ItemListFetchedState) {
      _itemsList = state.items;

      if (_itemsList.firstWhereOrNull(
              (element) => element.itemId == AppStrings.others) ==
          null) {
        _itemsList
            .add(Item(itemId: AppStrings.others, itemName: AppStrings.others));
      }
    }
    if (state is NewItemAddedToBillState) {
      _bills = state.bills;
      _selectedBill = state.bill;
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
    if (state is AdvancePaymentCreatedState) {
      _bills = state.bills;
      _selectedBill = state.bill;
      // log(_selectedBill!.toJson().toString());

      _generateTabView();
      SnackBarHelper.showSuccess(context, "Advance Payment Saved SuccessFully");
    }
    if (state is TransactionCountFetchedState) {
      print(state.count);
    }

    setState(() {});
  }

  Future<void> _showLoading(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          backgroundColor: appBgColorLight,
          title: CircleAvatar(
            backgroundColor: appBgColorLight,
            radius: 56,
            child: CircularProgressIndicator(
              color: appRed,
            ),
          ),
        );
      },
    );
  }

  void _calculateRoundOffs() {
    // if (_bills[_selectedBillIndex].hasAdvance != null &&
    //     _bills[_selectedBillIndex].hasAdvance!) {
    //   _billsBloc.add(GetAdvancePaymentsOfInvoiceEvent(
    //       invoiceId: _bills[_selectedBillIndex].invoiceId));
    // }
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
    double advance = double.tryParse(_advanceReceivedController.text) ?? 0;
    double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;

    _balanceController.text =
        (tenderCash - (cash - advance)).toStringAsFixed(2);
    _saveBill();
  }

  void _calculateBalanceReceivable() {}

  void _calculateBalanceDue() {
    double cash = double.tryParse(_grandTotalController.text) ?? 0;
    double advance = double.tryParse(_advanceReceivedController.text) ?? 0;
    double tenderCash = double.tryParse(_tenderCashController.text) ?? 0;
    if (((cash - advance) - tenderCash).isNegative) {
      _balanceDueController.text = '0';
    } else {
      _balanceDueController.text =
          ((cash - advance) - tenderCash).toStringAsFixed(2);
    }
    _saveBill();
  }

  void _clearValues() {
    _cashController.clear();
    _advancePaymentAmount.clear();
    _advanceReceivedController.clear();
    _tenderCashController.clear();
    _balanceController.clear();
    _balanceDueController.clear();
    _partialBalanceController.clear();
    _partialAmountControllers.clear();
    _partialPayments = [];
    _advanceReceivedTotalController.clear();
    _amountReceived = false;
    _partialPayment = false;
    _paymentMode = AppStrings.cash;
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
            } else if (keyEvent.physicalKey == PhysicalKeyboardKey.keyS) {
              if (_keyEvents.contains(PhysicalKeyboardKey.controlLeft) ||
                  _keyEvents.contains(PhysicalKeyboardKey.controlRight)) {
                if (_bills[_selectedBillIndex].items == null ||
                    _bills[_selectedBillIndex].items!.isEmpty) {
                  SnackBarHelper.showWarning(context, 'No Items Added');
                  return;
                }
                _calculateRoundOffs();
                _clearValues();
                await _showSavePopup(context).then((save) {
                  if (save != null && save) {
                    _billsBloc.add(SaveBillPdfAndTransactionEvent());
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
                                    color: appRed,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        const Text(
                                          'Total',
                                          style: TextStyle(
                                              color: appWhite,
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
                            backgroundColor: appBgColor,
                            appBar: TabBar(
                              isScrollable: true,
                              controller: _tabController,
                              labelPadding:
                                  const EdgeInsets.symmetric(horizontal: 32), //
                              tabs: _tabs,
                              indicatorColor: appRed,
                              indicatorWeight: 4,
                              // indicator:
                              //     BoxDecoration(color: appRed.withOpacity(0.9)),
                              onTap: (index) {
                                _billsBloc
                                    .add(ChangeSelectedBillIndex(index: index));
                                _selectedBillIndex = index;
                                setState(() {});
                              },
                              padding: const EdgeInsets.all(0),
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
                                      _generateTabs();
                                      // _tabHeadings[_selectedBillIndex] = reg;
                                      setState(() {});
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
                        color: appBgColorLight,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildBillGenerator(),
                            // _buildSeriesSelection(),
                            _addNewBillCard(),
                            _clearBillCard(context),
                            _advanceCard(context),
                            _saveCard(context),
                            _printCard(context),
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

  Future<bool?> _showConfirmAdminPasswordDialog() {
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;
    bool isPasswordVisible = false;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (BuildContext context, setState) {
          return BlocConsumer<BillsBloc, BillsState>(
            listener: (context, state) {
              if (state is AdminLoadingState) {
                if (state.isLoading) {
                  loading = state.isLoading;
                }
              }
              if (state is AdminPasswordState) {
                if (state.isValid) {
                  loading = false;
                  Navigator.pop(context, true);
                } else {
                  loading = false;
                  invalidState = true;
                }
                if (state is BillsErrorState) {
                  loading = false;
                }
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'Enter Admin Password To Proceed',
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
                        _billsBloc.add(GetAdminPasswordEvent(
                          adminPassword: adminPasswordController.text.trim(),
                        ));
                      },
                      child: const Text(
                        'Confirm',
                        style: TextStyle(color: Colors.green),
                      )),
                ],
              );
            },
          );
        });
      },
    );
  }

  Column _buildBillGenerator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8, left: 16),
          child: Text(
            'Bill Generated By',
            style: TextStyle(color: appWhite),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppDropdownInput<Employee?>(
            fillColor: appWhite.withOpacity(0.1),
            iconEnabledColor: appWhite,
            labelStyle: const TextStyle(color: appWhite),
            dropdownColor: appGreyMedium,
            style: const TextStyle(color: appWhite),
            hintText: 'Select',
            getLabel: (val) => Utils.parseString(val?.employeeName),
            value: _selectedEmployee,
            options: _employeeList,
            onChanged: (val) async {
              if (val != null) {
                if (val.employeeName == AppStrings.admin) {
                  final valid =
                      await _showConfirmAdminPasswordDialog() ?? false;
                  if (valid) {
                    _selectedEmployee = val;
                    _billsBloc.add(
                        UpdateBillGeneratorEvent(employee: _selectedEmployee!));
                  }
                } else {
                  _selectedEmployee = val;
                  _billsBloc.add(
                      UpdateBillGeneratorEvent(employee: _selectedEmployee!));
                }
              }
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  Column _buildSeriesSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8, left: 16),
          child: Text(
            'Select Series',
            style: TextStyle(color: appWhite),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: AppDropdownInput<String?>(
            fillColor: appWhite.withOpacity(0.1),
            iconEnabledColor: appWhite,
            labelStyle: const TextStyle(color: appWhite),
            dropdownColor: appGreyMedium,
            style: const TextStyle(color: appWhite),
            hintText: 'Select',
            getLabel: (val) => Utils.parseString(val),
            value: _selectedSeries,
            options: AppLists.alphabets,
            onChanged: (val) async {
              _selectedSeries = val;
              if (_selectedSeries != null)
                // _billsBloc.add(SaveBillSeriesEvent(series: _selectedSeries));
                setState(() {});
            },
          ),
        ),
      ],
    );
  }

  InkWell _addNewBillCard() {
    return InkWell(
      onTap: () async {
        _billsBloc.add(
          AddNewBillsEvent(),
        );
      },
      child: PrimaryCard(
        height: 100,
        width: 100,
        color: Colors.deepPurpleAccent.shade100,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              color: appWhite,
            ),
            Text(
              'Add Bill',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  InkWell _clearBillCard(BuildContext context) {
    return InkWell(
      onTap: () {
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: appBgColorLight,
              title: Text(
                AppMessages.clearBillMessages[0],
                style: const TextStyle(color: appWhite),
              ),
              content: SingleChildScrollView(
                child: ListBody(
                  children: <Widget>[
                    Text(
                      AppMessages.clearBillMessages[1],
                      style: const TextStyle(color: appWhite),
                    ),
                    Text(
                      AppMessages.clearBillMessages[2],
                      style: const TextStyle(color: appWhite),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text(
                    AppStrings.cancel,
                    style: TextStyle(color: greyDark),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text(
                    AppStrings.clear,
                    style: TextStyle(color: greyLight),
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
      child: PrimaryCard(
        height: 100,
        width: 100,
        color: Colors.redAccent.shade100,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.close,
              color: appWhite,
            ),
            Text(
              'Clear Bill',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  InkWell _advanceCard(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (_bills[_selectedBillIndex].transactionCompleted) {
          SnackBarHelper.showWarning(context,
              'Billing Completed, Please Choose another Bill to continue');
          return;
        }

        _clearValues();
        await _showAddAdvancePopup(context).then((save) {
          if (save != null && save) {
            _saveAdvancePayment();
          }
          // if (save != null && save) {
          //   _billsBloc.add(
          //     SaveBillPdfAndTransactionEvent(),
          //   );
          // }
        });
      },
      child: const PrimaryCard(
        height: 100,
        width: 100,
        color: Colors.blueGrey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.currency_rupee_rounded,
              color: appWhite,
            ),
            Text(
              'Advance',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  InkWell _saveCard(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (_bills[_selectedBillIndex].items == null ||
            _bills[_selectedBillIndex].items!.isEmpty) {
          SnackBarHelper.showWarning(context, 'No Items Added');
          return;
        }
        if (_bills[_selectedBillIndex].transactionCompleted) {
          SnackBarHelper.showWarning(context, 'Bill has Already Been Saved');
          return;
        }
        _calculateRoundOffs();
        _clearValues();
        await _showSavePopup(context).then((save) {
          if (save != null && save) {
            _billsBloc.add(
              SaveBillPdfAndTransactionEvent(),
            );
          }
        });
      },
      child: PrimaryCard(
        height: 100,
        width: 100,
        color: Colors.blueAccent.shade100,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Save Bill',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.w500),
            ),
            Text(
              'ctrl S',
              style: TextStyle(color: appWhite, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  InkWell _printCard(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (_bills[_selectedBillIndex].items == null ||
            _bills[_selectedBillIndex].items!.isEmpty) {
          SnackBarHelper.showWarning(context, 'No Items Added');
          return;
        } else if (_bills[_selectedBillIndex].transactionCompleted) {
          _billsBloc.add(PrintOtherBillEvent(bill: _bills[_selectedBillIndex]));
        } else {
          _calculateRoundOffs();
          _clearValues();
          await _showPrintPopup(context).then((print) {
            if (print != null && print) {
              _billsBloc.add(PrintBillEvent());
            }
          });
        }
      },
      child: const PrimaryCard(
        height: 100,
        width: 100,
        color: secondaryColor1,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Print',
              style: TextStyle(color: appWhite, fontWeight: FontWeight.w500),
            ),
            Text(
              'ctrl P',
              style: TextStyle(color: appWhite, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showAddAdvancePopup(BuildContext context) {
    _partialPayments = [
      PartialPayment(
        id: Utils.generateRandomId(),
        paymentMode: AppStrings.cash,
        amount: '0',
      ),
      PartialPayment(
        id: Utils.generateRandomId(),
        paymentMode: AppStrings.bank,
        amount: '0',
      )
    ];
    _partialAmountControllers = [
      TextEditingController(),
      TextEditingController(),
    ];

    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, innerState) {
          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.keyP,
                  includeRepeats: false, control: true): () async {
                // _billsBloc.add(PrintBillEvent());
                // context.pop();
              },
            },
            child: AlertDialog(
              backgroundColor: appGrey,
              title: Text(
                'Add Advance Payment for Bill ${_bills[_selectedBillIndex].invoiceId}',
                style: const TextStyle(color: appWhite),
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.4,
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      const SizedBox(
                        height: 8,
                      ),

                      // _partialPaymentCheckBox(innerState),
                      _buildPartialPaymentsNew(context, innerState),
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
                _buildCancelButton(context),
                TextButton(
                  child: const Text(
                    'Add Advance',
                    style: TextStyle(
                        color: secondaryColor1, fontWeight: FontWeight.bold),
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

  Future<bool?> _showPrintPopup(BuildContext context) {
    bool isLoading = false;
    List<Bill> advances = [];
    double totalAdvances = 0;
    int billNumber = 0;
    _partialPayments = [
      PartialPayment(
        id: Utils.generateRandomId(),
        paymentMode: AppStrings.cash,
      ),
      PartialPayment(
        id: Utils.generateRandomId(),
        paymentMode: AppStrings.bank,
      )
    ];
    _partialAmountControllers = [
      TextEditingController(),
      TextEditingController(),
    ];
    // final grandTotal = double.tryParse(_grandTotalController.text) ?? 0;
    // final advance = double.tryParse(_advanceReceivedController.text) ?? 0;

    // _tenderCashController.text = (grandTotal - advance).toStringAsFixed(2);
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        _billsBloc.add(GetTransactionCountEvent());
        if (_bills[_selectedBillIndex].hasAdvance != null &&
            _bills[_selectedBillIndex].hasAdvance!) {
          _billsBloc.add(GetAdvancePaymentsOfInvoiceEvent(
              invoiceId: _bills[_selectedBillIndex].invoiceId));
        }
        return StatefulBuilder(builder: (context, innerState) {
          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.keyP,
                  includeRepeats: false, control: true): () async {},
            },
            child: BlocConsumer<BillsBloc, BillsState>(
              listener: (context, state) {
                if (state is AdvanceFetchLoadingState) {
                  isLoading = state.isLoading;
                }
                if (state is AdvancePaymentsLoadedState) {
                  advances = state.advances;
                  for (var element in advances) {
                    totalAdvances = totalAdvances +
                        (double.tryParse(element.grandTotal ?? '0') ?? 0);
                    _advanceReceivedController.text =
                        totalAdvances.toStringAsFixed(2);
                    _balanceReceivableController.text =
                        ((double.tryParse(_grandTotalController.text) ?? 0) -
                                totalAdvances)
                            .toStringAsFixed(2);
                  }
                }
                if (state is TransactionCountFetchedState) {
                  billNumber = state.count;
                  billNumber = billNumber + 1;
                }
                innerState(() {});
              },
              builder: (context, state) {
                return AlertDialog(
                  backgroundColor: appGrey,
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bill Details',
                        style: TextStyle(color: appWhite),
                      ),
                      Text(
                        '#$billNumber',
                        style: const TextStyle(color: appWhite),
                      ),
                    ],
                  ),
                  content: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.4,
                    child: SingleChildScrollView(
                      child: Form(
                        key: _printFormKey,
                        child: Column(
                          children: isLoading
                              ? [
                                  const AppLoader(),
                                ]
                              : <Widget>[
                                  _buildSubTotal(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  _buildRoundOff(totalAdvances, innerState),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  _buildGrandTotal(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  if (_bills[_selectedBillIndex].hasAdvance !=
                                          null &&
                                      _bills[_selectedBillIndex]
                                          .hasAdvance!) ...[
                                    _buildAdvanceReceived(),
                                    _buildBalanceReceivable()
                                  ],
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  // _buildTenderCash(innerState),
                                  _buildPartialPaymentsNew(context, innerState),
                                  _buildBalanceDue(),
                                  _buildBalance(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                ],
                        ),
                      ),
                    ),
                  ),
                  actions: <Widget>[
                    _buildCancelButton(context),
                    TextButton(
                      child: const Text(
                        AppStrings.print,
                        style: TextStyle(
                            color: secondaryColor1,
                            fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        if (_printFormKey.currentState!.validate()) {
                          bool isValid = true;
                          if (_tenderCashController.text.isEmpty &&
                              _partialAmountControllers[1].text.isEmpty) {
                            isValid = false;
                          }
                          if (!isValid) {
                            SnackBarHelper.showError(
                                context, 'Please Enter the Amount');
                          } else {
                            Navigator.pop(context, true);
                          }
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          );
        });
      },
    );
  }
  // Future<bool?> _showPrintPopup(BuildContext context) {
  //   bool isLoading = false;
  //   List<Bill> advances = [];
  //   double totalAdvances = 0;
  //   _partialPayments=[
  //   PartialPayment(id: Utils.generateRandomId(),
  //   paymentMode: AppStrings.cash,
  //   ),
  //   PartialPayment(id: Utils.generateRandomId(),
  //    paymentMode: AppStrings.card,
  //   )
  //  ];
  //    _partialAmountControllers
  //                              =[
  //                               TextEditingController(),
  //                               TextEditingController(),
  //                              ];
  //   return showDialog<bool>(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (BuildContext context) {
  //       if (_bills[_selectedBillIndex].hasAdvance != null &&
  //           _bills[_selectedBillIndex].hasAdvance!) {
  //         _billsBloc.add(GetAdvancePaymentsOfInvoiceEvent(
  //             invoiceId: _bills[_selectedBillIndex].invoiceId));
  //       }
  //       return StatefulBuilder(builder: (context, innerState) {
  //         return CallbackShortcuts(
  //           bindings: <ShortcutActivator, VoidCallback>{
  //             const SingleActivator(LogicalKeyboardKey.keyP,
  //                 includeRepeats: false, control: true): () async {
  //               // _billsBloc.add(PrintBillEvent());
  //               // context.pop();
  //             },
  //           },
  //           child: BlocConsumer<BillsBloc, BillsState>(
  //             listener: (context, state) {
  //               if (state is AdvanceFetchLoadingState) {
  //                 isLoading = state.isLoading;
  //               }
  //               if (state is AdvancePaymentsLoadedState) {
  //                 advances = state.advances;
  //                 for (var element in advances) {
  //                   totalAdvances = totalAdvances +
  //                       (double.tryParse(element.grandTotal ?? '0') ?? 0);
  //                   _advanceReceivedController.text =
  //                       totalAdvances.toStringAsFixed(2);
  //                   _balanceReceivableController.text =
  //                       ((double.tryParse(_grandTotalController.text) ?? 0) -
  //                               totalAdvances)
  //                           .toStringAsFixed(2);
  //                 }
  //                 // _advanceReceivedTotalController.text =
  //                 //     totalAdvances.toStringAsFixed(2);
  //               }
  //               innerState(() {});
  //             },
  //             builder: (context, state) {
  //               return AlertDialog(
  //                 backgroundColor: appGrey,
  //                 title: const Text(
  //                   'Bill Details',
  //                   style: TextStyle(color: appWhite),
  //                 ),
  //                 content: SizedBox(
  //                   width: MediaQuery.of(context).size.width * 0.4,
  //                   child: SingleChildScrollView(
  //                     child: Form(
  //                       key: _printFormKey,
  //                       child: Column(
  //                         children: isLoading
  //                             ? [
  //                                 const AppLoader(),
  //                               ]
  //                             : <Widget>[
  //                                 _buildSubTotal(),
  //                                 const SizedBox(
  //                                   height: 8,
  //                                 ),
  //                                 _buildRoundOff(totalAdvances, innerState),
  //                                 const SizedBox(
  //                                   height: 8,
  //                                 ),
  //                                 _buildGrandTotal(),
  //                                 const SizedBox(
  //                                   height: 8,
  //                                 ),
  //                                 if (_bills[_selectedBillIndex].hasAdvance !=
  //                                         null &&
  //                                     _bills[_selectedBillIndex]
  //                                         .hasAdvance!) ...[
  //                                   _buildAdvanceReceived(),
  //                                   _buildBalanceReceivable()
  //                                 ],
  //                                 _buildTenderCash(innerState),
  //                                 // _partialPaymentCheckBox(innerState),
  //                                 if (true) ...[
  //                                   _buildPartialPaymentsNew(context, innerState),
  //                                   // _buildPartialPayments(context, innerState),
  //                                 ],
  //                                 _buildBalanceDue(),
  //                                 // if (!_partialPayment)
  //                                 //   _buildPaymentMode(context, innerState),
  //                                 const SizedBox(
  //                                   height: 8,
  //                                 ),
  //                                 const SizedBox(
  //                                   height: 8,
  //                                 ),
  //                               ],
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //                 actions: <Widget>[
  //                   _buildCancelButton(context),
  //                   TextButton(
  //                     child: const Text(
  //                       AppStrings.print,
  //                       style: TextStyle(
  //                           color: secondaryColor1,
  //                           fontWeight: FontWeight.bold),
  //                     ),
  //                     onPressed: () {
  //                       if (_printFormKey.currentState!.validate()) {
  //                         bool isValid = true;
  //                         if (_partialPayment) {
  //                           for (var payment in _partialPayments) {
  //                             if (payment.paymentMode == null ||
  //                                 payment.paymentMode!.isEmpty) {
  //                               isValid = false;

  //                               if (!isValid) {
  //                                 break;
  //                               }
  //                             }
  //                             if (!isValid) {
  //                               break;
  //                             }
  //                           }
  //                         }
  //                         if (!isValid) {
  //                           SnackBarHelper.showError(
  //                               context, 'Missing Partial Payment Types');
  //                         } else {
  //                           Navigator.pop(context, true);
  //                         }
  //                       }
  //                     },
  //                   ),
  //                 ],
  //               );
  //             },
  //           ),
  //         );
  //       });
  //     },
  //   );
  // }

  Row _buildBalanceReceivable() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(
            child: Text(
          "Balance Receivable",
          style: TextStyle(color: appWhite),
        )),
        const Spacer(),
        Expanded(
          child: TextFormField(
            readOnly: true,
            textAlign: TextAlign.end,
            controller: _balanceReceivableController,
            style: const TextStyle(
              color: appWhite,
              // fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefix: Text(
                currency,
                style: TextStyle(
                  color: appWhite,
                  fontSize: 21,
                ),
              ),
            ),
            onChanged: (val) {},
          ),
        ),
      ],
    );
  }

  Row _buildAdvanceReceived() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const SizedBox(
            child: Text(
          "Advance Received",
          style: TextStyle(color: appWhite),
        )),
        const Spacer(),
        Expanded(
          child: TextFormField(
            readOnly: true,
            textAlign: TextAlign.end,
            controller: _advanceReceivedController,
            style: const TextStyle(
              color: appWhite,
              // fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefix: Text(
                currency,
                style: TextStyle(
                  color: appWhite,
                  fontSize: 21,
                ),
              ),
            ),
            onChanged: (val) {},
          ),
        ),
      ],
    );
  }

  Future<bool?> _showSavePopup(BuildContext context) {
    bool isLoading = false;
    List<Bill> advances = [];
    double totalAdvances = 0;
    int billNumber = 0;
    _partialPayments = [
      PartialPayment(
        id: Utils.generateRandomId(),
        paymentMode: AppStrings.cash,
        amount: '0',
      ),
      PartialPayment(
        id: Utils.generateRandomId(),
        paymentMode: AppStrings.bank,
        amount: '0',
      )
    ];
    _partialAmountControllers = [
      TextEditingController(),
      TextEditingController(),
    ];
    final grandTotal = double.tryParse(_grandTotalController.text) ?? 0;
    final advance = double.tryParse(_advanceReceivedController.text) ?? 0;

    _tenderCashController.text = (grandTotal - advance).toStringAsFixed(2);
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        _billsBloc.add(GetTransactionCountEvent());
        if (_bills[_selectedBillIndex].hasAdvance != null &&
            _bills[_selectedBillIndex].hasAdvance!) {
          _billsBloc.add(GetAdvancePaymentsOfInvoiceEvent(
              invoiceId: _bills[_selectedBillIndex].invoiceId));
        }
        return StatefulBuilder(builder: (context, innerState) {
          return CallbackShortcuts(
            bindings: <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.keyP,
                  includeRepeats: false, control: true): () async {
                // _billsBloc.add(PrintBillEvent());
                // context.pop();
              },
            },
            child: BlocConsumer<BillsBloc, BillsState>(
              listener: (context, state) {
                if (state is AdvanceFetchLoadingState) {
                  isLoading = state.isLoading;
                }
                if (state is AdvancePaymentsLoadedState) {
                  advances = state.advances;
                  for (var element in advances) {
                    totalAdvances = totalAdvances +
                        (double.tryParse(element.grandTotal ?? '0') ?? 0);
                    _advanceReceivedController.text =
                        totalAdvances.toStringAsFixed(2);
                    _bills[_selectedBillIndex].advanceTotal =
                        totalAdvances.toStringAsFixed(2);
                    _balanceReceivableController.text =
                        ((double.tryParse(_grandTotalController.text) ?? 0) -
                                totalAdvances)
                            .toStringAsFixed(2);
                  }

                  // _advanceReceivedTotalController.text =
                  // totalAdvances.toStringAsFixed(2);
                }
                if (state is TransactionCountFetchedState) {
                  billNumber = state.count;
                  billNumber = billNumber + 1;
                }
                innerState(() {});
              },
              builder: (context, state) {
                return AlertDialog(
                  backgroundColor: appGrey,
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bill Details',
                        style: TextStyle(color: appWhite),
                      ),
                      Text(
                        '#$billNumber',
                        style: const TextStyle(color: appWhite),
                      ),
                    ],
                  ),
                  content: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.4,
                    child: SingleChildScrollView(
                      child: Form(
                        key: _saveFormKey,
                        child: Column(
                          children: isLoading
                              ? [
                                  const AppLoader(),
                                ]
                              : <Widget>[
                                  _buildSubTotal(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  _buildRoundOff(totalAdvances, innerState),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  _buildGrandTotal(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  if (_bills[_selectedBillIndex].hasAdvance !=
                                          null &&
                                      _bills[_selectedBillIndex]
                                          .hasAdvance!) ...[
                                    _buildAdvanceReceived(),
                                    _buildBalanceReceivable()
                                  ],
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  _buildPartialPaymentsNew(context, innerState),
                                  _buildBalanceDue(),
                                  _buildBalance(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                ],
                        ),
                      ),
                    ),
                  ),
                  actions: <Widget>[
                    _buildCancelButton(context),
                    TextButton(
                      child: const Text(
                        AppStrings.save,
                        style: TextStyle(
                            color: secondaryColor1,
                            fontWeight: FontWeight.bold),
                      ),
                      onPressed: () {
                        if (_saveFormKey.currentState!.validate()) {
                          bool isValid = true;
                          if (_partialAmountControllers[0].text.isEmpty &&
                              _partialAmountControllers[1].text.isEmpty) {
                            isValid = false;
                          }
                          if (!isValid) {
                            SnackBarHelper.showError(
                                context, 'Missing Partial Payment Types');
                          } else {
                            Navigator.pop(context, true);
                          }
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          );
        });
      },
    );
  }

  Future<bool?> _showAdvancesPaidPopup(BuildContext context, String invoiceId) {
    bool isLoading = false;
    List<Bill> advances = [];
    double totalAdvances = 0;
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(builder: (context, innerState) {
          _billsBloc
              .add(GetAdvancePaymentsOfInvoiceEvent(invoiceId: invoiceId));
          return BlocConsumer<BillsBloc, BillsState>(
            listener: (context, state) {
              if (state is AdvanceFetchLoadingState) {
                isLoading = state.isLoading;
              }
              if (state is AdvancePaymentsLoadedState) {
                advances = state.advances;
                for (var element in advances) {
                  totalAdvances = totalAdvances +
                      (double.tryParse(element.grandTotal ?? '0') ?? 0);
                }
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appGrey,
                title: const Text(
                  'Advances Paid',
                  style: TextStyle(color: appWhite),
                ),
                content: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.4,
                  child: SingleChildScrollView(
                    child: Column(
                      children: isLoading
                          ? [
                              const AppLoader(),
                            ]
                          : <Widget>[
                              Row(
                                children: [
                                  Expanded(
                                    child: DataTable(
                                      border: TableBorder(
                                        horizontalInside: BorderSide(
                                          width: 1,
                                          color: appGreyMedium.withOpacity(0.5),
                                        ),
                                      ),
                                      columns: const [
                                        DataColumn(
                                          label: Text(
                                            'Date',
                                            style: TextStyle(color: appWhite),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Advance Amount $currency',
                                            style: TextStyle(color: appWhite),
                                          ),
                                        ),
                                      ],
                                      rows: List.generate(advances.length,
                                          (index) {
                                        return DataRow(cells: [
                                          DataCell(Text(
                                            DateHelper.convertDateToString(
                                                advances[index].invoiceDate),
                                            style: const TextStyle(
                                                color: appWhite),
                                          )),
                                          DataCell(Text(
                                            Utils.parseCash(
                                                advances[index].grandTotal),
                                            style: const TextStyle(
                                                color: appWhite),
                                          )),
                                        ]);
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 32,
                              ),
                              dashedLine(color: appGreyMedium),
                              const SizedBox(
                                height: 8,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    const Text(
                                      'Total',
                                      style: TextStyle(
                                          color: appWhite,
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      Utils.parseCash(
                                          totalAdvances.toStringAsFixed(2)),
                                      style: const TextStyle(
                                          color: appWhite,
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              )
                            ],
                    ),
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    child: const Text(
                      'Close',
                      style: TextStyle(
                          color: appGreyMedium, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      // _clearValues();
                      Navigator.pop(context, false);
                    },
                  ),
                ],
              );
            },
          );
        });
      },
    );
  }

  TextButton _buildCancelButton(BuildContext context) {
    return TextButton(
      child: const Text(
        AppStrings.cancel,
        style: TextStyle(color: greyDark),
      ),
      onPressed: () {
        // _clearValues();
        Navigator.pop(context, false);
      },
    );
  }

  Row _buildPaymentMode(BuildContext context, StateSetter innerState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Payment Mode",
          style: TextStyle(color: appWhite),
        ),
        const SizedBox(
          width: 16,
        ),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.08,
          child: AppDropdownInput<String?>(
            fillColor: appWhite.withOpacity(0.1),
            iconEnabledColor: appWhite,
            labelStyle: const TextStyle(color: appWhite),
            dropdownColor: appGreyMedium,
            style: const TextStyle(color: appWhite),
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
    );
  }

  Row _buildBalanceDue() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
            flex: 2,
            child: Text(
              "Balance Due",
              style: TextStyle(color: appWhite),
            )),
        const Spacer(),
        Expanded(
          child: TextFormField(
            focusNode: _balanceDueFocusNode,
            readOnly: true,
            textAlign: TextAlign.end,
            controller: _balanceDueController,
            style: const TextStyle(
              color: appWhite,
              // fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefix: Text(
                currency,
                style: TextStyle(
                  color: appWhite,
                  fontSize: 21,
                ),
              ),
            ),
            onChanged: (val) {},
          ),
        ),
      ],
    );
  }

  Row _buildBalance() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Expanded(
            flex: 2,
            child: Text(
              "Balance",
              style: TextStyle(color: appWhite),
            )),
        const Spacer(),
        Expanded(
          child: TextFormField(
            readOnly: true,
            textAlign: TextAlign.end,
            controller: _balanceController,
            style: const TextStyle(
              color: appWhite,
              // fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefix: Text(
                "- $currency",
                style: TextStyle(
                  color: appWhite,
                  fontSize: 21,
                ),
              ),
            ),
            onChanged: (val) {},
          ),
        ),
      ],
    );
  }

  Widget _buildPartialPaymentsNew(
      BuildContext context, StateSetter innerState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.4,
          child: Column(
            children: [
              _buildCashPayment(innerState),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 2,
                    child: AppDropdownInput<String?>(
                      fillColor: appWhite.withOpacity(0.1),
                      hintText: 'Payment Mode',
                      iconEnabledColor: appWhite,
                      labelStyle: const TextStyle(color: appWhite),
                      dropdownColor: appGreyMedium,
                      style: const TextStyle(color: appWhite),
                      getLabel: (value) => value ?? "",
                      options: AppLists.paymentMode,
                      value: _partialPayments[1].paymentMode,
                      onChanged: null,
                    ),
                  ),
                  const Spacer(),
                  Expanded(
                    child: GestureDetector(
                      onDoubleTap: () {
                        _tenderCashController.text = _grandTotalController.text;
                        _partialAmountControllers[1].text =
                            _grandTotalController.text;
                        _partialPayments[1].amount = _grandTotalController.text;

                        double paidAmount =
                            (double.tryParse(_grandTotalController.text) ?? 0);

                        final partialBalance =
                            ((double.tryParse(_tenderCashController.text) ??
                                    0) -
                                paidAmount);

                        _partialBalanceController.text =
                            partialBalance.toStringAsFixed(2);
                        _balanceController.text =
                            partialBalance.toStringAsFixed(2);
                        _saveBill();
                        innerState(() {});
                      },
                      child: TextFormField(
                        textInputAction: TextInputAction.next,
                        textAlign: TextAlign.end,
                        controller: _partialAmountControllers[1],
                        style: const TextStyle(
                          color: appWhite,
                          fontSize: 19,
                        ),
                        cursorColor: appRedLowSat,
                        decoration: const InputDecoration(
                          isDense: true,
                          hintText: 'Enter Amount',
                          hintStyle:
                              TextStyle(color: appGreyMedium, fontSize: 15),
                          border: OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: appWhite)),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: appGreyLight)),
                          prefix: Text(
                            currency,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: appWhite,
                                fontSize: 21),
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                        ],
                        onChanged: (val) {
                          final cashAmount = double.tryParse(
                                  _partialAmountControllers[0].text) ??
                              0;
                          final advanceAmount = double.tryParse(
                                  _bills[_selectedBillIndex].advanceTotal ??
                                      '0') ??
                              0;
                          _partialPayments[1].amount = val;
                          _tenderCashController.text =
                              ((double.tryParse(val) ?? 0) + cashAmount)
                                  .toString();
                          if (((double.tryParse(val) ?? 0) + cashAmount) <
                              (double.tryParse(_grandTotalController.text) ??
                                      0) -
                                  advanceAmount) {
                            _balanceController.text = '0';
                            _balanceDueController.text =
                                ((double.tryParse(_grandTotalController.text) ??
                                            0) -
                                        advanceAmount -
                                        cashAmount -
                                        (double.tryParse(val) ?? 0))
                                    .toString();
                          } else if (((double.tryParse(val) ?? 0) +
                                  cashAmount) >=
                              (double.tryParse(_grandTotalController.text) ??
                                      0) -
                                  advanceAmount) {
                            _balanceDueController.text = '0';
                            _balanceController.text = ((double.tryParse(val) ??
                                        0) -
                                    ((double.tryParse(
                                                _grandTotalController.text) ??
                                            0) -
                                        advanceAmount) +
                                    cashAmount)
                                .toString();
                          }

                          _saveBill();
                          innerState(() {});
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ListView.builder(
          //   shrinkWrap: true,
          //   physics: const NeverScrollableScrollPhysics(),
          //   itemCount: _partialPayments.length,
          //   itemBuilder: (context, index) {
          //     return Padding(
          //       padding: const EdgeInsets.symmetric(vertical: 2),
          //       child: Row(
          //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //         children: [
          //           Expanded(
          //             flex: 2,
          //             child: AppDropdownInput<String?>(
          //               fillColor: appWhite.withOpacity(0.1),
          //               hintText: 'Payment Mode',
          //               iconEnabledColor: appWhite,
          //               labelStyle: const TextStyle(color: appWhite),
          //               dropdownColor: appGreyMedium,
          //               style: const TextStyle(color: appWhite),
          //               getLabel: (value) => value ?? "",
          //               options: AppLists.paymentMode,
          //               value: _partialPayments[index].paymentMode,
          //               onChanged: null,
          //             ),
          //           ),

          //           const Spacer(),
          //           Expanded(
          //             child: GestureDetector(
          //               onDoubleTap: () {
          //                 _tenderCashController.text =
          //                     _grandTotalController.text;
          //                 _partialAmountControllers[index].text =
          //                     _grandTotalController.text;
          //                 _partialPayments[index].amount =
          //                     _grandTotalController.text;

          //                 double paidAmount =
          //                     (double.tryParse(_grandTotalController.text) ??
          //                         0);

          //                 final partialBalance =
          //                     ((double.tryParse(_tenderCashController.text) ??
          //                             0) -
          //                         paidAmount);

          //                 _partialBalanceController.text =
          //                     partialBalance.toStringAsFixed(2);
          //                 _balanceController.text =
          //                     partialBalance.toStringAsFixed(2);
          //                 _saveBill();
          //                 innerState(() {});
          //               },
          //               child: TextFormField(
          //                 autofocus: index == 0,
          //                 textInputAction: TextInputAction.next,
          //                 textAlign: TextAlign.end,
          //                 controller: index == 0
          //                     ? _tenderCashController
          //                     : _partialAmountControllers[index],
          //                 style: const TextStyle(
          //                   color: appWhite,
          //                   fontSize: 19,
          //                 ),
          //                 cursorColor: appRedLowSat,
          //                 decoration: const InputDecoration(
          //                   isDense: true,
          //                   hintText: 'Enter Amount',
          //                   hintStyle:
          //                       TextStyle(color: appGreyMedium, fontSize: 15),
          //                   border: OutlineInputBorder(),
          //                   focusedBorder: OutlineInputBorder(
          //                       borderSide: BorderSide(color: appWhite)),
          //                   enabledBorder: OutlineInputBorder(
          //                       borderSide: BorderSide(color: appGreyLight)),
          //                   prefix: Text(
          //                     currency,
          //                     style: TextStyle(
          //                         fontWeight: FontWeight.bold,
          //                         color: appWhite,
          //                         fontSize: 21),
          //                   ),
          //                 ),
          //                 inputFormatters: [
          //                   FilteringTextInputFormatter.allow(
          //                       RegExp('[0-9.]')),
          //                 ],
          //                 onChanged: (val) {
          //                   // _partialPayments[index].amount = val;

          //                   if (index == 0) {
          //                     _partialPayments[index].amount =
          //                         _grandTotalController.text;

          //                     if ((double.tryParse(val) ?? 0) <
          //                         (double.tryParse(
          //                                 _grandTotalController.text) ??
          //                             0)) {
          //                       _balanceController.text = '0';
          //                       _balanceDueController
          //                           .text = ((double.tryParse(
          //                                       _grandTotalController.text) ??
          //                                   0) -
          //                               (double.tryParse(val) ?? 0))
          //                           .toString();
          //                     } else if ((double.tryParse(val) ?? 0) >=
          //                         (double.tryParse(
          //                                 _grandTotalController.text) ??
          //                             0)) {
          //                       _balanceDueController.text = '0';
          //                       _balanceController
          //                           .text = ((double.tryParse(val) ?? 0) -
          //                               (double.tryParse(
          //                                       _grandTotalController.text) ??
          //                                   0))
          //                           .toString();
          //                     }
          //                   } else {
          //                     double paidAmount = 0;
          //                     if (_partialPayments.isNotEmpty) {
          //                       for (var payment in _partialPayments) {
          //                         paidAmount = paidAmount +
          //                             (double.tryParse(
          //                                     payment.amount ?? '0') ??
          //                                 0);
          //                       }
          //                     }

          //                     final partialBalance = ((double.tryParse(
          //                                 _tenderCashController.text) ??
          //                             0) -
          //                         paidAmount);

          //                     _partialBalanceController.text =
          //                         partialBalance.toStringAsFixed(2);
          //                     _balanceController.text =
          //                         partialBalance.toStringAsFixed(2);

          //                     double cash = double.tryParse(
          //                             _grandTotalController.text) ??
          //                         0;
          //                     double advance = double.tryParse(
          //                             _advanceReceivedController.text) ??
          //                         0;
          //                     double tenderCash = double.tryParse(
          //                             _tenderCashController.text) ??
          //                         0;
          //                     if (((cash - advance) - tenderCash)
          //                         .isNegative) {
          //                       _balanceDueController.text = '0';
          //                     } else {
          //                       _balanceDueController.text =
          //                           ((cash - advance) -
          //                                   tenderCash +
          //                                   partialBalance)
          //                               .toStringAsFixed(2);
          //                     }
          //                   }

          //                   _saveBill();
          //                   innerState(() {});
          //                 },
          //               ),
          //             ),
          //           ),
          //         ],
          //       ),
          //     );
          //   }),
        ),
        //  Text(
        //   "Balance ${_partialBalanceController.text}",
        //   style: const TextStyle(color: greyLightest),
        // ),
      ],
    );
  }

  Row _buildCashPayment(StateSetter innerState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 2,
          child: AppDropdownInput<String?>(
            fillColor: appWhite.withOpacity(0.1),
            hintText: 'Payment Mode',
            iconEnabledColor: appWhite,
            labelStyle: const TextStyle(color: appWhite),
            dropdownColor: appGreyMedium,
            style: const TextStyle(color: appWhite),
            getLabel: (value) => value ?? "",
            options: AppLists.paymentMode,
            value: _partialPayments[0].paymentMode,
            onChanged: null,
          ),
        ),
        const Spacer(),
        Expanded(
          child: GestureDetector(
            onDoubleTap: () {
              _tenderCashController.text = _grandTotalController.text;
              _partialAmountControllers[0].text = _grandTotalController.text;
              _partialPayments[0].amount = _grandTotalController.text;

              double paidAmount =
                  (double.tryParse(_grandTotalController.text) ?? 0);

              final partialBalance =
                  ((double.tryParse(_tenderCashController.text) ?? 0) -
                      paidAmount);

              _partialBalanceController.text =
                  partialBalance.toStringAsFixed(2);
              _balanceController.text = partialBalance.toStringAsFixed(2);
              _saveBill();
              innerState(() {});
            },
            child: TextFormField(
              autofocus: true,
              textInputAction: TextInputAction.next,
              textAlign: TextAlign.end,
              controller: _partialAmountControllers[0],
              style: const TextStyle(
                color: appWhite,
                fontSize: 19,
              ),
              cursorColor: appRedLowSat,
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'Enter Amount',
                hintStyle: TextStyle(color: appGreyMedium, fontSize: 15),
                border: OutlineInputBorder(),
                focusedBorder:
                    OutlineInputBorder(borderSide: BorderSide(color: appWhite)),
                enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: appGreyLight)),
                prefix: Text(
                  currency,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: appWhite,
                      fontSize: 21),
                ),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
              ],
              onChanged: (val) {
                // _partialPayments[index].amount = val;
                final bankAmount =
                    double.tryParse(_partialAmountControllers[1].text) ?? 0;
                final advanceAmount = double.tryParse(
                        _bills[_selectedBillIndex].advanceTotal ?? '0') ??
                    0;
                _tenderCashController.text =
                    ((double.tryParse(val) ?? 0) + bankAmount).toString();
                _partialPayments[0].amount = val;

                if (((double.tryParse(val) ?? 0) + bankAmount) <
                    (double.tryParse(_grandTotalController.text) ?? 0) -
                        advanceAmount) {
                  _balanceController.text = '0';
                  _balanceDueController.text =
                      ((double.tryParse(_grandTotalController.text) ?? 0) -
                              advanceAmount -
                              bankAmount -
                              (double.tryParse(val) ?? 0))
                          .toString();
                } else if (((double.tryParse(val) ?? 0) + bankAmount) >=
                    (double.tryParse(_grandTotalController.text) ?? 0) -
                        advanceAmount) {
                  _balanceDueController.text = '0';
                  _balanceController.text = ((double.tryParse(val) ?? 0) -
                          ((double.tryParse(_grandTotalController.text) ?? 0) -
                              advanceAmount) +
                          bankAmount)
                      .toString();
                }

                _saveBill();
                innerState(() {});
              },
            ),
          ),
        ),
      ],
    );
  }

  DottedBorder _buildPartialPayments(
      BuildContext context, StateSetter innerState) {
    return DottedBorder(
      borderType: BorderType.RRect,
      color: appWhite.withOpacity(0.3),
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
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _partialPayments.length + 1,
                itemBuilder: (context, index) {
                  if (index == _partialPayments.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: TextButton.icon(
                          style: ButtonStyle(
                              backgroundColor: MaterialStatePropertyAll(
                                  appWhite.withOpacity(0.1))),
                          onPressed: () {
                            _partialPayments.add(PartialPayment(
                              id: Utils.generateRandomId(),
                            ));
                            _partialAmountControllers
                                .add(TextEditingController());
                            innerState(() {});
                          },
                          icon: const Icon(
                            Icons.add,
                            color: appWhite,
                          ),
                          label: const Text(
                            'Add',
                            style: TextStyle(color: appWhite),
                          )),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: AppDropdownInput<String?>(
                            fillColor: appWhite.withOpacity(0.1),
                            hintText: 'Payment Mode',
                            iconEnabledColor: appWhite,
                            labelStyle: const TextStyle(color: appWhite),
                            dropdownColor: appGreyMedium,
                            style: const TextStyle(color: appWhite),
                            getLabel: (value) => value ?? "",
                            options: AppLists.paymentMode,
                            value: _partialPayments[index].paymentMode,
                            onChanged: (val) {
                              if ((_partialPayments.firstWhereOrNull(
                                      (element) =>
                                          element.paymentMode == val)) !=
                                  null) {
                                return;
                              } else {
                                innerState(() {
                                  _partialPayments[index].paymentMode = val;
                                });
                              }
                              _saveBill();
                            },
                          ),
                        ),
                        const Spacer(),
                        Expanded(
                          child: TextFormField(
                            textAlign: TextAlign.end,
                            controller: _partialAmountControllers[index],
                            style: const TextStyle(
                              color: appWhite,
                              fontSize: 19,
                            ),
                            cursorColor: appRedLowSat,
                            decoration: const InputDecoration(
                              isDense: true,
                              hintText: 'Enter Amount',
                              hintStyle:
                                  TextStyle(color: appGreyMedium, fontSize: 15),
                              border: OutlineInputBorder(),
                              focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: appWhite)),
                              enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(color: appGreyLight)),
                              prefix: Text(
                                currency,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: appWhite,
                                    fontSize: 21),
                              ),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp('[0-9.]')),
                            ],
                            validator: (val) {
                              if (val == null ||
                                  val.isEmpty ||
                                  double.tryParse(val) == null) {
                                return 'Invalid Value';
                              }
                              return null;
                            },
                            onChanged: (val) {
                              _partialPayments[index].amount = val;
                              double paidAmount = 0;
                              if (_partialPayments.isNotEmpty) {
                                for (var payment in _partialPayments) {
                                  paidAmount = paidAmount +
                                      (double.tryParse(payment.amount ?? '0') ??
                                          0);
                                }
                              }

                              final partialBalance = ((double.tryParse(
                                          _tenderCashController.text) ??
                                      0) -
                                  paidAmount);

                              _partialBalanceController.text =
                                  partialBalance.toStringAsFixed(2);

                              double cash =
                                  double.tryParse(_grandTotalController.text) ??
                                      0;
                              double advance = double.tryParse(
                                      _advanceReceivedController.text) ??
                                  0;
                              double tenderCash =
                                  double.tryParse(_tenderCashController.text) ??
                                      0;
                              if (((cash - advance) - tenderCash).isNegative) {
                                _balanceDueController.text = '0';
                              } else {
                                _balanceDueController.text = ((cash - advance) -
                                        tenderCash +
                                        partialBalance)
                                    .toStringAsFixed(2);
                              }

                              _saveBill();
                              innerState(() {});
                            },
                          ),
                        ),
                        IconButton(
                            onPressed: () {
                              _partialPayments.removeAt(index);
                              double paidAmount = 0;
                              if (_partialPayments.isNotEmpty) {
                                for (var payment in _partialPayments) {
                                  paidAmount = paidAmount +
                                      (double.tryParse(payment.amount ?? '0') ??
                                          0);
                                }
                              }

                              final partialBalance = ((double.tryParse(
                                          _tenderCashController.text) ??
                                      0) -
                                  paidAmount);

                              _partialBalanceController.text =
                                  partialBalance.toStringAsFixed(2);

                              double cash =
                                  double.tryParse(_grandTotalController.text) ??
                                      0;
                              double advance = double.tryParse(
                                      _advanceReceivedController.text) ??
                                  0;
                              double tenderCash =
                                  double.tryParse(_tenderCashController.text) ??
                                      0;
                              if (((cash - advance) - tenderCash).isNegative) {
                                _balanceDueController.text = '0';
                              } else {
                                _balanceDueController.text = ((cash - advance) -
                                        tenderCash +
                                        partialBalance)
                                    .toStringAsFixed(2);
                              }

                              _saveBill();
                              innerState(() {});
                              setState(() {});
                            },
                            icon: const Icon(
                              Icons.close,
                              color: appGreyMedium,
                            ))
                      ],
                    ),
                  );
                }),
          ),
          Text(
            "Balance ${_partialBalanceController.text}",
            style: const TextStyle(color: greyLightest),
          ),
        ],
      ),
    );
  }

  Container _buildSubTotal() {
    return Container(
      decoration: BoxDecoration(
        color: appWhite.withOpacity(0.2),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: appWhite.withOpacity(0.4),
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Sub Total: ",
            style: TextStyle(color: appWhite),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: Text(
              "$currency ${_bills[_selectedBillIndex].subTotal ?? 0}",
              style:
                  const TextStyle(fontWeight: FontWeight.bold, color: appWhite),
            ),
          ),
        ],
      ),
    );
  }

  Row _buildRoundOff(double advance, StateSetter innerState) {
    return Row(
      children: [
        const Expanded(
          flex: 2,
          child: Text(
            "Round Off",
            style: TextStyle(color: appWhite),
          ),
        ),
        const Spacer(),
        Expanded(
          child: TextFormField(
            controller: _roundOffController,
            textAlign: TextAlign.end,
            style: const TextStyle(color: appWhite),
            cursorColor: appRedLowSat,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
            ],
            validator: (val) {
              if (val == null || val.isEmpty || double.tryParse(val) == null) {
                return 'Invalid Value';
              }
              return null;
            },
            decoration: const InputDecoration(
              hintText: 'Round Off',
              isDense: true,
              border: OutlineInputBorder(),
              focusedBorder:
                  OutlineInputBorder(borderSide: BorderSide(color: appWhite)),
              enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: appGreyMedium)),
              prefix: Text(
                '-$currency',
                style: TextStyle(
                    fontSize: 21, fontWeight: FontWeight.bold, color: appWhite),
              ),
            ),
            onChanged: (val) {
              _amountReceived = false;
              _tenderCashController.text = '0';
              _grandTotalController.text = (((double.tryParse(
                              _bills[_selectedBillIndex].subTotal ?? '0') ??
                          0)) -
                      ((double.tryParse(val) ?? 0)))
                  .toStringAsFixed(2);
              _balanceReceivableController.text =
                  ((double.tryParse(_grandTotalController.text) ?? 0) - advance)
                      .toStringAsFixed(2);
              _calculateBalance();
              _calculateBalanceDue();
              _saveBill();
              innerState(() {});
            },
          ),
        ),
      ],
    );
  }

  Row _partialPaymentCheckBox(StateSetter innerState) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const Text(
          'Partial Payment',
          style: TextStyle(color: appWhite),
        ),
        const SizedBox(
          width: 4,
        ),
        Checkbox(
            side: const BorderSide(
              color: greyLight,
            ),
            activeColor: appRed,
            value: _partialPayment,
            onChanged: (val) {
              _partialPayment = val!;
              if (_partialPayment) {
                _partialPayments.add(PartialPayment(
                  id: Utils.generateRandomId(),
                ));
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
        const SizedBox(
            child: Text(
          "Received",
          style: TextStyle(color: appWhite),
        )),
        const Spacer(),
        Expanded(
          child: TextFormField(
            focusNode: _tenderCashFocusNode,
            autofocus: true,
            textAlign: TextAlign.end,
            controller: _tenderCashController,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
            ],
            validator: (val) {
              if (val == null || val.isEmpty || double.tryParse(val) == null) {
                return 'Invalid Value';
              }
              return null;
            },
            cursorColor: appRedLowSat,
            style: const TextStyle(
              color: greyLight,
              fontWeight: FontWeight.bold,
              fontSize: 19,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              prefix: Text(
                currency,
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 21, color: appWhite),
              ),
            ),
            onChanged: (val) {
              _calculateBalance();
              _calculateBalanceDue();
            },
          ),
        ),
        const SizedBox(
          width: 4,
        ),
        Checkbox(
            side: const BorderSide(
              color: greyLight,
            ),
            activeColor: appRed,
            value: _amountReceived,
            onChanged: (val) {
              _amountReceived = val!;
              if (_amountReceived) {
                final grandTotal =
                    double.tryParse(_grandTotalController.text) ?? 0;
                final advance =
                    double.tryParse(_advanceReceivedController.text) ?? 0;

                _tenderCashController.text =
                    (grandTotal - advance).toStringAsFixed(2);
              } else {
                _tenderCashController.text = '0';
              }
              _calculateBalance();
              _calculateBalanceDue();
              innerState(() {});
            }),
      ],
    );
  }

  Container _buildGrandTotal() {
    return Container(
      decoration: BoxDecoration(
        color: secondaryColor1.withOpacity(0.2),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: secondaryColor1.withOpacity(0.4),
        ),
      ),
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Expanded(
              flex: 2,
              child: Text(
                "Grand Total",
                style: TextStyle(color: appWhite, fontSize: 19),
              )),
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
      backgroundColor: appBgColor,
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
                            border: Border(
                                bottom: BorderSide(color: appGreyMedium)),
                            color: appRed,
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
                                          fontWeight: FontWeight.w500,
                                          color: appWhite),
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

  Widget _addItemSectionNew(
    BuildContext context,
  ) {
    return Container(
      color: appBgColor,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: LayoutBuilder(builder: (context, constraints) {
                return RawAutocomplete(
                  key: _itemSectionKey,
                  displayStringForOption: (option) {
                    return option.itemName;
                  },
                  fieldViewBuilder: (context, textEditingController, focusNode,
                      onFieldSubmitted) {
                    return TextField(
                      controller: textEditingController,
                      style: const TextStyle(color: appWhite),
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
                      decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                              vertical: 0, horizontal: 8),
                          fillColor: appWhite.withOpacity(0.1),
                          filled: true,
                          focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: appRed)),
                          border: OutlineInputBorder(
                              borderSide: BorderSide(
                            color: appWhite.withOpacity(0.3),
                          )),
                          enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                            color: appWhite.withOpacity(0.3),
                          )),
                          hintText: 'Enter Part No/Name',
                          hintStyle:
                              TextStyle(color: appWhite.withOpacity(0.6))),
                    );
                  },
                  optionsViewBuilder: (context, onSelected, options) {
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
                                        ? appWhite.withOpacity(0.2)
                                        : null,
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.itemName,
                                          style: const TextStyle(
                                              fontSize: 17, color: appWhite),
                                        ),
                                        Text(
                                          item.itemId,
                                          style: const TextStyle(
                                              fontSize: 15, color: appWhite),
                                        ),
                                        Text(
                                          Utils.parseString(item.location),
                                          style: const TextStyle(
                                              fontSize: 15, color: appWhite),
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
                      final contains = checkItemName(
                          expenseEditingTextValue.text, option.itemName);
                      return (contains ||
                          option.itemName.toLowerCase().startsWith(
                              expenseEditingTextValue.text.toLowerCase()) ||
                          option.itemId.toLowerCase().startsWith(
                              expenseEditingTextValue.text.toLowerCase()) ||
                          (option.brand != null &&
                              option.brand!.toLowerCase().startsWith(
                                  expenseEditingTextValue.text
                                      .toLowerCase())) ||
                          (option.category != null &&
                              option.category!.toLowerCase().startsWith(
                                  expenseEditingTextValue.text
                                      .toLowerCase())) ||
                          option.itemName.toLowerCase().contains(
                              expenseEditingTextValue.text.toLowerCase()) ||
                          option.itemId.toLowerCase().contains(
                              expenseEditingTextValue.text.toLowerCase()));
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
            color: appRedLowSat,
            onPressed: () {
              if (_selectedItemToAdd != null) {
                _billsBloc
                    .add(AddNewItemToBillEvent(bill: _selectedBill!, items: [
                  Item(
                    itemId: _selectedItemToAdd!.itemId,
                    itemName: _selectedItemToAdd!.itemName,
                    mrp: _selectedItemToAdd!.mrp,
                    mop: _selectedItemToAdd!.mop,
                    qty: 1,
                    stock: _selectedItemToAdd!.stock,
                    hsnCode: _selectedItemToAdd!.hsnCode,
                    gst: _selectedItemToAdd!.gst,
                    discountPercentage: _selectedItemToAdd!.discountPercentage,
                  )
                ]));
                setState(() {
                  _itemSectionKey = UniqueKey();
                });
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
          ),
          const Spacer(),
          if (_bills.isNotEmpty &&
              _bills[_selectedBillIndex].hasAdvance != null &&
              _bills[_selectedBillIndex].hasAdvance!)
            TextButton.icon(
                onPressed: () async {
                  await _showAdvancesPaidPopup(
                      context, _bills[_selectedBillIndex].invoiceId);
                },
                icon: const Icon(
                  Icons.visibility,
                  color: appGreyMedium,
                ),
                label: const Text(
                  'View Advance',
                  style: TextStyle(color: appGreyMedium),
                )),
          const SizedBox(
            width: 16,
          ),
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
      crossAxisAlignment: CrossAxisAlignment.start,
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
            mainAxisAlignment: MainAxisAlignment.start,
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
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: appWhite),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        controller: dateText,
                        onTap: onDateSelected,
                        style: const TextStyle(color: appGreyLight),
                        cursorColor: appRed,
                        decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8),
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: appWhite)),
                            enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: appGrey)),
                            hintText: 'Date'),
                      ),
                    ),
                  ),
                ],
              ),
              // headingTextField(
              //   isReadOnly: true,
              //   label: 'Bill Number',
              //   hintText: 'Bill Number',
              //   controller: billNumber,
              // ),
              headingTextField(
                focusNode: _odometerFocus,
                label: 'Odometer Reading',
                hintText: 'Kms',
                controller: odometerReading,
                onChanged: onOdometerChanged,
                onEditingComplete: () {
                  FocusScope.of(context).requestFocus(_addItemFocusNode);
                },
              ),
              const SizedBox(),
            ],
          ),
        )
      ],
    );
  }
}
