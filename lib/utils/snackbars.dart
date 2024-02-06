import 'package:flutter/material.dart';
import 'package:legacy_workshop/constants.dart';

class SnackBarHelper {
  static void showInfo(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: primaryColor,
        duration: const Duration(milliseconds: 1500),
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showSuccess(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: Colors.green,
        duration: const Duration(milliseconds: 1500),
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showWarning(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: Colors.amber,
        duration: const Duration(milliseconds: 1500),
        content: Text(message ?? AppStrings.failed),
      ),
    );
  }

  static void showError(BuildContext context, String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        backgroundColor: Colors.redAccent,
        duration: const Duration(milliseconds: 1500),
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
