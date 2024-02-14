class ValidationHelpers{
  static String? isValidNumber(String? value) {
    if (!RegExp(r'^[0-9.]+$').hasMatch(value!)) {
      return "Invalid Value";
    }
    return null;
  }
}