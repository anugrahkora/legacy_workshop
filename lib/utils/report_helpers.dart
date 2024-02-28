import 'dart:developer';

import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';

List<int> generateSalesReport(List<Bill> bills, DateTime date) {
  final Workbook workbook = Workbook();
  final Worksheet saleReportSheet = workbook.worksheets[0];
  final Style boldStyle = workbook.styles.add('Style1');
  final Style numberStyle = workbook.styles.add('Style2');
  numberStyle.hAlign = HAlignType.right;
  numberStyle.bold = true;
  boldStyle.bold = true;
  boldStyle.hAlign = HAlignType.center;
  boldStyle.wrapText = true;
  saleReportSheet
      .getRangeByName('A1')
      .setText('Generated on ${DateHelper.convertDateToString(date)}');
  saleReportSheet.getRangeByName('A1').cellStyle = boldStyle;

  final List<ExcelDataRow> dataRows = _buildSalesReportDataRows(bills);
  int columnLength = dataRows.length;
  final footerIndex = (columnLength + 5).toString();
  final totalAmount = _calculateTotalAmount(bills);
  final receivedAmount = _calculateReceivedAmount(bills);
  final balanceAmount = _calculateBalanceAmount(bills);
  saleReportSheet.importData(dataRows, 3, 1);
  saleReportSheet.getRangeByName('A3:I3').cellStyle = boldStyle;
  saleReportSheet.getRangeByName('A3:I3').columnWidth = 21;
  saleReportSheet.getRangeByName('D$footerIndex').setText('Total');
  saleReportSheet
      .getRangeByName('E$footerIndex')
      .setText(totalAmount.toStringAsFixed(2));
  // saleReportSheet
  //     .getRangeByName('H$footerIndex')
  //     .setText(receivedAmount.toStringAsFixed(2));
  // saleReportSheet
  //     .getRangeByName('I$footerIndex')
  //     .setText(balanceAmount.toStringAsFixed(2));
  saleReportSheet.getRangeByName('A$footerIndex:I$footerIndex').cellStyle =
      numberStyle;

  final List<int> bytes = workbook.saveAsStream();

  workbook.dispose();

  return bytes;
}

List<int> generateTransactionsReport(List<Bill> bills, DateTime date) {
  final Workbook workbook = Workbook();
  final Worksheet saleReportSheet = workbook.worksheets[0];
  final Style boldStyle = workbook.styles.add('Style1');
  final Style numberStyle = workbook.styles.add('Style2');
  numberStyle.hAlign = HAlignType.right;
  numberStyle.bold = true;
  boldStyle.bold = true;
  boldStyle.hAlign = HAlignType.center;
  boldStyle.wrapText = true;
  saleReportSheet
      .getRangeByName('A1')
      .setText('Generated on ${DateHelper.convertDateToString(date)}');
  saleReportSheet.getRangeByName('A1').cellStyle = boldStyle;

  final List<ExcelDataRow> dataRows = _buildTransactionReportDataRows(bills);
  int columnLength = dataRows.length;
  final footerIndex = (columnLength + 5).toString();
  final totalAmount = _calculateTransactionTotalAmount(bills);
  saleReportSheet.importData(dataRows, 3, 1);
  saleReportSheet.getRangeByName('A3:I3').cellStyle = boldStyle;
  saleReportSheet.getRangeByName('A3:I3').columnWidth = 21;
  saleReportSheet.getRangeByName('E$footerIndex').setText('Total');
  saleReportSheet
      .getRangeByName('F$footerIndex')
      .setText(totalAmount.toStringAsFixed(2));

  saleReportSheet.getRangeByName('A$footerIndex:I$footerIndex').cellStyle =
      numberStyle;

  final List<int> bytes = workbook.saveAsStream();

  workbook.dispose();

  return bytes;
}

