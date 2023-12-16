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
        items: json["items"] == null
            ? []
            : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
      };
}

class Item {
  String? invoiceItemId;
  String itemId;
  String? taxable;
  String? rate;
  String itemName;
  String? description;
  int? qty;
  String? tags;
  String? discountPercentage;
  String? rating;
  int? stock;
  String? brand;
  String? category;
  String? thumbnail;
  List<String>? images;
  String? location;

  Item({
    this.invoiceItemId,
 required   this.itemId,
    this.taxable,
    this.rate,
 required   this.itemName,
    this.description,
    this.qty,
    this.tags,
    this.discountPercentage,
    this.rating,
    this.stock,
    this.brand,
    this.category,
    this.thumbnail,
    this.images,
    this.location,
  });

  Item copyWith({
    String? invoiceItemId,
    String? itemId,
    String? taxable,
    String? rate,
    String? itemName,
    String? description,
    int? qty,
    String? tags,
    String? discountPercentage,
    String? rating,
    int? stock,
    String? brand,
    String? category,
    String? thumbnail,
    List<String>? images,
    String? location,
  }) =>
      Item(
        invoiceItemId: invoiceItemId ?? this.invoiceItemId,
        itemId: itemId ?? this.itemId,
        taxable: taxable ?? this.taxable,
        rate: rate ?? this.rate,
        itemName: itemName ?? this.itemName,
        description: description ?? this.description,
        qty: qty ?? this.qty,
        tags: tags ?? this.tags,
        discountPercentage: discountPercentage ?? this.discountPercentage,
        rating: rating ?? this.rating,
        stock: stock ?? this.stock,
        brand: brand ?? this.brand,
        category: category ?? this.category,
        thumbnail: thumbnail ?? this.thumbnail,
        images: images ?? this.images,
        location:location?? this.location,
      );

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        invoiceItemId: json["invoiceItemId"],
        itemId: json["itemId"],
        taxable: json["taxable"],
        rate: json["rate"],
        itemName: json["itemName"],
        description: json["description"],
        qty: json["qty"],
        tags: json["tags"],
        discountPercentage: json["discountPercentage"],
        rating: json["rating"],
        stock: json["stock"],
        brand: json["brand"],
        category: json["category"],
        thumbnail: json["thumbnail"],
        images: json["images"] == null
            ? []
            : List<String>.from(json["images"]!.map((x) => x)),
            location: json['location'],
      );

  Map<String, dynamic> toJson() => {
        "invoiceItemId": invoiceItemId,
        "itemId": itemId,
        "taxable": taxable,
        "rate": rate,
        "itemName": itemName,
        "description": description,
        "qty": qty,
        "tags": tags,
        "discountPercentage": discountPercentage,
        "rating": rating,
        "stock": stock,
        "brand": brand,
        "category": category,
        "thumbnail": thumbnail,
        "images":
            images == null ? [] : List<dynamic>.from(images!.map((x) => x)),
            "location":location,
      };
}
