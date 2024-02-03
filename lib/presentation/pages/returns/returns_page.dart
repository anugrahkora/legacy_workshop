import 'dart:developer';
import 'dart:ui';

import 'package:collection/collection.dart';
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
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/dropdown_textfield.dart';
import 'package:legacy_workshop/presentation/widgets/text_form_field.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/snackbars.dart';
import 'package:legacy_workshop/utils/utils.dart';

class ReturnsPage extends StatefulWidget {
  const ReturnsPage({super.key});

  @override
  State<ReturnsPage> createState() => _ReturnsPageState();
}

class _ReturnsPageState extends State<ReturnsPage> {
  late BillsBloc _billsBloc;
  final _formKey = GlobalKey<FormState>();
  final _formBillsKey = GlobalKey<FormState>();
  List<TextEditingController> returnQuantityTextControllers = [];
  bool _isSearchLoading = false;
  // ignore: prefer_final_fields
  bool _isReturnLoading = false;
  final TextEditingController _invoiceIDController = TextEditingController();
  List<Bill> _transactionsList = [];
  Bill? _selectedBill;
  List<Item> _itemsToReturn = [];
  double _returnableAmount = 0;
  String _paymentMode = 'Cash';

  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);

    super.initState();
  }

  double _calculateReturnTotal(List<Item> itemsToReturn) {
    double res = 0;
    for (var item in itemsToReturn) {
      res = res +
          Utils.getItemTotalWithDiscountPercentageDouble(
              item.qty.toString(), item.mrp, item.discountPercentage);
    }
    return res;
  }

  void _addItemToReturn(Item item) {
    _returnableAmount = 0;
    final index =
        _itemsToReturn.indexWhere((element) => element.itemId == item.itemId);
    if (!index.isNegative) {
      _itemsToReturn[index] = item;
    } else {
      _itemsToReturn.add(item);
    }
    _returnableAmount = _calculateReturnTotal(_itemsToReturn);
    setState(() {});
    // print(_itemsToReturn.length);
    // _itemsToReturn.forEach((element) {
    //   log(element.toJson().toString());
    // });
  }

  void _removeItemFromReturn(Item item) {
    _returnableAmount = 0;
    final index =
        _itemsToReturn.indexWhere((element) => element.itemId == item.itemId);
    if (!index.isNegative) {
      _itemsToReturn.removeAt(index);
    }
    _returnableAmount = _calculateReturnTotal(_itemsToReturn);
    setState(() {});
    // print(_itemsToReturn.length);
    // _itemsToReturn.forEach((element) {
    //   log(element.toJson().toString());
    // });
  }

  List<DataRow> _buildItemRows(List<Item> items) {
    return List.generate(items.length, (index) {
      returnQuantityTextControllers.add(
        TextEditingController(text: '0'),
      );
      return DataRow(cells: [
        DataCell(Text(items[index].itemId)),
        DataCell(Text(items[index].itemName)),
        DataCell(
          Text(
            Utils.parseString(items[index].mrp),
          ),
        ),
        DataCell(Text(Utils.getItemTotalWithDiscountPercentage(
            Utils.parseStringFromInt(items[index].qty),
            Utils.parseString(items[index].mrp),
            Utils.parseString(items[index].discountPercentage)))),
        DataCell(Text(Utils.parseStringFromInt(items[index].qty))),
        DataCell(Row(
          children: [
            Expanded(
              child: textFormField(
                  controller: returnQuantityTextControllers[index],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (val) {
                    final quantity = int.tryParse(val) ?? 0;
                    if (quantity > 0 &&
                        items[index].qty != null &&
                        quantity <= items[index].qty!) {
                      final itemToReturn = items[index].copyWith(qty: quantity);
                      _addItemToReturn(itemToReturn);
                    } else {
                      final itemToReturn = items[index].copyWith(qty: quantity);
                      _removeItemFromReturn(itemToReturn);
                    }
                  },
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (val) {
                    if (val != null &&
                        items[index].qty != null &&
                        Utils.parseIntFromString(val) > items[index].qty!) {
                      return 'Maximum returnable is ${Utils.parseStringFromInt(items[index].qty)}';
                    }
                    return null;
                  }),
            ),
            Column(
              children: [
                InkWell(
                  onTap: () {
                    int addedQuantity = int.tryParse(
                            returnQuantityTextControllers[index].text) ??
                        0;
                    if (items[index].qty != null &&
                        addedQuantity < items[index].qty!) {
                      addedQuantity = addedQuantity + 1;
                      returnQuantityTextControllers[index].text =
                          addedQuantity.toString();

                      if (addedQuantity > 0) {
                        final itemToReturn =
                            items[index].copyWith(qty: addedQuantity);
                        _addItemToReturn(itemToReturn);
                      } else {
                        final itemToReturn =
                            items[index].copyWith(qty: addedQuantity);
                        _removeItemFromReturn(itemToReturn);
                      }
                    }
                  },
                  child: const Icon(
                    Icons.expand_less,
                    color: appGreyMedium,
                  ),
                ),
                InkWell(
                  onTap: () {
                    int addedQuantity = int.tryParse(
                            returnQuantityTextControllers[index].text) ??
                        0;
                    if (addedQuantity > 0) {
                      addedQuantity = addedQuantity - 1;
                      returnQuantityTextControllers[index].text =
                          addedQuantity.toString();
                      if (addedQuantity > 0) {
                        final itemToReturn =
                            items[index].copyWith(qty: addedQuantity);
                        _addItemToReturn(itemToReturn);
                      } else {
                        final itemToReturn =
                            items[index].copyWith(qty: addedQuantity);
                        _removeItemFromReturn(itemToReturn);
                      }
                    }
                  },
                  child: const Icon(
                    Icons.expand_more,
                    color: appGreyMedium,
                  ),
                ),
              ],
            )
          ],
        )),
      ]);
    });
  }

  Row _buildHeadingText({required String label, required String value}) {
    return Row(
      children: [
        Container(
          width: 150,
          padding: const EdgeInsets.all(4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 15),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          child: Text(
            value,
            style: const TextStyle(fontSize: 17),
          ),
        ),
      ],
    );
  }

  Widget _billDetailsHeadingSection() {
    return Container(
      color: greyLightest,
      padding: const EdgeInsets.all(8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildHeadingText(
                    label: 'Invoice No',
                    value: Utils.parseString(_selectedBill?.invoiceId),
                  ),
                  IconButton(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(
                          text: Utils.parseString(_selectedBill?.invoiceId),
                        ));
                        // ignore: use_build_context_synchronously
                        SnackBarHelper.showSuccess(
                            context, 'Invoice ID copied');
                      },
                      icon: const Icon(
                        Icons.copy,
                        color: appGreyMedium,
                        size: 16,
                      ))
                ],
              ),
              _buildHeadingText(
                label: 'Customer Name',
                value: Utils.parseString(_selectedBill?.customerName),
              ),
              _buildHeadingText(
                label: 'Customer Mobile',
                value: Utils.parseString(_selectedBill?.customerMobile),
              ),
              _buildHeadingText(
                label: 'Vehicle Number',
                value: Utils.parseString(_selectedBill?.vehicleNumber),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _buildHeadingText(
                label: 'Invoice Date',
                value:
                    DateHelper.convertDateToString(_selectedBill?.invoiceDate),
              ),
              _buildHeadingText(
                label: 'Billed By',
                value: Utils.parseString(_selectedBill?.billGeneratedBy),
              ),
              _buildHeadingText(
                label: 'Odometer',
                value: Utils.parseString(_selectedBill?.odometerReading),
              ),
            ],
          )
        ],
      ),
    );
  }

  void _listener(BuildContext context, BillsState state) {
    if (state is BillsLoadingState) {
      if (state.isLoading) {
        _isSearchLoading = true;
      }
    }
    if (state is BillsFetchedState) {
      _transactionsList = state.bills;

      _selectedBill = _transactionsList.firstWhereOrNull((bill) =>
          bill.invoiceId.toLowerCase() ==
          _invoiceIDController.text.toLowerCase());
      if (_selectedBill == null) {
        SnackBarHelper.showError(context, 'Invoice Doesn\'t exist');
      }

      _isSearchLoading = false;
    }

    if (state is BillsErrorState) {
      SnackBarHelper.showError(context, state.message);
    }
    if (state is InvoiceReturnLoadingState) {
      _isReturnLoading = state.isLoading;
    }
    if (state is InvoiceReturnSuccessState) {
      SnackBarHelper.showSuccess(context, 'Part Returned To Inventory');
    }
  }

  Future<bool?> showCheckPasswordDialog(BuildContext context) {
    _billsBloc.add(GetAdminPasswordEvent());
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;
    String? adminPassword;
    return showDialog<bool>(
      barrierDismissible: false,
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return BlocConsumer<BillsBloc, BillsState>(
          listener: (context, state) {
            if (state is AdminLoadingState) {
              loading = state.isLoading;
            }
            if (state is AdminPasswordFetchState) {
              adminPassword = state.adminPassword;
            }
            setState(() {});
          },
          builder: (context, state) {
            return AlertDialog(
              scrollable: true,
              title: const Text(
                'Enter Admin Password',
              ),
              content: loading
                  ? const CircularProgressIndicator()
                  : Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enter Password To Proceed',
                            style: TextStyle(color: greyDark),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          textFormField(
                              autofocus: true,
                              controller: adminPasswordController,
                              hintText: AppStrings.adminPassword,
                              obscureText: true,
                              fillColor: appGreyLight,
                              isFilled: true,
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
                      )),
              actions: [
                TextButton(
                    onPressed: () {
                      Navigator.pop(context, false);
                    },
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: greyLight),
                    )),
                TextButton(
                    onPressed: () {
                      if (adminPassword != null &&
                          adminPasswordController.text.trim() ==
                              adminPassword) {
                        Navigator.pop(context, true);
                      } else {
                        invalidState = true;
                        setState(() {});
                      }
                    },
                    child: const Text(
                      'Confirm',
                    )),
              ],
            );
          },
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BillsBloc, BillsState>(
      listener: _listener,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: bgColor,
          appBar: AppBar(
            backgroundColor: bgColor,
            elevation: 0,
            title: const Text(
              'Invoice Returns',
              style: TextStyle(
                color: primaryColor,
              ),
            ),
          ),
          body: SafeArea(
              child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(context),
                const SizedBox(
                  height: 16,
                ),
                _buildBillDetails(),
              ],
            ),
          )),
        );
      },
    );
  }

  Widget _buildBillDetails() {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: CardWidget(
              child: Container(
                constraints: const BoxConstraints.expand(),
                child: _selectedBill == null
                    ? const Center(
                        child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt,
                            size: 128,
                            color: greyLight,
                          ),
                          Text(
                            'No Bill Selected',
                            style:
                                TextStyle(color: appGreyMedium, fontSize: 21),
                          ),
                        ],
                      ))
                    : Stack(
                        children: [
                          SingleChildScrollView(
                            child: Form(
                              key: _formBillsKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Invoice Details",
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Spacer(),
                                      ],
                                    ),
                                  ),
                                  _billDetailsHeadingSection(),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DataTable(
                                            columns: const [
                                              DataColumn(
                                                label: Text('Part Code'),
                                              ),
                                              DataColumn(
                                                label: Text('Part Name'),
                                              ),
                                              DataColumn(
                                                label: Text('MRP $currency'),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                    'Total$currency (Inc. Disc)'),
                                              ),
                                              DataColumn(
                                                label: Text('Max Quantity'),
                                              ),
                                              DataColumn(
                                                label: Text('Return Quantity'),
                                              ),
                                            ],
                                            rows: _buildItemRows(
                                                _selectedBill?.items ?? [])),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 72,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Billed Total',
                                              style: TextStyle(
                                                  fontSize: 17,
                                                  color: greyDark,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              Utils.parseCash(
                                                  _selectedBill?.grandTotal),
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: greyDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Billed Mode',
                                              style: TextStyle(
                                                fontSize: 17,
                                                color: greyDark,
                                              ),
                                            ),
                                            Text(
                                              Utils.parseString(
                                                  _selectedBill?.paymentMode),
                                              style: const TextStyle(
                                                fontSize: 17,
                                                color: greyDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 16,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Return Total',
                                              style: TextStyle(
                                                  fontSize: 19,
                                                  color: appGrey,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              Utils.parseCash(_returnableAmount
                                                  .toStringAsFixed(2)),
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.bold,
                                                color: appGrey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Return Payment Mode',
                                              style: TextStyle(
                                                fontSize: 17,
                                                color: greyDark,
                                              ),
                                            ),
                                            SizedBox(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.08,
                                              child: AppDropdownInput<String?>(
                                                getLabel: (value) =>
                                                    value ?? "",
                                                options: AppLists.paymentMode,
                                                value: _paymentMode,
                                                onChanged: (val) {
                                                  setState(() {
                                                    _paymentMode = val!;
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 36,
                                  ),
                                  _returnButton(),
                                  const SizedBox(
                                    height: 16,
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
        ],
      ),
    );
  }

  Widget _returnButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            style: const ButtonStyle(
                backgroundColor: MaterialStatePropertyAll(Colors.green)),
            onPressed: () async {
              if (_formBillsKey.currentState!.validate()) {
                if (_selectedBill != null && _selectedBill!.items != null) {
                  final valid = await showCheckPasswordDialog(context) ?? false;
                  if (valid) {
                    _billsBloc.add(
                      ReturnInvoiceItemEvent(
                        invoice: _selectedBill!,
                        itemsToReturn: _itemsToReturn,
                        returnTotal: _returnableAmount.toStringAsFixed(2),
                        returnPaymentMode: _paymentMode,
                      ),
                    );
                  }
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              child: _isReturnLoading
                  ? const SizedBox(
                      height: 25,
                      width: 25,
                      child: Center(
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      ),
                    )
                  : const Text(
                      'Return Items',
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.3,
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: secondaryColor,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.6),
            offset: const Offset(16, 8),
            blurRadius: 28,
            spreadRadius: 10,
          ),
        ],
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
              controller: _invoiceIDController,
              onChanged: (val) {},
              decoration: InputDecoration(
                hintText: 'Invoice Number',
                isDense: true,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(24.0),
                ),
                fillColor: greyLightest,
                filled: true,
              ),
            ),
          ),
          IconButton(
              onPressed: () {
                _billsBloc.add(FetchAllBillEvent());
              },
              icon: _isSearchLoading
                  ? const CircularProgressIndicator()
                  : const Icon(
                      Icons.search,
                      color: greyLight,
                    ))
        ],
      ),
    );
  }
}