List<ExcelDataRow> _buildSalesReportDataRows(List<Bill> bills) {
  List<ExcelDataRow> excelDataRows = <ExcelDataRow>[];
  final List<SalesReport> reports = _getSalesReports(bills);

  excelDataRows = reports.map<ExcelDataRow>((SalesReport dataRow) {
    return ExcelDataRow(
      cells: <ExcelDataCell>[
        ExcelDataCell(columnHeader: 'Date', value: dataRow.invoiceDate),
        ExcelDataCell(columnHeader: 'Invoice No', value: dataRow.invoiceNo),
        ExcelDataCell(
            columnHeader: 'Return Invoice', value: dataRow.returnInvoice),
        // ExcelDataCell(
        //     columnHeader: 'Customer Name', value: dataRow.customerName),
        // ExcelDataCell(columnHeader: 'Phone No', value: dataRow.customerNo),
        ExcelDataCell(
            columnHeader: 'Transaction Type', value: dataRow.transactionType),
        ExcelDataCell(columnHeader: 'Total Amount', value: dataRow.totalAmount),
        // ExcelDataCell(columnHeader: 'Payment Type', value: dataRow.paymentType),
        // ExcelDataCell(
        //     columnHeader: 'Received Amount', value: dataRow.receivedAmount),
        // ExcelDataCell(
        //     columnHeader: 'Balance Amount', value: dataRow.balanceAmount),
      ],
    );
  }).toList();

  return excelDataRows;
}

List<ExcelDataRow> _buildTransactionReportDataRows(List<Bill> bills) {
  List<ExcelDataRow> excelDataRows = <ExcelDataRow>[];
  final List<TransactionReport> reports = _getTransactionsReports(bills);

  excelDataRows = reports.map<ExcelDataRow>((TransactionReport dataRow) {
    return ExcelDataRow(
      cells: <ExcelDataCell>[
        ExcelDataCell(columnHeader: 'Date', value: dataRow.invoiceDate),
        ExcelDataCell(columnHeader: 'Invoice No', value: dataRow.invoiceNo),
        ExcelDataCell(
            columnHeader: 'Return Invoice', value: dataRow.returnInvoice),
        ExcelDataCell(
            columnHeader: 'Advance For Invoice',
            value: dataRow.advanceForInvoice),
        // ExcelDataCell(
        //     columnHeader: 'Customer Name', value: dataRow.customerName),
        // ExcelDataCell(columnHeader: 'Phone No', value: dataRow.customerNo),
        ExcelDataCell(
            columnHeader: 'Transaction Type', value: dataRow.transactionType),
        ExcelDataCell(columnHeader: 'Total Amount', value: dataRow.totalAmount),
        // ExcelDataCell(columnHeader: 'Payment Type', value: dataRow.paymentType),
        // ExcelDataCell(
        //     columnHeader: 'Received Amount', value: dataRow.receivedAmount),
        // ExcelDataCell(
        //     columnHeader: 'Balance Amount', value: dataRow.balanceAmount),
      ],
    );
  }).toList();

  return excelDataRows;
}

double _calculateTotalAmount(List<Bill> bills) {
  double totalAmount = 0;
  for (var bill in bills) {
    if (bill.transactionType == AppStrings.returns) {
      totalAmount =
          totalAmount - (double.tryParse(bill.grandTotal ?? '0') ?? 0);
    } else if (bill.transactionType == AppStrings.sales) {
      totalAmount =
          totalAmount + (double.tryParse(bill.grandTotal ?? '0') ?? 0);
    }
  }
  return totalAmount;
}

double _calculateTransactionTotalAmount(List<Bill> bills) {
  double totalAmount = 0;
  for (var bill in bills) {
    if (bill.transactionType == AppStrings.returns ||
        bill.transactionType == AppStrings.expenses) {
      totalAmount =
          totalAmount - (double.tryParse(bill.grandTotal ?? '0') ?? 0);
    } else if (bill.transactionType == AppStrings.cashAdjustment &&
        bill.items?.first.itemId == AppStrings.cashReduced) {
      totalAmount =
          totalAmount - (double.tryParse(bill.grandTotal ?? '0') ?? 0);
    } else {
      totalAmount =
          totalAmount + (double.tryParse(bill.grandTotal ?? '0') ?? 0);
    }
  }
  return totalAmount;
}

double _calculateBalanceAmount(List<Bill> bills) {
  double balanceAmount = 0;
  for (var bill in bills) {
    balanceAmount =
        balanceAmount + (double.tryParse(bill.balanceDue ?? '0') ?? 0);
  }
  return balanceAmount;
}

double _calculateReceivedAmount(List<Bill> bills) {
  double receivedAmount = 0;
  for (var bill in bills) {
    receivedAmount =
        receivedAmount + (double.tryParse(bill.paidAmount ?? '0') ?? 0);
  }
  return receivedAmount;
}

