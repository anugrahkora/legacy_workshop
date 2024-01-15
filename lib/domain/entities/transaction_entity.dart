// To parse this JSON data, do
//
//     final transactions = transactionsFromJson(jsonString);

import 'dart:convert';

Transactions transactionsFromJson(String str) =>
    Transactions.fromJson(json.decode(str));

String transactionsToJson(Transactions data) => json.encode(data.toJson());

class Transactions {
  List<Transaction>? transactions;

  Transactions({
    this.transactions,
  });

  Transactions copyWith({
    List<Transaction>? transactions,
  }) =>
      Transactions(
        transactions: transactions ?? this.transactions,
      );

  factory Transactions.fromJson(Map<String, dynamic> json) => Transactions(
        transactions: json["transactions"] == null
            ? []
            : List<Transaction>.from(
                json["transactions"]!.map((x) => Transaction.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "transactions": transactions == null
            ? []
            : List<dynamic>.from(transactions!.map((x) => x.toJson())),
      };
}

class Transaction {
  String? description;
  DateTime? date;
  String? amount;
  String? invoiceId;
  String? transactionId;
  String? transactionType;
  String? paymentMode;
  bool? isPaid;

  Transaction({
    this.description,
    this.date,
    this.amount,
    this.invoiceId,
    this.transactionId,
    this.transactionType,
    this.paymentMode,
    this.isPaid,
  });

  Transaction copyWith({
    String? description,
    DateTime? date,
    String? amount,
    String? invoiceId,
    String? transactionId,
    String? transactionType,
    String? paymentMode,
    bool? isPaid,
  }) =>
      Transaction(
        description: description ?? this.description,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        invoiceId: invoiceId ?? this.invoiceId,
        transactionId: transactionId ?? this.transactionId,
        transactionType: transactionType ?? this.transactionType,
        isPaid: isPaid?? this.isPaid,
        paymentMode: paymentMode?? this.paymentMode
      );

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        description: json["description"],
        date: json["date"] == null ? null : DateTime.parse(json["date"]),
        amount: json["amount"],
        invoiceId: json["invoiceId"],
        transactionId: json["transactionId"],
        transactionType: json["transactionType"],
        isPaid: json['isPaid'],
      );

  Map<String, dynamic> toJson() => {
        "description": description,
        "date":
            "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}",
        "amount": amount,
        "invoiceId": invoiceId,
        "transactionId": transactionId,
        "transactionType": transactionType,
        "isPaid": isPaid,
      };
}
