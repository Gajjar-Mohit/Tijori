// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tijori';

  @override
  String get navCounter => 'Counter';

  @override
  String get navStock => 'Stock';

  @override
  String get navKhata => 'Khata';

  @override
  String get navHisaab => 'Hisaab';

  @override
  String get demo => 'Demo';

  @override
  String get demoTrial => 'Trial · Demo';

  @override
  String get demoShopName => 'Shree Ganesh Kirana';

  @override
  String get settings => 'Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get remove => 'Remove';

  @override
  String get update => 'Update';

  @override
  String get reset => 'Reset';

  @override
  String get stop => 'Stop';

  @override
  String get send => 'Send';

  @override
  String get continueLabel => 'Continue';

  @override
  String get total => 'Total';

  @override
  String get offline => 'Offline';

  @override
  String get todaysSales => 'Today\'s sales';

  @override
  String get counterActive => 'Counter active';

  @override
  String draftBillItems(int count) {
    return 'Draft bill · $count items';
  }

  @override
  String get speakToCreateBill => 'Speak to create a bill';

  @override
  String get orEnterManually => 'Or enter bill manually';

  @override
  String get createBill => 'Create bill';

  @override
  String get addNewStock => 'Add new stock';

  @override
  String get todaysSummary => 'Today\'s summary';

  @override
  String get enterBillManually => 'Enter bill manually';

  @override
  String get noInternetManualEntry => 'No internet · Manual entry';

  @override
  String get tapToAddFromStock => 'Tap to add from stock';

  @override
  String get addNewItem => 'Add new item';

  @override
  String get itemNameHint => 'Item name (e.g., Cheeni)';

  @override
  String get quantityHint => 'Quantity (2 kg)';

  @override
  String get amountHint => 'Amount (₹90)';

  @override
  String get addItem => 'Add item';

  @override
  String get enterItemNameError => 'Enter item name';

  @override
  String get enterValidQtyError =>
      'Enter valid quantity (e.g. 2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'Enter valid total amount (e.g. 90)';

  @override
  String get confirmBill => 'Confirm bill';

  @override
  String get oneQuestionLeft => 'One question left';

  @override
  String questionsLeft(int count) {
    return '$count questions left';
  }

  @override
  String get noItemsInBill => 'No items in this bill yet.';

  @override
  String get addItemsManually => 'Add items manually';

  @override
  String get cash => 'Cash';

  @override
  String get upi => 'UPI';

  @override
  String get udhaar => 'Udhaar';

  @override
  String get cashReceived => 'Cash received';

  @override
  String get changeToReturn => 'Change to return';

  @override
  String get chooseCustomer => 'Choose customer';

  @override
  String get selectCustomerForUdhaar => 'Select customer for Udhaar';

  @override
  String dueAmount(String amount) {
    return 'Due $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'Adds $amount to Khata';
  }

  @override
  String get saving => 'Saving...';

  @override
  String get yesSaveBill => 'Yes, save bill';

  @override
  String editItemTitle(String name) {
    return 'Edit $name';
  }

  @override
  String ratePerUnit(String unit) {
    return 'Rate per $unit (₹)';
  }

  @override
  String get vaultLocked => 'Vault locked';

  @override
  String get billSaved => 'Bill saved';

  @override
  String get billReversed => 'Bill reversed';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count items · Cash $cash · Change $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count items · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'Send on WhatsApp';

  @override
  String get print => 'Print';

  @override
  String get nextBill => 'Next bill';

  @override
  String get tooNoisy => 'Too noisy';

  @override
  String get thinking => 'Thinking...';

  @override
  String get priceNotFound => 'Price not found';

  @override
  String get needsAnswer => 'Needs answer';

  @override
  String get done => 'Done';

  @override
  String get listening => 'Listening...';

  @override
  String get newBill => 'New Bill';

  @override
  String newBillItems(int count) {
    return 'New Bill · $count items';
  }

  @override
  String get voicePromptHint =>
      'Try saying or tapping below:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'Please repeat';

  @override
  String get couldNotHearClearly => 'Could not hear the last item clearly';

  @override
  String get simulatedVoiceInput => 'Simulated voice input';

  @override
  String get typeTranscriptHint => 'Type transcript (e.g. 2 kilo aata)';

  @override
  String get micIsOff => 'Mic is off';

  @override
  String get turnOnMicrophone => 'Turn on microphone';

  @override
  String get micPermissionBody =>
      'Tijori needs microphone permission to create bills by voice.';

  @override
  String get enterManually => 'Enter manually';

  @override
  String get noInternet => 'No internet';

  @override
  String get noInternetVoiceBody =>
      'Voice needs internet in live mode. You can continue billing manually right now.';

  @override
  String get tryVoiceAgain => 'Try voice again';

  @override
  String get newStock => 'New stock';

  @override
  String get searchItemsHint => 'Search items...';

  @override
  String get runningLow => 'Running low';

  @override
  String itemCount(int count) {
    return '$count items';
  }

  @override
  String leftQty(String qty) {
    return '$qty left';
  }

  @override
  String get order => 'Order';

  @override
  String get allItems => 'All items';

  @override
  String get noMatchingStock => 'No matching stock items.';

  @override
  String get createOrderList => 'Create order list';

  @override
  String get addProduct => 'Add product';

  @override
  String get productName => 'Product name';

  @override
  String get unit => 'Unit';

  @override
  String get unitWeightLabel => 'Kilogram / gram (kg/g)';

  @override
  String get unitVolumeLabel => 'Litre / mL (L/mL)';

  @override
  String get unitCountLabel => 'Piece (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'Selling price per $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'Cost price per $unit (₹, optional)';
  }

  @override
  String get supplierBillPhoto => 'Supplier bill photo';

  @override
  String itemsTapToEdit(int count) {
    return '$count items · Tap to edit';
  }

  @override
  String get noItemsScanned => 'No items scanned yet.';

  @override
  String get scanDemoBill => 'Scan Demo bill #418';

  @override
  String get speakToEditAnything => 'Speak to edit anything';

  @override
  String get adding => 'Adding...';

  @override
  String get yesAddToStock => 'Yes, add to stock';

  @override
  String addedToStockMsg(int count) {
    return 'Added $count items to stock.';
  }

  @override
  String get couldNotReadBillPhoto => 'Could not read bill photo.';

  @override
  String get addCredit => 'Add credit';

  @override
  String get totalDue => 'Total due';

  @override
  String customerCount(int count) {
    return '$count customers';
  }

  @override
  String get noCustomersYet => 'No customers yet. Add credit to start a khata.';

  @override
  String get settled => 'Settled';

  @override
  String get remind => 'Remind';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get addCreditUdhaar => 'Add credit (Udhaar)';

  @override
  String get customerName => 'Customer name';

  @override
  String get amountLabel => 'Amount (₹)';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get addUdhaarByVoiceDemo => 'Add udhaar by voice (Demo)';

  @override
  String get expenses => 'Expenses';

  @override
  String get addExpense => 'Add expense';

  @override
  String get whatDidYouSpendOn => 'What did you spend on?';

  @override
  String get category => 'Category';

  @override
  String get totalExpenses => 'Total expenses';

  @override
  String get noExpensesYet => 'No expenses recorded yet.';

  @override
  String get listen => 'Listen';

  @override
  String get totalSales => 'Total sales';

  @override
  String get tapToAddOrView => 'Tap to add or view';

  @override
  String get estimatedProfit => 'Estimated profit';

  @override
  String get profit => 'Profit';

  @override
  String get someCostPricesMissing => 'Some cost prices missing';

  @override
  String get attentionLowStock => 'Attention · Low stock';

  @override
  String get tapToRestock => 'Tap to restock';

  @override
  String get recentBills => 'Recent bills';

  @override
  String get reversal => 'Reversal';

  @override
  String get reverseBill => 'Reverse bill';

  @override
  String reverseBillTitle(String billNo) {
    return 'Reverse $billNo?';
  }

  @override
  String get reverseBillBody =>
      'This creates a reversal entry, restores stock, and updates khata if needed. Originals are never deleted.';

  @override
  String get reverse => 'Reverse';

  @override
  String get chooseYourLanguage => 'Choose your language';

  @override
  String get speakYourShopName => 'Speak your shop name';

  @override
  String get heardShopName => 'Heard shop name';

  @override
  String get speakYourFirstBill => 'Speak your first bill';

  @override
  String get firstBillExample => 'Example: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'Get started';

  @override
  String get shopDetails => 'Shop details';

  @override
  String get shopName => 'Shop name';

  @override
  String get saveShopName => 'Save shop name';

  @override
  String get shopNameSaved => 'Shop name saved.';

  @override
  String get language => 'Language';

  @override
  String get voiceDemoTools => 'Voice & Demo tools';

  @override
  String get testTooNoisy => 'Test: Too noisy';

  @override
  String get testAskMissingPrice => 'Test: Ask missing price';

  @override
  String get testNoInternet => 'Test: No internet';

  @override
  String get testMicDenied => 'Test: Mic permission denied';

  @override
  String get openFirstRunSetup => 'Open First Run setup';

  @override
  String get resetDemoData => 'Reset demo data';

  @override
  String get resetDemoDataBody =>
      'This restores the default Shree Ganesh Kirana seed products, customers, bills, and expenses.';

  @override
  String get demoDataReset => 'Demo data reset.';

  @override
  String get catShop => 'Shop';

  @override
  String get catDelivery => 'Delivery';

  @override
  String get catPackaging => 'Packaging';

  @override
  String get catWages => 'Wages';

  @override
  String get catUtility => 'Utility';

  @override
  String get prodAata => 'Aata';

  @override
  String get prodToorDal => 'Toor dal';

  @override
  String get prodJeera => 'Jeera';

  @override
  String get prodCheeni => 'Cheeni';

  @override
  String get prodTel => 'Tel';

  @override
  String get prodMoongDal => 'Moong dal';

  @override
  String get expTransportTempo => 'Transport / Tempo';

  @override
  String get expChaiSnacks => 'Chai & snacks';

  @override
  String get expCarryBags => 'Carry bags';

  @override
  String get whatIsPrice => 'What is the price?';

  @override
  String orChoice(String a, String b) {
    return '$a or $b?';
  }

  @override
  String get todaysBills => 'Today\'s bills';

  @override
  String get totalBilledToday => 'Total billed today';

  @override
  String get all => 'All';

  @override
  String get noBillsYet => 'No bills recorded yet.';

  @override
  String get delete => 'Delete';

  @override
  String deleteBillTitle(String billNo) {
    return 'Delete $billNo?';
  }

  @override
  String get deleteBillBody =>
      'This creates a reversal entry, restores stock, and updates today\'s total.';

  @override
  String get yesDelete => 'Yes, delete';

  @override
  String get billDeleted => 'Bill reversed and stock restored.';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get itemsTapToUpdate => 'Items (tap − or + to update)';

  @override
  String get updatedTotal => 'Updated total';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get billUpdated => 'Bill updated.';

  @override
  String get orderList => 'Order list';

  @override
  String lowStockCount(int count) {
    return '$count low-stock';
  }

  @override
  String get addItemManually => 'Add item manually';

  @override
  String get addToList => 'Add to list';

  @override
  String get speakToAddMore => 'Speak to add more items';

  @override
  String get orderListReady => 'Order list ready to send on WhatsApp';

  @override
  String get backToStock => 'Back to Stock';

  @override
  String get noOrderItems => 'No items in order list yet.';

  @override
  String get customerLedger => 'Customer ledger';

  @override
  String get sendReminder => 'Send reminder';

  @override
  String get history => 'History';

  @override
  String get noLedgerHistory => 'No transactions yet.';

  @override
  String get seeAllBills => 'See all bills';

  @override
  String get reversed => 'Reversed';

  @override
  String get addCreditPlus => 'Add credit (+)';

  @override
  String get paymentMinus => 'Payment (−)';

  @override
  String get navProfile => 'Profile';

  @override
  String get signInTitle => 'Sign in to your shop';

  @override
  String get signInSubtitle =>
      'Enter your mobile number. Returning owners go straight to their store.';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get enterOtp => 'Enter 4-digit OTP';

  @override
  String get otpSentTo => 'Demo OTP: 4821';

  @override
  String get verifyAndContinue => 'Verify & continue';

  @override
  String get privacyFooter => 'Your shop data stays private on your phone';

  @override
  String get createYourStore => 'Create your store';

  @override
  String get addOneOrMoreStores => 'Add one or more stores';

  @override
  String get storeName => 'Store name';

  @override
  String get storeType => 'Store type';

  @override
  String get areaOrCity => 'Area / City';

  @override
  String get addStarterItems => 'Add demo starter items';

  @override
  String get addStoreToList => 'Add store to my list';

  @override
  String get yourStoresTapToSelect => 'Your stores · Tap to select';

  @override
  String storeCount(int count) {
    return '$count stores';
  }

  @override
  String openStore(String name) {
    return 'Open $name';
  }

  @override
  String get storeKirana => 'Kirana';

  @override
  String get storeStationery => 'Stationery';

  @override
  String get storeGeneral => 'General';

  @override
  String get storeMedical => 'Medical';

  @override
  String get myStores => 'My stores';

  @override
  String get addStore => 'Add store';

  @override
  String get signOut => 'Sign out';

  @override
  String get appLanguage => 'App language';

  @override
  String get active => 'Active';

  @override
  String advanceCredit(String amount) {
    return 'Advance $amount';
  }

  @override
  String get custRameshPatel => 'Ramesh Patel';

  @override
  String get custMeenaShah => 'Meena Shah';

  @override
  String get custIqbalBhai => 'Iqbal bhai';

  @override
  String get scenFullBill => '5-item bill (₹1,111)';

  @override
  String get scenUnclearQty => 'Unclear quantity (Jeera)';

  @override
  String get scenUnknownItem => 'Unknown item / Ask price';

  @override
  String get scenAskPriceReply => 'Reply price (Sabudana ₹95)';

  @override
  String get scenAddUdhaar => 'Add udhaar (Ramesh ₹200)';

  @override
  String get scenRecordPayment => 'Payment (Meena ₹300)';

  @override
  String get scenRecordExpense => 'Expense (Chai ₹50)';

  @override
  String get scenCheckLowStock => 'Check low stock';
}
