// To parse this JSON data, do
//
//     final dbPartialPayments = dbPartialPaymentsFromJson(jsonString);

import 'dart:convert';

DbPartialPayments dbPartialPaymentsFromJson(String str) =>
    DbPartialPayments.fromJson(json.decode(str));

String dbPartialPaymentsToJson(DbPartialPayments data) =>
    json.encode(data.toJson());

class DbPartialPayments {
  List<DbPartialPayment>? partialPayments;

  DbPartialPayments({
    this.partialPayments,
  });

  DbPartialPayments copyWith({
    List<DbPartialPayment>? partialPayments,
  }) =>
      DbPartialPayments(
        partialPayments: partialPayments ?? this.partialPayments,
      );

  factory DbPartialPayments.fromJson(Map<String, dynamic> json) =>
      DbPartialPayments(
        partialPayments: json["partialPayments"] == null
            ? []
            : List<DbPartialPayment>.from(json["partialPayments"]!
                .map((x) => DbPartialPayment.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "partialPayments": partialPayments == null
            ? []
            : List<dynamic>.from(partialPayments!.map((x) => x.toJson())),
      };
}

class DbPartialPayment {
  String? invoiceId;
  String? amount;
  String? paymentMode;

  DbPartialPayment({
    this.invoiceId,
    this.amount,
    this.paymentMode,
  });

  DbPartialPayment copyWith({
    String? invoiceId,
    String? amount,
    String? paymentMode,
  }) =>
      DbPartialPayment(
        invoiceId: invoiceId ?? this.invoiceId,
        amount: amount ?? this.amount,
        paymentMode: paymentMode ?? this.paymentMode,
      );

  factory DbPartialPayment.fromJson(Map<String, dynamic> json) => DbPartialPayment(
        invoiceId: json["invoiceId"],
        amount: json["amount"],
        paymentMode: json["paymentMode"],
      );

  Map<String, dynamic> toJson() => {
        "invoiceId": invoiceId,
        "amount": amount,
        "paymentMode": paymentMode,
      };
}
