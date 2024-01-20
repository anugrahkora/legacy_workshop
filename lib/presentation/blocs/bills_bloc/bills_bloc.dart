// ignore_for_file: prefer_final_fields

import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
// ignore: depend_on_referenced_packages
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/employee_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:legacy_workshop/domain/repositories/bills_repository/bills_repository.dart';
import 'package:legacy_workshop/domain/repositories/employee_repository/employee_repository.dart';
import 'package:legacy_workshop/domain/repositories/parts_repository/parts_repository.dart';
import 'package:legacy_workshop/domain/repositories/prefs_repo/prefs_repo.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_event.dart';
import 'package:legacy_workshop/presentation/blocs/bills_bloc/bills_state.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:printing/printing.dart';
import 'package:collection/collection.dart';

class BillsBloc extends Bloc<BillsEvent, BillsState> {
  final PartsRepository partsRepository;
  final BillsRepository billsRepository;
  final EmployeeRepository employeeRepository;
  final AdminRepository adminRepository;
  final PrefsRepo prefsRepo;
  BillsBloc(
    super.initialState, {
    required this.partsRepository,
    required this.billsRepository,
    required this.prefsRepo,
    required this.employeeRepository,
    required this.adminRepository,
  }) {
    on<InitialiseBillsEvent>(_initialiseBills);
    on<ChangeSelectedBillIndex>(_changeBillIndex);
    on<AddNewBillsEvent>(_addNewBill);
    on<AddNewItemToBillEvent>(_addNewItem);
    on<SaveBillDataEvent>(_saveBillData);
    on<FetchItemListEvent>(_fetchItemList);
    on<SaveBillEvent>(_saveBill);
    on<ClearBillEvent>(_clearBill);
    on<FetchAllBillEvent>(_fetchAllBills);
    on<FetchAllEmployeeEvent>(_fetchAllEmployee);
    on<FetchDefaultBillGeneratorEvent>(_fetchDefaultBillGenerator);
    on<UpdateAddedBillItem>(_updateAddedBillItem);
    on<UpdateBillGeneratorEvent>(_updateBillGenerator);
    on<PrintBillEvent>(_printBill);
    on<OnDeleteItemEvent>(_deleteItem);
    on<CheckDefaultPrinterAvailable>(_checkDefaultPrinterAvailable);
    on<SetTransactionAsCompleteEvent>(_setTransactionAsComplete);
  }
  Employee? _billGeneratedBy;
  final repository = DisksRepository();
  List<Disk> disks = [];
  List<Bill> _bills = [];
  int _selectedBillIndex = 0;

  int get selectedBill => _selectedBillIndex;
  List<Bill> get bills => _bills;

  FutureOr<void> _initialiseBills(
      InitialiseBillsEvent event, Emitter<BillsState> emit) async {
    emit(BillsLoadingState(true));
    final employee = prefsRepo.getBillGenerator();
    final savedBills = prefsRepo.getSavedBills();
    if (savedBills != null && savedBills.isNotEmpty) {
      _bills = savedBills;
    } else {
      _bills = [
        Bill(
          invoiceId: Utils.generateBillNumber(),
          invoiceDate: DateTime.now(),
          items: [],
          billGeneratedBy: employee?.employeeName ?? '',
          transactionCompleted: false,
        ),
      ];
    }
    emit(BillsInitialisedState(
      bills: _bills,
    ));
  }

  FutureOr<void> _changeBillIndex(
      ChangeSelectedBillIndex event, Emitter<BillsState> emit) {
    if (event.index < _bills.length) {
      _selectedBillIndex = event.index;

      emit(BillIndexChangedState(
          index: _selectedBillIndex, bill: _bills[_selectedBillIndex]));
    }
  }

  FutureOr<void> _addNewBill(AddNewBillsEvent event, Emitter<BillsState> emit) {
    final prevLength = _bills.length;
    final employee = prefsRepo.getBillGenerator();

    if (prevLength < 10) {
      _bills.add(
        Bill(
          invoiceId: Utils.generateBillNumber(),
          invoiceDate: DateTime.now(),
          billGeneratedBy: employee?.employeeName ?? '',
          transactionCompleted: false,
        ),
      );
      if (_bills.length > prevLength) {
        emit(NewBillAddedState(bills: _bills));
      }
    }
  }

