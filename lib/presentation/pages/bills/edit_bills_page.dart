// ignore_for_file: prefer_final_fields

import 'dart:developer';

import 'package:dotted_border/dotted_border.dart';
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
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/loader.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/input_helper.dart';
import 'package:legacy_workshop/utils/navigation_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';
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
  ];
  final List<String> _expenseHeading = [
    'Name Of Expense',
    'Total Amount',
  ];
  final List<String> _cashAdjustmentHeading = [
    'Adjustment Type',
    'Total Amount',
  ];
  final List<String> _advanceHeading = [
    'Invoice Number',
    'Vehicle Number',
    'Advance Amount',
  ];
  List<PartialPayment> _partialPayments = [];
  Item? _selectedItemToAdd;
  final FocusNode _addItemFocusNode = FocusNode();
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
          final mode = _selectedBill?.paymentMode;

          if (mode != null && mode.isEmpty) {
            _selectedPaymentMode = null;
          } else {
            _selectedPaymentMode = mode;
          }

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
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: appWhite),
                      ),
                    ),
                  )),
              tableTextField(
                isReadOnly: true,
                controller:
                    TextEditingController(text: bill.items![index].itemId),
                onChanged: (mrp) {},
                onEditingComplete: () {},
              ),
              tableTextField(
                isReadOnly: true,
                controller:
                    TextEditingController(text: bill.items![index].itemName),
                onChanged: (mrp) {},
                onEditingComplete: () {},
              ),
              tableTextField(
                isReadOnly: true,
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
                isReadOnly: true,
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
                isReadOnly: true,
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
      context.pop();
    }
    if (state is BillDeleteLoadingStateState) {
      _isDeleteLoading = state.isLoading;
    }
    if (state is BillDeletedState) {
      context.pop();
    }

    setState(() {});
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
    _paymentMode = AppStrings.cash;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_keyBoardFocusNode);
      },
      child: BlocConsumer<BillsBloc, BillsState>(
        listener: _billsListener,
        bloc: _billsBloc,
        builder: (context, state) {
          return Scaffold(
            bottomSheet: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    color: appRed,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                            onPressed: () {
                              context.pop();
                            },
                            child: Text(
                              'Discard',
                              style: TextStyle(
                                color: appWhite.withOpacity(0.8),
                              ),
                            )),
                        const SizedBox(
                          width: 16,
                        ),
                        TextButton(
                          onPressed: () {
                            if (_selectedBill != null) {
                              _showDeleteTransactionDialog(context);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: _isDeleteLoading
                                ? const SizedBox(
                                    height: 25,
                                    width: 25,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.redAccent),
                                    ),
                                  )
                                : const Text(
                                    'Delete Transaction',
                                    style: TextStyle(color: appWhite),
                                  ),
                          ),
                        ),
                        const SizedBox(
                          width: 16,
                        ),
                        TextButton(
                          style: const ButtonStyle(
                              backgroundColor:
                                  MaterialStatePropertyAll(Colors.green)),
                          onPressed: () async {
                            await _showEditTransactionDialog(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            child: _isUpdateLoading
                                ? const SizedBox(
                                    height: 25,
                                    width: 25,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Colors.white),
                                    ),
                                  )
                                : const Text(
                                    'Update Transaction',
                                    style: TextStyle(color: Colors.white),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: appBgColor,
            appBar: AppBar(
              backgroundColor: appBgColor,
              elevation: 0,
              iconTheme: const IconThemeData(color: appWhite),
              title: Text(
                Utils.parseString(_selectedBill?.customerName),
                style: const TextStyle(
                  color: appWhite,
                ),
              ),
            ),
            body: SafeArea(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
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
                          if (_selectedBill?.transactionType ==
                              AppStrings.sales)
                            _buildBody(
                              context,
                              dataRows: _dataRows,
                            ),
                          if (_selectedBill?.transactionType ==
                              AppStrings.expenses)
                            _buildExpensesBody(
                              context,
                            ),
                          if (_selectedBill?.transactionType ==
                              AppStrings.cashAdjustment)
                            _buildCashAdjustmentBody(
                              context,
                            ),
                          if (_selectedBill?.transactionType ==
                              AppStrings.advance)
                            _buildAdvanceBody(
                              context,
                            ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.35,
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (_selectedBill?.transactionType ==
                                    AppStrings.sales)
                                  _buildSubtotal(),
                                if (_selectedBill?.transactionType ==
                                    AppStrings.sales)
                                  _buildRoundOff(),
                                if (_selectedBill?.transactionType ==
                                    AppStrings.sales)
                                  _dashedLine(),
                                _showCashSplitHeading(
                                  label: 'Grand Total',
                                  value: Utils.parseCash(
                                      _grandTotalController.text),
                                ),
                                _buildReceivedAmount(),
                                if(_selectedBill!=null &&_selectedBill!.isPartiallyPaid!=null && _selectedBill!.isPartiallyPaid! )
                                _partialPaymentCheckBox(),
                                if (_partialPayment) ...[
                                  _buildPartialPaymentSection(context),
                                ],
                                if (_selectedBill?.transactionType ==
                                    AppStrings.sales)
                                  _showCashSplit(
                                    label: 'Balance Due',
                                    value: Utils.parseCash(
                                        _balanceDueController.text),
                                  ),
                                if (!_partialPayment) _buildPaymentMode(),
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
                                              MaterialStatePropertyAll(Colors
                                                  .green
                                                  .withOpacity(0.2))),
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
          );
        },
      ),
    );
  }

  Padding _buildPaymentMode() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Expanded(
            flex: 2,
            child: Text(
              'Payment Mode',
              style: TextStyle(
                color: appWhite,
                fontSize: 17.0,
              ),
            ),
          ),
          Expanded(
            child: AppDropdownInput<String?>(
              fillColor: appWhite.withOpacity(0.1),
              iconEnabledColor: appWhite,
              labelStyle: const TextStyle(color: appWhite),
              dropdownColor: appGreyMedium,
              style: const TextStyle(color: appWhite),
              hintText: 'Payment Mode',
              getLabel: (value) => value ?? "",
              options: AppLists.paymentMode,
              value: _selectedPaymentMode,
              onChanged: (val) {
                _selectedPaymentMode = val!;
                _selectedBill?.paymentMode = val;
                setState(() {});
              },
            ),
          ),
        ],
      ),
    );
  }

  DottedBorder _buildPartialPaymentSection(BuildContext context) {
    return DottedBorder(
      borderType: BorderType.RRect,
      color: appGreyMedium,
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
                    return TextButton(
                        onPressed: () {
                          _partialPayments.add(PartialPayment(
                            id: Utils.generateRandomId(),
                          ));
                          _partialAmountControllers
                              .add(TextEditingController());
                          setState(() {});
                        },
                        child: const Text('Add'));
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: AppDropdownInput<String?>(
                            hintText: 'Payment Mode',
                            fillColor: appWhite.withOpacity(0.1),
                            iconEnabledColor: appWhite,
                            labelStyle: const TextStyle(color: appWhite),
                            dropdownColor: appGreyMedium,
                            style: const TextStyle(color: appWhite),
                            getLabel: (value) => value ?? "",
                            options: AppLists.paymentMode,
                            value: _partialPayments[index].paymentMode,
                            onChanged: (val) {
                              setState(() {
                                _partialPayments[index].paymentMode = val;
                              });
                               if(_selectedBill!=null){
                _selectedBill=_selectedBill!.copyWith(partialPayments: _partialPayments);
              }
                              // _saveBill(_selectedBill);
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
                            decoration: InputDecoration(
                              isDense: true,
                              hintStyle: const TextStyle(color: appGreyMedium),
                              border: OutlineInputBorder(
                                borderSide: BorderSide.none,
                                borderRadius: BorderRadius.circular(5.0),
                              ),
                              fillColor: appWhite.withOpacity(0.1),
                              filled: true,
                              prefix: const Text(
                                currency,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 21),
                              ),
                            ),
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
                              _partialBalanceController.text =
                                  ((double.tryParse(
                                                  _tenderCashController.text) ??
                                              0) -
                                          paidAmount)
                                      .toStringAsFixed(2);
                              _balanceDueController.text =
                                  _partialBalanceController.text;
                              // _saveBill(_selectedBill);
                                if(_selectedBill!=null){
                _selectedBill=_selectedBill!.copyWith(balanceDue: _balanceDueController.text);
              }
                              setState(() {});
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
    );
  }

  Row _partialPaymentCheckBox() {
    return Row(
      children: [
        Checkbox(
          value: _partialPayment,
          activeColor: appRed,
          side: const BorderSide(color: greyLight),
          onChanged: null,
          // onChanged: (val) {
          //   _partialPayment = val!;
          //   if (!_partialPayment) {
          //     _partialPayments = [];
          //     // _selectedBill?.partialPayments = [];
          //     if(_selectedBill!=null){
          //       _selectedBill=_selectedBill!.copyWith(partialPayments: []);
          //     }
          //     _selectedPaymentMode = 'Cash';
          //   } else if (_partialPayment) {
          //     _selectedPaymentMode = '';
          //   }
          //   // _selectedBill?.isPartiallyPaid = val;
          //     _selectedBill=_selectedBill!.copyWith(isPartiallyPaid: val);

          //   setState(() {});
          // },
        ),
        const SizedBox(
          width: 8,
        ),
        const Text(
          'Partial Payment',
          style: TextStyle(color: appGreyMedium),
        ),
      ],
    );
  }

  Widget _buildReceivedAmount() {
    return _showCashSplitEditable(
      controller: _receivedAmountController,
      onChanged: (val) {
        double cash = double.tryParse(_grandTotalController.text) ?? 0;
        double received = double.tryParse(val) ?? 0;

        if ((cash - received).isNegative) {
          _balanceDueController.text = '0';
          _balanceController.text = (cash - received).toStringAsFixed(2);
          _selectedBill?.balanceDue = '0';

          _selectedBill?.balance = (received - cash).toStringAsFixed(2);
          _selectedBill?.cash = val;
        } else {
          _balanceDueController.text = (cash - received).toStringAsFixed(2);
          _tenderCashController.text = val;
          _selectedBill?.balanceDue = (cash - received).toStringAsFixed(2);
          _selectedBill?.cash = val;
          _selectedBill?.tenderCash = val;
          _selectedBill?.balance = (received - cash).isNegative
              ? '0'
              : (received - cash).toStringAsFixed(2);
        }
        _selectedBill?.paidAmount = val;
        _selectedBill?.tenderCash = val;
        setState(() {});
      },
      label: 'Received Amount',
      value: Utils.parseCash(_selectedBill?.paidAmount),
    );
  }

  Widget _buildRoundOff() {
    return _showCashSplitEditable(
      controller: _roundOffController,
      onChanged: (val) {
        _grandTotalController.text =
            (((double.tryParse(_selectedBill?.subTotal ?? '0') ?? 0)) -
                    ((double.tryParse(val) ?? 0)))
                .toStringAsFixed(2);
        _selectedBill?.grandTotal = _grandTotalController.text;
        _selectedBill?.roundoff = val;
        _balanceController.text =
            (((double.tryParse(_tenderCashController.text) ?? 0)) -
                    ((double.tryParse(_grandTotalController.text) ?? 0)))
                .toStringAsFixed(2);
        _selectedBill?.balance = _balanceController.text;
        setState(() {});
      },
      label: 'Round Off (-)',
      value: "- ${Utils.parseCash(_selectedBill?.roundoff)}",
    );
  }

  Widget _buildSubtotal() {
    return _showCashSplit(
      label: 'Sub Total',
      value: Utils.parseCash(_subTotalController.text),
    );
  }

  Future<dynamic> _showDeleteTransactionDialog(BuildContext context) {
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;
    bool isPasswordVisible = false;
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (BuildContext context, setState) {
          return BlocConsumer<BillsBloc, BillsState>(
            listener: (context, state) {
              if (state is AdminLoadingState) {
                loading = state.isLoading;
              }
              if (state is AdminPasswordState) {
                if (state.isValid) {
                  _billsBloc.add(DeleteBillEvent(billToDelete: _selectedBill!));
                  loading = false;
                  context.pop();
                } else {
                  invalidState = true;
                }
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'This Process is Irreversible. Do you want to proceed?',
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
                            Text(
                              'Invoice ID  ${_selectedBill!.invoiceId}',
                              style: const TextStyle(color: appGreyMedium),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            Text(
                              'No of Items  ${_selectedBill!.items?.length}',
                              style: const TextStyle(color: appGreyMedium),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            Text(
                              'Grand Total  ${Utils.parseCash(_selectedBill!.grandTotal)}',
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: appWhite),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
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
                            ],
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
                        style: TextStyle(color: greyLight),
                      )),
                  TextButton(
                      onPressed: () {
                        _billsBloc.add(GetAdminPasswordEvent(
                            adminPassword:
                                adminPasswordController.text.trim()));
                      },
                      child: const Text(
                        'Delete Transaction',
                        style: TextStyle(color: Colors.redAccent),
                      )),
                ],
              );
            },
          );
        });
      },
    );
  }

  Future<dynamic> _showEditTransactionDialog(BuildContext context) {
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;

    bool isPasswordVisible = false;
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (BuildContext context, setState) {
          return BlocConsumer<BillsBloc, BillsState>(
            listener: (context, state) {
              if (state is AdminLoadingState) {
                loading = state.isLoading;
              }
              if (state is AdminPasswordState) {
                if (state.isValid) {
                  if (_selectedBill != null) {
                    if (_selectedPaymentMode == null && !_partialPayment) {
                      SnackBarHelper.showError(context,
                          'Please Select a payment mode if No partial payments are applicable');
                    } else {
                      // log(_selectedBill!.toJson().toString()); 
                      _billsBloc
                          .add(UpdateBillEvent(billToUpdate: _selectedBill!));
                    }
                  }
                  loading = false;
                  context.pop();
                } else {
                  invalidState = true;
                  loading = false;
                }
              }
              if (state is BillsErrorState) {
                loading = false;
              }
              setState(() {});
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: appBgColorLight,
                title: const Text(
                  'Do you want to Edit this transaction?',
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
                            Text(
                              'Invoice ID  ${_selectedBill!.invoiceId}',
                              style: const TextStyle(color: appGreyMedium),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            Text(
                              'No of Items  ${_selectedBill!.items?.length}',
                              style: const TextStyle(color: appGreyMedium),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            Text(
                              'Grand Total  ${Utils.parseCash(_selectedBill!.grandTotal)}',
                              style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: appWhite),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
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
                            ],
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
                        style: TextStyle(color: greyLight),
                      )),
                  TextButton(
                      onPressed: () {
                        _billsBloc.add(GetAdminPasswordEvent(
                            adminPassword:
                                adminPasswordController.text.trim()));
                      },
                      child: const Text(
                        'Update Transaction',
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

  bool _checkIfPending() {
    return (double.tryParse(_selectedBill?.balanceDue ?? '0') ?? 0) > 0;
  }

  Row _dashedLine() {
    return Row(
      children: List.generate(
          71,
          (index) => Expanded(
                child: Container(
                  color: index % 2 == 0 ? Colors.transparent : appGrey,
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
              color: appWhite,
              fontWeight: FontWeight.bold,
              fontSize: 19.0,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: appWhite,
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
                color: appWhite,
                fontSize: 17.0,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textAlign: TextAlign.end,
              style: const TextStyle(color: appWhite),
              decoration: const InputDecoration(
                border: InputBorder.none,
                prefixIcon: Icon(
                  Icons.edit,
                  color: appWhite,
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
              color: appWhite,
              fontSize: 17.0,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: appWhite,
              fontSize: 17.0,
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
          },
          children: [
            TableRow(
                decoration: BoxDecoration(
                  color: appWhite.withOpacity(0.1),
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
                                fontWeight: FontWeight.w500, color: appWhite),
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

  Widget _buildCashAdjustmentBody(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Table(
          children: [
            TableRow(
                decoration: BoxDecoration(
                  color: appWhite.withOpacity(0.1),
                ),
                children: [
                  ..._cashAdjustmentHeading
                      .map(
                        (headings) => _buildTableHeading(headings),
                      )
                      .toList()
                ]),
            ..._selectedBill?.items != null
                ? _selectedBill!.items!.map(
                    (e) => TableRow(
                      decoration: _tableDecoration(),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: AppDropdownInput<String?>(
                            hintText: 'Adjustment Type',
                            fillColor: appWhite.withOpacity(0.1),
                            iconEnabledColor: appWhite,
                            labelStyle: const TextStyle(color: appWhite),
                            dropdownColor: appGreyMedium,
                            style: const TextStyle(color: appWhite),
                            getLabel: (value) => Utils.parseString(value),
                            options: AppLists.cashAdjustmentTypes,
                            value: _selectedBill?.items?.first.itemId,
                            onChanged: (val) {
                              if (_selectedBill != null && val != null) {
                                if (_selectedBill!.items != null) {
                                  List<Item> items = _selectedBill!.items!;
                                  items.first = items.first.copyWith(
                                    itemId: val,
                                    itemName: val,
                                  );
                                  _selectedBill =
                                      _selectedBill!.copyWith(items: items);
                                }
                              }

                              setState(() {});
                            },
                          ),
                        ),
                        tableTextField(
                          isReadOnly: false,
                          controller: 
                                  _grandTotalController,
                          onChanged: (grandTotal) {
                             _selectedBill =
                                      _selectedBill!.copyWith(grandTotal:grandTotal );
                                  
                                      setState(() {
                                        
                                      });
                          },
                          onEditingComplete: () {},
                        ),
                      ],
                    ),
                  )
                : [],
          ],
        ),
      ],
    );
  }

  Widget _buildExpensesBody(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Table(
          children: [
            TableRow(
                decoration: BoxDecoration(
                  color: appWhite.withOpacity(0.1),
                ),
                children: [
                  ..._expenseHeading
                      .map(
                        (headings) => _buildTableHeading(headings),
                      )
                      .toList()
                ]),
            ..._selectedBill?.items != null
                ? _selectedBill!.items!.map(
                    (e) => TableRow(
                      decoration: _tableDecoration(),
                      children: [
                        tableTextField(
                          isReadOnly: true,
                          controller: TextEditingController(text: e.itemId),
                          onChanged: (mrp) {},
                          onEditingComplete: () {},
                        ),
                        tableTextField(
                          isReadOnly: false,
                          controller: 
                                  _grandTotalController,
                          onChanged: (grandTotal) {
                             _selectedBill =
                                      _selectedBill!.copyWith(grandTotal:grandTotal );
                                  
                                      setState(() {
                                        
                                      });
                          },
                          onEditingComplete: () {},
                        ),
                      ],
                    ),
                  )
                : [],
          ],
        ),
      ],
    );
  }

  Widget _buildAdvanceBody(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Table(
          children: [
            TableRow(
                decoration: BoxDecoration(
                  color: appWhite.withOpacity(0.1),
                ),
                children: [
                  ..._advanceHeading
                      .map(
                        (headings) => _buildTableHeading(headings),
                      )
                      .toList()
                ]),
            ...[
              TableRow(
                decoration: _tableDecoration(),
                children: [
                  tableTextField(
                    isReadOnly: true,
                    controller: TextEditingController(
                        text: _selectedBill?.advanceInvoiceId),
                    onChanged: (mrp) {},
                    onEditingComplete: () {},
                  ),
                  tableTextField(
                    isReadOnly: true,
                    controller: TextEditingController(
                        text: _selectedBill?.vehicleNumber),
                    onChanged: (mrp) {},
                    onEditingComplete: () {},
                  ),
                tableTextField(
                          isReadOnly: false,
                          controller: 
                                  _grandTotalController,
                          onChanged: (grandTotal) {
                             _selectedBill =
                                      _selectedBill!.copyWith(grandTotal:grandTotal );
                                  
                                      setState(() {
                                        
                                      });
                          },
                          onEditingComplete: () {},
                        ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }

  BoxDecoration _tableDecoration() {
    return const BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: Color.fromARGB(255, 196, 196, 196),
        ),
      ),
    );
  }

  TableCell _buildTableHeading(String headings) {
    return TableCell(
        child: Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        headings,
        style: const TextStyle(fontWeight: FontWeight.w500, color: appWhite),
      ),
    ));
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
        if (_selectedBill?.transactionType == AppStrings.sales)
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
        if (_selectedBill?.transactionType == AppStrings.sales)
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
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: appWhite),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        readOnly: true,
                        controller: dateText,
                        onTap: onDateSelected,
                        style: const TextStyle(color: appGreyLight),
                        decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 0, horizontal: 8),
                            hintStyle: TextStyle(color: appGreyMedium),
                            border: OutlineInputBorder(),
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
              headingTextField(
                isReadOnly: true,
                label: 'Bill Number',
                hintText: 'Bill Number',
                controller: billNumber,
              ),
              if (_selectedBill?.transactionType == AppStrings.sales)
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
        ),
        if (_selectedBill?.transactionType != AppStrings.sales) const Spacer(),
      ],
    );
  }
}
