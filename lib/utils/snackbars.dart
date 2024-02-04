import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class SnackBarHelper {
  static void showInfo(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: primaryColor,
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showSuccess(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.greenAccent,
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showWarning(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.amber,
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showError(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showErrorDynamic(
      BuildContext context, String? message, ErrorType type) {
    if (type == ErrorType.error) {
      showError(context, message);
    } else if (type == ErrorType.info) {
      showInfo(context, message);
    } else if (type == ErrorType.warning) {
      showWarning(context, message);
    }
  }
}
