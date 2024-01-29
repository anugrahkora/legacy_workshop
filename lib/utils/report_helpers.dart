import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart';

List<int> generateSalesReport(List<Bill> bills, DateTime date) {
  final Workbook workbook = Workbook();
  final Worksheet saleReportSheet = workbook.worksheets[0];
  saleReportSheet
      .getRangeByName('A1')
      .setText('Generated on ${DateHelper.convertDateToString(date)}');
  final List<ExcelDataRow> dataRows = _buildReportDataRows();
  saleReportSheet.importData(dataRows, 3, 1);
  // saleReportSheet.getRangeByName('A3').setText('Date');
  // saleReportSheet.getRangeByName('B3').setText('Invoice No');
  // saleReportSheet.getRangeByName('C3').setText('Customer Name');
  // saleReportSheet.getRangeByName('D3').setText('Phone No');
  // saleReportSheet.getRangeByName('E3').setText('Total Amount');
  // saleReportSheet.getRangeByName('F3').setText('Payment Type');
  // saleReportSheet.getRangeByName('G3').setText('Received Amount');
  // saleReportSheet.getRangeByName('H3').setText('Balance Amount');
  // final ExcelTable table1 = saleReportSheet.tableCollection
  //     .create('Table1', saleReportSheet.getRangeByName('A3:H3'));
  final List<int> bytes = workbook.saveAsStream();

  workbook.dispose();

  return bytes;
}

List<ExcelDataRow> _buildReportDataRows() {
  List<ExcelDataRow> excelDataRows = <ExcelDataRow>[];
  final List<_Report> reports = _getSalesReports();

  excelDataRows = reports.map<ExcelDataRow>((_Report dataRow) {
    return ExcelDataRow(cells: <ExcelDataCell>[
      ExcelDataCell(columnHeader: 'Sales Person', value: dataRow.salesPerson),
      ExcelDataCell(
          columnHeader: 'Sales Jan to June', value: dataRow.salesJanJune),
      ExcelDataCell(
          columnHeader: 'Sales July to Dec', value: dataRow.salesJulyDec),
    ]);
  }).toList();

  return excelDataRows;
}

List<_Report> _getSalesReports() {
  final List<_Report> reports = <_Report>[];
  reports.add(_Report('Andy Bernard', 45000, 58000));
  reports.add(_Report('Jim Halpert', 34000, 65000));
  reports.add(_Report('Karen Fillippelli', 75000, 64000));
  reports.add(_Report('Phyllis Lapin', 56500, 33600));
  reports.add(_Report('Stanley Hudson', 46500, 52000));
  return reports;
}

class _Report {
  _Report(this.salesPerson, this.salesJanJune, this.salesJulyDec);
  late String salesPerson;
  late int salesJanJune;
  late int salesJulyDec;
}
