// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'তিজোরি';

  @override
  String get navCounter => 'কাউন্টার';

  @override
  String get navStock => 'স্টক';

  @override
  String get navKhata => 'খাতা';

  @override
  String get navHisaab => 'হিসাব';

  @override
  String get demo => 'ডেমো';

  @override
  String get demoTrial => 'ট্রায়াল · ডেমো';

  @override
  String get demoShopName => 'শ্রী গণেশ কিরানা';

  @override
  String get settings => 'সেটিংস';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'সেভ করুন';

  @override
  String get edit => 'বদলান';

  @override
  String get remove => 'সরান';

  @override
  String get update => 'আপডেট';

  @override
  String get reset => 'রিসেট';

  @override
  String get stop => 'থামুন';

  @override
  String get send => 'পাঠান';

  @override
  String get continueLabel => 'এগিয়ে যান';

  @override
  String get total => 'মোট';

  @override
  String get offline => 'অফলাইন';

  @override
  String get todaysSales => 'আজকের বিক্রি';

  @override
  String get counterActive => 'কাউন্টার চালু';

  @override
  String draftBillItems(int count) {
    return 'খসড়া বিল · $count টি';
  }

  @override
  String get speakToCreateBill => 'বিল তৈরি করতে বলুন';

  @override
  String get orEnterManually => 'বা হাতে বিল লিখুন';

  @override
  String get createBill => 'বিল তৈরি করুন';

  @override
  String get addNewStock => 'নতুন স্টক যোগ করুন';

  @override
  String get todaysSummary => 'আজকের হিসাব';

  @override
  String get enterBillManually => 'হাতে বিল লিখুন';

  @override
  String get noInternetManualEntry => 'ইন্টারনেট নেই · হাতে লিখুন';

  @override
  String get tapToAddFromStock => 'স্টক থেকে যোগ করতে ট্যাপ করুন';

  @override
  String get addNewItem => 'নতুন জিনিস যোগ করুন';

  @override
  String get itemNameHint => 'জিনিসের নাম (যেমন, চিনি)';

  @override
  String get quantityHint => 'পরিমাণ (2 kg)';

  @override
  String get amountHint => 'টাকা (₹90)';

  @override
  String get addItem => 'যোগ করুন';

  @override
  String get enterItemNameError => 'জিনিসের নাম লিখুন';

  @override
  String get enterValidQtyError => 'সঠিক পরিমাণ লিখুন (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'সঠিক টাকা লিখুন (যেমন 90)';

  @override
  String get confirmBill => 'বিল নিশ্চিত করুন';

  @override
  String get oneQuestionLeft => 'একটি প্রশ্ন বাকি';

  @override
  String questionsLeft(int count) {
    return '$countটি প্রশ্ন বাকি';
  }

  @override
  String get noItemsInBill => 'এই বিলে এখনো কিছু নেই।';

  @override
  String get addItemsManually => 'হাতে জিনিস যোগ করুন';

  @override
  String get cash => 'নগদ';

  @override
  String get upi => 'ইউপিআই';

  @override
  String get udhaar => 'বাকি';

  @override
  String get cashReceived => 'পাওয়া নগদ';

  @override
  String get changeToReturn => 'ফেরত টাকা';

  @override
  String get chooseCustomer => 'গ্রাহক বাছুন';

  @override
  String get selectCustomerForUdhaar => 'বাকির জন্য গ্রাহক বাছুন';

  @override
  String dueAmount(String amount) {
    return 'বাকি $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'খাতায় $amount যোগ হবে';
  }

  @override
  String get saving => 'সেভ হচ্ছে...';

  @override
  String get yesSaveBill => 'হ্যাঁ, বিল সেভ করুন';

  @override
  String editItemTitle(String name) {
    return '$name বদলান';
  }

  @override
  String ratePerUnit(String unit) {
    return 'দর প্রতি $unit (₹)';
  }

  @override
  String get vaultLocked => 'তিজোরি বন্ধ';

  @override
  String get billSaved => 'বিল সেভ হয়েছে';

  @override
  String get billReversed => 'বিল রিভার্স হয়েছে';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$countটি · নগদ $cash · ফেরত $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$countটি · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'হোয়াটসঅ্যাপে পাঠান';

  @override
  String get print => 'প্রিন্ট';

  @override
  String get nextBill => 'পরের বিল';

  @override
  String get tooNoisy => 'বেশি শব্দ';

  @override
  String get thinking => 'ভাবছে...';

  @override
  String get priceNotFound => 'দাম পাওয়া যায়নি';

  @override
  String get needsAnswer => 'উত্তর চাই';

  @override
  String get done => 'হয়েছে';

  @override
  String get listening => 'শুনছে...';

  @override
  String get newBill => 'নতুন বিল';

  @override
  String newBillItems(int count) {
    return 'নতুন বিল · $countটি';
  }

  @override
  String get voicePromptHint =>
      'বলুন বা নিচে ট্যাপ করুন:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'আবার বলুন';

  @override
  String get couldNotHearClearly => 'শেষ জিনিসটি পরিষ্কার শোনা যায়নি';

  @override
  String get simulatedVoiceInput => 'ডেমো ভয়েস ইনপুট';

  @override
  String get typeTranscriptHint => 'বাক্য লিখুন (যেমন 2 kilo aata)';

  @override
  String get micIsOff => 'মাইক বন্ধ';

  @override
  String get turnOnMicrophone => 'মাইক চালু করুন';

  @override
  String get micPermissionBody => 'বলে বিল বানাতে তিজোরির মাইক অনুমতি দরকার।';

  @override
  String get enterManually => 'হাতে লিখুন';

  @override
  String get noInternet => 'ইন্টারনেট নেই';

  @override
  String get noInternetVoiceBody =>
      'লাইভ ভয়েসের জন্য ইন্টারনেট দরকার। এখন হাতে বিল বানাতে পারেন।';

  @override
  String get tryVoiceAgain => 'আবার বলুন';

  @override
  String get newStock => 'নতুন স্টক';

  @override
  String get searchItemsHint => 'জিনিস খুঁজুন...';

  @override
  String get runningLow => 'কম স্টক';

  @override
  String itemCount(int count) {
    return '$countটি';
  }

  @override
  String leftQty(String qty) {
    return '$qty বাকি';
  }

  @override
  String get order => 'অর্ডার';

  @override
  String get allItems => 'সব জিনিস';

  @override
  String get noMatchingStock => 'কোনো স্টক পাওয়া যায়নি।';

  @override
  String get createOrderList => 'অর্ডার তালিকা বানান';

  @override
  String get addProduct => 'পণ্য যোগ করুন';

  @override
  String get productName => 'পণ্যের নাম';

  @override
  String get unit => 'একক';

  @override
  String get unitWeightLabel => 'কেজি / গ্রাম (kg/g)';

  @override
  String get unitVolumeLabel => 'লিটার / মি.লি. (L/mL)';

  @override
  String get unitCountLabel => 'পিস (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'বিক্রয় দর প্রতি $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'ক্রয় দর প্রতি $unit (₹, ঐচ্ছিক)';
  }

  @override
  String get supplierBillPhoto => 'সাপ্লায়ার বিলের ছবি';

  @override
  String itemsTapToEdit(int count) {
    return '$countটি · বদলাতে ট্যাপ করুন';
  }

  @override
  String get noItemsScanned => 'এখনো স্ক্যান হয়নি।';

  @override
  String get scanDemoBill => 'ডেমো বিল #418 স্ক্যান করুন';

  @override
  String get speakToEditAnything => 'বদলাতে বলুন';

  @override
  String get adding => 'যোগ হচ্ছে...';

  @override
  String get yesAddToStock => 'হ্যাঁ, স্টকে যোগ করুন';

  @override
  String addedToStockMsg(int count) {
    return '$countটি জিনিস স্টকে যোগ হয়েছে।';
  }

  @override
  String get couldNotReadBillPhoto => 'বিলের ছবি পড়া যায়নি।';

  @override
  String get addCredit => 'বাকি লিখুন';

  @override
  String get totalDue => 'মোট বাকি';

  @override
  String customerCount(int count) {
    return '$count জন গ্রাহক';
  }

  @override
  String get noCustomersYet => 'এখনো কোনো গ্রাহক নেই।';

  @override
  String get settled => 'পরিশোধিত';

  @override
  String get remind => 'মনে করান';

  @override
  String get recordPayment => 'জমা লিখুন';

  @override
  String get addCreditUdhaar => 'বাকি যোগ করুন';

  @override
  String get customerName => 'গ্রাহকের নাম';

  @override
  String get amountLabel => 'টাকা (₹)';

  @override
  String get noteOptional => 'নোট (ঐচ্ছিক)';

  @override
  String get addUdhaarByVoiceDemo => 'বলে বাকি যোগ করুন (ডেমো)';

  @override
  String get expenses => 'খরচ';

  @override
  String get addExpense => 'খরচ যোগ করুন';

  @override
  String get whatDidYouSpendOn => 'কীসে খরচ হয়েছে?';

  @override
  String get category => 'ধরন';

  @override
  String get totalExpenses => 'মোট খরচ';

  @override
  String get noExpensesYet => 'এখনো কোনো খরচ নেই।';

  @override
  String get listen => 'শুনুন';

  @override
  String get totalSales => 'মোট বিক্রি';

  @override
  String get tapToAddOrView => 'যোগ বা দেখতে ট্যাপ করুন';

  @override
  String get estimatedProfit => 'আনুমানিক লাভ';

  @override
  String get profit => 'লাভ';

  @override
  String get someCostPricesMissing => 'কিছু ক্রয় মূল্য নেই';

  @override
  String get attentionLowStock => 'লক্ষ্য করুন · কম স্টক';

  @override
  String get tapToRestock => 'স্টক বাড়াতে ট্যাপ করুন';

  @override
  String get recentBills => 'সাম্প্রতিক বিল';

  @override
  String get reversal => 'রিভার্সাল';

  @override
  String get reverseBill => 'বিল রিভার্স করুন';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo রিভার্স করবেন?';
  }

  @override
  String get reverseBillBody =>
      'এটি একটি রিভার্সাল এন্ট্রি তৈরি করবে, স্টক ফিরিয়ে দেবে এবং খাতা আপডেট করবে।';

  @override
  String get reverse => 'রিভার্স করুন';

  @override
  String get chooseYourLanguage => 'আপনার ভাষা বাছুন';

  @override
  String get speakYourShopName => 'দোকানের নাম বলুন';

  @override
  String get heardShopName => 'শোনা দোকানের নাম';

  @override
  String get speakYourFirstBill => 'প্রথম বিল বলুন';

  @override
  String get firstBillExample => 'উদাহরণ: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'শুরু করুন';

  @override
  String get shopDetails => 'দোকানের তথ্য';

  @override
  String get shopName => 'দোকানের নাম';

  @override
  String get saveShopName => 'নাম সেভ করুন';

  @override
  String get shopNameSaved => 'দোকানের নাম সেভ হয়েছে।';

  @override
  String get language => 'ভাষা';

  @override
  String get voiceDemoTools => 'ভয়েস ও ডেমো টুল';

  @override
  String get testTooNoisy => 'টেস্ট: বেশি শব্দ';

  @override
  String get testAskMissingPrice => 'টেস্ট: দাম জিজ্ঞাসা';

  @override
  String get testNoInternet => 'টেস্ট: ইন্টারনেট নেই';

  @override
  String get testMicDenied => 'টেস্ট: মাইক অনুমতি নেই';

  @override
  String get openFirstRunSetup => 'প্রথম সেটআপ খুলুন';

  @override
  String get resetDemoData => 'ডেমো ডেটা রিসেট করুন';

  @override
  String get resetDemoDataBody =>
      'এতে ডিফল্ট শ্রী গণেশ কিরানার পণ্য, গ্রাহক, বিল ও খরচ ফিরে আসবে।';

  @override
  String get demoDataReset => 'ডেমো ডেটা রিসেট হয়েছে।';

  @override
  String get catShop => 'দোকান';

  @override
  String get catDelivery => 'ডেলিভারি';

  @override
  String get catPackaging => 'প্যাকিং';

  @override
  String get catWages => 'মজুরি';

  @override
  String get catUtility => 'বিদ্যুৎ/জল';

  @override
  String get prodAata => 'আটা';

  @override
  String get prodToorDal => 'অড়হর ডাল';

  @override
  String get prodJeera => 'জিরে';

  @override
  String get prodCheeni => 'চিনি';

  @override
  String get prodTel => 'তেল';

  @override
  String get prodMoongDal => 'মুগ ডাল';

  @override
  String get expTransportTempo => 'ভাড়া / টেম্পো';

  @override
  String get expChaiSnacks => 'চা ও জলখাবার';

  @override
  String get expCarryBags => 'ব্যাগ';

  @override
  String get whatIsPrice => 'দাম কত?';

  @override
  String orChoice(String a, String b) {
    return '$a না $b?';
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
