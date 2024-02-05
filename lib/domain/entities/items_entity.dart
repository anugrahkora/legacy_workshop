// To parse this JSON data, do
//
//     final items = itemsFromJson(jsonString);

import 'dart:convert';

Items itemsFromJson(String str) => Items.fromJson(json.decode(str));

String itemsToJson(Items data) => json.encode(data.toJson());

class Items {
    List<Item>? items;

    Items({
        this.items,
    });

    Items copyWith({
        List<Item>? items,
    }) => 
        Items(
            items: items ?? this.items,
        );

    factory Items.fromJson(Map<String, dynamic> json) => Items(
        items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
    };
}

class Item {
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

    Item({
      required  this.itemId,
        this.gst,
        this.mrp,
        this.mop,
        this.margin,
      required  this.itemName,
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

    Item copyWith({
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
        Item(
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
            minStock: minStock?? this.minStock,
            brand: brand ?? this.brand,
            category: category ?? this.category,
            location: location ?? this.location,
            hsnCode: hsnCode?? this.hsnCode,
        );

    factory Item.fromJson(Map<String, dynamic> json) => Item(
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
        "minStock":minStock,
        "brand": brand,
        "category": category,
        "location": location,
        "hsnCode": hsnCode,
    };
}
