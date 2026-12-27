// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Assamese (`as`).
class AppLocalizationsAs extends AppLocalizations {
  AppLocalizationsAs([String locale = 'as']) : super(locale);

  @override
  String get appTitle => 'তিজোৰী';

  @override
  String get navCounter => 'কাউণ্টাৰ';

  @override
  String get navStock => 'ষ্টক';

  @override
  String get navKhata => 'খাতা';

  @override
  String get navHisaab => 'হিচাপ';

  @override
  String get demo => 'ডেমো';

  @override
  String get demoTrial => 'ট্ৰায়েল · ডেমো';

  @override
  String get demoShopName => 'শ্ৰী গণেশ কিৰানা';

  @override
  String get settings => 'ছেটিংছ';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'ছেভ কৰক';

  @override
  String get edit => 'সলনি';

  @override
  String get remove => 'আঁতৰাওক';

  @override
  String get update => 'আপডেট';

  @override
  String get reset => 'ৰিছেট';

  @override
  String get stop => 'বন্ধ কৰক';

  @override
  String get send => 'পঠিয়াওক';

  @override
  String get continueLabel => 'আগবাঢ়ক';

  @override
  String get total => 'মুঠ';

  @override
  String get offline => 'অফলাইন';

  @override
  String get todaysSales => 'আজিৰ বিক্ৰী';

  @override
  String get counterActive => 'কাউণ্টাৰ চালু';

  @override
  String draftBillItems(int count) {
    return 'ড্ৰাফ্ট বিল · $countটা';
  }

  @override
  String get speakToCreateBill => 'বিল বনাবলৈ কওক';

  @override
  String get orEnterManually => 'বা হাতেৰে লিখক';

  @override
  String get createBill => 'বিল বনাওক';

  @override
  String get addNewStock => 'নতুন ষ্টক যোগ কৰক';

  @override
  String get todaysSummary => 'আজিৰ হিচাপ';

  @override
  String get enterBillManually => 'হাতেৰে বিল লিখক';

  @override
  String get noInternetManualEntry => 'ইণ্টাৰনেট নাই · হাতেৰে লিখক';

  @override
  String get tapToAddFromStock => 'ষ্টকৰ পৰা যোগ কৰিবলৈ টিপক';

  @override
  String get addNewItem => 'নতুন বস্তু যোগ কৰক';

  @override
  String get itemNameHint => 'বস্তুৰ নাম (যেনে, চেনি)';

  @override
  String get quantityHint => 'পৰিমাণ (2 kg)';

  @override
  String get amountHint => 'টকা (₹90)';

  @override
  String get addItem => 'যোগ কৰক';

  @override
  String get enterItemNameError => 'বস্তুৰ নাম লিখক';

  @override
  String get enterValidQtyError => 'সঠিক পৰিমাণ লিখক (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'সঠিক টকা লিখক (90)';

  @override
  String get confirmBill => 'বিল নিশ্চিত কৰক';

  @override
  String get oneQuestionLeft => 'এটা প্ৰশ্ন বাকী';

  @override
  String questionsLeft(int count) {
    return '$countটা প্ৰশ্ন বাকী';
  }

  @override
  String get noItemsInBill => 'এই বিলত একো নাই।';

  @override
  String get addItemsManually => 'হাতেৰে যোগ কৰক';

  @override
  String get cash => 'নগদ';

  @override
  String get upi => 'ইউপিআই';

  @override
  String get udhaar => 'বাকী';

  @override
  String get cashReceived => 'পোৱা নগদ';

  @override
  String get changeToReturn => 'ঘূৰাই দিবলগীয়া';

  @override
  String get chooseCustomer => 'গ্ৰাহক বাছক';

  @override
  String get selectCustomerForUdhaar => 'বাকীৰ বাবে গ্ৰাহক বাছক';

  @override
  String dueAmount(String amount) {
    return 'বাকী $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'খাতাত $amount যোগ হ’ব';
  }

  @override
  String get saving => 'ছেভ হৈ আছে...';

  @override
  String get yesSaveBill => 'হয়, বিল ছেভ কৰক';