List<SalesReport> _getSalesReports(List<Bill> bills) {
  final List<SalesReport> reports = <SalesReport>[];
  for (var bill in bills) {
    final salesReportToAdd = SalesReport(
        invoiceDate: DateHelper.convertDateToString(bill.invoiceDate),
        invoiceNo: bill.invoiceId,
        returnInvoice: Utils.parseString(bill.returnInvoiceId),
        customerName: Utils.parseString(bill.customerName),
        customerNo: Utils.parseString(bill.customerMobile),
        transactionType: Utils.parseString(bill.transactionType),
        totalAmount: bill.transactionType == AppStrings.returns
            ? "-${Utils.parseString(bill.grandTotal)}"
            : Utils.parseString(bill.grandTotal),
        paymentType: Utils.parseString(bill.paymentMode),
        receivedAmount: Utils.parseString(bill.paidAmount),
        balanceAmount: Utils.parseString(bill.balanceDue));
    reports.add(salesReportToAdd);
  }

  return reports;
}

List<TransactionReport> _getTransactionsReports(List<Bill> bills) {
  final List<TransactionReport> reports = <TransactionReport>[];
  for (var bill in bills) {
    final salesReportToAdd = TransactionReport(
        invoiceDate: DateHelper.convertDateToString(bill.invoiceDate),
        invoiceNo: bill.invoiceId,
        returnInvoice: Utils.parseString(bill.returnInvoiceId),
        advanceForInvoice: Utils.parseString(bill.advanceInvoiceId),
        customerName: Utils.parseString(bill.customerName),
        customerNo: Utils.parseString(bill.customerMobile),
        transactionType: _getTransactionType(bill),
        totalAmount: _getTransactionTotalAmount(bill),
        paymentType: Utils.parseString(bill.paymentMode),
        receivedAmount: Utils.parseString(bill.paidAmount),
        balanceAmount: Utils.parseString(bill.balanceDue));
    reports.add(salesReportToAdd);
  }

  return reports;
}

String _getTransactionType(Bill bill) {
  if (bill.transactionType == AppStrings.cashAdjustment) {
    return Utils.parseString(bill.items?.first.itemId);
  } else if (bill.transactionType == AppStrings.expenses) {
    return Utils.parseString(bill.items?.first.itemId);
  } else {
    return Utils.parseString(bill.transactionType);
  }
}

String _getTransactionTotalAmount(Bill bill) {
  if (bill.transactionType == AppStrings.cashAdjustment) {
    if (bill.items?.first.itemId == AppStrings.cashReduced) {
      return "-${Utils.parseString(bill.grandTotal)}";
    } else {
      return Utils.parseString(bill.grandTotal);
    }
  } else if ((bill.transactionType == AppStrings.returns ||
      bill.transactionType == AppStrings.expenses)) {
    return "-${Utils.parseString(bill.grandTotal)}";
  } else {
    return Utils.parseString(bill.grandTotal);
  }
}

class SalesReport {
  final String invoiceDate;
  final String invoiceNo;
  final String returnInvoice;
  final String customerName;
  final String customerNo;
  final String transactionType;
  final String totalAmount;
  final String paymentType;
  final String receivedAmount;
  final String balanceAmount;
  SalesReport({
    required this.invoiceDate,
    required this.invoiceNo,
    required this.returnInvoice,
    required this.customerName,
    required this.customerNo,
    required this.transactionType,
    required this.totalAmount,
    required this.paymentType,
    required this.receivedAmount,
    required this.balanceAmount,
  });
}

class TransactionReport {
  final String invoiceDate;
  final String invoiceNo;
  final String returnInvoice;
  final String advanceForInvoice;
  final String customerName;
  final String customerNo;
  final String transactionType;
  final String totalAmount;
  final String paymentType;
  final String receivedAmount;
  final String balanceAmount;
  TransactionReport({
    required this.invoiceDate,
    required this.invoiceNo,
    required this.returnInvoice,
    required this.advanceForInvoice,
    required this.customerName,
    required this.customerNo,
    required this.transactionType,
    required this.totalAmount,
    required this.paymentType,
    required this.receivedAmount,
    required this.balanceAmount,
  });
}
