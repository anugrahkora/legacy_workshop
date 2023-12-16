
class Transactions {
  List<Transaction>? transaction;

  Transactions({
    this.transaction,
  });

  Transactions copyWith({
    List<Transaction>? transaction,
  }) =>
      Transactions(
        transaction: transaction ?? this.transaction,
      );

  factory Transactions.fromJson(Map<String, dynamic> json) => Transactions(
        transaction: json["transaction"] == null
            ? []
            : List<Transaction>.from(
                json["transaction"]!.map((x) => Transaction.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "transaction": transaction == null
            ? []
            : List<dynamic>.from(transaction!.map((x) => x.toJson())),
      };
}

class Transaction {
  String transactionId;
  DateTime transactionDate;
  String? invoiceId;
  String? amount;
  String? transactionMode;
  String? type;

  Transaction({
 required   this.transactionId,
  required  this.transactionDate,
    this.invoiceId,
    this.amount,
    this.transactionMode,
    this.type,
  });

  Transaction copyWith({
    String? transactionId,
    DateTime? transactionDate,
    String? invoiceId,
    String? amount,
    String? transactionMode,
    String? type,
  }) =>
      Transaction(
        transactionId: transactionId ?? this.transactionId,
        transactionDate: transactionDate ?? this.transactionDate,
        invoiceId: invoiceId ?? this.invoiceId,
        amount: amount ?? this.amount,
        transactionMode: transactionMode ?? this.transactionMode,
        type: type ?? this.type,
      );

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        transactionId: json["transactionId"],
        transactionDate:  DateTime.parse(json["transactionDate"]),
        invoiceId: json["invoiceId"],
        amount: json["amount"],
        transactionMode: json["transactionMode"],
        type: json["type"],
      );

  Map<String, dynamic> toJson() => {
        "transactionId": transactionId,
        "transactionDate":
            "${transactionDate.year.toString().padLeft(4, '0')}-${transactionDate.month.toString().padLeft(2, '0')}-${transactionDate.day.toString().padLeft(2, '0')}",
        "invoiceId": invoiceId,
        "amount": amount,
        "transactionMode": transactionMode,
        "type": type,
      };
}
