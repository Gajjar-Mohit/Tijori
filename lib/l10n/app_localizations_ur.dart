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
  String get todaysBills => 'آج کے بل';

  @override
  String get totalBilledToday => 'آج کا کل بل';

  @override
  String get all => 'سب';

  @override
  String get noBillsYet => 'ابھی تک کوئی بل نہیں بنا۔';

  @override
  String get delete => 'حذف کریں';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo حذف کریں؟';
  }

  @override
  String get deleteBillBody =>
      'اس سے بل واپس ہو جائے گا، اسٹاک بحال ہوگا اور آج کا کل اپ ڈیٹ ہوگا۔';

  @override
  String get yesDelete => 'ہاں، حذف کریں';

  @override
  String get billDeleted => 'بل منسوخ ہوگیا اور اسٹاک بحال ہوگیا۔';

  @override
  String get paymentMethod => 'ادائیگی کا طریقہ';

  @override
  String get itemsTapToUpdate => 'اشیاء (بدلنے کے لیے − یا + دبائیں)';

  @override
  String get updatedTotal => 'نیا کل';

  @override
  String get saveChanges => 'تبدیلیاں محفوظ کریں';

  @override
  String get billUpdated => 'بل اپ ڈیٹ ہوگیا۔';

  @override
  String get orderList => 'آرڈر فہرست';

  @override
  String lowStockCount(int count) {
    return '$count کم اسٹاک';
  }

  @override
  String get addItemManually => 'ہاتھ سے چیز شامل کریں';

  @override
  String get addToList => 'فہرست میں شامل کریں';

  @override
  String get speakToAddMore => 'مزید شامل کرنے کے لیے بولیں';

  @override
  String get orderListReady => 'واٹس ایپ پر بھیجنے کے لیے آرڈر فہرست تیار ہے';

  @override
  String get backToStock => 'اسٹاک پر واپس';

  @override
  String get noOrderItems => 'آرڈر فہرست میں ابھی کچھ نہیں۔';

  @override
  String get customerLedger => 'گاہک کھاتہ';

  @override
  String get sendReminder => 'یاد دہانی بھیجیں';

  @override
  String get history => 'تاریخچہ';

  @override
  String get noLedgerHistory => 'ابھی کوئی لین دین نہیں۔';

  @override
  String get seeAllBills => 'تمام بل دیکھیں';

  @override
  String get reversed => 'واپس';

  @override
  String get addCreditPlus => 'ادھار شامل کریں (+)';

  @override
  String get paymentMinus => 'ادائیگی (−)';

  @override
  String get navProfile => 'پروفائل';

  @override
  String get signInTitle => 'اپنی دکان میں سائن ان کریں';

  @override
  String get signInSubtitle =>
      'موبائل نمبر درج کریں۔ پرانے مالکان سیدھے دکان پر جائیں گے۔';

  @override
  String get mobileNumber => 'موبائل نمبر';

  @override
  String get sendOtp => 'OTP بھیجیں';

  @override
  String get resendOtp => 'دوبارہ OTP بھیجیں';

  @override
  String get enterOtp => '4 ہندسوں کا OTP درج کریں';

  @override
  String get otpSentTo => 'ڈیمو OTP: 4821';

  @override
  String get verifyAndContinue => 'تصدیق کریں اور آگے بڑھیں';

  @override
  String get privacyFooter => 'آپ کی دکان کا ڈیٹا فون پر محفوظ رہتا ہے';

  @override
  String get createYourStore => 'اپنی دکان بنائیں';

  @override
  String get addOneOrMoreStores => 'ایک یا زیادہ دکانیں شامل کریں';

  @override
  String get storeName => 'دکان کا نام';

  @override
  String get storeType => 'دکان کی قسم';

  @override
  String get areaOrCity => 'علاقہ / شہر';

  @override
  String get addStarterItems => 'ڈیمو ابتدائی اشیاء شامل کریں';

  @override
  String get addStoreToList => 'فہرست میں دکان شامل کریں';

  @override
  String get yourStoresTapToSelect =>
      'آپ کی دکانیں · منتخب کرنے کے لیے ٹیپ کریں';

  @override
  String storeCount(int count) {
    return '$count دکانیں';
  }

  @override
  String openStore(String name) {
    return '$name کھولیں';
  }

  @override
  String get storeKirana => 'کرانہ';

  @override
  String get storeStationery => 'اسٹیشنری';

  @override
  String get storeGeneral => 'جنرل';

  @override
  String get storeMedical => 'میڈیکل';

  @override
  String get myStores => 'میری دکانیں';

  @override
  String get addStore => 'دکان شامل کریں';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get appLanguage => 'ایپ کی زبان';

  @override
  String get active => 'فعال';

  @override
  String advanceCredit(String amount) {
    return 'ایڈوانس $amount';
  }

  @override
  String get custRameshPatel => 'رمیش پٹیل';

  @override
  String get custMeenaShah => 'مینا شاہ';

  @override
  String get custIqbalBhai => 'اقبال بھائی';

  @override
  String get scenFullBill => '5-اشیاء کا بل (₹1,111)';

  @override
  String get scenUnclearQty => 'غیر واضح مقدار (زیرہ)';

  @override
  String get scenUnknownItem => 'نامعلوم چیز / قیمت پوچھیں';

  @override
  String get scenAskPriceReply => 'قیمت جواب (سابودانہ ₹95)';

  @override
  String get scenAddUdhaar => 'ادھار شامل کریں (رمیش ₹200)';

  @override
  String get scenRecordPayment => 'ادائیگی (مینا ₹300)';

  @override
  String get scenRecordExpense => 'خرچ (چائے ₹50)';

  @override
  String get scenCheckLowStock => 'کم اسٹاک دیکھیں';
}
