// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'तिजोरी';

  @override
  String get navCounter => 'काउंटर';

  @override
  String get navStock => 'साठा';

  @override
  String get navKhata => 'खाते';

  @override
  String get navHisaab => 'हिशोब';

  @override
  String get demo => 'डेमो';

  @override
  String get demoTrial => 'चाचणी · डेमो';

  @override
  String get demoShopName => 'श्री गणेश किराणा';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get save => 'जतन करा';

  @override
  String get edit => 'बदला';

  @override
  String get remove => 'काढा';

  @override
  String get update => 'अपडेट करा';

  @override
  String get reset => 'रीसेट करा';

  @override
  String get stop => 'थांबवा';

  @override
  String get send => 'पाठवा';

  @override
  String get continueLabel => 'पुढे जा';

  @override
  String get total => 'एकूण';

  @override
  String get offline => 'ऑफलाइन';

  @override
  String get todaysSales => 'आजची विक्री';

  @override
  String get counterActive => 'काउंटर सुरू';

  @override
  String draftBillItems(int count) {
    return 'मसुदा बिल · $count वस्तू';
  }

  @override
  String get speakToCreateBill => 'बिल बनवण्यासाठी बोला';

  @override
  String get orEnterManually => 'किंवा हाताने बिल लिहा';

  @override
  String get createBill => 'बिल बनवा';

  @override
  String get addNewStock => 'नवीन साठा जोडा';

  @override
  String get todaysSummary => 'आजचा हिशोब';

  @override
  String get enterBillManually => 'हाताने बिल लिहा';

  @override
  String get noInternetManualEntry => 'इंटरनेट नाही · हाताने लिहा';

  @override
  String get tapToAddFromStock => 'साठ्यातून जोडण्यासाठी टॅप करा';

  @override
  String get addNewItem => 'नवीन वस्तू जोडा';

  @override
  String get itemNameHint => 'वस्तूचे नाव (उदा. साखर)';

  @override
  String get quantityHint => 'प्रमाण (2 kg)';

  @override
  String get amountHint => 'रक्कम (₹90)';

  @override
  String get addItem => 'वस्तू जोडा';

  @override
  String get enterItemNameError => 'वस्तूचे नाव लिहा';

  @override
  String get enterValidQtyError => 'योग्य प्रमाण लिहा (उदा. 2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'योग्य रक्कम लिहा (उदा. 90)';

  @override
  String get confirmBill => 'बिल पक्के करा';

  @override
  String get oneQuestionLeft => 'एक प्रश्न बाकी';

  @override
  String questionsLeft(int count) {
    return '$count प्रश्न बाकी';
  }

  @override
  String get noItemsInBill => 'या बिलात अजून कोणतीही वस्तू नाही.';

  @override
  String get addItemsManually => 'हाताने वस्तू जोडा';

  @override
  String get cash => 'रोख';

  @override
  String get upi => 'यूपीआय';

  @override
  String get udhaar => 'उधार';

  @override
  String get cashReceived => 'मिळालेली रोख रक्कम';

  @override
  String get changeToReturn => 'परत द्यायचे पैसे';

  @override
  String get chooseCustomer => 'ग्राहक निवडा';

  @override
  String get selectCustomerForUdhaar => 'उधारासाठी ग्राहक निवडा';

  @override
  String dueAmount(String amount) {
    return 'बाकी $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'खात्यात $amount जोडले जाईल';
  }

  @override
  String get saving => 'जतन होत आहे...';

  @override
  String get yesSaveBill => 'होय, बिल जतन करा';

  @override
  String editItemTitle(String name) {
    return '$name बदला';
  }

  @override
  String ratePerUnit(String unit) {
    return 'दर प्रति $unit (₹)';
  }

  @override
  String get vaultLocked => 'तिजोरी बंद';

  @override
  String get billSaved => 'बिल जतन झाले';

  @override
  String get billReversed => 'बिल रिव्हर्स झाले';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count वस्तू · रोख $cash · परत $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count वस्तू · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'व्हॉट्सॲपवर पाठवा';

  @override
  String get print => 'प्रिंट';

  @override
  String get nextBill => 'पुढील बिल';

  @override
  String get tooNoisy => 'खूप गोंगाट';

  @override
  String get thinking => 'विचार करत आहे...';

  @override
  String get priceNotFound => 'भाव सापडला नाही';

  @override
  String get needsAnswer => 'उत्तर हवे';

  @override
  String get done => 'झाले';

  @override
  String get listening => 'ऐकत आहे...';

  @override
  String get newBill => 'नवीन बिल';

  @override
  String newBillItems(int count) {
    return 'नवीन बिल · $count वस्तू';
  }

  @override
  String get voicePromptHint =>
      'बोला किंवा खाली टॅप करा:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'कृपया पुन्हा सांगा';

  @override
  String get couldNotHearClearly => 'शेवटची वस्तू स्पष्ट ऐकू आली नाही';

  @override
  String get simulatedVoiceInput => 'डेमो आवाज इनपुट';

  @override
  String get typeTranscriptHint => 'वाक्य लिहा (उदा. 2 kilo aata)';

  @override
  String get micIsOff => 'माइक बंद आहे';

  @override
  String get turnOnMicrophone => 'माइक चालू करा';

  @override
  String get micPermissionBody =>
      'बोलून बिल बनवण्यासाठी तिजोरीला माइकची परवानगी हवी आहे.';

  @override
  String get enterManually => 'हाताने लिहा';

  @override
  String get noInternet => 'इंटरनेट नाही';

  @override
  String get noInternetVoiceBody =>
      'लाइव्ह आवाजासाठी इंटरनेट हवे. आता हाताने बिल बनवू शकता.';

  @override
  String get tryVoiceAgain => 'पुन्हा बोला';

  @override
  String get newStock => 'नवीन साठा';

  @override
  String get searchItemsHint => 'वस्तू शोधा...';

  @override
  String get runningLow => 'कमी साठा';

  @override
  String itemCount(int count) {
    return '$count वस्तू';
  }

  @override
  String leftQty(String qty) {
    return '$qty शिल्लक';
  }

  @override
  String get order => 'ऑर्डर';

  @override
  String get allItems => 'सर्व वस्तू';

  @override
  String get noMatchingStock => 'जुळणारा साठा सापडला नाही.';

  @override
  String get createOrderList => 'ऑर्डर यादी बनवा';

  @override
  String get addProduct => 'वस्तू जोडा';

  @override
  String get productName => 'वस्तूचे नाव';

  @override
  String get unit => 'एकक';

  @override
  String get unitWeightLabel => 'किलो / ग्रॅम (kg/g)';

  @override
  String get unitVolumeLabel => 'लिटर / मि.ली. (L/mL)';

  @override
  String get unitCountLabel => 'नग (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'विक्री दर प्रति $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'खरेदी दर प्रति $unit (₹, ऐच्छिक)';
  }

  @override
  String get supplierBillPhoto => 'पुरवठादार बिल फोटो';

  @override
  String itemsTapToEdit(int count) {
    return '$count वस्तू · बदलण्यासाठी टॅप करा';
  }

  @override
  String get noItemsScanned => 'अजून कोणतीही वस्तू स्कॅन झाली नाही.';

  @override
  String get scanDemoBill => 'डेमो बिल #418 स्कॅन करा';

  @override
  String get speakToEditAnything => 'काहीही बदलण्यासाठी बोला';

  @override
  String get adding => 'जोडत आहे...';

  @override
  String get yesAddToStock => 'होय, साठ्यात जोडा';

  @override
  String addedToStockMsg(int count) {
    return '$count वस्तू साठ्यात जोडल्या.';
  }

  @override
  String get couldNotReadBillPhoto => 'बिल फोटो वाचता आला नाही.';

  @override
  String get addCredit => 'उधार जोडा';

  @override
  String get totalDue => 'एकूण बाकी';

  @override
  String customerCount(int count) {
    return '$count ग्राहक';
  }

  @override
  String get noCustomersYet =>
      'अजून ग्राहक नाहीत. खाते सुरू करण्यासाठी उधार जोडा.';

  @override
  String get settled => 'चुकते';

  @override
  String get remind => 'आठवण करून द्या';

  @override
  String get recordPayment => 'जमा नोंदवा';

  @override
  String get addCreditUdhaar => 'उधार जोडा';

  @override
  String get customerName => 'ग्राहकाचे नाव';

  @override
  String get amountLabel => 'रक्कम (₹)';

  @override
  String get noteOptional => 'नोंद (ऐच्छिक)';

  @override
  String get addUdhaarByVoiceDemo => 'बोलून उधार जोडा (डेमो)';

  @override
  String get expenses => 'खर्च';

  @override
  String get addExpense => 'खर्च जोडा';

  @override
  String get whatDidYouSpendOn => 'कशावर खर्च झाला?';

  @override
  String get category => 'प्रकार';

  @override
  String get totalExpenses => 'एकूण खर्च';

  @override
  String get noExpensesYet => 'अजून खर्च नोंदवला नाही.';

  @override
  String get listen => 'ऐका';

  @override
  String get totalSales => 'एकूण विक्री';

  @override
  String get tapToAddOrView => 'जोडण्यासाठी किंवा पाहण्यासाठी टॅप करा';

  @override
  String get estimatedProfit => 'अंदाजे नफा';

  @override
  String get profit => 'नफा';

  @override
  String get someCostPricesMissing => 'काही खरेदी दर नाहीत';

  @override
  String get attentionLowStock => 'लक्ष · कमी साठा';

  @override
  String get tapToRestock => 'साठा भरण्यासाठी टॅप करा';

  @override
  String get recentBills => 'अलीकडील बिले';

  @override
  String get reversal => 'रिव्हर्सल';

  @override
  String get reverseBill => 'बिल रिव्हर्स करा';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo रिव्हर्स करायचे?';
  }

  @override
  String get reverseBillBody =>
      'याने रिव्हर्सल नोंद बनेल, साठा परत येईल आणि खाते अद्ययावत होईल. मूळ बिल कधीही हटवले जात नाही.';

  @override
  String get reverse => 'रिव्हर्स करा';

  @override
  String get chooseYourLanguage => 'तुमची भाषा निवडा';

  @override
  String get speakYourShopName => 'दुकानाचे नाव बोला';

  @override
  String get heardShopName => 'ऐकलेले दुकानाचे नाव';

  @override
  String get speakYourFirstBill => 'पहिले बिल बोला';

  @override
  String get firstBillExample => 'उदाहरण: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'सुरू करा';

  @override
  String get shopDetails => 'दुकानाची माहिती';

  @override
  String get shopName => 'दुकानाचे नाव';

  @override
  String get saveShopName => 'नाव जतन करा';

  @override
  String get shopNameSaved => 'दुकानाचे नाव जतन झाले.';

  @override
  String get language => 'भाषा';

  @override
  String get voiceDemoTools => 'आवाज आणि डेमो साधने';

  @override
  String get testTooNoisy => 'चाचणी: खूप गोंगाट';

  @override
  String get testAskMissingPrice => 'चाचणी: भाव विचारा';

  @override
  String get testNoInternet => 'चाचणी: इंटरनेट नाही';

  @override
  String get testMicDenied => 'चाचणी: माइक परवानगी नाही';

  @override
  String get openFirstRunSetup => 'पहिला सेटअप उघडा';

  @override
  String get resetDemoData => 'डेमो डेटा रीसेट करा';

  @override
  String get resetDemoDataBody =>
      'याने मूळ श्री गणेश किराणाच्या वस्तू, ग्राहक, बिले आणि खर्च परत येतील.';

  @override
  String get demoDataReset => 'डेमो डेटा रीसेट झाला.';

  @override
  String get catShop => 'दुकान';

  @override
  String get catDelivery => 'डिलिव्हरी';

  @override
  String get catPackaging => 'पॅकिंग';

  @override
  String get catWages => 'मजुरी';

  @override
  String get catUtility => 'वीज/पाणी';

  @override
  String get prodAata => 'पीठ';

  @override
  String get prodToorDal => 'तूर डाळ';

  @override
  String get prodJeera => 'जिरे';

  @override
  String get prodCheeni => 'साखर';

  @override
  String get prodTel => 'तेल';

  @override
  String get prodMoongDal => 'मूग डाळ';

  @override
  String get expTransportTempo => 'भाडे / टेम्पो';

  @override
  String get expChaiSnacks => 'चहा आणि नाश्ता';

  @override
  String get expCarryBags => 'पिशव्या';

  @override
  String get whatIsPrice => 'भाव काय आहे?';

  @override
  String orChoice(String a, String b) {
    return '$a की $b?';
  }

  @override
  String get todaysBills => 'आजची बिले';

  @override
  String get totalBilledToday => 'आजचे एकूण बिल';

  @override
  String get all => 'सर्व';

  @override
  String get noBillsYet => 'अजून कोणतेही बिल नाही.';

  @override
  String get delete => 'हटवा';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo हटवायचे का?';
  }

  @override
  String get deleteBillBody =>
      'यामुळे बिल परत केले जाईल, स्टॉक परत येईल व आजची एकूण रक्कम बदलेल.';

  @override
  String get yesDelete => 'होय, हटवा';

  @override
  String get billDeleted => 'बिल रद्द केले आणि स्टॉक परत आला.';

  @override
  String get paymentMethod => 'पेमेंट पद्धत';

  @override
  String get itemsTapToUpdate => 'वस्तू (बदलण्यासाठी − किंवा + दाबा)';

  @override
  String get updatedTotal => 'नवीन एकूण';

  @override
  String get saveChanges => 'बदल जतन करा';

  @override
  String get billUpdated => 'बिल अद्ययावत केले.';

  @override
  String get orderList => 'ऑर्डर यादी';

  @override
  String lowStockCount(int count) {
    return '$count कमी स्टॉक';
  }

  @override
  String get addItemManually => 'हाताने वस्तू जोडा';

  @override
  String get addToList => 'यादीत जोडा';

  @override
  String get speakToAddMore => 'अजून जोडण्यासाठी बोला';

  @override
  String get orderListReady => 'व्हॉट्सअॅपवर पाठवण्यासाठी ऑर्डर यादी तयार';

  @override
  String get backToStock => 'स्टॉकवर परत';

  @override
  String get noOrderItems => 'ऑर्डर यादीत अजून काही नाही.';

  @override
  String get customerLedger => 'ग्राहक खाते';

  @override
  String get sendReminder => 'स्मरणपत्र पाठवा';

  @override
  String get history => 'इतिहास';

  @override
  String get noLedgerHistory => 'अजून व्यवहार नाहीत.';

  @override
  String get seeAllBills => 'सर्व बिले पहा';

  @override
  String get reversed => 'रद्द';

  @override
  String get addCreditPlus => 'उधार जोडा (+)';

  @override
  String get paymentMinus => 'जमा (−)';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String get signInTitle => 'तुमच्या दुकानात साइन इन करा';

  @override
  String get signInSubtitle => 'मोबाइल नंबर टाका. जुने मालक थेट दुकानात जातील.';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get sendOtp => 'OTP पाठवा';

  @override
  String get resendOtp => 'पुन्हा OTP पाठवा';

  @override
  String get enterOtp => '4 अंकी OTP टाका';

  @override
  String get otpSentTo => 'डेमो OTP: 4821';

  @override
  String get verifyAndContinue => 'पडताळणी करा व पुढे जा';

  @override
  String get privacyFooter => 'तुमच्या दुकानाचा डेटा फोनवर सुरक्षित राहतो';

  @override
  String get createYourStore => 'तुमचे दुकान तयार करा';

  @override
  String get addOneOrMoreStores => 'एक किंवा अधिक दुकाने जोडा';

  @override
  String get storeName => 'दुकानाचे नाव';

  @override
  String get storeType => 'दुकानाचा प्रकार';

  @override
  String get areaOrCity => 'परिसर / शहर';

  @override
  String get addStarterItems => 'डेमो सुरुवातीच्या वस्तू जोडा';

  @override
  String get addStoreToList => 'यादीत दुकान जोडा';

  @override
  String get yourStoresTapToSelect => 'तुमची दुकाने · निवडण्यासाठी टॅप करा';

  @override
  String storeCount(int count) {
    return '$count दुकाने';
  }

  @override
  String openStore(String name) {
    return '$name उघडा';
  }

  @override
  String get storeKirana => 'किराणा';

  @override
  String get storeStationery => 'स्टेशनरी';

  @override
  String get storeGeneral => 'जनरल';

  @override
  String get storeMedical => 'मेडिकल';

  @override
  String get myStores => 'माझी दुकाने';

  @override
  String get addStore => 'दुकान जोडा';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get appLanguage => 'अॅप भाषा';

  @override
  String get active => 'सक्रिय';

  @override
  String advanceCredit(String amount) {
    return 'आगाऊ $amount';
  }

  @override
  String get custRameshPatel => 'रमेश पटेल';

  @override
  String get custMeenaShah => 'मीना शाह';

  @override
  String get custIqbalBhai => 'इकबाल भाई';

  @override
  String get scenFullBill => '5-वस्तूंचे बिल (₹1,111)';

  @override
  String get scenUnclearQty => 'अस्पष्ट प्रमाण (जिरे)';

  @override
  String get scenUnknownItem => 'अनोळखी वस्तू / किंमत विचारा';

  @override
  String get scenAskPriceReply => 'किंमत उत्तर (साबुदाणा ₹95)';

  @override
  String get scenAddUdhaar => 'उधार जोडा (रमेश ₹200)';

  @override
  String get scenRecordPayment => 'देयक (मीना ₹300)';

  @override
  String get scenRecordExpense => 'खर्च (चहा ₹50)';

  @override
  String get scenCheckLowStock => 'कमी स्टॉक तपासा';
}
