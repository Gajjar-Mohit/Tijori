// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'تجوری';

  @override
  String get navCounter => 'کاؤنٹر';

  @override
  String get navStock => 'اسٹاک';

  @override
  String get navKhata => 'کھاتہ';

  @override
  String get navHisaab => 'حساب';

  @override
  String get demo => 'ڈیمو';

  @override
  String get demoTrial => 'ٹرائل · ڈیمو';

  @override
  String get demoShopName => 'شری گنیش کرانہ';

  @override
  String get settings => 'سیٹنگز';

  @override
  String get cancel => 'منسوخ';

  @override
  String get save => 'محفوظ کریں';

  @override
  String get edit => 'ترمیم';

  @override
  String get remove => 'ہٹائیں';

  @override
  String get update => 'اپ ڈیٹ';

  @override
  String get reset => 'ری سیٹ';

  @override
  String get stop => 'روکیں';

  @override
  String get send => 'بھیجیں';

  @override
  String get continueLabel => 'آگے بڑھیں';

  @override
  String get total => 'کل';

  @override
  String get offline => 'آف لائن';

  @override
  String get todaysSales => 'آج کی فروخت';

  @override
  String get counterActive => 'کاؤنٹر جاری';

  @override
  String draftBillItems(int count) {
    return 'ڈرافٹ بل · $count اشیاء';
  }

  @override
  String get speakToCreateBill => 'بل بنانے کے لیے بولیں';

  @override
  String get orEnterManually => 'یا ہاتھ سے لکھیں';

  @override
  String get createBill => 'بل بنائیں';

  @override
  String get addNewStock => 'نیا اسٹاک شامل کریں';

  @override
  String get todaysSummary => 'آج کا خلاصہ';

  @override
  String get enterBillManually => 'ہاتھ سے بل درج کریں';

  @override
  String get noInternetManualEntry => 'انٹرنیٹ نہیں · دستی اندراج';

  @override
  String get tapToAddFromStock => 'اسٹاک سے شامل کرنے کے لیے ٹیپ کریں';

  @override
  String get addNewItem => 'نئی چیز شامل کریں';

  @override
  String get itemNameHint => 'چیز کا نام (مثلاً، چینی)';

  @override
  String get quantityHint => 'مقدار (2 kg)';

  @override
  String get amountHint => 'رقم (₹90)';

  @override
  String get addItem => 'شامل کریں';

  @override
  String get enterItemNameError => 'چیز کا نام درج کریں';

  @override
  String get enterValidQtyError => 'درست مقدار درج کریں (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'درست رقم درج کریں (90)';

  @override
  String get confirmBill => 'بل کی تصدیق کریں';

  @override
  String get oneQuestionLeft => 'ایک سوال باقی';

  @override
  String questionsLeft(int count) {
    return '$count سوالات باقی';
  }

  @override
  String get noItemsInBill => 'اس بل میں ابھی کوئی چیز نہیں ہے۔';

  @override
  String get addItemsManually => 'دستی طور پر شامل کریں';

  @override
  String get cash => 'نقد';

  @override
  String get upi => 'یو پی آئی';

  @override
  String get udhaar => 'ادھار';

  @override
  String get cashReceived => 'وصول شدہ نقد';

  @override
  String get changeToReturn => 'واپس کرنے کی رقم';

  @override
  String get chooseCustomer => 'گاہک منتخب کریں';

  @override
  String get selectCustomerForUdhaar => 'ادھار کے لیے گاہک منتخب کریں';

  @override
  String dueAmount(String amount) {
    return 'باقی $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'کھاتے میں $amount شامل ہوگا';
  }

  @override
  String get saving => 'محفوظ ہو رہا ہے...';

  @override
  String get yesSaveBill => 'ہاں، بل محفوظ کریں';

  @override
  String editItemTitle(String name) {
    return '$name میں ترمیم';
  }

  @override
  String ratePerUnit(String unit) {
    return 'ریٹ فی $unit (₹)';
  }

  @override
  String get vaultLocked => 'تجوری بند';

  @override
  String get billSaved => 'بل محفوظ ہوگیا';

  @override
  String get billReversed => 'بل ریورس ہوگیا';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count اشیاء · نقد $cash · بقایا $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count اشیاء · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'واٹس ایپ پر بھیجیں';

  @override
  String get print => 'پرنٹ';

  @override
  String get nextBill => 'اگلا بل';

  @override
  String get tooNoisy => 'بہت شور';

  @override
  String get thinking => 'سوچ رہا ہے...';

  @override
  String get priceNotFound => 'قیمت نہیں ملی';

  @override
  String get needsAnswer => 'جواب درکار';

  @override
  String get done => 'مکمل';

  @override
  String get listening => 'سن رہا ہے...';

  @override
  String get newBill => 'نیا بل';

  @override
  String newBillItems(int count) {
    return 'نیا بل · $count اشیاء';
  }

  @override
  String get voicePromptHint =>
      'بولیں یا نیچے ٹیپ کریں:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'براہ کرم دہرائیں';

  @override
  String get couldNotHearClearly => 'آخری چیز واضح سنائی نہیں دی';

  @override
  String get simulatedVoiceInput => 'ڈیمو آواز ان پٹ';

  @override
  String get typeTranscriptHint => 'جملہ لکھیں (2 kilo aata)';

  @override
  String get micIsOff => 'مائیک بند ہے';

  @override
  String get turnOnMicrophone => 'مائیک آن کریں';

  @override
  String get micPermissionBody =>
      'آواز سے بل بنانے کے لیے مائیک کی اجازت درکار ہے۔';

  @override
  String get enterManually => 'دستی اندراج';

  @override
  String get noInternet => 'انٹرنیٹ نہیں';

  @override
  String get noInternetVoiceBody =>
      'لائیو آواز کے لیے انٹرنیٹ درکار ہے۔ ابھی دستی بل بنا سکتے ہیں۔';

  @override
  String get tryVoiceAgain => 'دوبارہ کوشش کریں';

  @override
  String get newStock => 'نیا اسٹاک';

  @override
  String get searchItemsHint => 'اشیاء تلاش کریں...';

  @override
  String get runningLow => 'کم اسٹاک';

  @override
  String itemCount(int count) {
    return '$count اشیاء';
  }

  @override
  String leftQty(String qty) {
    return '$qty باقی';
  }

  @override
  String get order => 'آرڈر';

  @override
  String get allItems => 'تمام اشیاء';

  @override
  String get noMatchingStock => 'کوئی اسٹاک نہیں ملا۔';

  @override
  String get createOrderList => 'آرڈر فہرست بنائیں';

  @override
  String get addProduct => 'چیز شامل کریں';

  @override
  String get productName => 'چیز کا نام';

  @override
  String get unit => 'اکائی';

  @override
  String get unitWeightLabel => 'کلو / گرام (kg/g)';

  @override
  String get unitVolumeLabel => 'لیٹر / ملی لیٹر (L/mL)';

  @override
  String get unitCountLabel => 'عدد (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'فروخت ریٹ فی $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'خرید ریٹ فی $unit (₹، اختیاری)';
  }

  @override
  String get supplierBillPhoto => 'سپلائر بل تصویر';

  @override
  String itemsTapToEdit(int count) {
    return '$count اشیاء · ترمیم کے لیے ٹیپ';
  }

  @override
  String get noItemsScanned => 'ابھی اسکین نہیں ہوا۔';

  @override
  String get scanDemoBill => 'ڈیمو بل #418 اسکین کریں';

  @override
  String get speakToEditAnything => 'ترمیم کے لیے بولیں';

  @override
  String get adding => 'شامل ہو رہا ہے...';

  @override
  String get yesAddToStock => 'ہاں، اسٹاک میں شامل کریں';

  @override
  String addedToStockMsg(int count) {
    return '$count اشیاء اسٹاک میں شامل ہوئیں۔';
  }

  @override
  String get couldNotReadBillPhoto => 'بل تصویر پڑھی نہیں جا سکی۔';

  @override
  String get addCredit => 'ادھار شامل کریں';

  @override
  String get totalDue => 'کل واجب الادا';

  @override
  String customerCount(int count) {
    return '$count گاہک';
  }

  @override
  String get noCustomersYet => 'ابھی کوئی گاہک نہیں ہے۔';

  @override
  String get settled => 'ادا شدہ';

  @override
  String get remind => 'یاد دلائیں';

  @override
  String get recordPayment => 'ادائیگی درج کریں';

  @override
  String get addCreditUdhaar => 'ادھار شامل کریں';

  @override
  String get customerName => 'گاہک کا نام';

  @override
  String get amountLabel => 'رقم (₹)';

  @override
  String get noteOptional => 'نوٹ (اختیاری)';

  @override
  String get addUdhaarByVoiceDemo => 'بول کر ادھار شامل کریں (ڈیمو)';

  @override
  String get expenses => 'اخراجات';

  @override
  String get addExpense => 'خرچ شامل کریں';

  @override
  String get whatDidYouSpendOn => 'کس چیز پر خرچ ہوا؟';

  @override
  String get category => 'زمرہ';

  @override
  String get totalExpenses => 'کل اخراجات';

  @override
  String get noExpensesYet => 'ابھی کوئی خرچ درج نہیں ہے۔';

  @override
  String get listen => 'سنیں';

  @override
  String get totalSales => 'کل فروخت';

  @override
  String get tapToAddOrView => 'شامل یا دیکھنے کے لیے ٹیپ';

  @override
  String get estimatedProfit => 'متوقع منافع';

  @override
  String get profit => 'منافع';

  @override
  String get someCostPricesMissing => 'کچھ خرید قیمتیں غائب ہیں';

  @override
  String get attentionLowStock => 'توجہ · کم اسٹاک';

  @override
  String get tapToRestock => 'اسٹاک بھرنے کے لیے ٹیپ';

  @override
  String get recentBills => 'حالیہ بل';

  @override
  String get reversal => 'ریورسل';

  @override
  String get reverseBill => 'بل ریورس کریں';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo ریورس کریں؟';
  }

  @override
  String get reverseBillBody =>
      'اس سے ریورسل اندراج بنے گا، اسٹاک اور کھاتہ واپس درست ہوگا۔';

  @override
  String get reverse => 'ریورس';

  @override
  String get chooseYourLanguage => 'اپنی زبان منتخب کریں';

  @override
  String get speakYourShopName => 'دکان کا نام بولیں';

  @override
  String get heardShopName => 'سنا ہوا دکان کا نام';

  @override
  String get speakYourFirstBill => 'پہلا بل بولیں';

  @override
  String get firstBillExample => 'مثال: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'شروع کریں';

  @override
  String get shopDetails => 'دکان کی تفصیل';

  @override
  String get shopName => 'دکان کا نام';

  @override
  String get saveShopName => 'نام محفوظ کریں';

  @override
  String get shopNameSaved => 'دکان کا نام محفوظ ہوگیا۔';

  @override
  String get language => 'زبان';

  @override
  String get voiceDemoTools => 'آواز اور ڈیمو ٹولز';

  @override
  String get testTooNoisy => 'ٹیسٹ: بہت شور';

  @override
  String get testAskMissingPrice => 'ٹیسٹ: قیمت پوچھیں';

  @override
  String get testNoInternet => 'ٹیسٹ: انٹرنیٹ نہیں';

  @override
  String get testMicDenied => 'ٹیسٹ: مائیک اجازت نہیں';

  @override
  String get openFirstRunSetup => 'پہلا سیٹ اپ کھولیں';

  @override
  String get resetDemoData => 'ڈیمو ڈیٹا ری سیٹ کریں';

  @override
  String get resetDemoDataBody =>
      'شری گنیش کرانہ کا ڈیفالٹ ڈیٹا واپس آجائے گا۔';

  @override
  String get demoDataReset => 'ڈیمو ڈیٹا ری سیٹ ہوگیا۔';

  @override
  String get catShop => 'دکان';

  @override
  String get catDelivery => 'ڈیلیوری';

  @override
  String get catPackaging => 'پیکنگ';

  @override
  String get catWages => 'مزدوری';

  @override
  String get catUtility => 'بجلی/پانی';

  @override
  String get prodAata => 'آٹا';

  @override
  String get prodToorDal => 'تور دال';

  @override
  String get prodJeera => 'زیرہ';

  @override
  String get prodCheeni => 'چینی';

  @override
  String get prodTel => 'تیل';

  @override
  String get prodMoongDal => 'مونگ دال';

  @override
  String get expTransportTempo => 'کرایہ / ٹیمپو';

  @override
  String get expChaiSnacks => 'چائے اور ناشتہ';

  @override
  String get expCarryBags => 'تھیلیاں';

  @override
  String get whatIsPrice => 'قیمت کیا ہے؟';

  @override
  String orChoice(String a, String b) {
    return '$a یا $b؟';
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
