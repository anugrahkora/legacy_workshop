import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:uuid/uuid.dart';

class Utils {
  static String generateBillNumber() {
    var uuid = const Uuid();
    return uuid.v1().substring(0, 12).replaceAll('-', '').toUpperCase();
  }

  static String generateProductId() {
    var uuid = const Uuid();
    return uuid.v1().substring(0, 13).toUpperCase();
  }

  static String getItemTotal(int? quantity, String? itemPrice) {
    final qty = quantity ?? 0;
    final price = double.tryParse(itemPrice ?? '0') ?? 0.0;

    return (price * qty).toStringAsFixed(2);
  }

  static String getItemTotalWithDiscountPercentage(
      String? quantity, String? itemPrice, String? discount) {
    final qty = double.tryParse(quantity ?? '0') ?? 0.0;
    final salePrice = double.tryParse(itemPrice ?? '0') ?? 0.0;
    final disc = double.tryParse(discount ?? '0') ?? 0.0;
    final discountedPrice = salePrice - (salePrice * (disc / 100));
    return (discountedPrice * qty).toStringAsFixed(2);
  }
  static String getItemDiscountedPrice(
       String? itemPrice, String? discount) {
   
    final salePrice = double.tryParse(itemPrice ?? '0') ?? 0.0;
    final disc = double.tryParse(discount ?? '0') ?? 0.0;
    final discountedPrice = salePrice - (salePrice * (disc / 100));
    return (discountedPrice).toStringAsFixed(2);
  }
  static double getItemTotalWithDiscountPercentageDouble(
      String? quantity, String? itemPrice, String? discount) {
    final qty = double.tryParse(quantity ?? '0') ?? 0.0;
    final salePrice = double.tryParse(itemPrice ?? '0') ?? 0.0;
    final disc = double.tryParse(discount ?? '0') ?? 0.0;
    final discountedPrice = salePrice - (salePrice * (disc / 100));
    return (discountedPrice * qty);
  }

  static String getSubTotal(List<double> items) {
    double total = 0;
    for (var item in items) {
      total += item;
    }
    return total.toStringAsFixed(2);
  }

  static String parseString(String? val) {
    return val ?? '';
  }
  static String parseCash(String? val) {
    return val!=null? '$currency$val':'';
  }

  static int parseIntFromString(String? data) {
    return int.tryParse(data ?? '0') ?? 0;
  }

  static String parseStringFromInt(int? data) {
    return data != null ? data.toString() : '0';
  }
 static   double getStockValue(List<Item> items) {
    double res = 0;
    for (var item in items) {
      if (item.stock != null && item.mop != null) {
        final qty = item.stock!;
        final price = double.tryParse(item.mop!) ?? 0;

        res = res + (qty * price);
      }
    }
    return res;
  }

  static int getLowStockItemsCount(List<Item> items,int lowStockLimit) {
    int res = 0;
    for (var item in items) {
      if (item.stock == null) {
        res = res + 1;
      } else if (item.stock != null && item.stock! < lowStockLimit) {
        res = res + 1;
      }
    }
    return res;
  }
}
