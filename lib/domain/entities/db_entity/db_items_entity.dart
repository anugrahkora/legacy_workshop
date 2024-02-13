// To parse this JSON data, do
//
//     final items = itemsFromJson(jsonString);

import 'dart:convert';

DbItems itemsFromJson(String str) => DbItems.fromJson(json.decode(str));

String itemsToJson(DbItems data) => json.encode(data.toJson());

class DbItems {
  List<DbItem>? items;

  DbItems({
    this.items,
  });

  DbItems copyWith({
    List<DbItem>? items,
  }) =>
      DbItems(
        items: items ?? this.items,
      );

  factory DbItems.fromJson(Map<String, dynamic> json) => DbItems(
        items: json["items"] == null
            ? []
            : List<DbItem>.from(json["items"]!.map((x) => DbItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
      };
}

class DbItem {
  String itemId;
  String? gst;
  String? mrp;
  String? mop;
  String? margin;
  String itemName;
  String? description;
  int? qty;
  String? hsnCode;
  String? discountPercentage;
  int? stock;
  int? minStock;
  String? brand;
  String? category;
  String? location;

  DbItem({
    required this.itemId,
    this.gst,
    this.mrp,
    this.mop,
    this.margin,
    required this.itemName,
    this.description,
    this.qty,
    this.discountPercentage,
    this.stock,
    this.minStock,
    this.hsnCode,
    this.brand,
    this.category,
    this.location,
  });

  DbItem copyWith({
    String? itemId,
    String? gst,
    String? mrp,
    String? mop,
    String? margin,
    String? itemName,
    String? description,
    String? hsnCode,
    int? qty,
    String? discountPercentage,
    int? stock,
    int? minStock,
    String? brand,
    String? category,
    String? location,
  }) =>
      DbItem(
        itemId: itemId ?? this.itemId,
        gst: gst ?? this.gst,
        mrp: mrp ?? this.mrp,
        mop: mop ?? this.mop,
        margin: margin ?? this.margin,
        itemName: itemName ?? this.itemName,
        description: description ?? this.description,
        qty: qty ?? this.qty,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        stock: stock ?? this.stock,
        minStock: minStock ?? this.minStock,
        brand: brand ?? this.brand,
        category: category ?? this.category,
        location: location ?? this.location,
        hsnCode: hsnCode ?? this.hsnCode,
      );

  factory DbItem.fromJson(Map<String, dynamic> json) => DbItem(
        itemId: json["itemId"],
        gst: json["gst"],
        mrp: json["mrp"],
        mop: json["mop"],
        margin: json["margin"],
        itemName: json["itemName"],
        description: json["description"],
        qty: json["qty"],
        discountPercentage: json["discountPercentage"],
        stock: json["stock"],
        minStock: json["minStock"],
        brand: json["brand"],
        category: json["category"],
        location: json["location"],
        hsnCode: json["hsnCode"],
      );

  Map<String, dynamic> toJson() => {
        "itemId": itemId,
        "gst": gst,
        "mrp": mrp,
        "mop": mop,
        "margin": margin,
        "itemName": itemName,
        "description": description,
        "qty": qty,
        "discountPercentage": discountPercentage,
        "stock": stock,
        "minStock": minStock,
        "brand": brand,
        "category": category,
        "location": location,
        "hsnCode": hsnCode,
      };
}
