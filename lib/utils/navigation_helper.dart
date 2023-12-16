import 'package:flutter/material.dart';
import 'package:legacy_workshop/routes/app_routes.dart';


extension NavigationHelper on BuildContext {
  Future<Object?> pushNamed(routeName, {argument}) {
    return Navigator.of(this).pushNamed(routeName, arguments: argument);
  }

  pushReplacementNamed(routeName) {
    Navigator.of(this).pushReplacementNamed(routeName);
  }

  pop({List? result}) {
    Navigator.of(this).pop(result);
  }

  goToHome() {
    Navigator.of(this)
        .pushNamedAndRemoveUntil(AppRoutes.base, (route) => false);
  }
}
