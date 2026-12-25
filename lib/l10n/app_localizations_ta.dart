// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'திஜோரி';

  @override
  String get navCounter => 'கவுண்டர்';

  @override
  String get navStock => 'இருப்பு';

  @override
  String get navKhata => 'கணக்கு';

  @override
  String get navHisaab => 'வரவு செலவு';

  @override
  String get demo => 'டெமோ';

  @override
  String get demoTrial => 'சோதனை · டெமோ';

  @override
  String get demoShopName => 'ஸ்ரீ கணேஷ் கிரானா';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get cancel => 'ரத்து';

  @override
  String get save => 'சேமி';

  @override
  String get edit => 'திருத்து';

  @override
  String get remove => 'நீக்கு';

  @override
  String get update => 'புதுப்பி';

  @override
  String get reset => 'மீட்டமை';

  @override
  String get stop => 'நிறுத்து';

  @override
  String get send => 'அனுப்பு';

  @override
  String get continueLabel => 'தொடர்';

  @override
  String get total => 'மொத்தம்';

  @override
  String get offline => 'ஆஃப்லைன்';

  @override
  String get todaysSales => 'இன்றைய விற்பனை';

  @override
  String get counterActive => 'கவுண்டர் இயக்கம்';

  @override
  String draftBillItems(int count) {
    return 'வரைவு பில் · $count பொருட்கள்';
  }

  @override
  String get speakToCreateBill => 'பில் போட பேசுங்கள்';

  @override
  String get orEnterManually => 'அல்லது கைமுறையாக உள்ளிடவும்';

  @override
  String get createBill => 'பில் உருவாக்கு';

  @override
  String get addNewStock => 'புதிய இருப்பு சேர்';

  @override
  String get todaysSummary => 'இன்றைய சுருக்கம்';

  @override
  String get enterBillManually => 'கைமுறையாக பில் உள்ளிடவும்';

  @override
  String get noInternetManualEntry => 'இணையம் இல்லை · கைமுறை பதிவு';

  @override
  String get tapToAddFromStock => 'இருப்பிலிருந்து சேர்க்க தட்டவும்';

  @override
  String get addNewItem => 'புதிய பொருள் சேர்';

  @override
  String get itemNameHint => 'பொருள் பெயர் (எ.கா., சர்க்கரை)';

  @override
  String get quantityHint => 'அளவு (2 kg)';

  @override
  String get amountHint => 'தொகை (₹90)';

  @override
  String get addItem => 'பொருள் சேர்';

  @override
  String get enterItemNameError => 'பொருள் பெயரை உள்ளிடவும்';

  @override
  String get enterValidQtyError => 'சரியான அளவை உள்ளிடவும் (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'சரியான தொகையை உள்ளிடவும் (90)';

  @override
  String get confirmBill => 'பில் உறுதி செய்';

  @override
  String get oneQuestionLeft => 'ஒரு கேள்வி மீதம்';

  @override
  String questionsLeft(int count) {
    return '$count கேள்விகள் மீதம்';
  }

  @override
  String get noItemsInBill => 'இந்த பில்லில் பொருட்கள் இல்லை.';

  @override
  String get addItemsManually => 'கைமுறையாக சேர்';

  @override
  String get cash => 'ரொக்கம்';

  @override
  String get upi => 'யுபிஐ';

  @override
  String get udhaar => 'கடன்';

  @override
  String get cashReceived => 'பெற்ற ரொக்கம்';

  @override
  String get changeToReturn => 'மீதித் தொகை';

  @override
  String get chooseCustomer => 'வாடிக்கையாளரைத் தேர்வு செய்';

  @override
  String get selectCustomerForUdhaar =>
      'கடனுக்கு வாடிக்கையாளரைத் தேர்ந்தெடுக்கவும்';

  @override
  String dueAmount(String amount) {
    return 'பாக்கி $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'கணக்கில் $amount சேர்க்கப்படும்';
  }

  @override
  String get saving => 'சேமிக்கப்படுகிறது...';

  @override
  String get yesSaveBill => 'ஆம், பில் சேமி';

  @override
  String editItemTitle(String name) {
    return '$name திருத்து';
  }

  @override
  String ratePerUnit(String unit) {
    return 'விலை / $unit (₹)';
  }

  @override
  String get vaultLocked => 'திஜோரி பூட்டப்பட்டது';

  @override
  String get billSaved => 'பில் சேமிக்கப்பட்டது';

  @override
  String get billReversed => 'பில் ரத்து செய்யப்பட்டது';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count பொருள் · ரொக்கம் $cash · மீதி $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count பொருள் · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'வாட்ஸ்அப்பில் அனுப்பு';

  @override
  String get print => 'அச்சிடு';

  @override
  String get nextBill => 'அடுத்த பில்';

  @override
  String get tooNoisy => 'அதிக சத்தம்';

  @override
  String get thinking => 'யோசிக்கிறது...';

  @override
  String get priceNotFound => 'விலை கிடைக்கவில்லை';

  @override
  String get needsAnswer => 'பதில் தேவை';

  @override
  String get done => 'முடிந்தது';

  @override
  String get listening => 'கேட்கிறது...';

  @override
  String get newBill => 'புதிய பில்';

  @override
  String newBillItems(int count) {
    return 'புதிய பில் · $count பொருட்கள்';
  }

  @override
  String get voicePromptHint =>
      'பேசுங்கள் அல்லது தட்டவும்:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'மீண்டும் சொல்லுங்கள்';

  @override
  String get couldNotHearClearly => 'கடைசி பொருள் தெளிவாகக் கேட்கவில்லை';

  @override
  String get simulatedVoiceInput => 'டெமோ குரல் உள்ளீடு';

  @override
  String get typeTranscriptHint => 'உரையைத் தட்டச்சு செய்க (2 kilo aata)';

  @override
  String get micIsOff => 'மைக் ஆஃப்';

  @override
  String get turnOnMicrophone => 'மைக்கை ஆன் செய்';

  @override
  String get micPermissionBody => 'குரலில் பில் உருவாக்க மைக் அனுமதி தேவை.';

  @override
  String get enterManually => 'கைமுறையாக உள்ளிடு';

  @override
  String get noInternet => 'இணையம் இல்லை';

  @override
  String get noInternetVoiceBody =>
      'நேரலை குரலுக்கு இணையம் தேவை. இப்போது கைமுறையாக பில் போடலாம்.';

  @override
  String get tryVoiceAgain => 'மீண்டும் பேசுங்கள்';

  @override
  String get newStock => 'புதிய இருப்பு';

  @override
  String get searchItemsHint => 'பொருட்களைத் தேடு...';

  @override
  String get runningLow => 'குறைவான இருப்பு';

  @override
  String itemCount(int count) {
    return '$count பொருட்கள்';
  }

  @override
  String leftQty(String qty) {
    return '$qty மீதம்';
  }

  @override
  String get order => 'ஆர்டர்';

  @override
  String get allItems => 'அனைத்து பொருட்கள்';

  @override
  String get noMatchingStock => 'பொருத்தமான இருப்பு இல்லை.';

  @override
  String get createOrderList => 'ஆர்டர் பட்டியல் உருவாக்கு';

  @override
  String get addProduct => 'பொருள் சேர்';

  @override
  String get productName => 'பொருள் பெயர்';

  @override
  String get unit => 'அலகு';

  @override
  String get unitWeightLabel => 'கிலோ / கிராம் (kg/g)';

  @override
  String get unitVolumeLabel => 'லிட்டர் / மி.லி (L/mL)';

  @override
  String get unitCountLabel => 'எண்ணிக்கை (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'விற்பனை விலை / $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'கொள்முதல் விலை / $unit (₹, விருப்பம்)';
  }

  @override
  String get supplierBillPhoto => 'சப்ளையர் பில் புகைப்படம்';

  @override
  String itemsTapToEdit(int count) {
    return '$count பொருள் · திருத்த தட்டவும்';
  }

  @override
  String get noItemsScanned => 'இன்னும் ஸ்கேன் செய்யவில்லை.';

  @override
  String get scanDemoBill => 'டெமோ பில் #418 ஸ்கேன் செய்';

  @override
  String get speakToEditAnything => 'திருத்த பேசுங்கள்';

  @override
  String get adding => 'சேர்க்கிறது...';

  @override
  String get yesAddToStock => 'ஆம், இருப்பில் சேர்';

  @override
  String addedToStockMsg(int count) {
    return '$count பொருட்கள் இருப்பில் சேர்க்கப்பட்டன.';
  }

  @override
  String get couldNotReadBillPhoto => 'பில் புகைப்படத்தைப் படிக்க முடியவில்லை.';

  @override
  String get addCredit => 'கடன் சேர்';

  @override
  String get totalDue => 'மொத்த பாக்கி';

  @override
  String customerCount(int count) {
    return '$count வாடிக்கையாளர்கள்';
  }

  @override
  String get noCustomersYet => 'இன்னும் வாடிக்கையாளர்கள் இல்லை.';

  @override
  String get settled => 'தீர்க்கப்பட்டது';

  @override
  String get remind => 'நினைவூட்டு';

  @override
  String get recordPayment => 'பணம் வரவு';

  @override
  String get addCreditUdhaar => 'கடன் சேர்';

  @override
  String get customerName => 'வாடிக்கையாளர் பெயர்';

  @override
  String get amountLabel => 'தொகை (₹)';

  @override
  String get noteOptional => 'குறிப்பு (விருப்பம்)';

  @override
  String get addUdhaarByVoiceDemo => 'குரலில் கடன் சேர் (டெமோ)';

  @override
  String get expenses => 'செலவுகள்';

  @override
  String get addExpense => 'செலவு சேர்';

  @override
  String get whatDidYouSpendOn => 'எதற்காக செலவு?';

  @override
  String get category => 'வகை';

  @override
  String get totalExpenses => 'மொத்த செலவு';

  @override
  String get noExpensesYet => 'இன்னும் செலவுகள் இல்லை.';

  @override
  String get listen => 'கேள்';

  @override
  String get totalSales => 'மொத்த விற்பனை';

  @override
  String get tapToAddOrView => 'சேர்க்க / பார்க்க தட்டவும்';

  @override
  String get estimatedProfit => 'மதிப்பிடப்பட்ட லாபம்';

  @override
  String get profit => 'லாபம்';

  @override
  String get someCostPricesMissing => 'சில கொள்முதல் விலைகள் இல்லை';

  @override
  String get attentionLowStock => 'கவனம் · குறைவான இருப்பு';

  @override
  String get tapToRestock => 'இருப்பு சேர்க்க தட்டவும்';

  @override
  String get recentBills => 'சமீபத்திய பில்கள்';

  @override
  String get reversal => 'ரத்து';

  @override
  String get reverseBill => 'பில் ரத்து செய்';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo ரத்து செய்யவா?';
  }

  @override
  String get reverseBillBody =>
      'இது எதிர் பதிவை உருவாக்கி இருப்பையும் கணக்கையும் மீட்டமைக்கும்.';

  @override
  String get reverse => 'ரத்து செய்';

  @override
  String get chooseYourLanguage => 'மொழியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get speakYourShopName => 'கடை பெயரைச் சொல்லுங்கள்';

  @override
  String get heardShopName => 'கேட்ட கடை பெயர்';

  @override
  String get speakYourFirstBill => 'முதல் பில்லைச் சொல்லுங்கள்';

  @override
  String get firstBillExample => 'உதாரணம்: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'தொடங்கு';

  @override
  String get shopDetails => 'கடை விவரம்';

  @override
  String get shopName => 'கடை பெயர்';

  @override
  String get saveShopName => 'பெயரைச் சேமி';

  @override
  String get shopNameSaved => 'கடை பெயர் சேமிக்கப்பட்டது.';

  @override
  String get language => 'மொழி';

  @override
  String get voiceDemoTools => 'குரல் & டெமோ கருவிகள்';

  @override
  String get testTooNoisy => 'சோதனை: அதிக சத்தம்';

  @override
  String get testAskMissingPrice => 'சோதனை: விலை கேள்';

  @override
  String get testNoInternet => 'சோதனை: இணையம் இல்லை';

  @override
  String get testMicDenied => 'சோதனை: மைக் அனுமதி இல்லை';

  @override
  String get openFirstRunSetup => 'முதல் அமைப்பைத் திற';

  @override
  String get resetDemoData => 'டெமோ தரவை மீட்டமை';

  @override
  String get resetDemoDataBody =>
      'ஸ்ரீ கணேஷ் கிரானாவின் இயல்புநிலை தரவு மீண்டும் ஏற்றப்படும்.';

  @override
  String get demoDataReset => 'டெமோ தரவு மீட்டமைக்கப்பட்டது.';

  @override
  String get catShop => 'கடை';

  @override
  String get catDelivery => 'டெலிவரி';

  @override
  String get catPackaging => 'பேக்கிங்';

  @override
  String get catWages => 'கூலி';

  @override
  String get catUtility => 'மின்/நீர்';

  @override
  String get prodAata => 'கோதுமை மாவு';

  @override
  String get prodToorDal => 'துவரம் பருப்பு';

  @override
  String get prodJeera => 'சீரகம்';

  @override
  String get prodCheeni => 'சர்க்கரை';

  @override
  String get prodTel => 'எண்ணெய்';

  @override
  String get prodMoongDal => 'பாசிப் பருப்பு';

  @override
  String get expTransportTempo => 'போக்குவரத்து / டெம்போ';

  @override
  String get expChaiSnacks => 'டீ & சிற்றுண்டி';

  @override
  String get expCarryBags => 'பைகள்';

  @override
  String get whatIsPrice => 'விலை என்ன?';

  @override
  String orChoice(String a, String b) {
    return '$a அல்லது $b?';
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
