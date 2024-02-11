import 'dart:convert';

import 'package:legacy_workshop/domain/entities/gst_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';

Bills billsFromJson(String str) => Bills.fromJson(json.decode(str));

String billsToJson(Bills data) => json.encode(data.toJson());

class Bills {
  List<Bill>? bills;

  Bills({
    this.bills,
  });

  Bills copyWith({
    List<Bill>? bills,
  }) =>
      Bills(
        bills: bills ?? this.bills,
      );

  factory Bills.fromJson(Map<String, dynamic> json) => Bills(
        bills: json["bills"] == null
            ? []
            : List<Bill>.from(json["bills"]!.map((x) => Bill.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "bills": bills == null
            ? []
            : List<dynamic>.from(bills!.map((x) => x.toJson())),
      };
}

class Bill {
  String? userId;
  String? clientId;
  String? odometerReading;
  String? customerName;
  String? customerMobile;
  String? vehicleNumber;
  String? discountPercentage;
  String? subTotal;
  String? discount;
  DateTime invoiceDate;
  String invoiceId;
  String? advanceInvoiceId;
  String? returnInvoiceId;
  String? vat;
  String? paid;
  String? comment;
  String? transactionType;
  String? paymentMode;
  String billGeneratedBy;
  List<Item>? items;
  String? tenderCash;
  List<GSTItem>? gstList;
  String? roundoff;
  String? grandTotal;
  String? advanceTotal;
  String? time;
  String? cash;
  String? balance;
  bool transactionCompleted;
  List<PartialPayment>? partialPayments;
  String? balanceDue;
  String? paidAmount;
  bool? isPartiallyPaid;
  bool? hasAdvance;

  Bill({
    this.userId,
    this.clientId,
    required this.invoiceDate,
    required this.invoiceId,
    this.vat,
    this.advanceInvoiceId,
    this.paid,
    this.comment,
    this.odometerReading,
    this.transactionType,
    this.paymentMode,
    required this.billGeneratedBy,
    this.items,
    this.customerName,
    this.customerMobile,
    this.vehicleNumber,
    this.discountPercentage,
    this.subTotal,
    this.discount,
    this.tenderCash,
    this.gstList,
    this.roundoff,
    this.grandTotal,
    this.advanceTotal,
    this.time,
    this.cash,
    this.balance,
    required this.transactionCompleted,
    this.partialPayments,
    this.balanceDue,
    this.paidAmount,
    this.isPartiallyPaid,
    this.returnInvoiceId,
    this.hasAdvance,
  });

  Bill copyWith({
    String? userId,
    String? clientId,
    String? odometerReading,
    String? customerName,
    String? customerMobile,
    String? vehicleNumber,
    String? discountPercentage,
    String? subTotal,
    String? discount,
    DateTime? invoiceDate,
    String? invoiceId,
      String? advanceInvoiceId,
    String? returnInvoiceId,
    String? vat,
    String? paid,
    String? comment,
    String? transactionType,
    String? paymentMode,
    String? billGeneratedBy,
    List<Item>? items,
    String? tenderCash,
    List<GSTItem>? gstList,
    String? roundoff,
    String? grandTotal,
      String? advanceTotal,
    String? time,
    String? cash,
    String? balance,
    bool? transactionCompleted,
    List<PartialPayment>? partialPayments,
    String? balanceDue,
    String? paidAmount,
    bool? isPartiallyPaid,
    bool? hasAdvance,
  }) =>
      Bill(
        userId: userId ?? this.userId,
        clientId: clientId ?? this.clientId,
        odometerReading: odometerReading ?? this.odometerReading,
        invoiceDate: invoiceDate ?? this.invoiceDate,
        invoiceId: invoiceId ?? this.invoiceId,
        advanceInvoiceId: advanceInvoiceId?? this.advanceInvoiceId,
        vat: vat ?? this.vat,
        paid: paid ?? this.paid,
        comment: comment ?? this.comment,
        transactionType: transactionType ?? this.transactionType,
        paymentMode: paymentMode ?? this.paymentMode,
        billGeneratedBy: billGeneratedBy ?? this.billGeneratedBy,
        items: items ?? this.items,
        customerName: customerName ?? this.customerName,
        customerMobile: customerMobile ?? this.customerMobile,
        vehicleNumber: vehicleNumber ?? this.vehicleNumber,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        subTotal: subTotal ?? this.subTotal,
        discount: discount ?? this.discount,
        tenderCash: tenderCash ?? this.tenderCash,
        gstList: gstList ?? this.gstList,
        roundoff: roundoff ?? this.roundoff,
        grandTotal: grandTotal ?? this.grandTotal,
        advanceTotal: advanceTotal?? this.advanceTotal,
        time: time ?? this.time,
        cash: cash ?? this.cash,
        balance: balance ?? this.balance,
        transactionCompleted: transactionCompleted ?? this.transactionCompleted,
        partialPayments: partialPayments ?? this.partialPayments,
        balanceDue: balanceDue ?? this.balanceDue,
        paidAmount: paidAmount ?? this.paidAmount,
        isPartiallyPaid: isPartiallyPaid ?? this.isPartiallyPaid,
        returnInvoiceId: returnInvoiceId?? this.returnInvoiceId,
        hasAdvance: hasAdvance?? this.hasAdvance,
      );

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
        userId: json["userId"],
        clientId: json["clientId"],
        invoiceDate: DateTime.parse(json["invoiceDate"]),
        odometerReading: json['odometerReading'],
        invoiceId: json["invoiceId"],
        advanceInvoiceId: json["advanceInvoiceId"],
        vat: json["vat"],
        paid: json["paid"],
        comment: json["comment"],
        transactionType: json["transactionType"],
        paymentMode: json["paymentMode"],
        billGeneratedBy: json["billGeneratedBy"],
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
        customerName: json["customerName"],
        customerMobile: json["customerMobile"],
        vehicleNumber: json["vehicleNumber"],
        discountPercentage: json["discountPercentage"],
        subTotal: json["subTotal"],
        discount: json["discount"],
        advanceTotal: json['advanceTotal'],
        gstList: json["gstList"] == null
            ? []
            : List<GSTItem>.from(
                json["gstList"]!.map((x) => GSTItem.fromJson(x))),
        roundoff: json["roundoff"],
        grandTotal: json["grandTotal"],
        cash: json["cash"],
        tenderCash: json["tenderCash"],
        balance: json["balance"],
        time: json["time"],
        transactionCompleted: json['transactionCompleted'],
        partialPayments: json["partialPayments"] == null
            ? []
            : List<PartialPayment>.from(json["partialPayments"]!
                .map((x) => PartialPayment.fromJson(x))),
        balanceDue: json["balanceDue"],
        paidAmount: json["paidAmount"],
        isPartiallyPaid: json["isPartiallyPaid"],
        returnInvoiceId: json["returnInvoiceId"],
        hasAdvance: json["hasAdvance"],
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "clientId": clientId,
        "odometerReading": odometerReading,
        "invoiceDate": invoiceDate.toIso8601String(),
        // "invoiceDate":
        //     "${invoiceDate.year.toString().padLeft(4, '0')}-${invoiceDate.month.toString().padLeft(2, '0')}-${invoiceDate.day.toString().padLeft(2, '0')}",
        "invoiceId": invoiceId,
        "advanceInvoiceId":advanceInvoiceId,
        "vat": vat,
        "paid": paid,
        "comment": comment,
        "transactionType": transactionType,
        "paymentMode": paymentMode,
        "billGeneratedBy": billGeneratedBy,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "customerName": customerName,
        "advanceTotal":advanceTotal,
        "customerMobile": customerMobile,
        "vehicleNumber": vehicleNumber,
        "discountPercentage": discountPercentage,
        "subTotal": subTotal,
        "discount": discount,
        "gstList": gstList == null
            ? []
            : List<dynamic>.from(gstList!.map((x) => x.toJson())),
        "roundoff": roundoff,
        "grandTotal": grandTotal,
        "cash": cash,
        "tenderCash": tenderCash,
        "balance": balance,
        "time": time,
        "transactionCompleted": transactionCompleted,
        "partialPayments": partialPayments == null
            ? []
            : List<dynamic>.from(partialPayments!.map((x) => x.toJson())),
        "balanceDue": balanceDue,
        "paidAmount": paidAmount,
        "isPartiallyPaid": isPartiallyPaid,
        "returnInvoiceId": returnInvoiceId,
        "hasAdvance": hasAdvance,
      };
}

class PartialPayment {
  String? amount;
  String? paymentMode;
  bool? transactionCompleted;
  String? balanceDue;

  PartialPayment({
    this.amount,
    this.paymentMode,
    this.transactionCompleted,
    this.balanceDue,
  });

  PartialPayment copyWith({
    String? amount,
    String? paymentMode,
    bool? transactionCompleted,
    String? balanceDue,
  }) =>
      PartialPayment(
        amount: amount ?? this.amount,
        paymentMode: paymentMode ?? this.paymentMode,
        transactionCompleted: transactionCompleted ?? this.transactionCompleted,
        balanceDue: balanceDue ?? this.balanceDue,
      );

  factory PartialPayment.fromJson(Map<String, dynamic> json) => PartialPayment(
        amount: json["amount"],
        paymentMode: json["paymentMode"],
        transactionCompleted: json["transactionCompleted"],
        balanceDue: json["balanceDue"],
      );

  Map<String, dynamic> toJson() => {
        "amount": amount,
        "paymentMode": paymentMode,
        "transactionCompleted": transactionCompleted,
        "balanceDue": balanceDue,
      };
}
