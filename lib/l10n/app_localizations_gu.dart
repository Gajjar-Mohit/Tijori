// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'તિજોરી';

  @override
  String get navCounter => 'કાઉન્ટર';

  @override
  String get navStock => 'સ્ટોક';

  @override
  String get navKhata => 'ખાતા';

  @override
  String get navHisaab => 'હિસાબ';

  @override
  String get demo => 'ડેમો';

  @override
  String get demoTrial => 'ટ્રાયલ · ડેમો';

  @override
  String get demoShopName => 'શ્રી ગણેશ કિરાણા';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get cancel => 'રદ કરો';

  @override
  String get save => 'સેવ કરો';

  @override
  String get edit => 'બદલો';

  @override
  String get remove => 'હટાવો';

  @override
  String get update => 'અપડેટ કરો';

  @override
  String get reset => 'રીસેટ કરો';

  @override
  String get stop => 'રોકો';

  @override
  String get send => 'મોકલો';

  @override
  String get continueLabel => 'આગળ વધો';

  @override
  String get total => 'કુલ';

  @override
  String get offline => 'ઓફલાઇન';

  @override
  String get todaysSales => 'આજનું વેચાણ';

  @override
  String get counterActive => 'કાઉન્ટર ચાલુ';

  @override
  String draftBillItems(int count) {
    return 'ડ્રાફ્ટ બિલ · $count વસ્તુ';
  }

  @override
  String get speakToCreateBill => 'બિલ બનાવવા માટે બોલો';

  @override
  String get orEnterManually => 'અથવા જાતે બિલ લખો';

  @override
  String get createBill => 'બિલ બનાવો';

  @override
  String get addNewStock => 'નવો સ્ટોક ઉમેરો';

  @override
  String get todaysSummary => 'આજનો હિસાબ';

  @override
  String get enterBillManually => 'જાતે બિલ લખો';

  @override
  String get noInternetManualEntry => 'ઇન્ટરનેટ નથી · જાતે લખો';

  @override
  String get tapToAddFromStock => 'સ્ટોકમાંથી ઉમેરવા ટેપ કરો';

  @override
  String get addNewItem => 'નવી વસ્તુ ઉમેરો';

  @override
  String get itemNameHint => 'વસ્તુનું નામ (જેમ કે, ખાંડ)';

  @override
  String get quantityHint => 'જથ્થો (2 kg)';

  @override
  String get amountHint => 'રકમ (₹90)';

  @override
  String get addItem => 'વસ્તુ ઉમેરો';

  @override
  String get enterItemNameError => 'વસ્તુનું નામ લખો';

  @override
  String get enterValidQtyError => 'સાચો જથ્થો લખો (જેમ કે 2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'સાચી રકમ લખો (જેમ કે 90)';

  @override
  String get confirmBill => 'બિલ પાકું કરો';

  @override
  String get oneQuestionLeft => 'એક સવાલ બાકી';

  @override
  String questionsLeft(int count) {
    return '$count સવાલ બાકી';
  }

  @override
  String get noItemsInBill => 'આ બિલમાં હજી કોઈ વસ્તુ નથી.';

  @override
  String get addItemsManually => 'જાતે વસ્તુ ઉમેરો';

  @override
  String get cash => 'રોકડ';

  @override
  String get upi => 'યુપીઆઈ';

  @override
  String get udhaar => 'ઉધાર';

  @override
  String get cashReceived => 'મળેલી રોકડ';

  @override
  String get changeToReturn => 'પાછા આપવાના પૈસા';

  @override
  String get chooseCustomer => 'ગ્રાહક પસંદ કરો';

  @override
  String get selectCustomerForUdhaar => 'ઉધાર માટે ગ્રાહક પસંદ કરો';

  @override
  String dueAmount(String amount) {
    return 'બાકી $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'ખાતામાં $amount ઉમેરાશે';
  }

  @override
  String get saving => 'સેવ થઈ રહ્યું છે...';

  @override
  String get yesSaveBill => 'હા, બિલ સેવ કરો';

  @override
  String editItemTitle(String name) {
    return '$name બદલો';
  }

  @override
  String ratePerUnit(String unit) {
    return 'ભાવ પ્રતિ $unit (₹)';
  }

  @override
  String get vaultLocked => 'તિજોરી બંધ';

  @override
  String get billSaved => 'બિલ સેવ થયું';

  @override
  String get billReversed => 'બિલ રિવર્સ થયું';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$count વસ્તુ · રોકડ $cash · પાછા $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$count વસ્તુ · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'વોટ્સએપ પર મોકલો';

  @override
  String get print => 'પ્રિન્ટ';

  @override
  String get nextBill => 'આગળનું બિલ';

  @override
  String get tooNoisy => 'વધારે અવાજ છે';

  @override
  String get thinking => 'વિચારી રહ્યું છે...';

  @override
  String get priceNotFound => 'ભાવ મળ્યો નથી';

  @override
  String get needsAnswer => 'જવાબ જોઈએ';

  @override
  String get done => 'થઈ ગયું';

  @override
  String get listening => 'સાંભળી રહ્યું છે...';

  @override
  String get newBill => 'નવું બિલ';

  @override
  String newBillItems(int count) {
    return 'નવું બિલ · $count વસ્તુ';
  }

  @override
  String get voicePromptHint =>
      'બોલો અથવા નીચે ટેપ કરો:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'ફરીથી બોલો';

  @override
  String get couldNotHearClearly => 'છેલ્લી વસ્તુ સ્પષ્ટ સંભળાઈ નથી';

  @override
  String get simulatedVoiceInput => 'ડેમો અવાજ ઇનપુટ';

  @override
  String get typeTranscriptHint => 'વાક્ય લખો (જેમ કે 2 kilo aata)';

  @override
  String get micIsOff => 'માઇક બંધ છે';

  @override
  String get turnOnMicrophone => 'માઇક ચાલુ કરો';

  @override
  String get micPermissionBody =>
      'બોલીને બિલ બનાવવા તિજોરીને માઇકની મંજૂરી જોઈએ છે.';

  @override
  String get enterManually => 'જાતે લખો';

  @override
  String get noInternet => 'ઇન્ટરનેટ નથી';

  @override
  String get noInternetVoiceBody =>
      'લાઇવ અવાજ માટે ઇન્ટરનેટ જોઈએ. અત્યારે જાતે બિલ બનાવી શકો છો.';

  @override
  String get tryVoiceAgain => 'ફરીથી બોલો';

  @override
  String get newStock => 'નવો સ્ટોક';

  @override
  String get searchItemsHint => 'વસ્તુ શોધો...';

  @override
  String get runningLow => 'ઓછો સ્ટોક';

  @override
  String itemCount(int count) {
    return '$count વસ્તુ';
  }

  @override
  String leftQty(String qty) {
    return '$qty બાકી';
  }

  @override
  String get order => 'ઓર્ડર';

  @override
  String get allItems => 'બધી વસ્તુ';

  @override
  String get noMatchingStock => 'કોઈ મળતો સ્ટોક મળ્યો નથી.';

  @override
  String get createOrderList => 'ઓર્ડર લિસ્ટ બનાવો';

  @override
  String get addProduct => 'વસ્તુ ઉમેરો';

  @override
  String get productName => 'વસ્તુનું નામ';

  @override
  String get unit => 'એકમ';

  @override
  String get unitWeightLabel => 'કિલો / ગ્રામ (kg/g)';

  @override
  String get unitVolumeLabel => 'લિટર / મિ.લિ. (L/mL)';

  @override
  String get unitCountLabel => 'નંગ (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'વેચાણ ભાવ પ્રતિ $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'ખરીદ ભાવ પ્રતિ $unit (₹, વૈકલ્પિક)';
  }

  @override
  String get supplierBillPhoto => 'સપ્લાયર બિલ ફોટો';

  @override
  String itemsTapToEdit(int count) {
    return '$count વસ્તુ · બદલવા ટેપ કરો';
  }

  @override
  String get noItemsScanned => 'હજી કોઈ વસ્તુ સ્કેન થઈ નથી.';

  @override
  String get scanDemoBill => 'ડેમો બિલ #418 સ્કેન કરો';

  @override
  String get speakToEditAnything => 'કંઈપણ બદલવા બોલો';

  @override
  String get adding => 'ઉમેરી રહ્યું છે...';

  @override
  String get yesAddToStock => 'હા, સ્ટોકમાં ઉમેરો';

  @override
  String addedToStockMsg(int count) {
    return '$count વસ્તુ સ્ટોકમાં ઉમેરાઈ.';
  }

  @override
  String get couldNotReadBillPhoto => 'બિલ ફોટો વંચાયો નથી.';

  @override
  String get addCredit => 'ઉધાર ઉમેરો';

  @override
  String get totalDue => 'કુલ બાકી';

  @override
  String customerCount(int count) {
    return '$count ગ્રાહક';
  }

  @override
  String get noCustomersYet => 'હજી કોઈ ગ્રાહક નથી. ખાતું શરૂ કરવા ઉધાર ઉમેરો.';

  @override
  String get settled => 'ચૂકવાયું';

  @override
  String get remind => 'યાદ અપાવો';

  @override
  String get recordPayment => 'જમા લખો';

  @override
  String get addCreditUdhaar => 'ઉધાર ઉમેરો';

  @override
  String get customerName => 'ગ્રાહકનું નામ';

  @override
  String get amountLabel => 'રકમ (₹)';

  @override
  String get noteOptional => 'નોંધ (વૈકલ્પિક)';

  @override
  String get addUdhaarByVoiceDemo => 'બોલીને ઉધાર ઉમેરો (ડેમો)';

  @override
  String get expenses => 'ખર્ચ';

  @override
  String get addExpense => 'ખર્ચ ઉમેરો';

  @override
  String get whatDidYouSpendOn => 'શેના પર ખર્ચ થયો?';

  @override
  String get category => 'શ્રેણી';

  @override
  String get totalExpenses => 'કુલ ખર્ચ';

  @override
  String get noExpensesYet => 'હજી કોઈ ખર્ચ નોંધાયો નથી.';

  @override
  String get listen => 'સાંભળો';

  @override
  String get totalSales => 'કુલ વેચાણ';

  @override
  String get tapToAddOrView => 'ઉમેરવા કે જોવા ટેપ કરો';

  @override
  String get estimatedProfit => 'અંદાજિત નફો';

  @override
  String get profit => 'નફો';

  @override
  String get someCostPricesMissing => 'અમુક ખરીદ ભાવ બાકી છે';

  @override
  String get attentionLowStock => 'ધ્યાન · ઓછો સ્ટોક';

  @override
  String get tapToRestock => 'સ્ટોક ભરવા ટેપ કરો';

  @override
  String get recentBills => 'તાજેતરના બિલ';

  @override
  String get reversal => 'રિવર્સલ';

  @override
  String get reverseBill => 'બિલ રિવર્સ કરો';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo રિવર્સ કરવું છે?';
  }

  @override
  String get reverseBillBody =>
      'આનાથી રિવર્સલ એન્ટ્રી બનશે, સ્ટોક પાછો ઉમેરાશે અને ખાતું સુધરશે. મૂળ બિલ ક્યારેય ભૂંસાતું નથી.';

  @override
  String get reverse => 'રિવર્સ કરો';

  @override
  String get chooseYourLanguage => 'તમારી ભાષા પસંદ કરો';

  @override
  String get speakYourShopName => 'તમારી દુકાનનું નામ બોલો';

  @override
  String get heardShopName => 'સાંભળેલું દુકાનનું નામ';

  @override
  String get speakYourFirstBill => 'તમારું પહેલું બિલ બોલો';

  @override
  String get firstBillExample => 'ઉદાહરણ: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'શરૂ કરો';

  @override
  String get shopDetails => 'દુકાનની વિગત';

  @override
  String get shopName => 'દુકાનનું નામ';

  @override
  String get saveShopName => 'નામ સેવ કરો';

  @override
  String get shopNameSaved => 'દુકાનનું નામ સેવ થયું.';

  @override
  String get language => 'ભાષા';

  @override
  String get voiceDemoTools => 'અવાજ અને ડેમો ટૂલ';

  @override
  String get testTooNoisy => 'ટેસ્ટ: વધારે અવાજ';

  @override
  String get testAskMissingPrice => 'ટેસ્ટ: ભાવ પૂછો';

  @override
  String get testNoInternet => 'ટેસ્ટ: ઇન્ટરનેટ નથી';

  @override
  String get testMicDenied => 'ટેસ્ટ: માઇક મંજૂરી નથી';

  @override
  String get openFirstRunSetup => 'પ્રથમ સેટઅપ ખોલો';

  @override
  String get resetDemoData => 'ડેમો ડેટા રીસેટ કરો';

  @override
  String get resetDemoDataBody =>
      'આનાથી મૂળ શ્રી ગણેશ કિરાણાની વસ્તુઓ, ગ્રાહકો, બિલ અને ખર્ચ પાછા આવશે.';

  @override
  String get demoDataReset => 'ડેમો ડેટા રીસેટ થયો.';

  @override
  String get catShop => 'દુકાન';

  @override
  String get catDelivery => 'ડિલિવરી';

  @override
  String get catPackaging => 'પેકિંગ';

  @override
  String get catWages => 'મજૂરી';

  @override
  String get catUtility => 'વીજળી/પાણી';

  @override
  String get prodAata => 'લોટ';

  @override
  String get prodToorDal => 'તુવેર દાળ';

  @override
  String get prodJeera => 'જીરું';

  @override
  String get prodCheeni => 'ખાંડ';

  @override
  String get prodTel => 'તેલ';

  @override
  String get prodMoongDal => 'મગ દાળ';

  @override
  String get expTransportTempo => 'ભાડું / ટેમ્પો';

  @override
  String get expChaiSnacks => 'ચા અને નાસ્તો';

  @override
  String get expCarryBags => 'થેલીઓ';

  @override
  String get whatIsPrice => 'ભાવ શું છે?';

  @override
  String orChoice(String a, String b) {
    return '$a કે $b?';
  }

  @override
  String get todaysBills => 'આજના બિલ';

  @override
  String get totalBilledToday => 'આજનું કુલ બિલિંગ';

  @override
  String get all => 'બધા';

  @override
  String get noBillsYet => 'હજી કોઈ બિલ નથી.';

  @override
  String get delete => 'હટાવો';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo હટાવવું છે?';
  }

  @override
  String get deleteBillBody =>
      'આનાથી રિવર્સલ એન્ટ્રી બનશે, સ્ટોક પાછો ઉમેરાશે અને આજનું કુલ સુધરશે.';

  @override
  String get yesDelete => 'હા, હટાવો';

  @override
  String get billDeleted => 'બિલ રિવર્સ થયું અને સ્ટોક પાછો ઉમેરાયો.';

  @override
  String get paymentMethod => 'ચુકવણીની રીત';

  @override
  String get itemsTapToUpdate => 'વસ્તુ (− કે + થી બદલો)';

  @override
  String get updatedTotal => 'નવું કુલ';

  @override
  String get saveChanges => 'ફેરફાર સેવ કરો';

  @override
  String get billUpdated => 'બિલ અપડેટ થયું.';

  @override
  String get orderList => 'ઓર્ડર લિસ્ટ';

  @override
  String lowStockCount(int count) {
    return '$count ઓછો સ્ટોક';
  }

  @override
  String get addItemManually => 'જાતે વસ્તુ ઉમેરો';

  @override
  String get addToList => 'લિસ્ટમાં ઉમેરો';

  @override
  String get speakToAddMore => 'વધુ ઉમેરવા બોલો';

  @override
  String get orderListReady => 'ઓર્ડર લિસ્ટ વોટ્સએપ પર મોકલવા તૈયાર છે';

  @override
  String get backToStock => 'સ્ટોક પર પાછા';

  @override
  String get noOrderItems => 'ઓર્ડર લિસ્ટમાં હજી કંઈ નથી.';

  @override
  String get customerLedger => 'ગ્રાહક ખાતું';

  @override
  String get sendReminder => 'યાદ અપાવો';

  @override
  String get history => 'ઇતિહાસ';

  @override
  String get noLedgerHistory => 'હજી કોઈ વ્યવહાર નથી.';

  @override
  String get seeAllBills => 'બધા બિલ જુઓ';

  @override
  String get reversed => 'રિવર્સ થયું';

  @override
  String get addCreditPlus => 'ઉધાર (+)';

  @override
  String get paymentMinus => 'જમા (−)';

  @override
  String get navProfile => 'પ્રોફાઇલ';

  @override
  String get signInTitle => 'તમારી દુકાનમાં સાઇન ઇન કરો';

  @override
  String get signInSubtitle =>
      'તમારો મોબાઇલ નંબર લખો. જૂના માલિકો સીધા પોતાના સ્ટોર પર જશે.';

  @override
  String get mobileNumber => 'મોબાઇલ નંબર';

  @override
  String get sendOtp => 'OTP મોકલો';

  @override
  String get resendOtp => 'OTP ફરી મોકલો';

  @override
  String get enterOtp => '4-અંકનો OTP લખો';

  @override
  String get otpSentTo => 'ડેમો OTP: 4821';

  @override
  String get verifyAndContinue => 'ચકાસો અને આગળ વધો';

  @override
  String get privacyFooter => 'તમારી દુકાનનો ડેટા તમારા ફોનમાં સુરક્ષિત રહે છે';

  @override
  String get createYourStore => 'તમારો સ્ટોર બનાવો';

  @override
  String get addOneOrMoreStores => 'એક અથવા વધુ સ્ટોર ઉમેરો';

  @override
  String get storeName => 'સ્ટોરનું નામ';

  @override
  String get storeType => 'સ્ટોરનો પ્રકાર';

  @override
  String get areaOrCity => 'વિસ્તાર / શહેર';

  @override
  String get addStarterItems => 'ડેમો શરૂઆતની વસ્તુ ઉમેરો';

  @override
  String get addStoreToList => 'સ્ટોર લિસ્ટમાં ઉમેરો';

  @override
  String get yourStoresTapToSelect => 'તમારા સ્ટોર · પસંદ કરવા ટેપ કરો';

  @override
  String storeCount(int count) {
    return '$count સ્ટોર';
  }

  @override
  String openStore(String name) {
    return '$name ખોલો';
  }

  @override
  String get storeKirana => 'કિરાણા';

  @override
  String get storeStationery => 'સ્ટેશનરી';

  @override
  String get storeGeneral => 'જનરલ';

  @override
  String get storeMedical => 'મેડિકલ';

  @override
  String get myStores => 'મારા સ્ટોર';

  @override
  String get addStore => 'સ્ટોર ઉમેરો';

  @override
  String get signOut => 'સાઇન આઉટ';

  @override
  String get appLanguage => 'એપની ભાષા';

  @override
  String get active => 'ચાલુ';

  @override
  String advanceCredit(String amount) {
    return 'એડવાન્સ $amount';
  }

  @override
  String get custRameshPatel => 'રમેશ પટેલ';

  @override
  String get custMeenaShah => 'મીના શાહ';

  @override
  String get custIqbalBhai => 'ઇકબાલ ભાઈ';

  @override
  String get scenFullBill => '5-વસ્તુ બિલ (₹1,111)';

  @override
  String get scenUnclearQty => 'જથ્થો પૂછો (જીરું)';

  @override
  String get scenUnknownItem => 'નવી વસ્તુ / ભાવ પૂછો';

  @override
  String get scenAskPriceReply => 'ભાવ જણાવો (સાબુદાણા ₹95)';

  @override
  String get scenAddUdhaar => 'ઉધાર ઉમેરો (રમેશ ₹200)';

  @override
  String get scenRecordPayment => 'જમા લખો (મીના ₹300)';

  @override
  String get scenRecordExpense => 'ખર્ચ (ચા ₹50)';

  @override
  String get scenCheckLowStock => 'ઓછો સ્ટોક જુઓ';
}
