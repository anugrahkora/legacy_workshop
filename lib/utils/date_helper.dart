class DateHelper {
  static String convertDateToString(DateTime? date) {
    if (date == null) {
      return '';
    }
    return "${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year.toString().padLeft(4, '0')}";
  }

    static String convertDateToSQLDateTime(DateTime? date) {
    if (date == null) {
      return '';
    }
    return date.toIso8601String().split('T').first;
  }

  static DateTime getMonthStartDateFromDateTime(DateTime date){
 
  return DateTime(date.year, date.month, 1);
 
  }
   static DateTime getMonthEndDateFromDateTime(DateTime date){
 
 

  DateTime endOfMonth = DateTime(date.year, date.month + 1, 1).subtract(const Duration(days: 1));

 
  if (date.month == 12) {
    endOfMonth = DateTime(date.year + 1, 1, 1).subtract(const Duration(days: 1));
  }
return DateTime(endOfMonth.year, endOfMonth.month, endOfMonth.day, 23, 59, 59);

  }
}