  @override
  String editItemTitle(String name) {
    return '$name সলনি';
  }

  @override
  String ratePerUnit(String unit) {
    return 'দৰ / $unit (₹)';
  }

  @override
  String get vaultLocked => 'তিজোৰী বন্ধ';

  @override
  String get billSaved => 'বিল ছেভ হ’ল';

  @override
  String get billReversed => 'বিল ৰিভাৰ্ছ হ’ল';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$countটা · নগদ $cash · ঘূৰাই $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$countটা · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'হোৱাটছএপত পঠিয়াওক';

  @override
  String get print => 'প্ৰিণ্ট';

  @override
  String get nextBill => 'পৰৱৰ্তী বিল';

  @override
  String get tooNoisy => 'বেছি শব্দ';

  @override
  String get thinking => 'ভাবি আছে...';

  @override
  String get priceNotFound => 'দাম পোৱা নগ’ল';

  @override
  String get needsAnswer => 'উত্তৰ লাগে';

  @override
  String get done => 'হ’ল';

  @override
  String get listening => 'শুনি আছে...';

  @override
  String get newBill => 'নতুন বিল';

  @override
  String newBillItems(int count) {
    return 'নতুন বিল · $countটা';
  }

  @override
  String get voicePromptHint =>
      'কওক বা তলত টিপক:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'আকৌ কওক';

  @override
  String get couldNotHearClearly => 'শেষৰ বস্তুটো স্পষ্ট শুনা নগ’ল';

  @override
  String get simulatedVoiceInput => 'ডেমো ভয়েছ ইনপুট';

  @override
  String get typeTranscriptHint => 'বাক্য লিখক (2 kilo aata)';

  @override
  String get micIsOff => 'মাইক বন্ধ';

  @override
  String get turnOnMicrophone => 'মাইক চালু কৰক';

  @override
  String get micPermissionBody => 'কৈ বিল বনাবলৈ মাইক অনুমতি লাগিব।';

  @override
  String get enterManually => 'হাতেৰে লিখক';

  @override
  String get noInternet => 'ইণ্টাৰনেট নাই';

  @override
  String get noInternetVoiceBody =>
      'লাইভ ভয়েছৰ বাবে ইণ্টাৰনেট লাগে। এতিয়া হাতেৰে বিল বনাওক।';

  @override
  String get tryVoiceAgain => 'আকৌ কওক';

  @override
  String get newStock => 'নতুন ষ্টক';

  @override
  String get searchItemsHint => 'বস্তু বিচাৰক...';

  @override
  String get runningLow => 'কম ষ্টক';

  @override
  String itemCount(int count) {
    return '$countটা';
  }

  @override
  String leftQty(String qty) {
    return '$qty বাকী';
  }

  @override
  String get order => 'অৰ্ডাৰ';

  @override
  String get allItems => 'সকলো বস্তু';

  @override
  String get noMatchingStock => 'কোনো ষ্টক পোৱা নগ’ল।';

  @override
  String get createOrderList => 'অৰ্ডাৰ তালিকা বনাওক';

  @override
  String get addProduct => 'বস্তু যোগ কৰক';

  @override
  String get productName => 'বস্তুৰ নাম';

  @override
  String get unit => 'একক';

  @override
  String get unitWeightLabel => 'কিলো / গ্ৰাম (kg/g)';

  @override
  String get unitVolumeLabel => 'লিটাৰ / মি.লি. (L/mL)';

