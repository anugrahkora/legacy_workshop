import 'dart:ui';

enum ErrorType { error, warning, info }

const appName = 'LEGACY GARAGE';
const primaryColor = Color.fromARGB(255, 6, 128, 249);
const primaryColorLight = Color.fromARGB(255, 99, 173, 246);
const bgColor = Color.fromARGB(255, 241, 247, 254);
const shadowColor = Color.fromARGB(255, 213, 227, 243);
const secondaryColor = Color.fromARGB(255, 255, 255, 255);
const secondaryColor1 = Color.fromARGB(255, 11, 199, 152);
const secondaryColor2 = Color.fromARGB(255, 251, 112, 158);
const secondaryColor3 = Color.fromARGB(255, 1, 58, 119);
const secondaryColor4 = Color.fromARGB(255, 107, 1, 119);
const greyLight = Color.fromARGB(255, 202, 202, 202);
const greyDark = Color.fromARGB(255, 126, 126, 126);
const currency = '₹';
const printerName = 'EPSON TM-T82X Receipt';
const billsKey = 'bills';
const primaryDirectoryKey = 'primaryDirectory';
const billGeneratorKey= 'billGenerator';

class AppStrings {
  static const employees = 'Employees';
  static const allEmployees = 'All Employees';
  static const search = 'Search';
  static const bills = 'Bills';
  static const failed = 'Failed';
  static const noData = 'No Data';
  static const clear = 'Clear';
  static const cancel = 'Cancel';
  static const transactions = 'Transactions';
  static const sort = 'Sort';
  static const fromDate = 'From Date';
  static const toDate = 'To Date';
  static const cashCounter = 'Cash Counter';
  static const cashTransaction = 'Cash Transactions';
  static const cardTransaction = 'Card Transactions';
  static const onlineTransaction = 'Online Transactions';
  static const adminPassword='Admin Password';
  static const save='Save';
  static const update='Update';
  static const configure='Configure';
}

// Dont change indexes
class AppMessages {
  static const clearBillMessages = [
    'Clear Current Bill?',
    'Are you sure you want to clear the current bill?',
    'This action is irreversible, do you like to continue?'
  ];
  static const clearSavedBillMessages = [
    'Clear Saved Bill?',
    'This bill has been saved.',
    'Tap on Clear to clear this bill.'
  ];
}

class AppLists {
  static const List<String> tranctionType = ['Cash', 'Card', 'Online'];
}
