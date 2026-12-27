// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Oriya (`or`).
class AppLocalizationsOr extends AppLocalizations {
  AppLocalizationsOr([String locale = 'or']) : super(locale);

  @override
  String get appTitle => 'ତିଜୋରୀ';

  @override
  String get navCounter => 'କାଉଣ୍ଟର';

  @override
  String get navStock => 'ଷ୍ଟକ୍';

  @override
  String get navKhata => 'ଖାତା';

  @override
  String get navHisaab => 'ହିସାବ';

  @override
  String get demo => 'ଡେମୋ';

  @override
  String get demoTrial => 'ଟ୍ରାଏଲ୍ · ଡେମୋ';

  @override
  String get demoShopName => 'ଶ୍ରୀ ଗଣେଶ କିରାନା';

  @override
  String get settings => 'ସେଟିଂସ୍';

  @override
  String get cancel => 'ବାତିଲ୍';

  @override
  String get save => 'ସେଭ୍ କରନ୍ତୁ';

  @override
  String get edit => 'ବଦଳାନ୍ତୁ';

  @override
  String get remove => 'କାଢ଼ନ୍ତୁ';

  @override
  String get update => 'ଅପଡେଟ୍';

  @override
  String get reset => 'ରିସେଟ୍';

  @override
  String get stop => 'ବନ୍ଦ କରନ୍ତୁ';

  @override
  String get send => 'ପଠାନ୍ତୁ';

  @override
  String get continueLabel => 'ଆଗକୁ ବଢ଼ନ୍ତୁ';

  @override
  String get total => 'ମୋଟ';

  @override
  String get offline => 'ଅଫଲାଇନ୍';

  @override
  String get todaysSales => 'ଆଜିର ବିକ୍ରି';

  @override
  String get counterActive => 'କାଉଣ୍ଟର ଚାଲୁ';

  @override
  String draftBillItems(int count) {
    return 'ଡ୍ରାଫ୍ଟ ବିଲ୍ · $count ଜିନିଷ';
  }

  @override
  String get speakToCreateBill => 'ବିଲ୍ ପାଇଁ କୁହନ୍ତୁ';

  @override
  String get orEnterManually => 'କିମ୍ବା ହାତରେ ଲେଖନ୍ତୁ';

  @override
  String get createBill => 'ବିଲ୍ କରନ୍ତୁ';

  @override
  String get addNewStock => 'ନୂଆ ଷ୍ଟକ୍ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get todaysSummary => 'ଆଜିର ହିସାବ';

  @override
  String get enterBillManually => 'ହାତରେ ବିଲ୍ ଲେଖନ୍ତୁ';

  @override
  String get noInternetManualEntry => 'ଇଣ୍ଟରନେଟ୍ ନାହିଁ · ହାତରେ ଲେଖନ୍ତୁ';

  @override
  String get tapToAddFromStock => 'ଷ୍ଟକ୍‌ରୁ ଯୋଡ଼ିବାକୁ ଟ୍ୟାପ୍';

  @override
  String get addNewItem => 'ନୂଆ ଜିନିଷ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get itemNameHint => 'ଜିନିଷ ନାମ (ଯେପରି, ଚିନି)';

  @override
  String get quantityHint => 'ପରିମାଣ (2 kg)';

  @override
  String get amountHint => 'ଟଙ୍କା (₹90)';

  @override
  String get addItem => 'ଯୋଡ଼ନ୍ତୁ';

  @override
  String get enterItemNameError => 'ଜିନିଷ ନାମ ଲେଖନ୍ତୁ';

  @override
  String get enterValidQtyError => 'ସଠିକ୍ ପରିମାଣ ଲେଖନ୍ତୁ (2 kg, 500 g, 1 L)';

  @override
  String get enterValidAmountError => 'ସଠିକ୍ ଟଙ୍କା ଲେଖନ୍ତୁ (90)';

