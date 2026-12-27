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
  String get todaysBills => 'இன்றைய பில்கள்';

  @override
  String get totalBilledToday => 'இன்றைய மொத்த பில்';

  @override
  String get all => 'அனைத்தும்';

  @override
  String get noBillsYet => 'இன்னும் பில்கள் இல்லை.';

  @override
  String get delete => 'நீக்கு';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo நீக்கவா?';
  }

  @override
  String get deleteBillBody =>
      'இது பில்லை ரத்து செய்து, இருப்பை மீட்டெடுத்து இன்றைய மொத்தத்தை புதுப்பிக்கும்.';

  @override
  String get yesDelete => 'ஆம், நீக்கு';

  @override
  String get billDeleted =>
      'பில் ரத்து செய்யப்பட்டு இருப்பு மீட்டெடுக்கப்பட்டது.';

  @override
  String get paymentMethod => 'பணம் செலுத்தும் முறை';

  @override
  String get itemsTapToUpdate => 'பொருட்கள் (மாற்ற − அல்லது + அழுத்தவும்)';

  @override
  String get updatedTotal => 'புதிய மொத்தம்';

  @override
  String get saveChanges => 'மாற்றங்களை சேமி';

  @override
  String get billUpdated => 'பில் புதுப்பிக்கப்பட்டது.';

  @override
  String get orderList => 'ஆர்டர் பட்டியல்';

  @override
  String lowStockCount(int count) {
    return '$count குறைந்த இருப்பு';
  }

  @override
  String get addItemManually => 'கையால் பொருள் சேர்க்கவும்';

  @override
  String get addToList => 'பட்டியலில் சேர்';

  @override
  String get speakToAddMore => 'மேலும் சேர்க்க பேசவும்';

  @override
  String get orderListReady => 'வாட்ஸ்அப்பில் அனுப்ப ஆர்டர் பட்டியல் தயார்';

  @override
  String get backToStock => 'இருப்பிற்கு திரும்பு';

  @override
  String get noOrderItems => 'ஆர்டர் பட்டியலில் இன்னும் பொருள் இல்லை.';

  @override
  String get customerLedger => 'வாடிக்கையாளர் கணக்கு';

  @override
  String get sendReminder => 'நினைவூட்டல் அனுப்பு';

  @override
  String get history => 'வரலாறு';

  @override
  String get noLedgerHistory => 'இன்னும் பரிவர்த்தனை இல்லை.';

  @override
  String get seeAllBills => 'அனைத்து பில்களும்';

  @override
  String get reversed => 'ரத்து';

  @override
  String get addCreditPlus => 'கடன் சேர் (+)';

  @override
  String get paymentMinus => 'கட்டணம் (−)';

  @override
  String get navProfile => 'சுயவிவரம்';

  @override
  String get signInTitle => 'உங்கள் கடையில் உள்நுழையவும்';

  @override
  String get signInSubtitle =>
      'மொபைல் எண்ணை உள்ளிடவும். பழைய உரிமையாளர்கள் நேரடியாக கடைக்கு செல்வர்.';

  @override
  String get mobileNumber => 'மொபைல் எண்';

  @override
  String get sendOtp => 'OTP அனுப்பு';

  @override
  String get resendOtp => 'மீண்டும் OTP அனுப்பு';

  @override
  String get enterOtp => '4 இலக்க OTP உள்ளிடவும்';

  @override
  String get otpSentTo => 'டெமோ OTP: 4821';

  @override
  String get verifyAndContinue => 'சரிபார்த்து தொடரவும்';

  @override
  String get privacyFooter =>
      'உங்கள் கடைத் தரவு உங்கள் போனில் பாதுகாப்பாக இருக்கும்';

  @override
  String get createYourStore => 'உங்கள் கடையை உருவாக்கவும்';

  @override
  String get addOneOrMoreStores =>
      'ஒன்று அல்லது அதற்கு மேற்பட்ட கடைகளைச் சேர்க்கவும்';

  @override
  String get storeName => 'கடை பெயர்';

  @override
  String get storeType => 'கடை வகை';

  @override
  String get areaOrCity => 'பகுதி / நகரம்';

  @override
  String get addStarterItems => 'டெமோ தொடக்க பொருட்களைச் சேர்';

  @override
  String get addStoreToList => 'பட்டியலில் கடையைச் சேர்';

  @override
  String get yourStoresTapToSelect => 'உங்கள் கடைகள் · தேர்வு செய்ய தட்டவும்';

  @override
  String storeCount(int count) {
    return '$count கடைகள்';
  }

  @override
  String openStore(String name) {
    return '$name திற';
  }

  @override
  String get storeKirana => 'மளிகை';

  @override
  String get storeStationery => 'ஸ்டேஷனரி';

  @override
  String get storeGeneral => 'ஜெனரல்';

  @override
  String get storeMedical => 'மெடிக்கல்';

  @override
  String get myStores => 'என் கடைகள்';

  @override
  String get addStore => 'கடை சேர்';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get appLanguage => 'ஆப் மொழி';

  @override
  String get active => 'செயலில்';

  @override
  String advanceCredit(String amount) {
    return 'முன்பணம் $amount';
  }

  @override
  String get custRameshPatel => 'ரமேஷ் படேல்';

  @override
  String get custMeenaShah => 'மீனா ஷா';

  @override
  String get custIqbalBhai => 'இக்பால் பாய்';

  @override
  String get scenFullBill => '5-பொருள் பில் (₹1,111)';

  @override
  String get scenUnclearQty => 'தெளிவற்ற அளவு (சீரகம்)';

  @override
  String get scenUnknownItem => 'தெரியாத பொருள் / விலை கேள்';

  @override
  String get scenAskPriceReply => 'விலை பதில் (ஜவ்வரிசி ₹95)';

  @override
  String get scenAddUdhaar => 'கடன் சேர் (ரமேஷ் ₹200)';

  @override
  String get scenRecordPayment => 'கட்டணம் (மீனா ₹300)';

  @override
  String get scenRecordExpense => 'செலவு (டீ ₹50)';

  @override
  String get scenCheckLowStock => 'குறைந்த இருப்பு பார்';
}
