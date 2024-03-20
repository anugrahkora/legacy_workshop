import 'package:legacy_workshop/constants.dart';
import 'package:legacy_workshop/domain/entities/bills_entity.dart';
import 'package:legacy_workshop/domain/entities/items_entity.dart';
import 'package:uuid/uuid.dart';

class Utils {
  static String generateBillNumber() {
    var uuid = const Uuid();
    return uuid.v1().substring(0, 12).replaceAll('-', '').toUpperCase();
  }

  static String generateProductId() {
    var uuid = const Uuid();
    return uuid.v1().substring(0, 13).replaceAll('-', '').toUpperCase();
  }

  static String generateRandomId() {
    var uuid = const Uuid();
    return uuid.v1().substring(0, 13).replaceAll('-', '').toUpperCase();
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

  static String getItemDiscountedPrice(String? itemPrice, String? discount) {
    final salePrice = double.tryParse(itemPrice ?? '0') ?? 0.0;
    final disc = double.tryParse(discount ?? '0') ?? 0.0;
    final discountedPrice = salePrice - (salePrice * (disc / 100));
    return (discountedPrice).toStringAsFixed(2);
  }

  static String getItemDiscountedPriceWithGST(
      String? itemPrice, String? discount, String? gstPercentage) {
    final salePrice = double.tryParse(itemPrice ?? '0') ?? 0.0;
    final disc = double.tryParse(discount ?? '0') ?? 0.0;
    // final gst = double.tryParse(gstPercentage ?? '0') ?? 0.0;

    // final discountedPrice =
    //     (salePrice - (salePrice * (disc / 100)) + (salePrice * (gst / 100)));
    final discountedPrice = (salePrice - (salePrice * (disc / 100)));
    // print(discountedPrice);
    return (discountedPrice).toStringAsFixed(2);
  }

  static String getItemPurchaseTotal(String? itemPrice, String? gst) {
    final salePrice = double.tryParse(itemPrice ?? '0') ?? 0.0;
    final gstAmount = double.tryParse(gst ?? '0') ?? 0.0;
    final purchaseTotal = salePrice + (salePrice * (gstAmount / 100));
    return (purchaseTotal).toStringAsFixed(2);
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
    return val != null ? '$currency$val' : '';
  }

  static int parseIntFromString(String? data) {
    return int.tryParse(data ?? '0') ?? 0;
  }

  static String parseStringFromInt(int? data) {
    return data != null ? data.toString() : '0';
  }

  static double getStockValue(List<Item> items) {
    double res = 0;
    for (var item in items) {
      if (item.stock != null && item.mop != null) {
        final qty = item.stock!;
        final price = double.tryParse(item.mop!) ?? 0;
        double gst = 0;
        if (item.gst != null) {
          gst = double.tryParse(item.gst!) ?? 0;
        }
        res = res + (qty * price) + ((price * qty) * (gst / 100));
      }
    }
    return res;
  }

  static int getLowStockItemsCount(List<Item> items, int lowStockLimit) {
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

  static String calculateProfit(Bill bill) {
    double res = 0;

    if (bill.transactionCompleted &&
        (bill.transactionType == AppStrings.sales ||
            bill.transactionType == AppStrings.returns) &&
        bill.items != null &&
        bill.grandTotal != null &&
        bill.items!.isNotEmpty) {
      for (var item in bill.items!) {
        if (item.mop != null &&
            item.mrp != null &&
            item.discountPercentage != null &&
            item.qty != null) {
          double gst = 0;
          if (item.gst != null) {
            gst = double.tryParse(item.gst!) ?? 0;
          }

          final purchasePrice = double.tryParse(item.mop!) ?? 0;
          final salePrice = double.tryParse(item.mrp!) ?? 0;
          final discount = double.tryParse(item.discountPercentage!) ?? 0;
          final discountedPrice = (salePrice - (salePrice * (discount / 100)));
          final profit = (discountedPrice -
                  (purchasePrice + (purchasePrice * (gst / 100)))) *
              item.qty!;
          if (bill.transactionType == AppStrings.sales) {
            res = res + profit;
          } else if (bill.transactionType == AppStrings.returns) {
            res = res - profit;
          }
        }
      }
    }
    final roundOff = double.tryParse(bill.roundoff ?? '0') ?? 0;
    final balanceDue = double.tryParse(bill.balanceDue ?? '0') ?? 0;

    res = res - balanceDue - roundOff;

    return res.toStringAsFixed(2);
  }
}
