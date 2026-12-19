// ignore_for_file: prefer_final_fields

import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:disks_desktop/disks_desktop.dart';
import 'package:encrypt/encrypt.dart';
import 'package:legacy_workshop/data/config/config.dart';
import 'package:legacy_workshop/domain/repositories/admin_repository/admin_repository.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/disk_helper.dart';
import 'package:legacy_workshop/utils/encrypt_decrypt.dart';
import 'package:legacy_workshop/utils/print_helper.dart';
import 'package:path_provider/path_provider.dart';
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
  Bill? returnBillBuffer;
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
    on<PrintOtherBillEvent>(_printOtherBill);
    on<UpdateBillEvent>(_updateBill);
    on<DeleteBillEvent>(_deleteBill);
    on<ReturnInvoiceItemEvent>(_returnInvoiceItem);
    on<GetAdminPasswordEvent>(_getAdminPassword);
    on<SaveBillPdfAndTransactionEvent>(_saveBillPdfAndTransaction);
    on<DeleteSelectedBillEvent>(_deleteSelectedBills);
    on<CreateAdvancePaymentEvent>(_createAdvancePayment);
    on<GetAdvancePaymentsOfInvoiceEvent>(_getAdvancePayments);
    on<FetchBillEvent>(_fetchBillEvent);
    on<GetReturnedQuantityEvent>(_getReturnedQuantity);
    on<GetTransactionCountEvent>(_getTransactionCount);
    on<SaveBillSeriesEvent>(_saveBillSeries);
    on<GetBillSeriesEvent>(_getBillSeries);

    returnBillBuffer = null;
  }
  Employee? _billGeneratedBy;
  final repository = DisksRepository();
  List<Disk> disks = [];
  List<Bill> _bills = [];
  int _selectedBillIndex = 0;

  int get selectedBill => _selectedBillIndex;
  List<Bill> get bills => _bills;

  Future<String?> _fetchPrimaryDirectory() async {
    final path = await DiskHelper.getConfigBasePath(repository: repository);
    if (path == null) return null;
    return await adminRepository.getDefaultPrimaryDir(path);
  }

  FutureOr<void> _initialiseBills(
      InitialiseBillsEvent event, Emitter<BillsState> emit) async {
    emit(BillsLoadingState(true));
    final employee = prefsRepo.getBillGenerator();
    final savedBills = prefsRepo.getSavedBills();
    if (savedBills != null && savedBills.isNotEmpty) {
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        List<Bill> savedTransactions = await billsRepository.fetchBills(path);

        for (var index = 0; index < savedBills.length; ++index) {
          double totalAdvances = 0;
          final advancePayments = savedTransactions
              .where((bill) =>
                  bill.advanceInvoiceId == savedBills[index].invoiceId)
              .toList();
          for (var advance in advancePayments) {
            totalAdvances += double.tryParse(advance.grandTotal ?? '0') ?? 0;
          }
          savedBills[index] = savedBills[index]
              .copyWith(advanceTotal: totalAdvances.toStringAsFixed(2));
        }

        // emit(AdvancePaymentsLoadedState(advances: advancePayments));
      }

      _bills = savedBills;
    } else {
      _bills = [
        Bill(
          invoiceId: Utils.generateBillNumber(),
          invoiceDate: DateTime.now(),
          items: [],
          billGeneratedBy: employee?.employeeName ?? '',
          transactionCompleted: false,
          grandTotal: null,
          cash: null,
          balance: null,
          balanceDue: null,
          isPartiallyPaid: false,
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

    if (prevLength < 500) {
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
          advanceInvoiceId: null,
          advanceTotal: '0',
          hasAdvance: false,
          subTotal: '0',
          discount: '0',
          grandTotal: '0',
          cash: '0',
          tenderCash: '0',
          balance: '0',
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
          billGeneratedBy: event.bill.billGeneratedBy,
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
          partialPayments: event.bill.partialPayments,
          balanceDue: event.bill.balanceDue,
          paidAmount: event.bill.paidAmount,
          discountPercentage: event.bill.discountPercentage,
          isPartiallyPaid: event.bill.isPartiallyPaid,
          discount: event.bill.discount);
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
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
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
      } else {
        // emit(BillsErrorState(
        //     AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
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
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        if (_bills[_selectedBillIndex].items != null &&
            _bills[_selectedBillIndex].items!.isEmpty) {
          emit(BillsErrorState("No Items Added", ErrorType.info));
        } else {
          int billNumber = await billsRepository.getTransactionCount(path);
          billNumber = billNumber + 1;
          _bills[_selectedBillIndex] = _bills[_selectedBillIndex]
              .copyWith(invoiceId: billNumber.toString());
          await billsRepository
              .saveBill(_bills[_selectedBillIndex], path)
              .then((success) async {
            if (success) {
              for (Item item in _bills[_selectedBillIndex].items!) {
                if (item.itemId != AppStrings.others && item.qty != null) {
                  bool decremented =
                      await partsRepository.decrementItemQuantityFromStock(
                          path, item.itemId, item.qty!);
                  if (!decremented) {
                    res = false;
                    break;
                  }
                }
                if (!res) {
                  break;
                }
              }

              if (res) {
                emit(BillsSavedState());
              } else {
                emit(BillsErrorState(
                    "Failed To decrement stock", ErrorType.error));
              }
            }
          });
        }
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
      final cleared = await prefsRepo.clearBill(
          _bills[_selectedBillIndex], _selectedBillIndex);
      final employee = prefsRepo.getBillGenerator();

      if (cleared) {
        if (_bills.length > 1) {
          int index = 0;
          final indexToRemove = _selectedBillIndex;

          if (_selectedBillIndex == (bills.length - 1)) {
            index = _selectedBillIndex - 1;
            _selectedBillIndex = index;
          } else if (_selectedBillIndex > 0 &&
              _selectedBillIndex < (bills.length - 1)) {
            index = _selectedBillIndex - 1;
            _selectedBillIndex = index;
          }
          _bills.removeAt(indexToRemove);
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
            grandTotal: null,
            cash: null,
            balance: null,
            balanceDue: null,
            isPartiallyPaid: false,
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
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository.fetchBills(path).then((bills) async {
          List<Bill> fetchedBills = bills;
          fetchedBills.sort(
            (a, b) => b.invoiceDate.compareTo(a.invoiceDate),
          );

          emit(BillsFetchedState(bills: fetchedBills));
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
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
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await employeeRepository.fetchEmployee(path).then((value) {
          List<Employee> employees = value;
          employees.add(
            Employee(
              employeeId: '0',
              employeeName: AppStrings.admin,
            ),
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
      } else {
        // emit(BillsErrorState(
        //     AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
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
          existingItem = existingItem.copyWith(qty: qty);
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
      final configPath =
          await DiskHelper.getConfigBasePath(repository: repository);
      if (configPath == null) {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
        emit(PrintingLoadingState(false));
        return;
      }

      await adminRepository.getDefaultPrinterDir(configPath).then((dir) async {
        if (dir != null) {
          List<Printer> printers = await Printing.listPrinters();
          final defaultPrinter =
              printers.firstWhereOrNull((element) => element.name == dir);
          if (defaultPrinter != null) {
            final path = await _fetchPrimaryDirectory();
            if (path != null) {
              final doc = pw.Document();
              int billNumber = await billsRepository.getTransactionCount(path);
              billNumber = billNumber + 1;
               _bills[_selectedBillIndex]= _bills[_selectedBillIndex].copyWith(time: billNumber.toString());
              final generatedPage = await generatePage(
                _bills[_selectedBillIndex],
              );
              doc.addPage(generatedPage);

              await _saveBillPdf(_bills[_selectedBillIndex]);
              final res = await Printing.directPrintPdf(
                printer: defaultPrinter,
                onLayout: (_) => doc.save(),
                format: PdfPageFormat.roll80,
                usePrinterSettings: true,
              );

              if (res) {
                _bills[_selectedBillIndex] =
                    _bills[_selectedBillIndex].copyWith(
                  transactionCompleted: true,
                );

                emit(BillPrintedSuccessState(
                  bill: _bills[_selectedBillIndex],
                  bills: _bills,
                ));
              } else {
                emit(BillsErrorState('Failed To Print', ErrorType.error));
              }
            } else {
              emit(BillsErrorState(
                  AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
            }
          }
        } else {}
      });
    } catch (e) {
      log(e.toString());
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
        _bills[_selectedBillIndex] =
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
      final path = await DiskHelper.getConfigBasePath(repository: repository);
      if (path == null) {
        emit(DefaultPrinterStatusState(false, null));
        emit(DefaultPrinterAvailableCheckingState(false));
        return;
      }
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

  FutureOr<void> _printOtherBill(
      PrintOtherBillEvent event, Emitter<BillsState> emit) async {
    emit(PrintingLoadingState(true));
    try {
      String fullPath = '';
      final configPath =
          await DiskHelper.getConfigBasePath(repository: repository);
      if (configPath == null) {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
        emit(PrintingLoadingState(false));
        return;
      }

      await adminRepository.getDefaultPrinterDir(configPath).then((dir) async {
        if (dir != null) {
          List<Printer> printers = await Printing.listPrinters();
          final defaultPrinter =
              printers.firstWhereOrNull((element) => element.name == dir);
          if (defaultPrinter != null) {
            final path = await _fetchPrimaryDirectory();
            if (path != null) {
              final doc = pw.Document();
              final generatedPage = await generatePage(
                event.bill,
              );
              doc.addPage(generatedPage);

              final Directory appDocDirFolder =
                  Directory('$path/$appFolderName/$billsFile');
              if (await appDocDirFolder.exists()) {
                fullPath = appDocDirFolder.path;
              } else {
                final Directory appDocDirNewFolder =
                    await appDocDirFolder.create(recursive: true);
                fullPath = appDocDirNewFolder.path;
              }
              File file = File("$fullPath/${event.bill.invoiceId}.pdf");

              await file.writeAsBytes(await doc.save());
              final res = await Printing.directPrintPdf(
                printer: defaultPrinter,
                onLayout: (_) => doc.save(),
                format: PdfPageFormat.roll80,
                usePrinterSettings: true,
              );

              if (res) {
                emit(PrintedSuccessState(
                  bill: event.bill,
                  bills: _bills,
                ));
              } else {
                emit(BillsErrorState('Failed To Print', ErrorType.error));
              }
            } else {
              emit(BillsErrorState(
                  AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
            }
          }
        } else {}
      });
    } catch (e) {
      emit(BillsErrorState(e.toString(), ErrorType.error));
    }
    emit(PrintingLoadingState(false));
  }

  FutureOr<void> _updateBill(
      UpdateBillEvent event, Emitter<BillsState> emit) async {
    try {
      emit(BillUpdateLoadingStateState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository
            .updateBill(event.billToUpdate, path)
            .then((success) async {
          if (success) {
            add(FetchAllBillEvent());
            emit(BillUpdatedState());
          }
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Update Transaction", ErrorType.error));
    }
    emit(BillUpdateLoadingStateState(false));
  }

  FutureOr<void> _deleteBill(
    DeleteBillEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(BillDeleteLoadingStateState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository
            .deleteBill(event.billToDelete, path)
            .then((success) async {
          if (success) {
            add(FetchAllBillEvent());
            emit(BillDeletedState());
          }
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Delete Transaction", ErrorType.error));
    }
    emit(BillDeleteLoadingStateState(false));
  }

  FutureOr<void> _returnInvoiceItem(
    ReturnInvoiceItemEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(InvoiceReturnLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await partsRepository
            .returnItems(path, event.itemsToReturn)
            .then((success) async {
          if (success) {
            final returnTransaction = Bill(
              transactionType: AppStrings.returns,
              invoiceDate: DateTime.now(),
              invoiceId: Utils.generateBillNumber(),
              items: event.itemsToReturn,
              billGeneratedBy: AppStrings.admin,
              transactionCompleted: true,
              returnInvoiceId: event.invoice.invoiceId,
              grandTotal: event.returnTotal,
              paidAmount: event.returnTotal,
              tenderCash: event.returnTotal,
              paymentMode: event.returnPaymentMode,
            );
            await billsRepository.saveBill(returnTransaction, path);
            emit(InvoiceReturnSuccessState());
          }
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Return Invoice Items", ErrorType.error));
    }
    emit(InvoiceReturnLoadingState(false));
  }

  FutureOr<void> _getAdminPassword(
    GetAdminPasswordEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(AdminLoadingState(true));
      final path = await DiskHelper.getConfigBasePath(repository: repository);
      if (path == null) {
        emit(AdminPasswordState(isValid: false));
        emit(AdminLoadingState(false));
        return;
      }
      await adminRepository.getAdminPassword(path).then((password) async {
        if (password != null) {
          Encrypted encrypted = encrypt(securityKey, event.adminPassword);
          if (encrypted.base64 == password) {
            emit(AdminPasswordState(isValid: true));
          } else {
            emit(AdminPasswordState(isValid: false));
          }
        } else {
          emit(AdminPasswordState(isValid: false));
        }
      });
    } catch (e) {
      emit(BillsErrorState("Failed To Check Admin Password", ErrorType.error));
    }
    emit(AdminLoadingState(false));
  }

  FutureOr<void> _saveBillPdfAndTransaction(
      SaveBillPdfAndTransactionEvent event, Emitter<BillsState> emit) async {
    emit(SavingLoadingState(true));
    try {
       final path = await _fetchPrimaryDirectory();
            if (path != null) {
       int billNumber = await billsRepository.getTransactionCount(path);
      billNumber = billNumber + 1;
      _bills[_selectedBillIndex] =
          _bills[_selectedBillIndex].copyWith(time: billNumber.toString());
      await _saveBillPdf(_bills[_selectedBillIndex]);
      _bills[_selectedBillIndex] = _bills[_selectedBillIndex].copyWith(
        transactionCompleted: true,
      );
      emit(BillPdfTransactionSavedState(
        bill: _bills[_selectedBillIndex],
        bills: _bills,
      ));
            }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState(e.toString(), ErrorType.error));
    }
    emit(SavingLoadingState(false));
  }

  Future<void> _saveBillPdf(Bill bill) async {
    String fullPath = '';
    String backupFullPath = '';

    final configPath =
        await DiskHelper.getConfigBasePath(repository: repository);
    final backupPath = configPath != null
        ? await adminRepository.getDefaultBackupDir(configPath)
        : null;
    final Directory? appDownloadsDir = await getDownloadsDirectory();
    final doc = pw.Document();
    final generatedPage = await generatePage(
      bill,
    );
    doc.addPage(generatedPage);
    if (appDownloadsDir != null && await appDownloadsDir.exists()) {
      final Directory billSaveDirectory = Directory(
          '${appDownloadsDir.path}/$billsFile/${DateHelper.convertDateToString(bill.invoiceDate)}');

      if (await billSaveDirectory.exists()) {
        fullPath = billSaveDirectory.path;
      } else {
        final Directory billSaveDirectoryNew =
            await billSaveDirectory.create(recursive: true);
        fullPath = billSaveDirectoryNew.path;
      }
    }
    if (backupPath != null) {
      final Directory backupDir = Directory(
          '$backupPath/$backupFolder/${DateHelper.convertDateToString(bill.invoiceDate)}');
      if (await backupDir.exists()) {
        backupFullPath = backupDir.path;
      } else {
        final Directory backupDirectoryNew =
            await backupDir.create(recursive: true);
        backupFullPath = backupDirectoryNew.path;
      }
    }
    final pdfBytes = await doc.save();
    if (fullPath.isNotEmpty) {
      File file = File("$fullPath/${bill.invoiceId}.pdf");
      await file.writeAsBytes(pdfBytes);
    }
    if (backupFullPath.isNotEmpty) {
      File backupFile = File("$backupFullPath/${bill.invoiceId}.pdf");
      await backupFile.writeAsBytes(pdfBytes);
    }
  }

  FutureOr<void> _deleteSelectedBills(
    DeleteSelectedBillEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(BillDeleteLoadingStateState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        List<Bill> selectedBills = [];
        List<Bill> savedBills = await billsRepository.fetchBills(path);
        for (var selectedBill in event.selectedBills) {
          final bill = savedBills
              .firstWhereOrNull((element) => element.invoiceId == selectedBill);

          if (bill != null) {
            selectedBills.add(bill);
          }
        }

        for (var element in selectedBills) {
          await billsRepository.deleteBill(element, path);
        }
        add(FetchAllBillEvent());
        emit(BillDeletedState());
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState(
          "Failed To Delete Selected Transactions", ErrorType.error));
    }
    emit(BillDeleteLoadingStateState(false));
  }

  FutureOr<void> _createAdvancePayment(
      CreateAdvancePaymentEvent event, Emitter<BillsState> emit) async {
    bool res = true;
    try {
      emit(BillsSavingLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      double advanceAmount = double.tryParse(event.advanceAmount) ?? 0;
      if (path != null) {
        await billsRepository
            .saveBill(event.advancePayment, path)
            .then((success) async {
          if (success) {
            double previousAdvance = double.tryParse(
                    _bills[_selectedBillIndex].advanceTotal ?? '0') ??
                0;
            advanceAmount = advanceAmount + previousAdvance;
            _bills[_selectedBillIndex] = _bills[_selectedBillIndex].copyWith(
              hasAdvance: true,
              advanceTotal: advanceAmount.toStringAsFixed(2),
            );

            if (res) {
              emit(AdvancePaymentCreatedState(
                bill: _bills[_selectedBillIndex],
                bills: _bills,
                advance: event.advancePayment,
              ));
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

  FutureOr<void> _getAdvancePayments(
    GetAdvancePaymentsOfInvoiceEvent event,
    Emitter<BillsState> emit,
  ) async {
    try {
      emit(AdvanceFetchLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        List<Bill> savedBills = await billsRepository.fetchBills(path);

        final advancePayments = savedBills
            .where((bill) => bill.advanceInvoiceId == event.invoiceId)
            .toList();

        emit(AdvancePaymentsLoadedState(advances: advancePayments));
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState(
          "Failed To Load Advance Transactions", ErrorType.error));
    }
    emit(AdvanceFetchLoadingState(false));
  }

  FutureOr<void> _fetchBillEvent(
      FetchBillEvent event, Emitter<BillsState> emit) async {
    try {
      emit(BillsLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository
            .fetchBill(path, event.invoiceId)
            .then((bill) async {
          emit(BillFetchedState(bill: bill));
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Fetch Transactions", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _getReturnedQuantity(
      GetReturnedQuantityEvent event, Emitter<BillsState> emit) async {
    try {
      emit(ReturnQuantityFetchLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository
            .getReturnedQuantity(path, event.invoiceId, event.itemId)
            .then((quantity) async {
          emit(BillItemReturnedQuantityFetchedState(
            quantity: quantity,
            itemId: event.itemId,
          ));
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Fetch Transactions", ErrorType.error));
    }
    emit(ReturnQuantityFetchLoadingState(false));
  }

  FutureOr<void> _getTransactionCount(
      GetTransactionCountEvent event, Emitter<BillsState> emit) async {
    try {
      emit(BillsLoadingState(true));
      final path = await _fetchPrimaryDirectory();
      if (path != null) {
        await billsRepository
            .getTransactionCount(
          path,
        )
            .then((count) async {
          emit(TransactionCountFetchedState(count: count));
        });
      } else {
        emit(BillsErrorState(
            AppStrings.failedToFetchDefaultDirectory, ErrorType.warning));
      }
    } catch (e) {
      log(e.toString());
      emit(
          BillsErrorState("Failed To Fetch Last Bill Number", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _saveBillSeries(
      SaveBillSeriesEvent event, Emitter<BillsState> emit) async {
    try {
      emit(BillsLoadingState(true));
      final success = await prefsRepo.setBillSeries(event.series);
      if (success) {
        emit(BillSeriesSetState());
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Save Bill Series", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }

  FutureOr<void> _getBillSeries(
      GetBillSeriesEvent event, Emitter<BillsState> emit) async {
    try {
      emit(BillsLoadingState(true));
      final series = prefsRepo.getBillSeries();
      if (series != null) {
        emit(BillSeriesFetchedState(series: series));
      }
    } catch (e) {
      log(e.toString());
      emit(BillsErrorState("Failed To Fetch Bill Series", ErrorType.error));
    }
    emit(BillsLoadingState(false));
  }
}
