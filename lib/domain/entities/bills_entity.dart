import 'dart:convert';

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
  String? vat;
  String? paid;
  String? comment;
  String? transactionType;
  String billGeneratedBy;
  List<Item>? items;

  Bill({
    this.userId,
    this.clientId,
    required this.invoiceDate,
    required this.invoiceId,
    this.vat,
    this.paid,
    this.comment,
    this.odometerReading,
    this.transactionType,
    required this.billGeneratedBy,
    this.items,
    this.customerName,
    this.customerMobile,
    this.vehicleNumber,
    this.discountPercentage,
    this.subTotal,
    this.discount,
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
    String? vat,
    String? paid,
    String? comment,
    String? transactionType,
    String? billGeneratedBy,
    List<Item>? items,
  }) =>
      Bill(
        userId: userId ?? this.userId,
        clientId: clientId ?? this.clientId,
        odometerReading: odometerReading ?? this.odometerReading,
        invoiceDate: invoiceDate ?? this.invoiceDate,
        invoiceId: invoiceId ?? this.invoiceId,
        vat: vat ?? this.vat,
        paid: paid ?? this.paid,
        comment: comment ?? this.comment,
        transactionType: transactionType ?? this.transactionType,
        billGeneratedBy: billGeneratedBy ?? this.billGeneratedBy,
        items: items ?? this.items,
        customerName: customerName ?? this.customerName,
        customerMobile: customerMobile ?? this.customerMobile,
        vehicleNumber: vehicleNumber ?? this.vehicleNumber,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        subTotal: subTotal ?? this.subTotal,
        discount: discount ?? this.discount,
      );

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
        userId: json["userId"],
        clientId: json["clientId"],
        invoiceDate: DateTime.parse(json["invoiceDate"]),
        odometerReading: json['odometerReading'],
        invoiceId: json["invoiceId"],
        vat: json["vat"],
        paid: json["paid"],
        comment: json["comment"],
        transactionType: json["transactionType"],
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
      );

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "clientId": clientId,
        "odometerReading": odometerReading,
        "invoiceDate":
            "${invoiceDate.year.toString().padLeft(4, '0')}-${invoiceDate.month.toString().padLeft(2, '0')}-${invoiceDate.day.toString().padLeft(2, '0')}",
        "invoiceId": invoiceId,
        "vat": vat,
        "paid": paid,
        "comment": comment,
        "transactionType": transactionType,
        "billGeneratedBy": billGeneratedBy,
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "customerName": customerName,
        "customerMobile": customerMobile,
        "vehicleNumber": vehicleNumber,
        "discountPercentage": discountPercentage,
        "subTotal": subTotal,
        "discount": discount,
      };
}