  @override
  String get confirmBill => 'ବିଲ୍ ନିଶ୍ଚିତ କରନ୍ତୁ';

  @override
  String get oneQuestionLeft => 'ଗୋଟିଏ ପ୍ରଶ୍ନ ବାକି';

  @override
  String questionsLeft(int count) {
    return '$countଟି ପ୍ରଶ୍ନ ବାକି';
  }

  @override
  String get noItemsInBill => 'ଏହି ବିଲ୍‌ରେ କିଛି ନାହିଁ।';

  @override
  String get addItemsManually => 'ହାତରେ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get cash => 'ନଗଦ';

  @override
  String get upi => 'ୟୁପିଆଇ';

  @override
  String get udhaar => 'ବାକି';

  @override
  String get cashReceived => 'ମିଳିଥିବା ନଗଦ';

  @override
  String get changeToReturn => 'ଫେରସ୍ତ ଟଙ୍କା';

  @override
  String get chooseCustomer => 'ଗ୍ରାହକ ବାଛନ୍ତୁ';

  @override
  String get selectCustomerForUdhaar => 'ବାକି ପାଇଁ ଗ୍ରାହକ ବାଛନ୍ତୁ';

  @override
  String dueAmount(String amount) {
    return 'ବାକି $amount';
  }

  @override
  String addsToKhata(String amount) {
    return 'ଖାତାରେ $amount ଯୋଡ଼ିହେବ';
  }

  @override
  String get saving => 'ସେଭ୍ ହେଉଛି...';

  @override
  String get yesSaveBill => 'ହଁ, ବିଲ୍ ସେଭ୍ କରନ୍ତୁ';

  @override
  String editItemTitle(String name) {
    return '$name ବଦଳାନ୍ତୁ';
  }

  @override
  String ratePerUnit(String unit) {
    return 'ଦର / $unit (₹)';
  }

  @override
  String get vaultLocked => 'ତିଜୋରୀ ବନ୍ଦ';

  @override
  String get billSaved => 'ବିଲ୍ ସେଭ୍ ହେଲା';

  @override
  String get billReversed => 'ବିଲ୍ ରିଭର୍ସ ହେଲା';

  @override
  String savedCashSummary(int count, String cash, String change) {
    return '$countଟି · ନଗଦ $cash · ଫେରସ୍ତ $change';
  }

  @override
  String savedModeSummary(int count, String mode, String billNo) {
    return '$countଟି · $mode · $billNo';
  }

  @override
  String get sendOnWhatsApp => 'ହ୍ଵାଟସ୍‌ଆପ୍‌ରେ ପଠାନ୍ତୁ';

  @override
  String get print => 'ପ୍ରିଣ୍ଟ';

  @override
  String get nextBill => 'ପର ବିଲ୍';

  @override
  String get tooNoisy => 'ଅଧିକ ଶବ୍ଦ';

  @override
  String get thinking => 'ଭାବୁଛି...';

  @override
  String get priceNotFound => 'ଦାମ ମିଳିଲା ନାହିଁ';

  @override
  String get needsAnswer => 'ଉତ୍ତର ଦରକାର';

  @override
  String get done => 'ହୋଇଗଲା';

  @override
  String get listening => 'ଶୁଣୁଛି...';

  @override
  String get newBill => 'ନୂଆ ବିଲ୍';

  @override
  String newBillItems(int count) {
    return 'ନୂଆ ବିଲ୍ · $countଟି';
  }

  @override
  String get voicePromptHint =>
      'କୁହନ୍ତୁ କିମ୍ବା ଟ୍ୟାପ୍ କରନ୍ତୁ:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"';

  @override
  String get pleaseRepeat => 'ପୁଣି କୁହନ୍ତୁ';

  @override
  String get couldNotHearClearly => 'ଶେଷ ଜିନିଷ ସ୍ପଷ୍ଟ ଶୁଣାଗଲା ନାହିଁ';

