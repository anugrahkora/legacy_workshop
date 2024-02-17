// To parse this JSON data, do
//
//     final brandNamesList = brandNamesListFromJson(jsonString);

import 'dart:convert';

List<BrandNamesList> brandNamesListFromJson(String str) => List<BrandNamesList>.from(json.decode(str).map((x) => BrandNamesList.fromJson(x)));

String brandNamesListToJson(List<BrandNamesList> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class BrandNamesList {
    final String brand;

    BrandNamesList({
        required this.brand,
    });

    BrandNamesList copyWith({
        String? brand,
    }) => 
        BrandNamesList(
            brand: brand ?? this.brand,
        );

    factory BrandNamesList.fromJson(Map<String, dynamic> json) => BrandNamesList(
        brand: json["brand"],
    );

    Map<String, dynamic> toJson() => {
        "brand": brand,
    };
}
