// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appTitle => 'తిజోరీ';

  @override
  String get navCounter => 'కౌంటర్';

  @override
  String get navStock => 'స్టాక్';

  @override
  String get navKhata => 'ఖాతా';

  @override
  String get navHisaab => 'లెక్క';

  @override
  String get demo => 'డెమో';

  @override
  String get demoTrial => 'ట్రయల్ · డెమో';

  @override
  String get demoShopName => 'శ్రీ గణేష్ కిరాణా';

  @override
  String get settings => 'సెట్టింగ్స్';

  @override
  String get cancel => 'రద్దు';

  @override
  String get save => 'సేవ్';

  @override
  String get edit => 'మార్చు';

  @override
  String get remove => 'తీసివేయి';

  @override
  String get update => 'అప్‌డేట్';

  @override
  String get reset => 'రీసెట్';

  @override
  String get stop => 'ఆపు';

  @override
  String get send => 'పంపు';

  @override
  String get continueLabel => 'కొనసాగించు';

  @override
  String get total => 'మొత్తం';

  @override
  String get offline => 'ఆఫ్‌లైన్';

  @override
  String get todaysSales => 'నేటి అమ్మకాలు';

  @override
  String get counterActive => 'కౌంటర్ ఆన్';

  @override
  String draftBillItems(int count) {
    return 'డ్రాఫ్ట్ బిల్ · $count వస్తువులు';
  }

  @override
  String get speakToCreateBill => 'బిల్ కోసం మాట్లాడండి';

  @override
  String get orEnterManually => 'లేదా చేతితో నమోదు చేయండి';

  @override
  String get createBill => 'బిల్ తయారు చేయి';

  @override
  String get addNewStock => 'కొత్త స్టాక్ చేర్చు';

  @override
  String get todaysSummary => 'నేటి సారాంశం';

  @override
  String get enterBillManually => 'బిల్ చేతితో నమోదు చేయండి';

  @override
  String get noInternetManualEntry => 'ఇంటర్నెట్ లేదు · చేతితో నమోదు';

  @override
  String get tapToAddFromStock => 'స్టాక్ నుండి చేర్చడానికి ట్యాప్ చేయండి';

  @override
  String get addNewItem => 'కొత్త వస్తువు చేర్చు';

  @override
  String get itemNameHint => 'వస్తువు పేరు (ఉదా., పంచదార)';

  @override
  String get quantityHint => 'పరిమాణం (2 kg)';

  @override
  String get amountHint => 'మొత్తం (₹90)';

  @override
  String get addItem => 'చేర్చు';

  @override
  String get enterItemNameError => 'వస్తువు పేరు నమోదు చేయండి';

  @override
  String get enterValidQtyError =>
      'సరైన పరిమాణం నమోదు చేయండి (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'సరైన మొత్తం నమోదు చేయండి (90)';

  @override
  String get confirmBill => 'బిల్ నిర్ధారించు';

  @override
  String get oneQuestionLeft => 'ఒక ప్రశ్న మిగిలి ఉంది';

  @override
  String questionsLeft(int count) {
    return '$count ప్రశ్నలు మిగిలి ఉన్నాయి';
  }

  @override
  String get noItemsInBill => 'ఈ బిల్‌లో వస్తువులు లేవు.';

  @override
  String get addItemsManually => 'చేతితో చేర్చు';

  @override
  String get cash => 'నగదు';

  @override
  String get upi => 'యూపీఐ';

  @override
  String get udhaar => 'అప్పు';

  @override
  String get cashReceived => 'అందిన నగదు';

  @override
  String get changeToReturn => 'తిరిగి ఇవ్వాల్సిన చిల్లర';

  @override
  String get chooseCustomer => 'కస్టమర్ ఎంచుకోండి';

  @override
  String get selectCustomerForUdhaar => 'అప్పు కోసం కస్టమర్‌ను ఎంచుకోండి';

  @override
  String dueAmount(String amount) {
    return 'బాకీ $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'ఖాతాలో $amount చేర్చబడుతుంది';
  }

  @override
  String get saving => 'సేవ్ అవుతోంది...';

  @override
  String get yesSaveBill => 'అవును, బిల్ సేవ్ చేయి';

  @override
  String editItemTitle(String name) {
    return '$name మార్చు';
  }

  @override
  String ratePerUnit(String unit) {
    return 'ధర / $unit (₹)';
  }

  @override
  String get vaultLocked => 'తిజోరీ లాక్ అయింది';

  @override
  String get billSaved => 'బిల్ సేవ్ అయింది';

  @override
  String get billReversed => 'బిల్ రివర్స్ అయింది';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count వస్తువులు · నగదు $cash · చిల్లర $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count వస్తువులు · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'వాట్సాప్‌లో పంపు';

  @override
  String get print => 'ప్రింట్';

  @override
  String get nextBill => 'తదుపరి బిల్';

  @override
  String get tooNoisy => 'ఎక్కువ శబ్దం';

  @override
  String get thinking => 'ఆలోచిస్తోంది...';

  @override
  String get priceNotFound => 'ధర దొరకలేదు';

  @override
  String get needsAnswer => 'సమాధానం కావాలి';

  @override
  String get done => 'అయింది';

  @override
  String get listening => 'వింటోంది...';

  @override
  String get newBill => 'కొత్త బిల్';

  @override
  String newBillItems(int count) {
    return 'కొత్త బిల్ · $count వస్తువులు';
  }

  @override
  String get voicePromptHint =>
      'మాట్లాడండి లేదా ట్యాప్ చేయండి:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'మళ్లీ చెప్పండి';

  @override
  String get couldNotHearClearly => 'చివరి వస్తువు స్పష్టంగా వినిపించలేదు';

  @override
  String get simulatedVoiceInput => 'డెమో వాయిస్ ఇన్‌పుట్';

  @override
  String get typeTranscriptHint => 'వాక్యం రాయండి (2 kilo aata)';

  @override
  String get micIsOff => 'మైక్ ఆఫ్';

  @override
  String get turnOnMicrophone => 'మైక్ ఆన్ చేయి';

  @override
  String get micPermissionBody => 'మాట్లాడి బిల్ చేయడానికి మైక్ అనుమతి అవసరం.';

  @override
  String get enterManually => 'చేతితో నమోదు';

  @override
  String get noInternet => 'ఇంటర్నెట్ లేదు';

  @override
  String get noInternetVoiceBody =>
      'లైవ్ వాయిస్ కోసం ఇంటర్నెట్ అవసరం. ఇప్పుడు చేతితో బిల్ చేయవచ్చు.';

  @override
  String get tryVoiceAgain => 'మళ్లీ ప్రయత్నించు';

  @override
  String get newStock => 'కొత్త స్టాక్';

  @override
  String get searchItemsHint => 'వస్తువులు వెతకండి...';

  @override
  String get runningLow => 'తక్కువ స్టాక్';

  @override
  String itemCount(int count) {
    return '$count వస్తువులు';
  }

  @override
  String leftQty(String qty) {
    return '$qty మిగిలింది';
  }

  @override
  String get order => 'ఆర్డర్';

  @override
  String get allItems => 'అన్ని వస్తువులు';

  @override
  String get noMatchingStock => 'సరిపోయే స్టాక్ లేదు.';

  @override
  String get createOrderList => 'ఆర్డర్ జాబితా చేయి';

  @override
  String get addProduct => 'వస్తువు చేర్చు';

  @override
  String get productName => 'వస్తువు పేరు';

  @override
  String get unit => 'యూనిట్';

  @override
  String get unitWeightLabel => 'కిలో / గ్రాము (kg/g)';

  @override
  String get unitVolumeLabel => 'లీటర్ / మి.లీ (L/mL)';

  @override
  String get unitCountLabel => 'పీస్ (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'అమ్మకం ధర / $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'కొనుగోలు ధర / $unit (₹, ఐచ్ఛికం)';
  }

  @override
  String get supplierBillPhoto => 'సప్లయర్ బిల్ ఫోటో';

  @override
  String itemsTapToEdit(int count) {
    return '$count వస్తువులు · మార్చడానికి ట్యాప్';
  }

  @override
  String get noItemsScanned => 'ఇంకా స్కాన్ కాలేదు.';

  @override
  String get scanDemoBill => 'డెమో బిల్ #418 స్కాన్ చేయి';

  @override
  String get speakToEditAnything => 'మార్చడానికి మాట్లాడండి';

  @override
  String get adding => 'చేరుస్తోంది...';

  @override
  String get yesAddToStock => 'అవును, స్టాక్‌లో చేర్చు';

  @override
  String addedToStockMsg(int count) {
    return '$count వస్తువులు స్టాక్‌లో చేర్చబడ్డాయి.';
  }

  @override
  String get couldNotReadBillPhoto => 'బిల్ ఫోటో చదవలేకపోయాము.';

  @override
  String get addCredit => 'అప్పు చేర్చు';

  @override
  String get totalDue => 'మొత్తం బాకీ';

  @override
  String customerCount(int count) {
    return '$count కస్టమర్లు';
  }

  @override
  String get noCustomersYet => 'ఇంకా కస్టమర్లు లేరు.';

  @override
  String get settled => 'చెల్లించబడింది';

  @override
  String get remind => 'గుర్తు చేయి';

  @override
  String get recordPayment => 'జమ నమోదు';

  @override
  String get addCreditUdhaar => 'అప్పు చేర్చు';

  @override
  String get customerName => 'కస్టమర్ పేరు';

  @override
  String get amountLabel => 'మొత్తం (₹)';

  @override
  String get noteOptional => 'నోట్ (ఐచ్ఛికం)';

  @override
  String get addUdhaarByVoiceDemo => 'మాట్లాడి అప్పు చేర్చు (డెమో)';

  @override
  String get expenses => 'ఖర్చులు';

  @override
  String get addExpense => 'ఖర్చు చేర్చు';

  @override
  String get whatDidYouSpendOn => 'దేనిపై ఖర్చు అయింది?';

  @override
  String get category => 'వర్గం';

  @override
  String get totalExpenses => 'మొత్తం ఖర్చులు';

  @override
  String get noExpensesYet => 'ఇంకా ఖర్చులు లేవు.';

  @override
  String get listen => 'వినండి';

  @override
  String get totalSales => 'మొత్తం అమ్మకాలు';

  @override
  String get tapToAddOrView => 'చేర్చడానికి లేదా చూడటానికి ట్యాప్';

  @override
  String get estimatedProfit => 'అంచనా లాభం';

  @override
  String get profit => 'లాభం';

  @override
  String get someCostPricesMissing => 'కొన్ని కొనుగోలు ధరలు లేవు';

  @override
  String get attentionLowStock => 'గమనిక · తక్కువ స్టాక్';

  @override
  String get tapToRestock => 'స్టాక్ నింపడానికి ట్యాప్';

  @override
  String get recentBills => 'ఇటీవలి బిల్లులు';

  @override
  String get reversal => 'రివర్సల్';

  @override
  String get reverseBill => 'బిల్ రివర్స్ చేయి';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo రివర్స్ చేయాలా?';
  }

  @override
  String get reverseBillBody =>
      'ఇది రివర్సల్ ఎంట్రీని సృష్టించి స్టాక్ మరియు ఖాతాను తిరిగి అప్‌డేట్ చేస్తుంది.';

  @override
  String get reverse => 'రివర్స్ చేయి';

  @override
  String get chooseYourLanguage => 'మీ భాషను ఎంచుకోండి';

  @override
  String get speakYourShopName => 'షాప్ పేరు చెప్పండి';

  @override
  String get heardShopName => 'విన్న షాప్ పేరు';

  @override
  String get speakYourFirstBill => 'మొదటి బిల్ చెప్పండి';

  @override
  String get firstBillExample => 'ఉదాహరణ: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'ప్రారంభించు';

  @override
  String get shopDetails => 'షాప్ వివరాలు';

  @override
  String get shopName => 'షాప్ పేరు';

  @override
  String get saveShopName => 'పేరు సేవ్ చేయి';

  @override
  String get shopNameSaved => 'షాప్ పేరు సేవ్ అయింది.';

  @override
  String get language => 'భాష';

  @override
  String get voiceDemoTools => 'వాయిస్ & డెమో టూల్స్';

  @override
  String get testTooNoisy => 'టెస్ట్: ఎక్కువ శబ్దం';

  @override
  String get testAskMissingPrice => 'టెస్ట్: ధర అడుగు';

  @override
  String get testNoInternet => 'టెస్ట్: ఇంటర్నెట్ లేదు';

  @override
  String get testMicDenied => 'టెస్ట్: మైక్ అనుమతి లేదు';

  @override
  String get openFirstRunSetup => 'మొదటి సెటప్ తెరువు';

  @override
  String get resetDemoData => 'డెమో డేటా రీసెట్ చేయి';

  @override
  String get resetDemoDataBody =>
      'శ్రీ గణేష్ కిరాణా డిఫాల్ట్ డేటా తిరిగి లోడ్ అవుతుంది.';

  @override
  String get demoDataReset => 'డెమో డేటా రీసెట్ అయింది.';

  @override
  String get catShop => 'షాప్';

  @override
  String get catDelivery => 'డెలివరీ';

  @override
  String get catPackaging => 'ప్యాకింగ్';

  @override
  String get catWages => 'కూలీ';

  @override
  String get catUtility => 'విద్యుత్/నీరు';

  @override
  String get prodAata => 'పిండి';

  @override
  String get prodToorDal => 'కందిపప్పు';

  @override
  String get prodJeera => 'జీలకర్ర';

  @override
  String get prodCheeni => 'పంచదార';

  @override
  String get prodTel => 'నూనె';

  @override
  String get prodMoongDal => 'పెసరపప్పు';

  @override
  String get expTransportTempo => 'రవాణా / టెంపో';

  @override
  String get expChaiSnacks => 'టీ & టిఫిన్';

  @override
  String get expCarryBags => 'బ్యాగులు';

  @override
  String get whatIsPrice => 'ధర ఎంత?';

  @override
  String orChoice(String a, String b) {
    return '$a లేదా $b?';
  }

  @override
  String get todaysBills => 'ఈరోజు బిల్లులు';

  @override
  String get totalBilledToday => 'ఈరోజు మొత్తం బిల్లు';

  @override
  String get all => 'అన్నీ';

  @override
  String get noBillsYet => 'ఇంకా బిల్లులు లేవు.';

  @override
  String get delete => 'తొలగించు';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo తొలగించాలా?';
  }

  @override
  String get deleteBillBody =>
      'ఇది బిల్లును రద్దు చేసి, స్టాక్‌ను తిరిగి తెచ్చి ఈరోజు మొత్తాన్ని అప్‌డేట్ చేస్తుంది.';

  @override
  String get yesDelete => 'అవును, తొలగించు';

  @override
  String get billDeleted => 'బిల్లు రద్దు చేయబడింది, స్టాక్ తిరిగి వచ్చింది.';

  @override
  String get paymentMethod => 'చెల్లింపు విధానం';

  @override
  String get itemsTapToUpdate => 'వస్తువులు (మార్చడానికి − లేదా + నొక్కండి)';

  @override
  String get updatedTotal => 'కొత్త మొత్తం';

  @override
  String get saveChanges => 'మార్పులను సేవ్ చేయండి';

  @override
  String get billUpdated => 'బిల్లు అప్‌డేట్ అయింది.';

  @override
  String get orderList => 'ఆర్డర్ జాబితా';

  @override
  String lowStockCount(int count) {
    return '$count తక్కువ స్టాక్';
  }

  @override
  String get addItemManually => 'చేతితో వస్తువు జోడించండి';

  @override
  String get addToList => 'జాబితాలో జోడించు';

  @override
  String get speakToAddMore => 'మరిన్ని జోడించడానికి మాట్లాడండి';

  @override
  String get orderListReady => 'వాట్సాప్‌లో పంపడానికి ఆర్డర్ జాబితా సిద్ధం';

  @override
  String get backToStock => 'స్టాక్‌కు వెళ్ళండి';

  @override
  String get noOrderItems => 'ఆర్డర్ జాబితాలో ఇంకా వస్తువులు లేవు.';

  @override
  String get customerLedger => 'కస్టమర్ ఖాతా';

  @override
  String get sendReminder => 'రిమైండర్ పంపండి';

  @override
  String get history => 'చరిత్ర';

  @override
  String get noLedgerHistory => 'ఇంకా లావాదేవీలు లేవు.';

  @override
  String get seeAllBills => 'అన్ని బిల్లులు చూడండి';

  @override
  String get reversed => 'రద్దు';

  @override
  String get addCreditPlus => 'అప్పు జోడించు (+)';

  @override
  String get paymentMinus => 'చెల్లింపు (−)';

  @override
  String get navProfile => 'ప్రొఫైల్';

  @override
  String get signInTitle => 'మీ షాప్‌లో సైన్ ఇన్ చేయండి';

  @override
  String get signInSubtitle =>
      'మొబైల్ నంబర్ నమోదు చేయండి. పాత యజమానులు నేరుగా షాప్‌కు వెళ్తారు.';

  @override
  String get mobileNumber => 'మొబైల్ నంబర్';

  @override
  String get sendOtp => 'OTP పంపండి';

  @override
  String get resendOtp => 'మళ్ళీ OTP పంపండి';

  @override
  String get enterOtp => '4 అంకెల OTP నమోదు చేయండి';

  @override
  String get otpSentTo => 'డెమో OTP: 4821';

  @override
  String get verifyAndContinue => 'ధృవీకరించి కొనసాగండి';

  @override
  String get privacyFooter => 'మీ షాప్ డేటా మీ ఫోన్‌లో సురక్షితంగా ఉంటుంది';

  @override
  String get createYourStore => 'మీ షాప్ సృష్టించండి';

  @override
  String get addOneOrMoreStores =>
      'ఒకటి లేదా అంతకంటే ఎక్కువ షాప్‌లను జోడించండి';

  @override
  String get storeName => 'షాప్ పేరు';

  @override
  String get storeType => 'షాప్ రకం';

  @override
  String get areaOrCity => 'ప్రాంతం / నగరం';

  @override
  String get addStarterItems => 'డెమో ప్రారంభ వస్తువులను జోడించండి';

  @override
  String get addStoreToList => 'జాబితాలో షాప్ జోడించండి';

  @override
  String get yourStoresTapToSelect =>
      'మీ షాప్‌లు · ఎంచుకోవడానికి ట్యాప్ చేయండి';

  @override
  String storeCount(int count) {
    return '$count షాప్‌లు';
  }

  @override
  String openStore(String name) {
    return '$name తెరవండి';
  }

  @override
  String get storeKirana => 'కిరాణా';

  @override
  String get storeStationery => 'స్టేషనరీ';

  @override
  String get storeGeneral => 'జనరల్';

  @override
  String get storeMedical => 'మెడికల్';

  @override
  String get myStores => 'నా షాప్‌లు';

  @override
  String get addStore => 'షాప్ జోడించు';

  @override
  String get signOut => 'సైన్ అవుట్';

  @override
  String get appLanguage => 'యాప్ భాష';

  @override
  String get active => 'యాక్టివ్';

  @override
  String advanceCredit(String amount) {
    return 'అడ్వాన్స్ $amount';
  }

  @override
  String get custRameshPatel => 'రమేష్ పటేల్';

  @override
  String get custMeenaShah => 'మీనా షా';

  @override
  String get custIqbalBhai => 'ఇక్బాల్ భాయ్';

  @override
  String get scenFullBill => '5-వస్తువుల బిల్లు (₹1,111)';

  @override
  String get scenUnclearQty => 'అస్పష్ట పరిమాణం (జీలకర్ర)';

  @override
  String get scenUnknownItem => 'తెలియని వస్తువు / ధర అడగండి';

  @override
  String get scenAskPriceReply => 'ధర సమాధానం (సగ్గుబియ్యం ₹95)';

  @override
  String get scenAddUdhaar => 'అప్పు జోడించు (రమేష్ ₹200)';

  @override
  String get scenRecordPayment => 'చెల్లింపు (మీనా ₹300)';

  @override
  String get scenRecordExpense => 'ఖర్చు (టీ ₹50)';

  @override
  String get scenCheckLowStock => 'తక్కువ స్టాక్ చూడండి';
}