  @override
  String get simulatedVoiceInput => 'ଡେମୋ ଭଏସ୍ ଇନପୁଟ୍';

  @override
  String get typeTranscriptHint => 'ବାକ୍ୟ ଲେଖନ୍ତୁ (2 kilo aata)';

  @override
  String get micIsOff => 'ମାଇକ୍ ବନ୍ଦ';

  @override
  String get turnOnMicrophone => 'ମାଇକ୍ ଚାଲୁ କରନ୍ତୁ';

  @override
  String get micPermissionBody => 'କହି ବିଲ୍ କରିବାକୁ ମାଇକ୍ ଅନୁମତି ଦରକାର।';

  @override
  String get enterManually => 'ହାତରେ ଲେଖନ୍ତୁ';

  @override
  String get noInternet => 'ଇଣ୍ଟରନେଟ୍ ନାହିଁ';

  @override
  String get noInternetVoiceBody =>
      'ଲାଇଭ୍ ଭଏସ୍ ପାଇଁ ଇଣ୍ଟରନେଟ୍ ଦରକାର। ଏବେ ହାତରେ ବିଲ୍ କରନ୍ତୁ।';

  @override
  String get tryVoiceAgain => 'ପୁଣି କୁହନ୍ତୁ';

  @override
  String get newStock => 'ନୂଆ ଷ୍ଟକ୍';

  @override
  String get searchItemsHint => 'ଜିନିଷ ଖୋଜନ୍ତୁ...';

  @override
  String get runningLow => 'କମ୍ ଷ୍ଟକ୍';

  @override
  String itemCount(int count) {
    return '$countଟି';
  }

  @override
  String leftQty(String qty) {
    return '$qty ବାକି';
  }

  @override
  String get order => 'ଅର୍ଡର';

  @override
  String get allItems => 'ସବୁ ଜିନିଷ';

  @override
  String get noMatchingStock => 'କୌଣସି ଷ୍ଟକ୍ ମିଳିଲା ନାହିଁ।';

  @override
  String get createOrderList => 'ଅର୍ଡର ତାଲିକା କରନ୍ତୁ';

  @override
  String get addProduct => 'ଜିନିଷ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get productName => 'ଜିନିଷ ନାମ';

  @override
  String get unit => 'ଏକକ';

  @override
  String get unitWeightLabel => 'କିଲୋ / ଗ୍ରାମ (kg/g)';

  @override
  String get unitVolumeLabel => 'ଲିଟର / ମି.ଲି (L/mL)';

  @override
  String get unitCountLabel => 'ପିସ୍ (pc)';

  @override
  String sellingPricePerUnit(String unit) {
    return 'ବିକ୍ରି ଦର / $unit (₹)';
  }

  @override
  String costPricePerUnit(String unit) {
    return 'କିଣା ଦର / $unit (₹, ଇଚ୍ଛାଧୀନ)';
  }

  @override
  String get supplierBillPhoto => 'ସପ୍ଲାୟର ବିଲ୍ ଫଟୋ';

  @override
  String itemsTapToEdit(int count) {
    return '$countଟି · ବଦଳାଇବାକୁ ଟ୍ୟାପ୍';
  }

  @override
  String get noItemsScanned => 'ଏପର୍ଯ୍ୟନ୍ତ ସ୍କାନ୍ ହୋଇନାହିଁ।';

  @override
  String get scanDemoBill => 'ଡେମୋ ବିଲ୍ #418 ସ୍କାନ୍';

  @override
  String get speakToEditAnything => 'ବଦଳାଇବାକୁ କୁହନ୍ତୁ';

  @override
  String get adding => 'ଯୋଡ଼ୁଛି...';

  @override
  String get yesAddToStock => 'ହଁ, ଷ୍ଟକ୍‌ରେ ଯୋଡ଼ନ୍ତୁ';