  @override
  String get unitCountLabel => 'পিছ (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'বিক্ৰী দৰ / $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'ক্ৰয় দৰ / $unit (₹, ঐচ্ছিক)';
  }

  @override
  String get supplierBillPhoto => 'ছাপ্লায়াৰ বিল ফটো';

  @override
  String itemsTapToEdit(int count) {
    return '$countটা · সলনি কৰিবলৈ টিপক';
  }

  @override
  String get noItemsScanned => 'স্কেন হোৱা নাই।';

  @override
  String get scanDemoBill => 'ডেমো বিল #418 স্কেন';

  @override
  String get speakToEditAnything => 'সলনি কৰিবলৈ কওক';

  @override
  String get adding => 'যোগ হৈছে...';

  @override
  String get yesAddToStock => 'হয়, ষ্টকত যোগ কৰক';

  @override
  String addedToStockMsg(int count) {
    return '$countটা বস্তু ষ্টকত যোগ হ’ল।';
  }

  @override
  String get couldNotReadBillPhoto => 'বিল ফটো পঢ়িব নোৱাৰি।';

  @override
  String get addCredit => 'বাকী লিখক';

  @override
  String get totalDue => 'মুঠ বাকী';

  @override
  String customerCount(int count) {
    return '$count গ্ৰাহক';
  }

  @override
  String get noCustomersYet => 'এতিয়ালৈ গ্ৰাহক নাই।';

  @override
  String get settled => 'পৰিশোধ';

  @override
  String get remind => 'মনত পেলাওক';

  @override
  String get recordPayment => 'জমা লিখক';

  @override
  String get addCreditUdhaar => 'বাকী যোগ কৰক';

  @override
  String get customerName => 'গ্ৰাহকৰ নাম';

  @override
  String get amountLabel => 'টকা (₹)';

  @override
  String get noteOptional => 'টীকা (ঐচ্ছিক)';

  @override
  String get addUdhaarByVoiceDemo => 'কৈ বাকী যোগ কৰক (ডেমো)';

  @override
  String get expenses => 'খৰচ';

  @override
  String get addExpense => 'খৰচ যোগ কৰক';

  @override
  String get whatDidYouSpendOn => 'কিহত খৰচ?';

  @override
  String get category => 'শ্রেণী';

  @override
  String get totalExpenses => 'মুঠ খৰচ';

  @override
  String get noExpensesYet => 'এতিয়ালৈ খৰচ নাই।';

  @override
  String get listen => 'শুনক';

  @override
  String get totalSales => 'মুঠ বিক্ৰী';

  @override
  String get tapToAddOrView => 'যোগ বা চাবলৈ টিপক';

  @override
  String get estimatedProfit => 'আনুমানিক লাভ';

  @override
  String get profit => 'লাভ';

  @override
  String get someCostPricesMissing => 'কিছু ক্ৰয় মূল্য নাই';

  @override
  String get attentionLowStock => 'মন দিয়ক · কম ষ্টক';

  @override
  String get tapToRestock => 'ষ্টক ভৰাবলৈ টিপক';

  @override
  String get recentBills => 'শেহতীয়া বিল';

  @override
  String get reversal => 'ৰিভাৰ্ছাল';

  @override
  String get reverseBill => 'বিল ৰিভাৰ্ছ';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo ৰিভাৰ্ছ কৰিব?';
  }

  @override
  String get reverseBillBody =>
      'ই ৰিভাৰ্ছাল এণ্ট্ৰি বনাই ষ্টক আৰু খাতা ঠিক কৰিব।';

  @override
  String get reverse => 'ৰিভাৰ্ছ';

  @override
  String get chooseYourLanguage => 'আপোনাৰ ভাষা বাছক';

  @override
  String get speakYourShopName => 'দোকানৰ নাম কওক';

  @override
  String get heardShopName => 'শুনা দোকানৰ নাম';

  @override
  String get speakYourFirstBill => 'প্ৰথম বিল কওক';

  @override
  String get firstBillExample => 'উদাহৰণ: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'আৰম্ভ কৰক';

  @override
  String get shopDetails => 'দোকানৰ তথ্য';

  @override
  String get shopName => 'দোকানৰ নাম';

  @override
  String get saveShopName => 'নাম ছেভ';

  @override
  String get shopNameSaved => 'দোকানৰ নাম ছেভ হ’ল।';

  @override
  String get language => 'ভাষা';

  @override
  String get voiceDemoTools => 'ভয়েছ ও ডেমো টুল';

  @override
  String get testTooNoisy => 'টেষ্ট: বেছি শব্দ';

  @override
  String get testAskMissingPrice => 'টেষ্ট: দাম সুধিব';

  @override
  String get testNoInternet => 'টেষ্ট: ইণ্টাৰনেট নাই';

  @override
  String get testMicDenied => 'টেষ্ট: মাইক অনুমতি নাই';

  @override
  String get openFirstRunSetup => 'প্ৰথম ছেটআপ খোলক';

  @override
  String get resetDemoData => 'ডেমো ডাটা ৰিছেট';

  @override
  String get resetDemoDataBody => 'শ্ৰী গণেশ কিৰানাৰ ডিফল্ট ডাটা ঘূৰি আহিব।';

  @override
  String get demoDataReset => 'ডেমো ডাটা ৰিছেট হ’ল।';

  @override
  String get catShop => 'দোকান';

  @override
  String get catDelivery => 'ডেলিভাৰী';

  @override
  String get catPackaging => 'পেকিং';

  @override
  String get catWages => 'মজুৰি';

  @override
  String get catUtility => 'বিজুলী/পানী';

  @override
  String get prodAata => 'আটা';

  @override
  String get prodToorDal => 'ৰহৰ ডাইল';

  @override
  String get prodJeera => 'জিৰা';

  @override
  String get prodCheeni => 'চেনি';

  @override
  String get prodTel => 'তেল';

  @override
  String get prodMoongDal => 'মগু ডাইল';

  @override
  String get expTransportTempo => 'ভাড়া / টেম্পো';

  @override
  String get expChaiSnacks => 'চাহ ও জলপান';

  @override
  String get expCarryBags => 'মোনা';

  @override
  String get whatIsPrice => 'দাম কিমান?';

  @override
  String orChoice(String a, String b) {
    return '$a নে $b?';
  }

  @override
  String get todaysBills => 'আজিৰ বিল';

  @override
  String get totalBilledToday => 'আজিৰ মুঠ বিল';

  @override
  String get all => 'সকলো';

  @override
  String get noBillsYet => 'এতিয়ালৈ কোনো বিল হোৱা নাই।';

  @override
  String get delete => 'মচক';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo মচিব নেকি?';
  }

  @override
  String get deleteBillBody =>
      'ই এটা ৰিভাৰ্ছেল এণ্ট্ৰি কৰিব, ষ্টক ঘূৰাই আনিব আৰু আজিৰ মুঠ আপডেট কৰিব।';

  @override
  String get yesDelete => 'হয়, মচক';

  @override
  String get billDeleted => 'বিল বাতিল হ’ল আৰু ষ্টক ঘূৰি আহিল।';

  @override
  String get paymentMethod => 'পেমেণ্ট পদ্ধতি';

  @override
  String get itemsTapToUpdate => 'সামগ্ৰী (সলনি কৰিবলৈ − বা + টিপক)';

  @override
  String get updatedTotal => 'নতুন মুঠ';

  @override
  String get saveChanges => 'পৰিৱৰ্তন ছেভ কৰক';

  @override
  String get billUpdated => 'বিল আপডেট হ’ল।';

  @override
  String get orderList => 'অৰ্ডাৰ তালিকা';

  @override
  String lowStockCount(int count) {
    return '$count কম ষ্টক';
  }

  @override
  String get addItemManually => 'হাতেৰে সামগ্ৰী যোগ কৰক';

  @override
  String get addToList => 'তালিকাত যোগ কৰক';

  @override
  String get speakToAddMore => 'আৰু যোগ কৰিবলৈ কওক';

  @override
  String get orderListReady => 'হোৱাটছএপত পঠিয়াবলৈ অৰ্ডাৰ তালিকা সাজু';

  @override
  String get backToStock => 'ষ্টকলৈ উভতি যাওক';

  @override
  String get noOrderItems => 'অৰ্ডাৰ তালিকাত এতিয়াও একো নাই।';

  @override
  String get customerLedger => 'গ্ৰাহকৰ খাতা';

  @override
  String get sendReminder => 'ৰিমাইণ্ডাৰ পঠিয়াওক';

  @override
  String get history => 'ইতিহাস';

  @override
  String get noLedgerHistory => 'এতিয়ালৈ কোনো লেনদেন হোৱা নাই।';

  @override
  String get seeAllBills => 'সকলো বিল চাওক';

  @override
  String get reversed => 'বাতিল';

  @override
  String get addCreditPlus => 'বাকী যোগ কৰক (+)';

  @override
  String get paymentMinus => 'পেমেণ্ট (−)';

  @override
  String get navProfile => 'প্ৰ’ফাইল';

  @override
  String get signInTitle => 'আপোনাৰ দোকানত ছাইন ইন কৰক';

  @override
  String get signInSubtitle =>
      'ম’বাইল নম্বৰ দিয়ক। পুৰণি মালিকসকল পোনে পোনে দোকানলৈ যাব।';

  @override
  String get mobileNumber => 'ম’বাইল নম্বৰ';

  @override
  String get sendOtp => 'OTP পঠিয়াওক';

  @override
  String get resendOtp => 'পুনৰ OTP পঠিয়াওক';

  @override
  String get enterOtp => '4 অংকৰ OTP দিয়ক';

  @override
  String get otpSentTo => 'ডেম’ OTP: 4821';

  @override
  String get verifyAndContinue => 'যাচাই কৰি আগবাঢ়ক';

  @override
  String get privacyFooter => 'আপোনাৰ দোকানৰ তথ্য ফোনত সুৰক্ষিত থাকে';

  @override
  String get createYourStore => 'আপোনাৰ দোকান বনাওক';

  @override
  String get addOneOrMoreStores => 'এটা বা একাধিক দোকান যোগ কৰক';

  @override
  String get storeName => 'দোকানৰ নাম';

  @override
  String get storeType => 'দোকানৰ ধৰণ';

  @override
  String get areaOrCity => 'অঞ্চল / চহৰ';

  @override
  String get addStarterItems => 'ডেম’ আৰম্ভণি সামগ্ৰী যোগ কৰক';

  @override
  String get addStoreToList => 'তালিকাত দোকান যোগ কৰক';

  @override
  String get yourStoresTapToSelect => 'আপোনাৰ দোকান · বাছিবলৈ টেপ কৰক';

  @override
  String storeCount(int count) {
    return '$count দোকান';
  }

  @override
  String openStore(String name) {
    return '$name খোলক';
  }

  @override
  String get storeKirana => 'কীৰানা';

  @override
  String get storeStationery => 'ষ্টেচনাৰী';

  @override
  String get storeGeneral => 'জেনেৰেল';

  @override
  String get storeMedical => 'মেডিকেল';

  @override
  String get myStores => 'মোৰ দোকান';

  @override
  String get addStore => 'দোকান যোগ কৰক';

  @override
  String get signOut => 'ছাইন আউট';

  @override
  String get appLanguage => 'এপৰ ভাষা';

  @override
  String get active => 'সক্ৰিয়';

  @override
  String advanceCredit(String amount) {
    return 'অগ্ৰীম $amount';
  }

  @override
  String get custRameshPatel => 'ৰমেশ পেটেল';

  @override
  String get custMeenaShah => 'মীনা শ্বাহ';

  @override
  String get custIqbalBhai => 'ইকবাল ভাই';

  @override
  String get scenFullBill => '5-সামগ্ৰীৰ বিল (₹1,111)';

  @override
  String get scenUnclearQty => 'অস্পষ্ট পৰিমাণ (জীৰা)';

  @override
  String get scenUnknownItem => 'অজ্ঞাত সামগ্ৰী / দাম সোধক';

  @override
  String get scenAskPriceReply => 'দামৰ উত্তৰ (সাবুদানা ₹95)';

  @override
  String get scenAddUdhaar => 'বাকী যোগ কৰক (ৰমেশ ₹200)';

  @override
  String get scenRecordPayment => 'পেমেণ্ট (মীনা ₹300)';

  @override
  String get scenRecordExpense => 'খৰচ (চাহ ₹50)';

  @override
  String get scenCheckLowStock => 'কম ষ্টক চাওক';
}
