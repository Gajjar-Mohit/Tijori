// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'तिजोरी';

  @override
  String get navCounter => 'काउंटर';

  @override
  String get navStock => 'स्टॉक';

  @override
  String get navKhata => 'खाता';

  @override
  String get navHisaab => 'हिसाब';

  @override
  String get demo => 'डेमो';

  @override
  String get demoTrial => 'ट्रायल · डेमो';

  @override
  String get demoShopName => 'श्री गणेश किराना';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सेव करें';

  @override
  String get edit => 'बदलें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get update => 'अपडेट करें';

  @override
  String get reset => 'रीसेट करें';

  @override
  String get stop => 'रोकें';

  @override
  String get send => 'भेजें';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get total => 'कुल';

  @override
  String get offline => 'ऑफ़लाइन';

  @override
  String get todaysSales => 'आज की बिक्री';

  @override
  String get counterActive => 'काउंटर चालू';

  @override
  String draftBillItems(int count) {
    return 'ड्राफ्ट बिल · $count आइटम';
  }

  @override
  String get speakToCreateBill => 'बिल बनाने के लिए बोलें';

  @override
  String get orEnterManually => 'या हाथ से बिल डालें';

  @override
  String get createBill => 'बिल बनाएँ';

  @override
  String get addNewStock => 'नया स्टॉक जोड़ें';

  @override
  String get todaysSummary => 'आज का हिसाब';

  @override
  String get enterBillManually => 'हाथ से बिल डालें';

  @override
  String get noInternetManualEntry => 'इंटरनेट नहीं · हाथ से लिखें';

  @override
  String get tapToAddFromStock => 'स्टॉक से जोड़ने के लिए टैप करें';

  @override
  String get addNewItem => 'नया आइटम जोड़ें';

  @override
  String get itemNameHint => 'आइटम का नाम (जैसे, चीनी)';

  @override
  String get quantityHint => 'मात्रा (2 kg)';

  @override
  String get amountHint => 'रकम (₹90)';

  @override
  String get addItem => 'आइटम जोड़ें';

  @override
  String get enterItemNameError => 'आइटम का नाम लिखें';

  @override
  String get enterValidQtyError => 'सही मात्रा लिखें (जैसे 2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'सही रकम लिखें (जैसे 90)';

  @override
  String get confirmBill => 'बिल पक्का करें';

  @override
  String get oneQuestionLeft => 'एक सवाल बाकी';

  @override
  String questionsLeft(int count) {
    return '$count सवाल बाकी';
  }

  @override
  String get noItemsInBill => 'इस बिल में अभी कोई आइटम नहीं है।';

  @override
  String get addItemsManually => 'हाथ से आइटम जोड़ें';

  @override
  String get cash => 'नकद';

  @override
  String get upi => 'यूपीआई';

  @override
  String get udhaar => 'उधार';

  @override
  String get cashReceived => 'मिली नकद रकम';

  @override
  String get changeToReturn => 'लौटाने वाले पैसे';

  @override
  String get chooseCustomer => 'ग्राहक चुनें';

  @override
  String get selectCustomerForUdhaar => 'उधार के लिए ग्राहक चुनें';

  @override
  String dueAmount(String amount) {
    return 'बाकी $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'खाते में $amount जुड़ेगा';
  }

  @override
  String get saving => 'सेव हो रहा है...';

  @override
  String get yesSaveBill => 'हाँ, बिल सेव करें';

  @override
  String editItemTitle(String name) {
    return '$name बदलें';
  }

  @override
  String ratePerUnit(String unit) {
    return 'दर प्रति $unit (₹)';
  }

  @override
  String get vaultLocked => 'तिजोरी बंद';

  @override
  String get billSaved => 'बिल सेव हुआ';

  @override
  String get billReversed => 'बिल रद्द (रिवर्सल)';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count आइटम · नकद $cash · बाकी $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count आइटम · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'व्हाट्सएप पर भेजें';

  @override
  String get print => 'प्रिंट';

  @override
  String get nextBill => 'अगला बिल';

  @override
  String get tooNoisy => 'बहुत शोर है';

  @override
  String get thinking => 'सोच रहा है...';

  @override
  String get priceNotFound => 'भाव नहीं मिला';

  @override
  String get needsAnswer => 'जवाब चाहिए';

  @override
  String get done => 'हो गया';

  @override
  String get listening => 'सुन रहा है...';

  @override
  String get newBill => 'नया बिल';

  @override
  String newBillItems(int count) {
    return 'नया बिल · $count आइटम';
  }

  @override
  String get voicePromptHint =>
      'बोलें या नीचे टैप करें:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'कृपया दोहराएँ';

  @override
  String get couldNotHearClearly => 'आख़िरी आइटम साफ सुनाई नहीं दिया';

  @override
  String get simulatedVoiceInput => 'डेमो आवाज़ इनपुट';

  @override
  String get typeTranscriptHint => 'वाक्य लिखें (जैसे 2 kilo aata)';

  @override
  String get micIsOff => 'माइक बंद है';

  @override
  String get turnOnMicrophone => 'माइक चालू करें';

  @override
  String get micPermissionBody =>
      'बोलकर बिल बनाने के लिए तिजोरी को माइक की अनुमति चाहिए।';

  @override
  String get enterManually => 'हाथ से डालें';

  @override
  String get noInternet => 'इंटरनेट नहीं';

  @override
  String get noInternetVoiceBody =>
      'लाइव आवाज़ के लिए इंटरनेट चाहिए। अभी आप हाथ से बिल बना सकते हैं।';

  @override
  String get tryVoiceAgain => 'फिर से बोलें';

  @override
  String get newStock => 'नया स्टॉक';

  @override
  String get searchItemsHint => 'आइटम खोजें...';

  @override
  String get runningLow => 'कम स्टॉक';

  @override
  String itemCount(int count) {
    return '$count आइटम';
  }

  @override
  String leftQty(String qty) {
    return '$qty बचा';
  }

  @override
  String get order => 'ऑर्डर';

  @override
  String get allItems => 'सभी आइटम';

  @override
  String get noMatchingStock => 'कोई मिलता हुआ स्टॉक नहीं मिला।';

  @override
  String get createOrderList => 'ऑर्डर लिस्ट बनाएँ';

  @override
  String get addProduct => 'सामान जोड़ें';

  @override
  String get productName => 'सामान का नाम';

  @override
  String get unit => 'इकाई';

  @override
  String get unitWeightLabel => 'किलो / ग्राम (kg/g)';

  @override
  String get unitVolumeLabel => 'लीटर / मि.ली. (L/mL)';

  @override
  String get unitCountLabel => 'पीस (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'बिक्री दर प्रति $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'खरीद दर प्रति $unit (₹, वैकल्पिक)';
  }

  @override
  String get supplierBillPhoto => 'सप्लायर बिल फ़ोटो';

  @override
  String itemsTapToEdit(int count) {
    return '$count आइटम · बदलने के लिए टैप करें';
  }

  @override
  String get noItemsScanned => 'अभी कोई आइटम स्कैन नहीं हुआ।';

  @override
  String get scanDemoBill => 'डेमो बिल #418 स्कैन करें';

  @override
  String get speakToEditAnything => 'कुछ भी बदलने के लिए बोलें';

  @override
  String get adding => 'जोड़ रहा है...';

  @override
  String get yesAddToStock => 'हाँ, स्टॉक में जोड़ें';

  @override
  String addedToStockMsg(int count) {
    return '$count आइटम स्टॉक में जोड़े गए।';
  }

  @override
  String get couldNotReadBillPhoto => 'बिल फ़ोटो पढ़ी नहीं जा सकी।';

  @override
  String get addCredit => 'उधार जोड़ें';

  @override
  String get totalDue => 'कुल बाकी';

  @override
  String customerCount(int count) {
    return '$count ग्राहक';
  }

  @override
  String get noCustomersYet =>
      'अभी कोई ग्राहक नहीं है। खाता शुरू करने के लिए उधार जोड़ें।';

  @override
  String get settled => 'चुकता';

  @override
  String get remind => 'याद दिलाएँ';

  @override
  String get recordPayment => 'जमा लिखें';

  @override
  String get addCreditUdhaar => 'उधार जोड़ें';

  @override
  String get customerName => 'ग्राहक का नाम';

  @override
  String get amountLabel => 'रकम (₹)';

  @override
  String get noteOptional => 'नोट (वैकल्पिक)';

  @override
  String get addUdhaarByVoiceDemo => 'बोलकर उधार जोड़ें (डेमो)';

  @override
  String get expenses => 'खर्चे';

  @override
  String get addExpense => 'खर्च जोड़ें';

  @override
  String get whatDidYouSpendOn => 'किस पर खर्च हुआ?';

  @override
  String get category => 'श्रेणी';

  @override
  String get totalExpenses => 'कुल खर्च';

  @override
  String get noExpensesYet => 'अभी कोई खर्च नहीं लिखा गया।';

  @override
  String get listen => 'सुनें';

  @override
  String get totalSales => 'कुल बिक्री';

  @override
  String get tapToAddOrView => 'जोड़ने या देखने के लिए टैप करें';

  @override
  String get estimatedProfit => 'अनुमानित मुनाफ़ा';

  @override
  String get profit => 'मुनाफ़ा';

  @override
  String get someCostPricesMissing => 'कुछ खरीद दरें बाकी हैं';

  @override
  String get attentionLowStock => 'ध्यान दें · कम स्टॉक';

  @override
  String get tapToRestock => 'स्टॉक भरने के लिए टैप करें';

  @override
  String get recentBills => 'हाल के बिल';

  @override
  String get reversal => 'रिवर्सल';

  @override
  String get reverseBill => 'बिल रिवर्स करें';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo रिवर्स करें?';
  }

  @override
  String get reverseBillBody =>
      'इससे रिवर्सल एंट्री बनेगी, स्टॉक वापस जुड़ेगा और खाते में सुधार होगा। पुराना बिल कभी नहीं मिटता।';

  @override
  String get reverse => 'रिवर्स करें';

  @override
  String get chooseYourLanguage => 'अपनी भाषा चुनें';

  @override
  String get speakYourShopName => 'अपनी दुकान का नाम बोलें';

  @override
  String get heardShopName => 'सुना गया दुकान का नाम';

  @override
  String get speakYourFirstBill => 'अपना पहला बिल बोलें';

  @override
  String get firstBillExample => 'उदाहरण: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get shopDetails => 'दुकान की जानकारी';

  @override
  String get shopName => 'दुकान का नाम';

  @override
  String get saveShopName => 'नाम सेव करें';

  @override
  String get shopNameSaved => 'दुकान का नाम सेव हुआ।';

  @override
  String get language => 'भाषा';

  @override
  String get voiceDemoTools => 'आवाज़ और डेमो टूल';

  @override
  String get testTooNoisy => 'टेस्ट: बहुत शोर';

  @override
  String get testAskMissingPrice => 'टेस्ट: भाव पूछें';

  @override
  String get testNoInternet => 'टेस्ट: इंटरनेट नहीं';

  @override
  String get testMicDenied => 'टेस्ट: माइक अनुमति नहीं';

  @override
  String get openFirstRunSetup => 'पहला सेटअप खोलें';

  @override
  String get resetDemoData => 'डेमो डेटा रीसेट करें';

  @override
  String get resetDemoDataBody =>
      'इससे डिफ़ॉल्ट श्री गणेश किराना के सामान, ग्राहक, बिल और खर्चे वापस आ जाएँगे।';

  @override
  String get demoDataReset => 'डेमो डेटा रीसेट हुआ।';

  @override
  String get catShop => 'दुकान';

  @override
  String get catDelivery => 'डिलीवरी';

  @override
  String get catPackaging => 'पैकिंग';

  @override
  String get catWages => 'मज़दूरी';

  @override
  String get catUtility => 'बिजली/पानी';

  @override
  String get prodAata => 'आटा';

  @override
  String get prodToorDal => 'तुअर दाल';

  @override
  String get prodJeera => 'जीरा';

  @override
  String get prodCheeni => 'चीनी';

  @override
  String get prodTel => 'तेल';

  @override
  String get prodMoongDal => 'मूंग दाल';

  @override
  String get expTransportTempo => 'भाड़ा / टेम्पो';

  @override
  String get expChaiSnacks => 'चाय और नाश्ता';

  @override
  String get expCarryBags => 'थैलियाँ';

  @override
  String get whatIsPrice => 'क्या भाव है?';

  @override
  String orChoice(String a, String b) {
    return '$a या $b?';
  }

  @override
  String get todaysBills => 'आज के बिल';

  @override
  String get totalBilledToday => 'आज की कुल बिलिंग';

  @override
  String get all => 'सभी';

  @override
  String get noBillsYet => 'अभी कोई बिल नहीं है।';

  @override
  String get delete => 'हटाएँ';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo हटाएँ?';
  }

  @override
  String get deleteBillBody =>
      'इससे रिवर्सल एंट्री बनेगी, स्टॉक वापस जुड़ेगा और आज का कुल सुधरेगा।';

  @override
  String get yesDelete => 'हाँ, हटाएँ';

  @override
  String get billDeleted => 'बिल रिवर्स हुआ और स्टॉक वापस जुड़ा।';

  @override
  String get paymentMethod => 'भुगतान का तरीका';

  @override
  String get itemsTapToUpdate => 'आइटम (− या + से बदलें)';

  @override
  String get updatedTotal => 'नया कुल';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get billUpdated => 'बिल अपडेट हुआ।';

  @override
  String get orderList => 'ऑर्डर लिस्ट';

  @override
  String lowStockCount(int count) {
    return '$count कम स्टॉक';
  }

  @override
  String get addItemManually => 'हाथ से आइटम जोड़ें';

  @override
  String get addToList => 'लिस्ट में जोड़ें';

  @override
  String get speakToAddMore => 'और जोड़ने के लिए बोलें';

  @override
  String get orderListReady => 'ऑर्डर लिस्ट व्हाट्सएप पर भेजने के लिए तैयार है';

  @override
  String get backToStock => 'स्टॉक पर वापस';

  @override
  String get noOrderItems => 'ऑर्डर लिस्ट में अभी कुछ नहीं है।';

  @override
  String get customerLedger => 'ग्राहक खाता';

  @override
  String get sendReminder => 'याद दिलाएँ';

  @override
  String get history => 'इतिहास';

  @override
  String get noLedgerHistory => 'अभी कोई लेनदेन नहीं है।';

  @override
  String get seeAllBills => 'सभी बिल देखें';

  @override
  String get reversed => 'रिवर्स हुआ';

  @override
  String get addCreditPlus => 'उधार (+)';

  @override
  String get paymentMinus => 'जमा (−)';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get signInTitle => 'अपनी दुकान में साइन इन करें';

  @override
  String get signInSubtitle =>
      'अपना मोबाइल नंबर डालें। पहले से जुड़े दुकानदार सीधे स्टोर पर जाते हैं।';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get resendOtp => 'OTP फिर से भेजें';

  @override
  String get enterOtp => '4-अंकों का OTP डालें';

  @override
  String get otpSentTo => 'डेमो OTP: 4821';

  @override
  String get verifyAndContinue => 'सत्यापित करें और आगे बढ़ें';

  @override
  String get privacyFooter =>
      'आपकी दुकान का डेटा आपके फ़ोन पर सुरक्षित रहता है';

  @override
  String get createYourStore => 'अपना स्टोर बनाएँ';

  @override
  String get addOneOrMoreStores => 'एक या अधिक स्टोर जोड़ें';

  @override
  String get storeName => 'स्टोर का नाम';

  @override
  String get storeType => 'स्टोर का प्रकार';

  @override
  String get areaOrCity => 'इलाका / शहर';

  @override
  String get addStarterItems => 'डेमो शुरुआती आइटम जोड़ें';

  @override
  String get addStoreToList => 'स्टोर लिस्ट में जोड़ें';

  @override
  String get yourStoresTapToSelect => 'आपके स्टोर · चुनने के लिए टैप करें';

  @override
  String storeCount(int count) {
    return '$count स्टोर';
  }

  @override
  String openStore(String name) {
    return '$name खोलें';
  }

  @override
  String get storeKirana => 'किराना';

  @override
  String get storeStationery => 'स्टेशनरी';

  @override
  String get storeGeneral => 'जनरल';

  @override
  String get storeMedical => 'मेडिकल';

  @override
  String get myStores => 'मेरे स्टोर';

  @override
  String get addStore => 'स्टोर जोड़ें';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get appLanguage => 'ऐप की भाषा';

  @override
  String get active => 'सक्रिय';

  @override
  String advanceCredit(String amount) {
    return 'एडवांस $amount';
  }

  @override
  String get custRameshPatel => 'रमेश पटेल';

  @override
  String get custMeenaShah => 'मीना शाह';

  @override
  String get custIqbalBhai => 'इक़बाल भाई';

  @override
  String get scenFullBill => '5-आइटम बिल (₹1,111)';

  @override
  String get scenUnclearQty => 'मात्रा पूछें (जीरा)';

  @override
  String get scenUnknownItem => 'अज्ञात आइटम / भाव पूछें';

  @override
  String get scenAskPriceReply => 'भाव बताएँ (साबूदाना ₹95)';

  @override
  String get scenAddUdhaar => 'उधार जोड़ें (रमेश ₹200)';

  @override
  String get scenRecordPayment => 'जमा लिखें (मीना ₹300)';

  @override
  String get scenRecordExpense => 'खर्च (चाय ₹50)';

  @override
  String get scenCheckLowStock => 'कम स्टॉक देखें';
}
