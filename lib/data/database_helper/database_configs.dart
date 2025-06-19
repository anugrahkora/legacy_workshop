class DatabaseConfigs {
  static const transactionsTable = 'transactions';
  static const itemsTable = 'items';
  static const invoiceItemsTable = 'invoiceItems';
  static const partialPaymentsTable = 'partialPayments';
  static const employeesTable = 'employees';
  static const numberingTable='numbering';

  static const createItemsTableQuery = '''
  CREATE TABLE $itemsTable (
  itemId TEXT PRIMARY KEY,
  gst TEXT NULL,
  mrp TEXT,
  mop TEXT,
  margin TEXT NULL,
  itemName TEXT,
  description TEXT NULL,
  qty TEXT NULL,
  discountPercentage TEXT NULL,
  stock INT,
  minStock INT,
  brand TEXT NULL,
  category TEXT NULL,
  location TEXT NULL,
  hsnCode TEXT NULL
)
  ''';

  static const createTransactionsTableQuery = '''
  CREATE TABLE $transactionsTable (
  invoiceId TEXT PRIMARY KEY,
  odometerReading TEXT NULL,
  invoiceDate DATETIME,
  advanceInvoiceId TEXT NULL,
  comment TEXT NULL,
  transactionType TEXT NULL,
  paymentMode TEXT NULL,
  billGeneratedBy TEXT NULL,
  customerName TEXT NULL,
  advanceTotal TEXT NULL,
  customerMobile TEXT NULL,
  vehicleNumber TEXT NULL,
  discountPercentage TEXT NULL,
  subTotal TEXT NULL,
  discount TEXT NULL,
  roundoff TEXT NULL,
  grandTotal TEXT NULL,
  cash TEXT NULL,
  tenderCash TEXT NULL,
  balance TEXT NULL,
  time TEXT NULL,
  transactionCompleted INT NULL,
  balanceDue TEXT NULL,
  paidAmount TEXT NULL,
  isPartiallyPaid INT NULL,
  returnInvoiceId TEXT NULL,
  hasAdvance INT NULL
)
''';

  static const createInvoiceItemTableQuery = '''
CREATE TABLE $invoiceItemsTable (
  id TEXT PRIMARY KEY,
  invoiceId TEXT,
  itemId TEXT,
  itemName TEXT,
  mrp TEXT,
  qty INT,
  mop TEXT,
  discountPercentage TEXT,
  gst TEXT
)
''';

  static const createPartialPaymentTableQuery = '''
CREATE TABLE $partialPaymentsTable (
  id TEXT PRIMARY KEY,
  invoiceId TEXT,
  amount TEXT NULL,
  paymentMode TEXT NULL
)
''';
  static const createEmployeesTableQuery = '''
CREATE TABLE $employeesTable (
 employeeId  TEXT PRIMARY KEY,
  employeeName TEXT,
  dob TEXT NULL,
  mobileNumber TEXT NULL
  email TEXT NULL
  address TEXT NULL
  salary TEXT NULL
)
''';

  static const createNumberingTableQuery = '''
CREATE TABLE $numberingTable (
 numberingId  TEXT PRIMARY KEY,
  prefix TEXT NULL,
  suffix TEXT NULL,
  fromDate DATE 
  toDate DATE 

)
''';
}