  FutureOr<void> _addNewItem(
      AddNewItemToBillEvent event, Emitter<BillsState> emit) {
    final employee = prefsRepo.getBillGenerator();
    final index =
        _bills.indexWhere((bill) => bill.invoiceId == event.bill.invoiceId);
    if (!index.isNegative) {
      List<Item>? items = _bills[index].items;
      if (items != null) {
        final existingIndex =
            items.indexWhere((item) => item.itemId == event.items.first.itemId);
        if (!existingIndex.isNegative) {
          int quantity = items[existingIndex].qty ?? 0;
          quantity = quantity + 1;
          items[existingIndex] = items[existingIndex].copyWith(
            qty: quantity,
          );
        } else {
          items.addAll(event.items);
        }
      } else {
        items ??= event.items;
      }
      if (_bills[index].transactionCompleted) {
        _bills[index] = _bills[index].copyWith(
          transactionCompleted: false,
          customerMobile: '',
          customerName: '',
          odometerReading: '',
          vehicleNumber: '',
          items: event.items,
          invoiceId: Utils.generateBillNumber(),
          invoiceDate: DateTime.now(),
          billGeneratedBy: employee?.employeeName ?? '',
        );
      } else {
        _bills[index] = _bills[index].copyWith(items: items);
      }

      emit(NewItemAddedToBillState(
          bill: _bills[index], bills: _bills, items: items));
    }
  }

  FutureOr<void> _saveBillData(
    SaveBillDataEvent event,
    Emitter<BillsState> emit,
  ) async {
    final index =
        _bills.indexWhere((bill) => bill.invoiceId == event.bill.invoiceId);

    if (!index.isNegative) {
      _bills[index] = _bills[index].copyWith(
        userId: event.bill.userId,
        clientId: event.bill.clientId,
        invoiceDate: event.bill.invoiceDate,
        billGeneratedBy: _billGeneratedBy?.employeeName,
        invoiceId: event.bill.invoiceId,
        paid: event.bill.paid,
        subTotal: event.bill.subTotal,
        comment: event.bill.comment,
        transactionType: event.bill.transactionType,
        items: event.bill.items,
        customerMobile: event.bill.customerMobile,
        customerName: event.bill.customerName,
        vehicleNumber: event.bill.vehicleNumber,
        odometerReading: event.bill.odometerReading,
        time: event.bill.time,
        roundoff: event.bill.roundoff,
        grandTotal: event.bill.grandTotal,
        cash: event.bill.cash,
        tenderCash: event.bill.tenderCash,
        balance: event.bill.balance,
        paymentMode: event.bill.paymentMode,
        gstList: event.bill.gstList,
        transactionCompleted: event.bill.transactionCompleted,
      );
      final billToSave = Bills(
        bills: _bills,
      );

      final saved = await prefsRepo.saveBill(
        billToSave,
      );
      if (saved) {
        emit(BillDataSavedState(bills: _bills, bill: _bills[index]));
      }
    }
  }

  FutureOr<void> _fetchItemList(
    FetchItemListEvent event,
    Emitter<BillsState> emit,
  ) async {
    emit(ItemListLoadingState(true));
    try {
      const path = 'path';
      await partsRepository.getItems(path).then((items) {
        final filteredItems = items.where(
          (item) {
            final stock = item.stock ?? 0;
            return stock > 0;
          },
        ).toList();
        filteredItems.where(
          (item) {
            return true;
          },
        );
        emit(ItemListFetchedState(items: filteredItems));
      });
    } catch (e) {
      emit(BillsErrorState(e.toString(), ErrorType.error));
    }
    emit(ItemListLoadingState(false));
  }

