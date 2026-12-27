// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'തിജോരി';

  @override
  String get navCounter => 'കൗണ്ടർ';

  @override
  String get navStock => 'സ്റ്റോക്ക്';

  @override
  String get navKhata => 'കണക്ക്';

  @override
  String get navHisaab => 'വരവ് ചെലവ്';

  @override
  String get demo => 'ഡെമോ';

  @override
  String get demoTrial => 'ട്രയൽ · ഡെമോ';

  @override
  String get demoShopName => 'ശ്രീ ഗണേഷ് കിരാന';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get cancel => 'റദ്ദാക്കുക';

  @override
  String get save => 'സേവ് ചെയ്യുക';

  @override
  String get edit => 'തിരുത്തുക';

  @override
  String get remove => 'നീക്കുക';

  @override
  String get update => 'അപ്ഡേറ്റ്';

  @override
  String get reset => 'റീസെറ്റ്';

  @override
  String get stop => 'നിർത്തുക';

  @override
  String get send => 'അയയ്ക്കുക';

  @override
  String get continueLabel => 'തുടരുക';

  @override
  String get total => 'ആകെ';

  @override
  String get offline => 'ഓഫ്‌ലൈൻ';

  @override
  String get todaysSales => 'ഇന്നത്തെ വിൽപ്പന';

  @override
  String get counterActive => 'കൗണ്ടർ സജീവം';

  @override
  String draftBillItems(int count) {
    return 'ഡ്രാഫ്റ്റ് ബിൽ · $count ഇനം';
  }

  @override
  String get speakToCreateBill => 'ബിൽ ഇടാൻ സംസാരിക്കുക';

  @override
  String get orEnterManually => 'അല്ലെങ്കിൽ നേരിട്ട് നൽകുക';

  @override
  String get createBill => 'ബിൽ ഉണ്ടാക്കുക';

  @override
  String get addNewStock => 'പുതിയ സ്റ്റോക്ക് ചേർക്കുക';

  @override
  String get todaysSummary => 'ഇന്നത്തെ സംഗ്രഹം';

  @override
  String get enterBillManually => 'ബിൽ നേരിട്ട് നൽകുക';

  @override
  String get noInternetManualEntry => 'ഇന്റർനെറ്റ് ഇല്ല · നേരിട്ട് നൽകുക';

  @override
  String get tapToAddFromStock => 'സ്റ്റോക്കിൽ നിന്ന് ചേർക്കാൻ ടാപ്പ്';

  @override
  String get addNewItem => 'പുതിയ ഇനം ചേർക്കുക';

  @override
  String get itemNameHint => 'ഇനത്തിന്റെ പേര് (ഉദാ., പഞ്ചസാര)';

  @override
  String get quantityHint => 'അളവ് (2 kg)';

  @override
  String get amountHint => 'തുക (₹90)';

  @override
  String get addItem => 'ചേർക്കുക';

  @override
  String get enterItemNameError => 'പേര് നൽകുക';

  @override
  String get enterValidQtyError => 'ശരിയായ അളവ് നൽകുക (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'ശരിയായ തുക നൽകുക (90)';

  @override
  String get confirmBill => 'ബിൽ ഉറപ്പിക്കുക';

  @override
  String get oneQuestionLeft => 'ഒരു ചോദ്യം ബാക്കി';

  @override
  String questionsLeft(int count) {
    return '$count ചോദ്യങ്ങൾ ബാക്കി';
  }

  @override
  String get noItemsInBill => 'ഈ ബില്ലിൽ ഇനങ്ങൾ ഇല്ല.';

  @override
  String get addItemsManually => 'നേരിട്ട് ചേർക്കുക';

  @override
  String get cash => 'പണം';

  @override
  String get upi => 'യുപിഐ';

  @override
  String get udhaar => 'കടം';

  @override
  String get cashReceived => 'ലഭിച്ച പണം';

  @override
  String get changeToReturn => 'തിരികെ നൽകേണ്ടത്';

  @override
  String get chooseCustomer => 'ഉപഭോക്താവിനെ തിരഞ്ഞെടുക്കുക';

  @override
  String get selectCustomerForUdhaar => 'കടത്തിന് ഉപഭോക്താവിനെ തിരഞ്ഞെടുക്കുക';

  @override
  String dueAmount(String amount) {
    return 'ബാക്കി $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'കണക്കിൽ $amount ചേർക്കും';
  }

  @override
  String get saving => 'സേവ് ചെയ്യുന്നു...';

  @override
  String get yesSaveBill => 'അതെ, സേവ് ചെയ്യുക';

  @override
  String editItemTitle(String name) {
    return '$name തിരുത്തുക';
  }

  @override
  String ratePerUnit(String unit) {
    return 'വില / $unit (₹)';
  }

  @override
  String get vaultLocked => 'തിജോരി ലോക്കായി';

  @override
  String get billSaved => 'ബിൽ സേവ് ചെയ്തു';

  @override
  String get billReversed => 'ബിൽ റദ്ദാക്കി';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count ഇനം · പണം $cash · ബാക്കി $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count ഇനം · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'വാട്സാപ്പിൽ അയയ്ക്കുക';

  @override
  String get print => 'പ്രിന്റ്';

  @override
  String get nextBill => 'അടുത്ത ബിൽ';

  @override
  String get tooNoisy => 'അധികം ശബ്ദം';

  @override
  String get thinking => 'ആലോചിക്കുന്നു...';

  @override
  String get priceNotFound => 'വില കണ്ടെത്തിയില്ല';

  @override
  String get needsAnswer => 'മറുപടി വേണം';

  @override
  String get done => 'കഴിഞ്ഞു';

  @override
  String get listening => 'കേൾക്കുന്നു...';

  @override
  String get newBill => 'പുതിയ ബിൽ';

  @override
  String newBillItems(int count) {
    return 'പുതിയ ബിൽ · $count ഇനം';
  }

  @override
  String get voicePromptHint =>
      'പറയുക അല്ലെങ്കിൽ ടാപ്പ് ചെയ്യുക:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'വീണ്ടും പറയുക';

  @override
  String get couldNotHearClearly => 'അവസാന ഇനം വ്യക്തമായി കേട്ടില്ല';

  @override
  String get simulatedVoiceInput => 'ഡെമോ ശബ്ദ ഇൻപുട്ട്';

  @override
  String get typeTranscriptHint => 'വാക്യം ടൈപ്പ് ചെയ്യുക (2 kilo aata)';

  @override
  String get micIsOff => 'മൈക്ക് ഓഫ്';

  @override
  String get turnOnMicrophone => 'മൈക്ക് ഓൺ ചെയ്യുക';

  @override
  String get micPermissionBody => 'ശബ്ദത്തിലൂടെ ബിൽ ഇടാൻ മൈക്ക് അനുമതി വേണം.';

  @override
  String get enterManually => 'നേരിട്ട് നൽകുക';

  @override
  String get noInternet => 'ഇന്റർനെറ്റ് ഇല്ല';

  @override
  String get noInternetVoiceBody =>
      'ലൈവ് ശബ്ദത്തിന് ഇന്റർനെറ്റ് വേണം. ഇപ്പോൾ നേരിട്ട് ബിൽ ചെയ്യാം.';

  @override
  String get tryVoiceAgain => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get newStock => 'പുതിയ സ്റ്റോക്ക്';

  @override
  String get searchItemsHint => 'ഇനങ്ങൾ തിരയുക...';

  @override
  String get runningLow => 'കുറഞ്ഞ സ്റ്റോക്ക്';

  @override
  String itemCount(int count) {
    return '$count ഇനം';
  }

  @override
  String leftQty(String qty) {
    return '$qty ബാക്കി';
  }

  @override
  String get order => 'ഓർഡർ';

  @override
  String get allItems => 'എല്ലാ ഇനങ്ങളും';

  @override
  String get noMatchingStock => 'സ്റ്റോക്ക് കണ്ടെത്തിയില്ല.';

  @override
  String get createOrderList => 'ഓർഡർ ലിസ്റ്റ്';

  @override
  String get addProduct => 'ഇനം ചേർക്കുക';

  @override
  String get productName => 'ഇനത്തിന്റെ പേര്';

  @override
  String get unit => 'യൂണിറ്റ്';

  @override
  String get unitWeightLabel => 'കിലോ / ഗ്രാം (kg/g)';

  @override
  String get unitVolumeLabel => 'ലിറ്റർ / മി.ലി (L/mL)';

  @override
  String get unitCountLabel => 'പീസ് (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'വിൽപ്പന വില / $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'വാങ്ങിയ വില / $unit (₹, ഐച്ഛികം)';
  }

  @override
  String get supplierBillPhoto => 'സപ്ലയർ ബിൽ ഫോട്ടോ';

  @override
  String itemsTapToEdit(int count) {
    return '$count ഇനം · തിരുത്താൻ ടാപ്പ്';
  }

  @override
  String get noItemsScanned => 'സ്കാൻ ചെയ്തിട്ടില്ല.';

  @override
  String get scanDemoBill => 'ഡെമോ ബിൽ #418 സ്കാൻ';

  @override
  String get speakToEditAnything => 'തിരുത്താൻ പറയുക';

  @override
  String get adding => 'ചേർക്കുന്നു...';

  @override
  String get yesAddToStock => 'അതെ, സ്റ്റോക്കിൽ ചേർക്കുക';

  @override
  String addedToStockMsg(int count) {
    return '$count ഇനങ്ങൾ സ്റ്റോക്കിൽ ചേർത്തു.';
  }

  @override
  String get couldNotReadBillPhoto => 'ബിൽ ഫോട്ടോ വായിക്കാൻ കഴിഞ്ഞില്ല.';

  @override
  String get addCredit => 'കടം ചേർക്കുക';

  @override
  String get totalDue => 'ആകെ ബാക്കി';

  @override
  String customerCount(int count) {
    return '$count ഉപഭോക്താക്കൾ';
  }

  @override
  String get noCustomersYet => 'ഉപഭോക്താക്കൾ ഇല്ല.';

  @override
  String get settled => 'തീർന്നു';

  @override
  String get remind => 'ഓർമ്മിപ്പിക്കുക';

  @override
  String get recordPayment => 'വരവ് രേഖപ്പെടുത്തുക';

  @override
  String get addCreditUdhaar => 'കടം ചേർക്കുക';

  @override
  String get customerName => 'ഉപഭോക്താവിന്റെ പേര്';

  @override
  String get amountLabel => 'തുക (₹)';

  @override
  String get noteOptional => 'കുറിപ്പ് (ഐച്ഛികം)';

  @override
  String get addUdhaarByVoiceDemo => 'ശബ്ദത്തിൽ കടം ചേർക്കുക (ഡെമോ)';

  @override
  String get expenses => 'ചെലവുകൾ';

  @override
  String get addExpense => 'ചെലവ് ചേർക്കുക';

  @override
  String get whatDidYouSpendOn => 'എന്തിനാണ് ചെലവ്?';

  @override
  String get category => 'വിഭാഗം';

  @override
  String get totalExpenses => 'ആകെ ചെലവ്';

  @override
  String get noExpensesYet => 'ചെലവുകൾ രേഖപ്പെടുത്തിയിട്ടില്ല.';

  @override
  String get listen => 'കേൾക്കുക';

  @override
  String get totalSales => 'ആകെ വിൽപ്പന';

  @override
  String get tapToAddOrView => 'ചേർക്കാൻ / കാണാൻ ടാപ്പ്';

  @override
  String get estimatedProfit => 'ഏകദേശ ലാഭം';

  @override
  String get profit => 'ലാഭം';

  @override
  String get someCostPricesMissing => 'ചില വാങ്ങിയ വിലകൾ ഇല്ല';

  @override
  String get attentionLowStock => 'ശ്രദ്ധിക്കുക · കുറഞ്ഞ സ്റ്റോക്ക്';

  @override
  String get tapToRestock => 'സ്റ്റോക്ക് നിറയ്ക്കാൻ ടാപ്പ്';

  @override
  String get recentBills => 'സമീപകാല ബില്ലുകൾ';

  @override
  String get reversal => 'റിവേഴ്സൽ';

  @override
  String get reverseBill => 'ബിൽ റിവേഴ്സ്';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo റിവേഴ്സ് ചെയ്യണോ?';
  }

  @override
  String get reverseBillBody =>
      'ഇത് റിവേഴ്സൽ രേഖ സൃഷ്ടിച്ച് സ്റ്റോക്കും കണക്കും പുനഃസ്ഥാപിക്കും.';

  @override
  String get reverse => 'റിവേഴ്സ്';

  @override
  String get chooseYourLanguage => 'ഭാഷ തിരഞ്ഞെടുക്കുക';

  @override
  String get speakYourShopName => 'കടയുടെ പേര് പറയുക';

  @override
  String get heardShopName => 'കേട്ട കടയുടെ പേര്';

  @override
  String get speakYourFirstBill => 'ആദ്യ ബിൽ പറയുക';

  @override
  String get firstBillExample => 'ഉദാഹരണം: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'തുടങ്ങുക';

  @override
  String get shopDetails => 'കട വിവരങ്ങൾ';

  @override
  String get shopName => 'കടയുടെ പേര്';

  @override
  String get saveShopName => 'പേര് സേവ്';

  @override
  String get shopNameSaved => 'കടയുടെ പേര് സേവ് ചെയ്തു.';

  @override
  String get language => 'ഭാഷ';

  @override
  String get voiceDemoTools => 'ശബ്ദ & ഡെമോ ടൂളുകൾ';

  @override
  String get testTooNoisy => 'ടെസ്റ്റ്: അധികം ശബ്ദം';

  @override
  String get testAskMissingPrice => 'ടെസ്റ്റ്: വില ചോദിക്കുക';

  @override
  String get testNoInternet => 'ടെസ്റ്റ്: ഇന്റർനെറ്റ് ഇല്ല';

  @override
  String get testMicDenied => 'ടെസ്റ്റ്: മൈക്ക് അനുമതി ഇല്ല';

  @override
  String get openFirstRunSetup => 'ആദ്യ സെറ്റപ്പ് തുറക്കുക';

  @override
  String get resetDemoData => 'ഡെമോ ഡാറ്റ റീസെറ്റ്';

  @override
  String get resetDemoDataBody =>
      'ശ്രീ ഗണേഷ് കിരാനയിലെ ഡിഫോൾട്ട് ഡാറ്റ തിരിച്ചുവരും.';

  @override
  String get demoDataReset => 'ഡെമോ ഡാറ്റ റീസെറ്റ് ചെയ്തു.';

  @override
  String get catShop => 'കട';

  @override
  String get catDelivery => 'ഡെലിവറി';

  @override
  String get catPackaging => 'പാക്കിംഗ്';

  @override
  String get catWages => 'കൂലി';

  @override
  String get catUtility => 'വൈദ്യുതി/വെള്ളം';

  @override
  String get prodAata => 'ഗോതമ്പ് പൊടി';

  @override
  String get prodToorDal => 'തുവര പരിപ്പ്';

  @override
  String get prodJeera => 'ജീരകം';

  @override
  String get prodCheeni => 'പഞ്ചസാര';

  @override
  String get prodTel => 'എണ്ണ';

  @override
  String get prodMoongDal => 'ചെറുപയർ പരിപ്പ്';

  @override
  String get expTransportTempo => 'ഗതാഗതം / ടെമ്പോ';

  @override
  String get expChaiSnacks => 'ചായ & പലഹാരം';

  @override
  String get expCarryBags => 'സഞ്ചികൾ';

  @override
  String get whatIsPrice => 'വില എത്ര?';

  @override
  String orChoice(String a, String b) {
    return '$a അല്ലെങ്കിൽ $b?';
  }

  @override
  String get todaysBills => 'ഇന്നത്തെ ബില്ലുകൾ';

  @override
  String get totalBilledToday => 'ഇന്നത്തെ ആകെ ബിൽ';

  @override
  String get all => 'എല്ലാം';

  @override
  String get noBillsYet => 'ഇതുവരെ ബില്ലുകൾ ഇല്ല.';

  @override
  String get delete => 'നീക്കം ചെയ്യുക';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo നീക്കം ചെയ്യണോ?';
  }

  @override
  String get deleteBillBody =>
      'ഇത് ബിൽ റദ്ദാക്കി സ്റ്റോക്ക് തിരികെ കൊണ്ടുവന്ന് ഇന്നത്തെ ആകെ പുതുക്കും.';

  @override
  String get yesDelete => 'അതെ, നീക്കം ചെയ്യുക';

  @override
  String get billDeleted => 'ബിൽ റദ്ദാക്കി സ്റ്റോക്ക് തിരികെ എത്തി.';

  @override
  String get paymentMethod => 'പേയ്‌മെന്റ് രീതി';

  @override
  String get itemsTapToUpdate => 'സാധനങ്ങൾ (മാറ്റാൻ − അല്ലെങ്കിൽ + അമർത്തുക)';

  @override
  String get updatedTotal => 'പുതിയ ആകെ';

  @override
  String get saveChanges => 'മാറ്റങ്ങൾ സേവ് ചെയ്യുക';

  @override
  String get billUpdated => 'ബിൽ അപ്‌ഡേറ്റ് ചെയ്തു.';

  @override
  String get orderList => 'ഓർഡർ ലിസ്റ്റ്';

  @override
  String lowStockCount(int count) {
    return '$count കുറഞ്ഞ സ്റ്റോക്ക്';
  }

  @override
  String get addItemManually => 'കൈകൊണ്ട് സാധനം ചേർക്കുക';

  @override
  String get addToList => 'ലിസ്റ്റിൽ ചേർക്കുക';

  @override
  String get speakToAddMore => 'കൂടുതൽ ചേർക്കാൻ സംസാരിക്കുക';

  @override
  String get orderListReady => 'വാട്ട്‌സ്ആപ്പിൽ അയക്കാൻ ഓർഡർ ലിസ്റ്റ് തയ്യാർ';

  @override
  String get backToStock => 'സ്റ്റോക്കിലേക്ക് മടങ്ങുക';

  @override
  String get noOrderItems => 'ഓർഡർ ലിസ്റ്റിൽ ഇതുവരെ ഒന്നുമില്ല.';

  @override
  String get customerLedger => 'ഉപഭോക്തൃ ഖാത';

  @override
  String get sendReminder => 'ഓർമ്മപ്പെടുത്തൽ അയക്കുക';

  @override
  String get history => 'ചരിത്രം';

  @override
  String get noLedgerHistory => 'ഇതുവരെ ഇടപാടുകൾ ഇല്ല.';

  @override
  String get seeAllBills => 'എല്ലാ ബില്ലുകളും കാണുക';

  @override
  String get reversed => 'റദ്ദാക്കി';

  @override
  String get addCreditPlus => 'കടം ചേർക്കുക (+)';

  @override
  String get paymentMinus => 'പേയ്‌മെന്റ് (−)';

  @override
  String get navProfile => 'പ്രൊഫൈൽ';

  @override
  String get signInTitle => 'നിങ്ങളുടെ കടയിൽ സൈൻ ഇൻ ചെയ്യുക';

  @override
  String get signInSubtitle =>
      'മൊബൈൽ നമ്പർ നൽകുക. പഴയ ഉടമകൾ നേരിട്ട് കടയിലേക്ക് പോകും.';

  @override
  String get mobileNumber => 'മൊബൈൽ നമ്പർ';

  @override
  String get sendOtp => 'OTP അയക്കുക';

  @override
  String get resendOtp => 'വീണ്ടും OTP അയക്കുക';

  @override
  String get enterOtp => '4 അക്ക OTP നൽകുക';

  @override
  String get otpSentTo => 'ഡെമോ OTP: 4821';

  @override
  String get verifyAndContinue => 'പരിശോധിച്ച് തുടരുക';

  @override
  String get privacyFooter => 'നിങ്ങളുടെ കടയുടെ ഡാറ്റ ഫോണിൽ സുരക്ഷിതമാണ്';

  @override
  String get createYourStore => 'നിങ്ങളുടെ കട ഉണ്ടാക്കുക';

  @override
  String get addOneOrMoreStores => 'ഒന്നോ അതിലധികമോ കടകൾ ചേർക്കുക';

  @override
  String get storeName => 'കടയുടെ പേര്';

  @override
  String get storeType => 'കടയുടെ തരം';

  @override
  String get areaOrCity => 'സ്ഥലം / നഗരം';

  @override
  String get addStarterItems => 'ഡെമോ തുടക്ക സാധനങ്ങൾ ചേർക്കുക';

  @override
  String get addStoreToList => 'ലിസ്റ്റിൽ കട ചേർക്കുക';

  @override
  String get yourStoresTapToSelect =>
      'നിങ്ങളുടെ കടകൾ · തിരഞ്ഞെടുക്കാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String storeCount(int count) {
    return '$count കടകൾ';
  }

  @override
  String openStore(String name) {
    return '$name തുറക്കുക';
  }

  @override
  String get storeKirana => 'പലചരക്ക്';

  @override
  String get storeStationery => 'സ്റ്റേഷനറി';

  @override
  String get storeGeneral => 'ജനറൽ';

  @override
  String get storeMedical => 'മെഡിക്കൽ';

  @override
  String get myStores => 'എന്റെ കടകൾ';

  @override
  String get addStore => 'കട ചേർക്കുക';

  @override
  String get signOut => 'സൈൻ ഔട്ട്';

  @override
  String get appLanguage => 'ആപ്പ് ഭാഷ';

  @override
  String get active => 'സജീവം';

  @override
  String advanceCredit(String amount) {
    return 'അഡ്വാൻസ് $amount';
  }

  @override
  String get custRameshPatel => 'രമേഷ് പട്ടേൽ';

  @override
  String get custMeenaShah => 'മീന ഷാ';

  @override
  String get custIqbalBhai => 'ഇഖ്ബാൽ ഭായ്';

  @override
  String get scenFullBill => '5-ഇനം ബിൽ (₹1,111)';

  @override
  String get scenUnclearQty => 'അവ്യക്ത അളവ് (ജീരകം)';

  @override
  String get scenUnknownItem => 'അജ്ഞാത സാധനം / വില ചോദിക്കുക';

  @override
  String get scenAskPriceReply => 'വില ഉത്തരം (സാബുദാന ₹95)';

  @override
  String get scenAddUdhaar => 'കടം ചേർക്കുക (രമേഷ് ₹200)';

  @override
  String get scenRecordPayment => 'പേയ്‌മെന്റ് (മീന ₹300)';

  @override
  String get scenRecordExpense => 'ചെലവ് (ചായ ₹50)';

  @override
  String get scenCheckLowStock => 'കുറഞ്ഞ സ്റ്റോക്ക് പരിശോധിക്കുക';
}
