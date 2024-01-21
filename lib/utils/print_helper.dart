import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/utils/date_helper.dart';
import 'package:legacy_workshop/utils/utils.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';



Future<pw.Page> generatePage( Bill bill)async{
  final font = await PdfGoogleFonts.robotoRegular();
      final boldFont = await PdfGoogleFonts.robotoBlack();
  const width = 31.4 * PdfPageFormat.inch;
  const height = 300.0 * PdfPageFormat.mm;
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
            bill.roundoff ?? '0.00',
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
            bill.grandTotal ?? '0.00',
            style: textStyleHeadingMediumBold,
          ),
        ]);
  }

  buildCashSplit() {
    return pw.Column(children: [
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text(
          'Cash',
          style: textStyleHeadingSmall,
        ),
        pw.Text(
          ':',
          style: textStyleHeadingSmall,
        ),
        pw.Text(
          bill.cash ?? '0.00',
          style: textStyleHeadingSmall,
        ),
      ]),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text(
          'Tender Cash',
          style: textStyleHeadingSmall,
        ),
        pw.Text(
          ':',
          style: textStyleHeadingSmall,
        ),
        pw.Text(
          bill.tenderCash ?? '0.00',
          style: textStyleHeadingSmall,
        ),
      ]),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text(
          'Balance',
          style: textStyleHeadingSmall,
        ),
        pw.Text(
          ':',
          style: textStyleHeadingSmall,
        ),
        pw.Text(
          bill.balance ?? '0.00',
          style: textStyleHeadingSmall,
        ),
      ]),
    ]);
  }

  buidNumberOfItems() {
    return pw.Align(
      alignment: pw.Alignment.centerLeft,
      child: pw.Text(
          'No of Items : ${bill.items!.length}',
          style: textStyleHeadingMedium,
          textAlign: pw.TextAlign.start),
    );
  }

  buidFooterText() {
    return pw.Text(BillConstants.footerText,
        style: textStyleHeadingMedium, textAlign: pw.TextAlign.center);
  }

  buildThankyouNote() {
    return pw.Text(BillConstants.thankyouNote,
        style: textStyleHeadingMediumBold, textAlign: pw.TextAlign.center);
  }
  return pw.Page(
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
                                "Bill :${bill.invoiceId}",
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                "Date :${DateHelper.convertDateToString(bill.invoiceDate)}",
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                          ]),
                      pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Text(
                            "To :${bill.customerName}",
                            style: textStyleHeadingSmall,
                            textAlign: pw.TextAlign.start),
                      ),
                      pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Text(
                            "To :${bill.customerMobile}",
                            style: textStyleHeadingSmall,
                            textAlign: pw.TextAlign.start),
                      ),
                      pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: pw.Text(
                            "Reg Number :${bill.vehicleNumber}",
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
                            i < bill.items!.length;
                            i++)
                          pw.TableRow(children: [
                            pw.Expanded(
                              flex: 2,
                              child: pw.Text(
                                  bill
                                      .items![i]
                                      .itemName
                                      .toUpperCase(),
                                  style: textStyleHeadingSmall,
                                  maxLines: 10,
                                  textAlign: pw.TextAlign.start),
                            ),
                            pw.Text(
                                bill.items![i].mrp ?? '0',
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                "${bill.items![i].discountPercentage ?? '0'}%",
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                Utils.getItemDiscountedPrice(
                                    bill.items![i].mrp,
                                    bill
                                        .items![i]
                                        .discountPercentage),
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                bill
                                    .items![i]
                                    .qty
                                    .toString(),
                                style: textStyleHeadingSmall,
                                textAlign: pw.TextAlign.center),
                            pw.Text(
                                Utils.getItemTotalWithDiscountPercentage(
                                    Utils.parseStringFromInt(
                                        bill
                                            .items![i]
                                            .qty),
                                    bill.items![i].mrp,
                                    bill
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
            );
}