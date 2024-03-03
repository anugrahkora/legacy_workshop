import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_bloc.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/presentation/presentation_models/return_item_model.dart';
import 'package:legacy_workshop/presentation/widgets/card_widget.dart';
import 'package:legacy_workshop/presentation/widgets/dashed_line.dart';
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
  List<ReturnItemModel> _returnedQuantity = [];
  bool _isSearchLoading = false;
  // ignore: prefer_final_fields
  bool _isReturnLoading = false;
  final TextEditingController _invoiceIDController = TextEditingController();
  List<Bill> _transactionsList = [];
  Bill? _selectedBill;
  // ignore: prefer_final_fields
  List<Item> _itemsToReturn = [];
  double _returnableAmount = 0;
  String _paymentMode = 'Cash';

  @override
  void initState() {
    _billsBloc = BlocProvider.of<BillsBloc>(context);
    if (_billsBloc.returnBillBuffer != null) {
      _selectedBill = _billsBloc.returnBillBuffer;
      _billsBloc.add(FetchBillEvent(
        invoiceId: _selectedBill!.invoiceId,
      ));
      _invoiceIDController.text = _selectedBill!.invoiceId;
    }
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
      final returnedQuantity = _returnedQuantity
          .firstWhereOrNull((element) => element.itemId == items[index].itemId)
          ?.quantity;
      returnQuantityTextControllers.add(
        TextEditingController(text: '0'),
      );
      return DataRow(cells: [
        DataCell(Text(
          items[index].itemId,
          style: const TextStyle(color: appWhite),
        )),
        DataCell(Text(
          items[index].itemName,
          style: const TextStyle(color: appWhite),
        )),
        DataCell(
          Text(
            Utils.parseString(
              items[index].mrp,
            ),
            style: const TextStyle(color: appWhite),
          ),
        ),
        DataCell(Text(
          Utils.getItemTotalWithDiscountPercentage(
              Utils.parseStringFromInt(items[index].qty),
              Utils.parseString(items[index].mrp),
              Utils.parseString(items[index].discountPercentage)),
          style: const TextStyle(color: appWhite),
        )),
        DataCell(
          Text(
            Utils.parseStringFromInt(items[index].qty),
            style:
                const TextStyle(color: appWhite, fontWeight: FontWeight.bold),
          ),
        ),
        DataCell(
          Text(
            Utils.parseStringFromInt(returnedQuantity),
            style:
                const TextStyle(color: appWhite, fontWeight: FontWeight.bold),
          ),
        ),
        DataCell(Row(
          children: [
            Expanded(
              child: textFormField(
                  isReadOnly: returnedQuantity == items[index].qty,
                  style: const TextStyle(color: appWhite),
                  hintStyle: const TextStyle(color: appGreyMedium),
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
                        Utils.parseIntFromString(val) >
                            (items[index].qty! - (returnedQuantity ?? 0))) {
                      return 'Maximum returnable is ${Utils.parseStringFromInt((items[index].qty! - (returnedQuantity ?? 0)))}';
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
            style: const TextStyle(fontSize: 15, color: appWhite),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          child: Text(
            value,
            style: const TextStyle(fontSize: 17, color: appWhite),
          ),
        ),
      ],
    );
  }

  Widget _billDetailsHeadingSection() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: appWhite.withOpacity(0.15),
      ),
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
    if (state is BillFetchedState) {
      if (state.bill == null) {
        SnackBarHelper.showError(context, 'Invoice Doesn\'t exist');
      } else if (state.bill != null &&
          state.bill!.transactionType != AppStrings.sales) {
        SnackBarHelper.showError(context, 'Invoice is not for a Cash Sales');
      } else {
        _selectedBill = state.bill;
        _billsBloc.returnBillBuffer = _selectedBill;
        if (state.bill?.items != null && state.bill!.items!.isNotEmpty) {
          for (var item in state.bill!.items!) {
            _billsBloc.add(GetReturnedQuantityEvent(
                invoiceId: state.bill!.invoiceId, itemId: item.itemId));
          }
        }
      }
      _isSearchLoading = false;
    }
    if (state is ReturnQuantityFetchLoadingState) {
      _isSearchLoading = state.isLoading;
    }
    if (state is BillItemReturnedQuantityFetchedState) {
      _returnedQuantity
          .add(ReturnItemModel(quantity: state.quantity, itemId: state.itemId));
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
    final TextEditingController adminPasswordController =
        TextEditingController();
    bool loading = false;
    bool invalidState = false;

    bool isPasswordVisible = false;
    return showDialog<bool>(
      barrierDismissible: false,
      context: context,
      builder: (_) => StatefulBuilder(builder: (context, setState) {
        return BlocConsumer<BillsBloc, BillsState>(
          listener: (context, state) {
            if (state is AdminLoadingState) {
              loading = state.isLoading;
            }
            if (state is AdminPasswordState) {
              if (state.isValid) {
                loading = false;
                Navigator.pop(context, true);
              } else {
                invalidState = true;
              }
            }
            if (state is BillsErrorState) {
              loading = false;
            }
            setState(() {});
          },
          builder: (context, state) {
            return AlertDialog(
              scrollable: true,
              backgroundColor: appBgColorLight,
              title: const Text(
                'Enter Admin Password',
                style: TextStyle(color: appWhite),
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
                              style: const TextStyle(color: appWhite),
                              hintStyle: const TextStyle(color: appGreyMedium),
                              obscureText: !isPasswordVisible,
                              onChanged: (password) {},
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
                      if (adminPasswordController.text.isNotEmpty) {
                        _billsBloc.add(GetAdminPasswordEvent(
                            adminPassword:
                                adminPasswordController.text.trim()));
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

  Widget _buildBillDetails() {
    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: CardWidget(
              color: appWhite.withOpacity(0.1),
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
                                              fontWeight: FontWeight.bold,
                                              color: appWhite),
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
                                                label: Text(
                                                  'Part Code',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                  'Part Name',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                  'MRP $currency',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                  'Total$currency (Inc. Disc)',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                  'Max Quantity',
                                                  style: TextStyle(
                                                      color: Colors.green),
                                                ),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                  'Returned Quantity',
                                                  style: TextStyle(
                                                      color: Colors.red),
                                                ),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                  'Return Quantity',
                                                  style: TextStyle(
                                                      color: appWhite),
                                                ),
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
                                                  color: appWhite,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              Utils.parseCash(
                                                  _selectedBill?.grandTotal),
                                              style: const TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                                color: appWhite,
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
                                            Text(
                                              'Billed Mode',
                                              style: TextStyle(
                                                fontSize: 17,
                                                color:
                                                    appWhite.withOpacity(0.8),
                                              ),
                                            ),
                                            Text(
                                              Utils.parseString(
                                                  _selectedBill?.paymentMode),
                                              style: TextStyle(
                                                fontSize: 17,
                                                color:
                                                    appWhite.withOpacity(0.8),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 32,
                                        ),
                                        dashedLine(),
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
                                                  color: appWhite,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              Utils.parseCash(_returnableAmount
                                                  .toStringAsFixed(2)),
                                              style: const TextStyle(
                                                fontSize: 19,
                                                fontWeight: FontWeight.bold,
                                                color: appWhite,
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
                                              'Return Payment Mode',
                                              style: TextStyle(
                                                fontSize: 17,
                                                color: appWhite,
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
                                                fillColor:
                                                    appWhite.withOpacity(0.1),
                                                iconEnabledColor: appWhite,
                                                labelStyle: const TextStyle(
                                                    color: appWhite),
                                                dropdownColor: appGreyMedium,
                                                style: const TextStyle(
                                                    color: appWhite),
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
              controller: _invoiceIDController,
              onChanged: (val) {},
              style: const TextStyle(color: appWhite),
              decoration: InputDecoration(
                hintText: 'Invoice Number',
                hintStyle: const TextStyle(color: appGreyMedium),
                isDense: true,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(24.0),
                ),
                fillColor: appWhite.withOpacity(0.15),
                filled: true,
              ),
            ),
          ),
          IconButton(
              onPressed: () {
                _returnedQuantity = [];
                _billsBloc.add(FetchBillEvent(
                  invoiceId: _invoiceIDController.text.trim(),
                ));
              },
              icon: _isSearchLoading
                  ? const CircularProgressIndicator()
                  : const Icon(
                      Icons.search,
                      color: greyLight,
                    )),
          IconButton(
              onPressed: () {
                _billsBloc.returnBillBuffer = null;
                _selectedBill = null;
                _invoiceIDController.clear();
                _returnedQuantity = [];
                setState(() {});
              },
              icon: const Icon(
                Icons.close,
                color: greyLight,
              ))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BillsBloc, BillsState>(
      listener: _listener,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: appBgColor,
          appBar: AppBar(
            backgroundColor: appBgColor,
            elevation: 0,
            title: const Text(
              'Invoice Returns',
              style: TextStyle(
                color: appWhite,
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
}
