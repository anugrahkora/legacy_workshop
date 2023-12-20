import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:legacy_workshop/constants.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:collection/collection.dart';

class PrintingPage extends StatefulWidget {
  const PrintingPage({super.key});

  @override
  State<PrintingPage> createState() => _PrintingPageState();
}

class _PrintingPageState extends State<PrintingPage> {
  final title = 'Flutter Demo';
  Future<Uint8List> _generatePdf(PdfPageFormat format, String title) async {
    final pdf = pw.Document(
      title: title,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        build: (context) => pw.Placeholder(),
      ),
    );

    return pdf.save();
  }

  Future<List<Printer>> findPrinters() async {
    return await Printing.listPrinters();
  }

  final doc = pw.Document();

  Future<void> print(Printer? printer) async {
    if (printer == null) return;

    final doc = pw.Document();
    const width = 31.4 * PdfPageFormat.inch;
    const height = 300.0 * PdfPageFormat.mm;
    const pageFormat = PdfPageFormat(width, height, marginLeft: 20);

    final textStyleBold = pw.TextStyle(
      fontSize: 24.0,
      color: PdfColor.fromHex("#000000"),
    );
    final textStyleMedium = pw.TextStyle(
      fontSize: 17.0,
      color: PdfColor.fromHex("#000000"),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        build: (pw.Context context) {
          return [
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Test',
                    style: textStyleBold,
                  ),
                ),
              ],
            ),
            pw.Row(
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'Print',
                    style: textStyleMedium,
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    final res = await Printing.directPrintPdf(
      printer: printer,
      // don't use doc.document.save() - it's not working, even with MS pdf printers
      onLayout: (_) => doc.save(),
      format: pageFormat,
      usePrinterSettings: true,
    );

    if (res) {
      log("Printed!");
    } else {
      log("Error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: true),
      body: SafeArea(
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                  onPressed: () async {
                    Printer? selectedPrinter;
                    final printers = await findPrinters();
                    selectedPrinter = printers.firstWhereOrNull(
                        (element) => element.name == printerName);
                    if (selectedPrinter != null) {
                      await print(selectedPrinter);
                    }
                  },
                  child: const Text('Print'))
            ]),
      ),
    );
  }
}
