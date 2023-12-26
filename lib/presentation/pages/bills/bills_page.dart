import 'dart:developer';

import 'package:flutter/material.dart';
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
import 'package:legacy_workshop/presentation/widgets/primary_card.dart';
import 'package:legacy_workshop/routes/app_routes.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:searchfield/searchfield.dart';
import 'package:uuid/uuid.dart';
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
  int _billIndex = 0;
  Bill? _selectedBill;
  List<Employee> _employeeList = [];
  List<List<TextEditingController>> _textControllers = [];
  List<Item> _itemsList = [];
  final List<String> _dataHeadings = [
    '',
    'Product Code',
    'Name',
    'Quantity',
    'MRP',
    'Discount %',
    'Item Total',
  ];
  Item? _selectedItemToAdd;
  FocusNode _addItemFocusNode = FocusNode();
  final TextEditingController _roundOffController = TextEditingController();
  final TextEditingController _grandTotalController = TextEditingController();
  Employee? _selectedEmployee;
  List<Item?> _selectedItemsToAddList = [];
  String _itemTotal = '0';
  List<List<TableRow>> _dataRows = [];
  List<FocusNode> _focusNodes = [];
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
  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    _billsBloc.add(InitialiseBillsEvent());
    _billsBloc.add(ChangeSelectedBillIndex(index: 0));
    _billsBloc.add(FetchAllEmployeeEvent());
    _billsBloc.add(FetchDefaultBillGeneratorEvent());
    _billsBloc.add(FetchItemListEvent());

    _dateTextEditingController = TextEditingController(
        text: DateHelper.convertDateToString(DateTime.now()));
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
    _textControllers = List.generate(
        _bills.length,
        (index) => [
              TextEditingController(), //name
              TextEditingController(), //phone
              TextEditingController(), //vehicle
              TextEditingController(text: Utils.generateBillNumber()), //bill
              TextEditingController(), //date
              TextEditingController(), //odometer
              TextEditingController(), //item search
            ]);

    _dataRows = _buildDataRows();
    _tabView = List.generate(
      _bills.length,
      (index) {
        return _buildBody(
          context,
          itemTotal: index.toString(),
          dataRows: _dataRows[index],
        );
      },
    );
    setState(() {});
  }

  List<List<TableRow>> _buildDataRows() {
    return List.generate(_bills.length, (billIndex) {
      if (_bills[billIndex].items == null) {
        return [];
      }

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
              TableCell(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                  child: SearchField<Item>(
                    searchStyle: const TextStyle(fontWeight: FontWeight.w500),
                    controller: TextEditingController(
                        text: _bills[billIndex].items![index].itemId),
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
                        text: _bills[billIndex].items![index].itemName),
                    autovalidateMode: AutovalidateMode.always,
                    searchInputDecoration: const InputDecoration(
                        contentPadding:
                            EdgeInsets.symmetric(vertical: 0, horizontal: 8),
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
                controller: TextEditingController(
                  text: Utils.parseStringFromInt(
                      _bills[billIndex].items![index].qty),
                ),
                onChanged: (quantity) {
                  // _saveBill();
                },
                onEditingComplete: () {
                  // _saveBill();
                },
              ),
              tableTextField(
                controller: TextEditingController(
                    text: _bills[billIndex].items![index].mrp),
                onChanged: (price) {
                  // _saveBill();
                },
                onEditingComplete: () {
                  // _saveBill();
                },
              ),
              tableTextField(
                controller: TextEditingController(
                    text: _bills[billIndex].items![index].discountPercentage),
                onChanged: (discount) {
                  // _saveBill();
                },
                onEditingComplete: () {
                  // _saveBill();
                },
              ),
              tableTextField(
                controller: TextEditingController(
                    text: Utils.getItemTotalWithDiscountPercentage(
                        Utils.parseStringFromInt(
                            _bills[billIndex].items![index].qty),
                        _bills[billIndex].items![index].mrp,
                        _bills[billIndex].items![index].discountPercentage)),
                onChanged: (total) {
                  // _saveBill();
                },
                isReadOnly: true,
                onEditingComplete: () {
                  // _saveBill();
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
    });
  }

  void _onEnterPressed() {
    if (_selectedItemToAdd != null && _selectedBill != null) {
      _billsBloc.add(AddNewItemToBillEvent(bill: _selectedBill!, items: [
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
    setState(() {});
  }

  void _billsListener(BuildContext context, BillsState state) {
    if (state is NewBillAddedState) {
      _bills = state.bills;
      _generateTabs();
      _generateTabView();
    }
    if (state is NewItemAddedToBillState) {
      _generateTabView();
      _selectedItemToAdd = null;
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    if (state is BillIndexChangedState) {
      _selectedBill = state.bill;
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
      _bills = state.bills;

      _generateTabs();
      _generateTabView();
      Navigator.popAndPushNamed(context, AppRoutes.home);
    }
    if (state is BillsInitialisedState) {
      _bills = state.bills;

      if (_bills.isNotEmpty) {
        _selectedBill = _bills.first;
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
    if (state is BillPrintedSuccessState) {}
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
      // if (_addItemFocusNode.hasFocus) {
      //   _addItemFocusNode.unfocus();
      // }
    }
    if (state is AddedItemUpdatedState) {
      _selectedBill = state.updatedBill;
      _generateTabView();
      _itemDetailsController.clear();
      if (_addItemFocusNode.hasFocus) {
        _addItemFocusNode.unfocus();
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BillsBloc, BillsState>(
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
                              _billsBloc
                                  .add(ChangeSelectedBillIndex(index: index));
                              _billIndex = index;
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
                                customerName: TextEditingController(
                                    text: _selectedBill?.customerName),
                                onCustomerNameChanged: (name) {
                                  _bills[_billIndex].customerName = name;
                                },
                                customerNumber: TextEditingController(
                                    text: _selectedBill?.customerMobile),
                                onCustomerNumberChanged: (number) {
                                  _bills[_billIndex].customerMobile = number;
                                },
                                vehicleNumber: TextEditingController(
                                    text: _selectedBill?.vehicleNumber),
                                onVehicleNumberChanged: (reg) {
                                  _bills[_billIndex].vehicleNumber = reg;
                                },
                                dateText: TextEditingController(
                                    text: DateHelper.convertDateToString(
                                        _selectedBill?.invoiceDate)),
                                billNumber: TextEditingController(
                                    text: _selectedBill?.invoiceId),
                                odometerReading: TextEditingController(
                                    text: _selectedBill?.odometerReading),
                                onOdometerChanged: (odo) {
                                  _bills[_billIndex].odometerReading = odo;
                                },
                                onDateSelected: () async {
                                  FocusScope.of(context)
                                      .requestFocus(FocusNode());

                                  _bills[_billIndex].invoiceDate =
                                      await showDatePicker(
                                              context: context,
                                              initialDate: DateTime.now(),
                                              firstDate: DateTime(1900),
                                              lastDate: DateTime(2100)) ??
                                          DateTime.now();
                                },
                              ),
                              _addItemSection(
                                context,
                              ),
                              if (_tabView.isNotEmpty)
                                Expanded(
                                  child: _tabView[_billIndex],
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
                                    borderSide: BorderSide(color: greyLight),
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(4.0)),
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
                                        _billsBloc.add(UpdateBillGeneratorEvent(
                                            employee: _selectedEmployee!));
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
                                  title: Text(AppMessages.clearBillMessages[0]),
                                  content: SingleChildScrollView(
                                    child: ListBody(
                                      children: <Widget>[
                                        Text(AppMessages.clearBillMessages[1]),
                                        Text(AppMessages.clearBillMessages[2]),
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
                          onTap: () {
                            _billsBloc.add(SaveBillEvent());
                          },
                          child: PrimaryCard(
                            height: 100,
                            width: 100,
                            color: secondaryColor1,
                            child: _isSaveLoading
                                ? const Center(
                                    child: CircularProgressIndicator())
                                : const Text(
                                    'Save',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () async {
                            _roundOffController.text = ((double.tryParse(
                                                _bills[_billIndex].subTotal ??
                                                    '0') ??
                                            0)
                                        .ceilToDouble() -
                                    (double.tryParse(
                                            _bills[_billIndex].subTotal ??
                                                '0') ??
                                        0))
                                .toStringAsFixed(2);

                            _grandTotalController.text =
                                "$currency ${(((double.tryParse(_roundOffController.text) ?? 0)) + ((double.tryParse(_bills[_billIndex].subTotal ?? '0') ?? 0))).toStringAsFixed(2)}";
                            await showDialog<bool>(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return StatefulBuilder(
                                    builder: (context, snapshot) {
                                  return AlertDialog(
                                    title: const Text('Bill Details'),
                                    content: SingleChildScrollView(
                                      child: ListBody(
                                        children: <Widget>[
                                          Container(
                                            color: bgColor,
                                            padding: const EdgeInsets.all(8),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text("No of Items: "),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  child: Text(
                                                    "${_bills[_billIndex].items?.length ?? 0}",
                                                    style: const TextStyle(
                                                        color: primaryColor,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 4,
                                          ),
                                          Container(
                                            color: bgColor,
                                            padding: const EdgeInsets.all(8),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const Text("Sub Total: "),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.all(8),
                                                  child: Text(
                                                    "$currency ${_bills[_billIndex].subTotal ?? 0}",
                                                    style: const TextStyle(
                                                        color: primaryColor,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Row(
                                            children: [
                                              const SizedBox(
                                                  width: 100,
                                                  child: Text("Round Off")),
                                              Expanded(
                                                child: TextFormField(
                                                  controller:
                                                      _roundOffController,
                                                  decoration:
                                                      const InputDecoration(
                                                    hintText: 'Round Off',
                                                    enabledBorder:
                                                        OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: greyLight,
                                                      ),
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderSide: BorderSide(
                                                        color: greyLight,
                                                      ),
                                                    ),
                                                  ),
                                                  onChanged: (val) {
                                                    _grandTotalController.text =
                                                        "$currency ${(((double.tryParse(val) ?? 0)) + ((double.tryParse(_bills[_billIndex].subTotal ?? '0') ?? 0))).toStringAsFixed(2)}";
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(
                                            height: 8,
                                          ),
                                          Container(
                                            color: secondaryColor1
                                                .withOpacity(0.1),
                                            padding: const EdgeInsets.all(8),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                const SizedBox(
                                                    child: Text("Grand Total")),
                                                const Spacer(),
                                                Expanded(
                                                  child: TextFormField(
                                                    readOnly: true,
                                                    textAlign: TextAlign.end,
                                                    controller:
                                                        _grandTotalController,
                                                    style: const TextStyle(
                                                        color: secondaryColor1,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 21),
                                                    decoration:
                                                        const InputDecoration(
                                                            hintText:
                                                                'Grand Total',
                                                            border: InputBorder
                                                                .none),
                                                    onChanged: null,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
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
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required String itemTotal,
    required List<TableRow> dataRows,
  }) {
    return Scaffold(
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
                  Text(itemTotal,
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
                      ...dataRows,
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    child: Text("$currency $itemTotal",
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
        autofocus: true,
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
                label: 'Customer',
                hintText: 'Name',
                controller: customerName,
                onChanged: onCustomerNameChanged,
              ),
              headingTextField(
                label: 'Customer',
                hintText: 'Mobile Number',
                controller: customerNumber,
                onChanged: onCustomerNumberChanged,
              ),
              headingTextField(
                label: 'Vehicle',
                hintText: 'Reg Number',
                controller: vehicleNumber,
                onChanged: onVehicleNumberChanged,
              ),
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
                label: 'Odometer Reading',
                hintText: 'Kms',
                controller: odometerReading,
                onChanged: onOdometerChanged,
              ),
            ],
          ),
        )
      ],
    );
  }
}