  @override
  String addedToStockMsg(int count) {
    return '$countଟି ଜିନିଷ ଷ୍ଟକ୍‌ରେ ଯୋଡ଼ିହେଲା।';
  }

  @override
  String get couldNotReadBillPhoto => 'ବିଲ୍ ଫଟୋ ପଢ଼ାଯାଇପାରିଲା ନାହିଁ।';

  @override
  String get addCredit => 'ବାକି ଯୋଡ଼ନ୍ତୁ';

  @override
  String get totalDue => 'ମୋଟ ବାକି';

  @override
  String customerCount(int count) {
    return '$count ଗ୍ରାହକ';
  }

  @override
  String get noCustomersYet => 'ଏପର୍ଯ୍ୟନ୍ତ ଗ୍ରାହକ ନାହାନ୍ତି।';

  @override
  String get settled => 'ପରିଶୋଧ';

  @override
  String get remind => 'ମନେ ପକାନ୍ତୁ';

  @override
  String get recordPayment => 'ଜମା ଲେଖନ୍ତୁ';

  @override
  String get addCreditUdhaar => 'ବାକି ଯୋଡ଼ନ୍ତୁ';

  @override
  String get customerName => 'ଗ୍ରାହକ ନାମ';

  @override
  String get amountLabel => 'ଟଙ୍କା (₹)';

  @override
  String get noteOptional => 'ନୋଟ୍ (ଇଚ୍ଛାଧୀନ)';

  @override
  String get addUdhaarByVoiceDemo => 'କହି ବାକି ଯୋଡ଼ନ୍ତୁ (ଡେମୋ)';

  @override
  String get expenses => 'ଖର୍ଚ୍ଚ';

  @override
  String get addExpense => 'ଖର୍ଚ୍ଚ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get whatDidYouSpendOn => 'କେଉଁଥିରେ ଖର୍ଚ୍ଚ?';

  @override
  String get category => 'ବର୍ଗ';

  @override
  String get totalExpenses => 'ମୋଟ ଖର୍ଚ୍ଚ';

  @override
  String get noExpensesYet => 'ଏପର୍ଯ୍ୟନ୍ତ ଖର୍ଚ୍ଚ ନାହିଁ।';

  @override
  String get listen => 'ଶୁଣନ୍ତୁ';

  @override
  String get totalSales => 'ମୋଟ ବିକ୍ରି';

  @override
  String get tapToAddOrView => 'ଯୋଡ଼ିବାକୁ / ଦେଖିବାକୁ ଟ୍ୟାପ୍';

  @override
  String get estimatedProfit => 'ଆନୁମାନିକ ଲାଭ';

  @override
  String get profit => 'ଲାଭ';

  @override
  String get someCostPricesMissing => 'କିଛି କିଣା ଦର ନାହିଁ';

  @override
  String get attentionLowStock => 'ଧ୍ୟାନ · କମ୍ ଷ୍ଟକ୍';

  @override
  String get tapToRestock => 'ଷ୍ଟକ୍ ଭରିବାକୁ ଟ୍ୟାପ୍';

  @override
  String get recentBills => 'ନିକଟତମ ବିଲ୍';

  @override
  String get reversal => 'ରିଭର୍ସଲ';

  @override
  String get reverseBill => 'ବିଲ୍ ରିଭର୍ସ';

  @override
  String reverseBillTitle(String billNo) {
    return '$billNo ରିଭର୍ସ କରିବେ?';
  }

  @override
  String get reverseBillBody =>
      'ଏହା ରିଭର୍ସଲ ଏଣ୍ଟ୍ରି କରି ଷ୍ଟକ୍ ଓ ଖାତା ଫେରସ୍ତ କରିବ।';

  @override
  String get reverse => 'ରିଭର୍ସ';

  @override
  String get chooseYourLanguage => 'ଆପଣଙ୍କ ଭାଷା ବାଛନ୍ତୁ';

  @override
  String get speakYourShopName => 'ଦୋକାନ ନାମ କୁହନ୍ତୁ';

