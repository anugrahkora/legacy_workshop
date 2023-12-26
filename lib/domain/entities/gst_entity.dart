// To parse this JSON data, do
//
//     final gstList = gstListFromJson(jsonString);

import 'dart:convert';

GstList gstListFromJson(String str) => GstList.fromJson(json.decode(str));

String gstListToJson(GstList data) => json.encode(data.toJson());

class GstList {
  List<GSTItem>? gstList;

  GstList({
    this.gstList,
  });

  GstList copyWith({
    List<GSTItem>? gstList,
  }) =>
      GstList(
        gstList: gstList ?? this.gstList,
      );

  factory GstList.fromJson(Map<String, dynamic> json) => GstList(
        gstList: json["gstList"] == null
            ? []
            : List<GSTItem>.from(
                json["gstList"]!.map((x) => GSTItem.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "gstList": gstList == null
            ? []
            : List<dynamic>.from(gstList!.map((x) => x.toJson())),
      };
}

class GSTItem {
  String? percent;
  String? netAmount;
  String? gstAmount;
  String? cgstAmount;
  String? sgstAmount;

  GSTItem({
    this.percent,
    this.netAmount,
    this.gstAmount,
    this.cgstAmount,
    this.sgstAmount,
  });

  GSTItem copyWith({
    String? percent,
    String? netAmount,
    String? gstAmount,
    String? cgstAmount,
    String? sgstAmount,
  }) =>
      GSTItem(
        percent: percent ?? this.percent,
        netAmount: netAmount ?? this.netAmount,
        gstAmount: gstAmount ?? this.gstAmount,
        cgstAmount: cgstAmount ?? this.cgstAmount,
        sgstAmount: sgstAmount ?? this.sgstAmount,
      );

  factory GSTItem.fromJson(Map<String, dynamic> json) => GSTItem(
        percent: json["percent"],
        netAmount: json["netAmount"],
        gstAmount: json["gstAmount"],
        cgstAmount: json["cgstAmount"],
        sgstAmount: json["sgstAmount"],
      );

  Map<String, dynamic> toJson() => {
        "percent": percent,
        "netAmount": netAmount,
        "gstAmount": gstAmount,
        "cgstAmount": cgstAmount,
        "sgstAmount": sgstAmount,
      };
}
