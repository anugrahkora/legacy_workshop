class DateHelper {
  static String convertDateToString(DateTime? date) {
    if (date == null) {
      return '';
    }
    return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year.toString().padLeft(4, '0')}";
  }
}