  @override
  String get heardShopName => 'ଶୁଣା ଦୋକାନ ନାମ';

  @override
  String get speakYourFirstBill => 'ପ୍ରଥମ ବିଲ୍ କୁହନ୍ତୁ';

  @override
  String get firstBillExample => 'ଉଦାହରଣ: \"2 kilo aata, 1 litre tel\"';

  @override
  String get getStarted => 'ଆରମ୍ଭ କରନ୍ତୁ';

  @override
  String get shopDetails => 'ଦୋକାନ ବିବରଣୀ';

  @override
  String get shopName => 'ଦୋକାନ ନାମ';

  @override
  String get saveShopName => 'ନାମ ସେଭ୍';

  @override
  String get shopNameSaved => 'ଦୋକାନ ନାମ ସେଭ୍ ହେଲା।';

  @override
  String get language => 'ଭାଷା';

  @override
  String get voiceDemoTools => 'ଭଏସ୍ ଓ ଡେମୋ ଟୁଲ୍';

  @override
  String get testTooNoisy => 'ଟେଷ୍ଟ: ଅଧିକ ଶବ୍ଦ';

  @override
  String get testAskMissingPrice => 'ଟେଷ୍ଟ: ଦାମ ପଚାରନ୍ତୁ';

  @override
  String get testNoInternet => 'ଟେଷ୍ଟ: ଇଣ୍ଟରନେଟ୍ ନାହିଁ';

  @override
  String get testMicDenied => 'ଟେଷ୍ଟ: ମାଇକ୍ ଅନୁମତି ନାହିଁ';

  @override
  String get openFirstRunSetup => 'ପ୍ରଥମ ସେଟଅପ୍ ଖୋଲନ୍ତୁ';

  @override
  String get resetDemoData => 'ଡେମୋ ଡାଟା ରିସେଟ୍';

  @override
  String get resetDemoDataBody => 'ଶ୍ରୀ ଗଣେଶ କିରାନାର ଡିଫଲ୍ଟ ଡାଟା ଫେରିଆସିବ।';

  @override
  String get demoDataReset => 'ଡେମୋ ଡାଟା ରିସେଟ୍ ହେଲା।';

  @override
  String get catShop => 'ଦୋକାନ';

  @override
  String get catDelivery => 'ଡେଲିଭରି';

  @override
  String get catPackaging => 'ପ୍ୟାକିଂ';

  @override
  String get catWages => 'ମଜୁରୀ';

  @override
  String get catUtility => 'ବିଜୁଳି/ପାଣି';

  @override
  String get prodAata => 'ଅଟା';

  @override
  String get prodToorDal => 'ହରଡ଼ ଡାଲି';

  @override
  String get prodJeera => 'ଜିରା';

  @override
  String get prodCheeni => 'ଚିନି';

  @override
  String get prodTel => 'ତେଲ';

  @override
  String get prodMoongDal => 'ମୁଗ ଡାଲି';

  @override
  String get expTransportTempo => 'ପରିବହନ / ଟେମ୍ପୋ';

  @override
  String get expChaiSnacks => 'ଚା ଓ ଜଳଖିଆ';

  @override
  String get expCarryBags => 'ବ୍ୟାଗ';

  @override
  String get whatIsPrice => 'ଦାମ କେତେ?';

  @override
  String orChoice(String a, String b) {
    return '$a ନା $b?';
  }

  @override
  String get todaysBills => 'ଆଜିର ବିଲ୍';

  @override
  String get totalBilledToday => 'ଆଜିର ମୋଟ ବିଲ୍';

  @override
  String get all => 'ସବୁ';

  @override
  String get noBillsYet => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି ବିଲ୍ ହୋଇନାହିଁ।';

  @override
  String get delete => 'ହଟାନ୍ତୁ';

  @override
  String deleteBillTitle(String billNo) {
    return '$billNo ହଟାଇବେ କି?';
  }