  FutureOr<void> _saveBill(
    SaveBillEvent event,
    Emitter<BillsState> emit,
  ) async {
    bool res = true;
    try {
      emit(BillsSavingLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      if (_bills[_selectedBillIndex].items != null &&
          _bills[_selectedBillIndex].items!.isEmpty) {
        emit(BillsErrorState("No Items Added", ErrorType.info));
      } else {
        await billsRepository
            .saveBill(_bills[_selectedBillIndex], path)
            .then((success) async {
          if (success) {
            for (Item item in _bills[_selectedBillIndex].items!) {
              if (item.qty != null) {
                bool decremented =
                    await partsRepository.decrementItemQuantityFromStock(
                        path, item.itemId, item.qty!);
                if (!decremented) {
                  res = false;
                  break;
                }
              }
            }

            if (res) {
              emit(BillsSavedState());
            } else {
              emit(BillsErrorState("Failed To Save Bill", ErrorType.error));
            }
          }
        });
      }
    } catch (e) {
      emit(BillsErrorState("Failed To Save Bill", ErrorType.error));
      log(e.toString());
    }
    emit(BillsSavingLoadingState(false));
  }

  FutureOr<void> _clearBill(
      ClearBillEvent event, Emitter<BillsState> emit) async {
    emit(BillsLoadingState(true));
    try {
      final cleared = await prefsRepo.clearBill(_bills[_selectedBillIndex]);
      final employee = prefsRepo.getBillGenerator();

      if (cleared) {
        if (_bills.length > 1) {
          int index = 0;
          if (_selectedBillIndex == (bills.length - 1)) {
            index = _selectedBillIndex - 1;
            _selectedBillIndex = index;
          }
          _bills.removeAt(_selectedBillIndex);
          emit(
            BillClearedState(
              bills: _bills,
              newBillIndex: index,
            ),
          );
        } else {
          _bills[_selectedBillIndex] = Bill(
            items: [],
            invoiceId: Utils.generateBillNumber(),
            invoiceDate: DateTime.now(),
            billGeneratedBy: employee?.employeeName ?? '',
            transactionCompleted: false,
          );
          emit(
            BillClearedState(
              bills: _bills,
              newBillIndex: _selectedBillIndex,
            ),
          );
        }
      } else {
        emit(BillsErrorState('Failed To Clear', ErrorType.error));
      }
    } catch (e) {
      emit(BillsErrorState('Error Occured', ErrorType.error));
      log(e.toString());
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _fetchAllBills(
    FetchAllBillEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(BillsLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await billsRepository.fetchBills(path).then((bills) async {
        emit(BillsFetchedState(bills: bills));
      });
    } catch (e) {
      emit(BillsErrorState("Failed To Fetch Transactions", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _fetchAllEmployee(
    FetchAllEmployeeEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(BillsLoadingState(true));
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await employeeRepository.fetchEmployee(path).then((value) {
        List<Employee> employees = value;
        employees.add(
          Employee(employeeId: '0', employeeName: 'ADMIN'),
        );
        final employee = prefsRepo.getBillGenerator();
        if (employee != null) {
          emit(
            EmployeeFetchedState(
                employees: employees, defaultEmployee: employee),
          );
        } else {
          emit(
            EmployeeFetchedState(
                employees: employees, defaultEmployee: employees.first),
          );
        }
      });
    } catch (e) {
      emit(BillsErrorState("Failed To Fetch Employees", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _fetchDefaultBillGenerator(
    FetchDefaultBillGeneratorEvent event,
    Emitter<BillsState> emit,
  ) async {
    emit(BillsLoadingState(true));
    try {
      final employee = prefsRepo.getBillGenerator();
      if (employee != null) {
        _billGeneratedBy = employee;
        emit(
          DefaultEmployeeFetchedState(employee: employee),
        );
      }
    } catch (e) {
      emit(BillsErrorState('Error Occured', ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _updateAddedBillItem(
    UpdateAddedBillItem event,
    Emitter<BillsState> emit,
  ) {
    List<Item>? items = _bills[_selectedBillIndex].items;
    if (items != null) {
      if (items.firstWhereOrNull(
              (element) => element.itemId == event.newItem.itemId) !=
          null) {
        final existingIndex = items
            .indexWhere((element) => element.itemId == event.newItem.itemId);
        if (!existingIndex.isNegative) {
          Item existingItem = items[existingIndex];
          int qty = items[existingIndex].qty ?? 0;
          qty = qty + 1;
          existingItem.copyWith(qty: qty);
          items[existingIndex] = existingItem;
          _bills[_selectedBillIndex] =
              _bills[_selectedBillIndex].copyWith(items: items);
          emit(AddedItemUpdatedState(updatedBill: _bills[_selectedBillIndex]));
        }
      } else {
        final existingIndex =
            items.indexWhere((item) => item.itemId == event.oldItem.itemId);
        if (!existingIndex.isNegative) {
          final newItem = event.newItem.copyWith(qty: 1);
          items[existingIndex] = newItem;
          _bills[_selectedBillIndex] =
              _bills[_selectedBillIndex].copyWith(items: items);
          emit(AddedItemUpdatedState(updatedBill: _bills[_selectedBillIndex]));
        }
      }
    }
  }

  FutureOr<void> _updateBillGenerator(
    UpdateBillGeneratorEvent event,
    Emitter<BillsState> emit,
  ) async {
    emit(BillsLoadingState(true));
    try {
      final success = await prefsRepo.setBillGenerator(event.employee);
      if (success) {
        emit(
          BillGeneratorSetState(employee: event.employee),
        );
      } else {
        emit(
            BillsErrorState('Failed To Set Default Employee', ErrorType.error));
      }
    } catch (e) {
      emit(BillsErrorState('Error Occured', ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _printBill(
      PrintBillEvent event, Emitter<BillsState> emit) async {
    emit(PrintingLoadingState(true));
    try {
      final font = await PdfGoogleFonts.robotoRegular();
      final boldFont = await PdfGoogleFonts.robotoBlack();
      final repository = DisksRepository();
      List<Disk> disks = [];
      String fullPath = '';
      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;

      await adminRepository.getDefaultPrinterDir(path).then((dir) async {
        if (dir != null) {
          List<Printer> printers = await Printing.listPrinters();
          final defaultPrinter =
              printers.firstWhereOrNull((element) => element.name == dir);
          if (defaultPrinter != null) {
            final doc = pw.Document();
            const width = 31.4 * PdfPageFormat.inch;
            const height = 300.0 * PdfPageFormat.mm;
            // const pageFormat = PdfPageFormat(width, height, marginAll: 20);

            final textStyleHeadingBold = pw.TextStyle(
              fontSize: 15.0,
              font: boldFont,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex("#000000"),
            );
            final textStyleHeadingRegular = pw.TextStyle(
              fontSize: 9.0,
              font: font,
              color: PdfColor.fromHex("#000000"),
            );
            final textStyleHeadingMedium = pw.TextStyle(
              fontSize: 9.0,
              font: font,
              color: PdfColor.fromHex("#000000"),
            );
            final textStyleHeadingMediumBold = pw.TextStyle(
              fontSize: 9.0,
              font: boldFont,
              color: PdfColor.fromHex("#000000"),
            );
            final textStyleHeadingSmall = pw.TextStyle(
              fontSize: 7.0,
              font: font,
              color: PdfColor.fromHex("#000000"),
            );
            final textStyleHeadingSmallBold = pw.TextStyle(
              fontSize: 7.0,
              font: boldFont,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex("#000000"),
            );
            final textStyleMedium = pw.TextStyle(
              font: font,
              fontSize: 11.0,
              color: PdfColor.fromHex("#000000"),
            );
            final spacerSmall = pw.SizedBox(height: height * 0.008);
            final dividerThin = pw.Container(
              color: PdfColor.fromHex("#000000"),
              height: 1,
              width: width,
            );

            buildRoundoff() {
              return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Round Off',
                      style: textStyleHeadingSmall,
                    ),
                    pw.Text(
                      _bills[_selectedBillIndex].roundoff ?? '0.00',
                      style: textStyleHeadingSmall,
                    ),
                  ]);
            }

            buildGrandTotal() {
              return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Grand Total',
                      style: textStyleHeadingMediumBold,
                    ),
                    pw.Text(
                      _bills[_selectedBillIndex].grandTotal ?? '0.00',
                      style: textStyleHeadingMediumBold,
                    ),
                  ]);
            }

            buildCashSplit() {
              return pw.Column(children: [
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Cash',
                        style: textStyleHeadingSmall,
                      ),
                      pw.Text(
                        ':',
                        style: textStyleHeadingSmall,
                      ),
                      pw.Text(
                        _bills[_selectedBillIndex].cash ?? '0.00',
                        style: textStyleHeadingSmall,
                      ),
                    ]),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Tender Cash',
                        style: textStyleHeadingSmall,
                      ),
                      pw.Text(
                        ':',
                        style: textStyleHeadingSmall,
                      ),
                      pw.Text(
                        _bills[_selectedBillIndex].tenderCash ?? '0.00',
                        style: textStyleHeadingSmall,
                      ),
                    ]),
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Balance',
                        style: textStyleHeadingSmall,
                      ),
                      pw.Text(
                        ':',
                        style: textStyleHeadingSmall,
                      ),
                      pw.Text(
                        _bills[_selectedBillIndex].balance ?? '0.00',
                        style: textStyleHeadingSmall,
                      ),
                    ]),
              ]);
            }

            buidNumberOfItems() {
              return pw.Align(
                alignment: pw.Alignment.centerLeft,
                child: pw.Text(
                    'No of Items : ${_bills[_selectedBillIndex].items!.length}',
                    style: textStyleHeadingMedium,
                    textAlign: pw.TextAlign.start),
              );
            }

            buidFooterText() {
              return pw.Text(BillConstants.footerText,
                  style: textStyleHeadingMedium,
                  textAlign: pw.TextAlign.center);
            }

            buildThankyouNote() {
              return pw.Text(BillConstants.thankyouNote,
                  style: textStyleHeadingMediumBold,
                  textAlign: pw.TextAlign.center);
            }

            doc.addPage(pw.Page(
              pageFormat: PdfPageFormat.roll80,
              build: (context) {
                return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.SvgImage(
                          height: height * 0.03, svg: BillConstants.logo),
                      spacerSmall,
                      pw.SvgImage(
                          height: height * 0.03, svg: BillConstants.logoText),
                      spacerSmall,
                      pw.Text(BillConstants.address,
                          style: textStyleHeadingRegular,
                          textAlign: pw.TextAlign.center),
                      pw.Text(BillConstants.place,
                          style: textStyleHeadingRegular,
                          textAlign: pw.TextAlign.center),
                      pw.Text(BillConstants.phone,
                          style: textStyleHeadingRegular,
                          textAlign: pw.TextAlign.center),
                      pw.Text(BillConstants.email,
                          style: textStyleHeadingRegular,
                          textAlign: pw.TextAlign.center),
                      pw.Text(BillConstants.gstNumber,
                          style: textStyleHeadingRegular,
                          textAlign: pw.TextAlign.center),
                      spacerSmall,
                      pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(
                                "Bill :${_bills[_selectedBillIndex].invoiceId}",
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                "Date :${DateHelper.convertDateToString(_bills[_selectedBillIndex].invoiceDate)}",
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                          ]),
                      pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Text(
                            "To :${_bills[_selectedBillIndex].customerName}",
                            style: textStyleHeadingSmall,
                            textAlign: pw.TextAlign.start),
                      ),
                      pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Text(
                            "To :${_bills[_selectedBillIndex].customerMobile}",
                            style: textStyleHeadingSmall,
                            textAlign: pw.TextAlign.start),
                      ),
                      pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Text(
                            "Reg Number :${_bills[_selectedBillIndex].vehicleNumber}",
                            style: textStyleHeadingSmall,
                            textAlign: pw.TextAlign.start),
                      ),
                      dividerThin,
                      pw.Table(columnWidths: {
                        0: const pw.FlexColumnWidth(3),
                        1: const pw.FlexColumnWidth(1),
                        2: const pw.FlexColumnWidth(1),
                        3: const pw.FlexColumnWidth(1),
                        4: const pw.FlexColumnWidth(1),
                      }, children: [
                        pw.TableRow(
                            decoration: const pw.BoxDecoration(
                                border: pw.Border.symmetric(
                                    horizontal: pw.BorderSide())),
                            children: [
                              pw.Text("Name",
                                  style: textStyleHeadingSmallBold,
                                  textAlign: pw.TextAlign.start),
                              pw.Text("MRP",
                                  style: textStyleHeadingSmallBold,
                                  textAlign: pw.TextAlign.center),
                              pw.Text("DISC%",
                                  style: textStyleHeadingSmallBold,
                                  textAlign: pw.TextAlign.center),
                              pw.Text("RATE",
                                  style: textStyleHeadingSmallBold,
                                  textAlign: pw.TextAlign.center),
                              pw.Text("QTY",
                                  style: textStyleHeadingSmallBold,
                                  textAlign: pw.TextAlign.center),
                              pw.Text("TOTAL",
                                  style: textStyleHeadingSmallBold,
                                  textAlign: pw.TextAlign.end),
                            ]),
                        for (var i = 0;
                            i < _bills[_selectedBillIndex].items!.length;
                            i++)
                          pw.TableRow(children: [
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                  _bills[_selectedBillIndex]
                                      .items![i]
                                      .itemName
                                      .toUpperCase(),
                                  style: textStyleHeadingSmall,
                                  maxLines: 10,
                                  textAlign: pw.TextAlign.start),
                            ),
                            pw.Text(
                                _bills[_selectedBillIndex].items![i].mrp ?? '0',
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                "${_bills[_selectedBillIndex].items![i].discountPercentage ?? '0'}%",
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                Utils.getItemDiscountedPrice(
                                    _bills[_selectedBillIndex].items![i].mrp,
                                    _bills[_selectedBillIndex]
                                        .items![i]
                                        .discountPercentage),
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                _bills[_selectedBillIndex]
                                    .items![i]
                                    .qty
                                    .toString(),
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                Utils.getItemTotalWithDiscountPercentage(
                                    Utils.parseStringFromInt(
                                        _bills[_selectedBillIndex]
                                            .items![i]
                                            .qty),
                                    _bills[_selectedBillIndex].items![i].mrp,
                                    _bills[_selectedBillIndex]
                                        .items![i]
                                        .discountPercentage),
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.end),
                          ])
                      ]),
                      pw.Container(
                        color: PdfColor.fromHex("#000000"),
                        height: 1,
                        width: width,
                      ),
                      buildRoundoff(),
                      buildGrandTotal(),
                      dividerThin,
                      buildCashSplit(),
                      buidNumberOfItems(),
                      buidFooterText(),
                      buildThankyouNote(),
                    ]);
              },
            ));

            //  final Directory appDocDirFolder = Directory('$path/$appFolderName');
            // if (await appDocDirFolder.exists()) {
            //   fullPath = appDocDirFolder.path;
            // } else {
            //   final Directory appDocDirNewFolder =
            //       await appDocDirFolder.create(recursive: true);
            //   fullPath = appDocDirNewFolder.path;
            // }
            // File file = File(
            //     "$fullPath/$billsFile/${_bills[_selectedBillIndex].invoiceId}.pdf");

            // await file.writeAsBytes(await doc.save());
            final res = await Printing.directPrintPdf(
              printer: defaultPrinter,
              onLayout: (_) => doc.save(),
              format: PdfPageFormat.roll80,
              usePrinterSettings: true,
            );

            if (res) {
              _bills[_selectedBillIndex] = _bills[_selectedBillIndex].copyWith(
                transactionCompleted: true,
              );

              emit(BillPrintedSuccessState(
                bill: _bills[_selectedBillIndex],
                bills: _bills,
              ));
            } else {
              emit(BillsErrorState('Failed To Print', ErrorType.error));
            }
          }
        } else {}
      });
    } catch (e) {
      emit(BillsErrorState(e.toString(), ErrorType.error));
    }
    emit(PrintingLoadingState(false));
  }

  Future<void> print(Printer? printer) async {
    if (printer == null) return;
  }

  FutureOr<void> _deleteItem(
      OnDeleteItemEvent event, Emitter<BillsState> emit) async {
    emit(BillsLoadingState(true));
    if (_bills[_selectedBillIndex].items != null &&
        _bills[_selectedBillIndex].items!.isNotEmpty) {
      final index = _bills[_selectedBillIndex]
          .items!
          .indexWhere((element) => element.itemId == event.item.itemId);

      if (!index.isNegative) {
        List<Item> prevItems = _bills[_selectedBillIndex].items!;
        prevItems.removeAt(index);
        _bills[_selectedBillIndex].copyWith(items: prevItems);
        final res = await prefsRepo.deleteItemFromBill(
            _bills[_selectedBillIndex], event.item);
        if (res) {
          emit(BillItemRemovedState(
            bill: _bills[_selectedBillIndex],
            bills: _bills,
          ));
        }
      }
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _checkDefaultPrinterAvailable(
      CheckDefaultPrinterAvailable event, Emitter<BillsState> emit) async {
    try {
      emit(DefaultPrinterAvailableCheckingState(true));
      List<Disk> disks = [];

      disks = await repository.query;
      final path = disks.last.mountpoints.first.path;
      await adminRepository.getDefaultPrinterDir(path).then((dir) async {
        if (dir != null) {
          List<Printer> printers = await Printing.listPrinters();
          final defaultPrinter =
              printers.firstWhereOrNull((element) => element.name == dir);
          if (defaultPrinter != null) {
            if (defaultPrinter.isAvailable) {
              emit(DefaultPrinterStatusState(true, defaultPrinter.name));
            } else {
              emit(DefaultPrinterStatusState(false, defaultPrinter.name));
            }
          } else {
            emit(DefaultPrinterStatusState(false, null));
          }
        }
      });
    } catch (e) {
      emit(BillsErrorState(e.toString(), ErrorType.error));
    }
    emit(DefaultPrinterAvailableCheckingState(false));
  }

  FutureOr<void> _setTransactionAsComplete(
      SetTransactionAsCompleteEvent event, Emitter<BillsState> emit) {
    final index =
        _bills.indexWhere((bill) => bill.invoiceId == event.bill.invoiceId);
    if (!index.isNegative) {
      _bills[index] = _bills[index].copyWith(
        transactionCompleted: true,
      );
    }
  }
}
