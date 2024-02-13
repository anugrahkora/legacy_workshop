// To parse this JSON data, do
//
//     final dbBills = dbBillsFromJson(jsonString);

import 'dart:convert';

DbBills dbBillsFromJson(String str) => DbBills.fromJson(json.decode(str));

String dbBillsToJson(DbBills data) => json.encode(data.toJson());

class DbBills {
  List<DbBill>? bills;

  DbBills({
    this.bills,
  });

  DbBills copyWith({
    List<DbBill>? bills,
  }) =>
      DbBills(
        bills: bills ?? this.bills,
      );

  factory DbBills.fromJson(Map<String, dynamic> json) => DbBills(
        bills: json["bills"] == null
            ? []
            : List<DbBill>.from(json["bills"]!.map((x) => DbBill.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "bills": bills == null
            ? []
            : List<dynamic>.from(bills!.map((x) => x.toJson())),
      };
}

class DbBill {
  dynamic odometerReading;
  DateTime? invoiceDate;
  String? invoiceId;
  String? advanceInvoiceId;
  dynamic comment;
  String? transactionType;
  dynamic paymentMode;
  String? billGeneratedBy;
  dynamic customerName;
  dynamic advanceTotal;
  dynamic customerMobile;
  dynamic vehicleNumber;
  dynamic discountPercentage;
  dynamic subTotal;
  dynamic discount;
  dynamic roundoff;
  String? grandTotal;
  dynamic cash;
  String? tenderCash;
  String? balance;
  dynamic time;
  int? transactionCompleted;
  String? balanceDue;
  String? paidAmount;
  int? isPartiallyPaid;
  dynamic returnInvoiceId;
  int? hasAdvance;

  DbBill({
    this.odometerReading,
    this.invoiceDate,
    this.invoiceId,
    this.advanceInvoiceId,
    this.comment,
    this.transactionType,
    this.paymentMode,
    this.billGeneratedBy,
    this.customerName,
    this.advanceTotal,
    this.customerMobile,
    this.vehicleNumber,
    this.discountPercentage,
    this.subTotal,
    this.discount,
    this.roundoff,
    this.grandTotal,
    this.cash,
    this.tenderCash,
    this.balance,
    this.time,
    this.transactionCompleted,
    this.balanceDue,
    this.paidAmount,
    this.isPartiallyPaid,
    this.returnInvoiceId,
    this.hasAdvance,
  });

  DbBill copyWith({
    dynamic odometerReading,
    DateTime? invoiceDate,
    String? invoiceId,
    String? advanceInvoiceId,
    dynamic comment,
    String? transactionType,
    dynamic paymentMode,
    String? billGeneratedBy,
    dynamic customerName,
    dynamic advanceTotal,
    dynamic customerMobile,
    dynamic vehicleNumber,
    dynamic discountPercentage,
    dynamic subTotal,
    dynamic discount,
    dynamic roundoff,
    String? grandTotal,
    dynamic cash,
    String? tenderCash,
    String? balance,
    dynamic time,
    int? transactionCompleted,
    String? balanceDue,
    String? paidAmount,
    int? isPartiallyPaid,
    dynamic returnInvoiceId,
    int? hasAdvance,
  }) =>
      DbBill(
        odometerReading: odometerReading ?? this.odometerReading,
        invoiceDate: invoiceDate ?? this.invoiceDate,
        invoiceId: invoiceId ?? this.invoiceId,
        advanceInvoiceId: advanceInvoiceId ?? this.advanceInvoiceId,
        comment: comment ?? this.comment,
        transactionType: transactionType ?? this.transactionType,
        paymentMode: paymentMode ?? this.paymentMode,
        billGeneratedBy: billGeneratedBy ?? this.billGeneratedBy,
        customerName: customerName ?? this.customerName,
        advanceTotal: advanceTotal ?? this.advanceTotal,
        customerMobile: customerMobile ?? this.customerMobile,
        vehicleNumber: vehicleNumber ?? this.vehicleNumber,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        subTotal: subTotal ?? this.subTotal,
        discount: discount ?? this.discount,
        roundoff: roundoff ?? this.roundoff,
        grandTotal: grandTotal ?? this.grandTotal,
        cash: cash ?? this.cash,
        tenderCash: tenderCash ?? this.tenderCash,
        balance: balance ?? this.balance,
        time: time ?? this.time,
        transactionCompleted: transactionCompleted ?? this.transactionCompleted,
        balanceDue: balanceDue ?? this.balanceDue,
        paidAmount: paidAmount ?? this.paidAmount,
        isPartiallyPaid: isPartiallyPaid ?? this.isPartiallyPaid,
        returnInvoiceId: returnInvoiceId ?? this.returnInvoiceId,
        hasAdvance: hasAdvance ?? this.hasAdvance,
      );

  factory DbBill.fromJson(Map<String, dynamic> json) => DbBill(
      odometerReading: json["odometerReading"],
      invoiceDate: json["invoiceDate"] == null
          ? null
          : DateTime.parse(json["invoiceDate"]),
      invoiceId: json["invoiceId"],
      advanceInvoiceId: json["advanceInvoiceId"],
      comment: json["comment"],
      transactionType: json["transactionType"],
      paymentMode: json["paymentMode"],
      billGeneratedBy: json["billGeneratedBy"],
      customerName: json["customerName"],
      advanceTotal: json["advanceTotal"],
      customerMobile: json["customerMobile"],
      vehicleNumber: json["vehicleNumber"],
      discountPercentage: json["discountPercentage"],
      subTotal: json["subTotal"],
      discount: json["discount"],
      roundoff: json["roundoff"],
      grandTotal: json["grandTotal"],
      cash: json["cash"],
      tenderCash: json["tenderCash"],
      balance: json["balance"],
      time: json["time"],
      transactionCompleted: json["transactionCompleted"],
      balanceDue: json["balanceDue"],
      paidAmount: json["paidAmount"],
      isPartiallyPaid: json["isPartiallyPaid"],
      returnInvoiceId: json["returnInvoiceId"],
      hasAdvance: json["hasAdvance"]);


      
  factory DbBill.fromJsonToDbModel(Map<String, dynamic> json) => DbBill(
        odometerReading: json["odometerReading"],
        invoiceDate: json["invoiceDate"] == null
            ? null
            : DateTime.parse(json["invoiceDate"]),
        invoiceId: json["invoiceId"],
        advanceInvoiceId: json["advanceInvoiceId"],
        comment: json["comment"],
        transactionType: json["transactionType"],
        paymentMode: json["paymentMode"],
        billGeneratedBy: json["billGeneratedBy"],
        customerName: json["customerName"],
        advanceTotal: json["advanceTotal"],
        customerMobile: json["customerMobile"],
        vehicleNumber: json["vehicleNumber"],
        discountPercentage: json["discountPercentage"],
        subTotal: json["subTotal"],
        discount: json["discount"],
        roundoff: json["roundoff"],
        grandTotal: json["grandTotal"],
        cash: json["cash"],
        tenderCash: json["tenderCash"],
        balance: json["balance"],
        time: json["time"],
        transactionCompleted: json["transactionCompleted"] != null
            ? json["transactionCompleted"]
                ? 1
                : 0
            : 0,
        balanceDue: json["balanceDue"],
        paidAmount: json["paidAmount"],
        isPartiallyPaid: json["isPartiallyPaid"] != null
            ? json["isPartiallyPaid"]
                ? 1
                : 0
            : 0,
        returnInvoiceId: json["returnInvoiceId"],
        hasAdvance: json["hasAdvance"] != null
            ? json["hasAdvance"]
                ? 1
                : 0
            : 0,
      );

  Map<String, dynamic> toJson() => {
        "odometerReading": odometerReading,
        "invoiceDate": invoiceDate?.toIso8601String(),
        "invoiceId": invoiceId,
        "advanceInvoiceId": advanceInvoiceId,
        "comment": comment,
        "transactionType": transactionType,
        "paymentMode": paymentMode,
        "billGeneratedBy": billGeneratedBy,
        "customerName": customerName,
        "advanceTotal": advanceTotal,
        "customerMobile": customerMobile,
        "vehicleNumber": vehicleNumber,
        "discountPercentage": discountPercentage,
        "subTotal": subTotal,
        "discount": discount,
        "roundoff": roundoff,
        "grandTotal": grandTotal,
        "cash": cash,
        "tenderCash": tenderCash,
        "balance": balance,
        "time": time,
        "transactionCompleted": transactionCompleted,
        "balanceDue": balanceDue,
        "paidAmount": paidAmount,
        "isPartiallyPaid": isPartiallyPaid,
        "returnInvoiceId": returnInvoiceId,
        "hasAdvance": hasAdvance,
      };
  Map<String, dynamic> toBillJson() => {
        "odometerReading": odometerReading,
        "invoiceDate": invoiceDate?.toIso8601String(),
        "invoiceId": invoiceId,
        "advanceInvoiceId": advanceInvoiceId,
        "comment": comment,
        "transactionType": transactionType,
        "paymentMode": paymentMode,
        "billGeneratedBy": billGeneratedBy,
        "customerName": customerName,
        "advanceTotal": advanceTotal,
        "customerMobile": customerMobile,
        "vehicleNumber": vehicleNumber,
        "discountPercentage": discountPercentage,
        "subTotal": subTotal,
        "discount": discount,
        "roundoff": roundoff,
        "grandTotal": grandTotal,
        "cash": cash,
        "tenderCash": tenderCash,
        "balance": balance,
        "time": time,
        "transactionCompleted": transactionCompleted != null
            ? transactionCompleted! == 1
                ? true
                : false
            : null,
        "balanceDue": balanceDue,
        "paidAmount": paidAmount,
        "isPartiallyPaid": isPartiallyPaid != null
            ? isPartiallyPaid! == 1
                ? true
                : false
            : null,
        "returnInvoiceId": returnInvoiceId,
        "hasAdvance": hasAdvance != null
            ? hasAdvance! == 1
                ? true
                : false
            : null,
      };
}