  @override
  String get deleteBillBody =>
      'ଏହା ଏକ ରିଭର୍ସାଲ୍ ଏଣ୍ଟ୍ରି କରିବ, ଷ୍ଟକ୍ ଫେରାଇବ ଓ ଆଜିର ମୋଟ ଅପଡେଟ୍ କରିବ।';

  @override
  String get yesDelete => 'ହଁ, ହଟାନ୍ତୁ';

  @override
  String get billDeleted => 'ବିଲ୍ ରଦ୍ଦ ହେଲା ଓ ଷ୍ଟକ୍ ଫେରିଲା।';

  @override
  String get paymentMethod => 'ପେମେଣ୍ଟ ମାଧ୍ୟମ';

  @override
  String get itemsTapToUpdate => 'ସାମଗ୍ରୀ (ବଦଳାଇବାକୁ − କିମ୍ବା + ଦବାନ୍ତୁ)';

  @override
  String get updatedTotal => 'ନୂଆ ମୋଟ';

  @override
  String get saveChanges => 'ପରିବର୍ତ୍ତନ ସେଭ୍ କରନ୍ତୁ';

  @override
  String get billUpdated => 'ବିଲ୍ ଅପଡେଟ୍ ହେଲା।';

  @override
  String get orderList => 'ଅର୍ଡର ତାଲିକା';

  @override
  String lowStockCount(int count) {
    return '$count କମ୍ ଷ୍ଟକ୍';
  }

  @override
  String get addItemManually => 'ହାତରେ ସାମଗ୍ରୀ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get addToList => 'ତାଲିକାରେ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get speakToAddMore => 'ଆଉ ଯୋଡ଼ିବାକୁ କୁହନ୍ତୁ';

  @override
  String get orderListReady => 'ହ୍ୱାଟ୍ସଆପ୍‌ରେ ପଠାଇବାକୁ ଅର୍ଡର ତାଲିକା ପ୍ରସ୍ତୁତ';

  @override
  String get backToStock => 'ଷ୍ଟକ୍‌କୁ ଫେରନ୍ତୁ';

  @override
  String get noOrderItems => 'ଅର୍ଡର ତାଲିକାରେ କୌଣସି ସାମଗ୍ରୀ ନାହିଁ।';

  @override
  String get customerLedger => 'ଗ୍ରାହକ ଖାତା';

  @override
  String get sendReminder => 'ରିମାଇଣ୍ଡର ପଠାନ୍ତୁ';

  @override
  String get history => 'ଇତିହାସ';

  @override
  String get noLedgerHistory => 'ଏପର୍ଯ୍ୟନ୍ତ କୌଣସି କାରବାର ନାହିଁ।';

  @override
  String get seeAllBills => 'ସବୁ ବିଲ୍ ଦେଖନ୍ତୁ';

  @override
  String get reversed => 'ରଦ୍ଦ';

  @override
  String get addCreditPlus => 'ବାକି ଯୋଡ଼ନ୍ତୁ (+)';

  @override
  String get paymentMinus => 'ପେମେଣ୍ଟ (−)';

  @override
  String get navProfile => 'ପ୍ରୋଫାଇଲ୍';

  @override
  String get signInTitle => 'ଆପଣଙ୍କ ଦୋକାନରେ ସାଇନ୍ ଇନ୍ କରନ୍ତୁ';

  @override
  String get signInSubtitle =>
      'ମୋବାଇଲ୍ ନମ୍ବର ଦିଅନ୍ତୁ। ପୁରୁଣା ମାଲିକ ସିଧା ଦୋକାନକୁ ଯିବେ।';

  @override
  String get mobileNumber => 'ମୋବାଇଲ୍ ନମ୍ବର';

  @override
  String get sendOtp => 'OTP ପଠାନ୍ତୁ';

  @override
  String get resendOtp => 'ପୁଣି OTP ପଠାନ୍ତୁ';

