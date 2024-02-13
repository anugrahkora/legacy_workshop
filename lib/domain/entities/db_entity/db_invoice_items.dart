// To parse this JSON data, do
//
//     final dbInvoiceItems = dbInvoiceItemsFromJson(jsonString);

import 'dart:convert';

DbInvoiceItems dbInvoiceItemsFromJson(String str) =>
    DbInvoiceItems.fromJson(json.decode(str));

String dbInvoiceItemsToJson(DbInvoiceItems data) => json.encode(data.toJson());

class DbInvoiceItems {
  List<DbInvoiceItem>? items;

  DbInvoiceItems({
    this.items,
  });

  DbInvoiceItems copyWith({
    List<DbInvoiceItem>? items,
  }) =>
      DbInvoiceItems(
        items: items ?? this.items,
      );

  factory DbInvoiceItems.fromJson(Map<String, dynamic> json) => DbInvoiceItems(
        items: json["items"] == null
            ? []
            : List<DbInvoiceItem>.from(
                json["items"]!.map((x) => DbInvoiceItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
      };
}

class DbInvoiceItem {
  String id;
  String invoiceId;
  String itemId;
  String? itemName;
  String? mrp;
  int? qty;
  String? mop;
  String? discountPercentage;
  String? gst;

  DbInvoiceItem({
    required this.id,
  required  this.invoiceId,
  required  this.itemId,
    this.itemName,
    this.mrp,
    this.qty,
    this.mop,
    this.discountPercentage,
    this.gst,
  });

  DbInvoiceItem copyWith({
    String? id,
    String? invoiceId,
    String? itemId,
    String? itemName,
    String? mrp,
    int? qty,
    String? mop,
    String? discountPercentage,
    String? gst,
  }) =>
      DbInvoiceItem(
        id: id ?? this.id,
        invoiceId: invoiceId ?? this.invoiceId,
        itemId: itemId ?? this.itemId,
        itemName: itemName ?? this.itemName,
        mrp: mrp ?? this.mrp,
        qty: qty ?? this.qty,
        mop: mop ?? this.mop,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        gst: gst ?? this.gst,
      );

  factory DbInvoiceItem.fromJson(Map<String, dynamic> json) => DbInvoiceItem(
        id: json['id'],
        invoiceId: json["invoiceId"],
        itemId: json["itemId"],
        itemName: json["itemName"],
        mrp: json["mrp"],
        qty: json["qty"],
        mop: json["mop"],
        discountPercentage: json["discountPercentage"],
        gst: json["gst"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "invoiceId": invoiceId,
        "itemId": itemId,
        "itemName": itemName,
        "mrp": mrp,
        "qty": qty,
        "mop": mop,
        "discountPercentage": discountPercentage,
        "gst": gst,
      };
}