  @override
  String get enterOtp => '4 ଅଙ୍କର OTP ଦିଅନ୍ତୁ';

  @override
  String get otpSentTo => 'ଡେମୋ OTP: 4821';

  @override
  String get verifyAndContinue => 'ଯାଞ୍ଚ କରି ଆଗକୁ ବଢ଼ନ୍ତୁ';

  @override
  String get privacyFooter => 'ଆପଣଙ୍କ ଦୋକାନର ତଥ୍ୟ ଫୋନ୍‌ରେ ସୁରକ୍ଷିତ ରହେ';

  @override
  String get createYourStore => 'ଆପଣଙ୍କ ଦୋକାନ ତିଆରି କରନ୍ତୁ';

  @override
  String get addOneOrMoreStores => 'ଏକ ବା ଏକାଧିକ ଦୋକାନ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get storeName => 'ଦୋକାନର ନାମ';

  @override
  String get storeType => 'ଦୋକାନର ପ୍ରକାର';

  @override
  String get areaOrCity => 'ଅଞ୍ଚଳ / ସହର';

  @override
  String get addStarterItems => 'ଡେମୋ ପ୍ରାରମ୍ଭିକ ସାମଗ୍ରୀ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get addStoreToList => 'ତାଲିକାରେ ଦୋକାନ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get yourStoresTapToSelect => 'ଆପଣଙ୍କ ଦୋକାନ · ବାଛିବାକୁ ଟାପ୍ କରନ୍ତୁ';

  @override
  String storeCount(int count) {
    return '$count ଦୋକାନ';
  }

  @override
  String openStore(String name) {
    return '$name ଖୋଲନ୍ତୁ';
  }

  @override
  String get storeKirana => 'କିରାଣା';

  @override
  String get storeStationery => 'ଷ୍ଟେସନାରୀ';

  @override
  String get storeGeneral => 'ଜେନେରାଲ';

  @override
  String get storeMedical => 'ମେଡିକାଲ';

  @override
  String get myStores => 'ମୋର ଦୋକାନ';

  @override
  String get addStore => 'ଦୋକାନ ଯୋଡ଼ନ୍ତୁ';

  @override
  String get signOut => 'ସାଇନ୍ ଆଉଟ୍';

  @override
  String get appLanguage => 'ଆପ୍ ଭାଷା';

  @override
  String get active => 'ସକ୍ରିୟ';

  @override
  String advanceCredit(String amount) {
    return 'ଅଗ୍ରିମ $amount';
  }

  @override
  String get custRameshPatel => 'ରମେଶ ପଟେଲ';

  @override
  String get custMeenaShah => 'ମୀନା ଶାହ';

  @override
  String get custIqbalBhai => 'ଇକବାଲ ଭାଇ';

  @override
  String get scenFullBill => '5-ସାମଗ୍ରୀ ବିଲ୍ (₹1,111)';

  @override
  String get scenUnclearQty => 'ଅସ୍ପଷ୍ଟ ପରିମାଣ (ଜୀରା)';

  @override
  String get scenUnknownItem => 'ଅଜଣା ସାମଗ୍ରୀ / ଦାମ୍ ପଚାରନ୍ତୁ';

  @override
  String get scenAskPriceReply => 'ଦାମ୍ ଉତ୍ତର (ସାବୁଦାନା ₹95)';

  @override
  String get scenAddUdhaar => 'ବାକି ଯୋଡ଼ନ୍ତୁ (ରମେଶ ₹200)';

  @override
  String get scenRecordPayment => 'ପେମେଣ୍ଟ (ମୀନା ₹300)';

  @override
  String get scenRecordExpense => 'ଖର୍ଚ୍ଚ (ଚା ₹50)';

  @override
  String get scenCheckLowStock => 'କମ୍ ଷ୍ଟକ୍ ଯାଞ୍ଚ';
}
