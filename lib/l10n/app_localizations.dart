import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_as.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_or.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('as'),
    Locale('bn'),
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('kn'),
    Locale('ml'),
    Locale('mr'),
    Locale('or'),
    Locale('pa'),
    Locale('ta'),
    Locale('te'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tijori'**
  String get appTitle;

  /// No description provided for @navCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get navCounter;

  /// No description provided for @navStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @navKhata.
  ///
  /// In en, this message translates to:
  /// **'Khata'**
  String get navKhata;

  /// No description provided for @navHisaab.
  ///
  /// In en, this message translates to:
  /// **'Hisaab'**
  String get navHisaab;

  /// No description provided for @demo.
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demo;

  /// No description provided for @demoTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial · Demo'**
  String get demoTrial;

  /// No description provided for @demoShopName.
  ///
  /// In en, this message translates to:
  /// **'Shree Ganesh Kirana'**
  String get demoShopName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @todaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'\'s sales'**
  String get todaysSales;

  /// No description provided for @counterActive.
  ///
  /// In en, this message translates to:
  /// **'Counter active'**
  String get counterActive;

  /// No description provided for @draftBillItems.
  ///
  /// In en, this message translates to:
  /// **'Draft bill · {count} items'**
  String draftBillItems(int count);

  /// No description provided for @speakToCreateBill.
  ///
  /// In en, this message translates to:
  /// **'Speak to create a bill'**
  String get speakToCreateBill;

  /// No description provided for @orEnterManually.
  ///
  /// In en, this message translates to:
  /// **'Or enter bill manually'**
  String get orEnterManually;

  /// No description provided for @createBill.
  ///
  /// In en, this message translates to:
  /// **'Create bill'**
  String get createBill;

  /// No description provided for @addNewStock.
  ///
  /// In en, this message translates to:
  /// **'Add new stock'**
  String get addNewStock;

  /// No description provided for @todaysSummary.
  ///
  /// In en, this message translates to:
  /// **'Today\'\'s summary'**
  String get todaysSummary;

  /// No description provided for @enterBillManually.
  ///
  /// In en, this message translates to:
  /// **'Enter bill manually'**
  String get enterBillManually;

  /// No description provided for @noInternetManualEntry.
  ///
  /// In en, this message translates to:
  /// **'No internet · Manual entry'**
  String get noInternetManualEntry;

  /// No description provided for @tapToAddFromStock.
  ///
  /// In en, this message translates to:
  /// **'Tap to add from stock'**
  String get tapToAddFromStock;

  /// No description provided for @addNewItem.
  ///
  /// In en, this message translates to:
  /// **'Add new item'**
  String get addNewItem;

  /// No description provided for @itemNameHint.
  ///
  /// In en, this message translates to:
  /// **'Item name (e.g., Cheeni)'**
  String get itemNameHint;

  /// No description provided for @quantityHint.
  ///
  /// In en, this message translates to:
  /// **'Quantity (2 kg)'**
  String get quantityHint;

  /// No description provided for @amountHint.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹90)'**
  String get amountHint;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @enterItemNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter item name'**
  String get enterItemNameError;

  /// No description provided for @enterValidQtyError.
  ///
  /// In en, this message translates to:
  /// **'Enter valid quantity (e.g. 2 kg, 500 g, 1 L)'**
  String get enterValidQtyError;

  /// No description provided for @enterValidAmountError.
  ///
  /// In en, this message translates to:
  /// **'Enter valid total amount (e.g. 90)'**
  String get enterValidAmountError;

  /// No description provided for @confirmBill.
  ///
  /// In en, this message translates to:
  /// **'Confirm bill'**
  String get confirmBill;

  /// No description provided for @oneQuestionLeft.
  ///
  /// In en, this message translates to:
  /// **'One question left'**
  String get oneQuestionLeft;

  /// No description provided for @questionsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} questions left'**
  String questionsLeft(int count);

  /// No description provided for @noItemsInBill.
  ///
  /// In en, this message translates to:
  /// **'No items in this bill yet.'**
  String get noItemsInBill;

  /// No description provided for @addItemsManually.
  ///
  /// In en, this message translates to:
  /// **'Add items manually'**
  String get addItemsManually;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @upi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get upi;

  /// No description provided for @udhaar.
  ///
  /// In en, this message translates to:
  /// **'Udhaar'**
  String get udhaar;

  /// No description provided for @cashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash received'**
  String get cashReceived;

  /// No description provided for @changeToReturn.
  ///
  /// In en, this message translates to:
  /// **'Change to return'**
  String get changeToReturn;

  /// No description provided for @chooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose customer'**
  String get chooseCustomer;

  /// No description provided for @selectCustomerForUdhaar.
  ///
  /// In en, this message translates to:
  /// **'Select customer for Udhaar'**
  String get selectCustomerForUdhaar;

  /// No description provided for @dueAmount.
  ///
  /// In en, this message translates to:
  /// **'Due {amount}'**
  String dueAmount(String amount);

  /// No description provided for @addsToKhata.
  ///
  /// In en, this message translates to:
  /// **'Adds {amount} to Khata'**
  String addsToKhata(String amount);

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @yesSaveBill.
  ///
  /// In en, this message translates to:
  /// **'Yes, save bill'**
  String get yesSaveBill;

  /// No description provided for @editItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editItemTitle(String name);

  /// No description provided for @ratePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Rate per {unit} (₹)'**
  String ratePerUnit(String unit);

  /// No description provided for @vaultLocked.
  ///
  /// In en, this message translates to:
  /// **'Vault locked'**
  String get vaultLocked;

  /// No description provided for @billSaved.
  ///
  /// In en, this message translates to:
  /// **'Bill saved'**
  String get billSaved;

  /// No description provided for @billReversed.
  ///
  /// In en, this message translates to:
  /// **'Bill reversed'**
  String get billReversed;

  /// No description provided for @savedCashSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items · Cash {cash} · Change {change}'**
  String savedCashSummary(int count, String cash, String change);

  /// No description provided for @savedModeSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} items · {mode} · {billNo}'**
  String savedModeSummary(int count, String mode, String billNo);

  /// No description provided for @sendOnWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get sendOnWhatsApp;

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @nextBill.
  ///
  /// In en, this message translates to:
  /// **'Next bill'**
  String get nextBill;

  /// No description provided for @tooNoisy.
  ///
  /// In en, this message translates to:
  /// **'Too noisy'**
  String get tooNoisy;

  /// No description provided for @thinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get thinking;

  /// No description provided for @priceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Price not found'**
  String get priceNotFound;

  /// No description provided for @needsAnswer.
  ///
  /// In en, this message translates to:
  /// **'Needs answer'**
  String get needsAnswer;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening...'**
  String get listening;

  /// No description provided for @newBill.
  ///
  /// In en, this message translates to:
  /// **'New Bill'**
  String get newBill;

  /// No description provided for @newBillItems.
  ///
  /// In en, this message translates to:
  /// **'New Bill · {count} items'**
  String newBillItems(int count);

  /// No description provided for @voicePromptHint.
  ///
  /// In en, this message translates to:
  /// **'Try saying or tapping below:\n\"3 kilo aata, 4 kilo toor dal, aadha kilo jeera, 2 kilo cheeni, 1 litre tel\"'**
  String get voicePromptHint;

  /// No description provided for @pleaseRepeat.
  ///
  /// In en, this message translates to:
  /// **'Please repeat'**
  String get pleaseRepeat;

  /// No description provided for @couldNotHearClearly.
  ///
  /// In en, this message translates to:
  /// **'Could not hear the last item clearly'**
  String get couldNotHearClearly;

  /// No description provided for @simulatedVoiceInput.
  ///
  /// In en, this message translates to:
  /// **'Simulated voice input'**
  String get simulatedVoiceInput;

  /// No description provided for @typeTranscriptHint.
  ///
  /// In en, this message translates to:
  /// **'Type transcript (e.g. 2 kilo aata)'**
  String get typeTranscriptHint;

  /// No description provided for @micIsOff.
  ///
  /// In en, this message translates to:
  /// **'Mic is off'**
  String get micIsOff;

  /// No description provided for @turnOnMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Turn on microphone'**
  String get turnOnMicrophone;

  /// No description provided for @micPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Tijori needs microphone permission to create bills by voice.'**
  String get micPermissionBody;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get enterManually;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get noInternet;

  /// No description provided for @noInternetVoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Voice needs internet in live mode. You can continue billing manually right now.'**
  String get noInternetVoiceBody;

  /// No description provided for @tryVoiceAgain.
  ///
  /// In en, this message translates to:
  /// **'Try voice again'**
  String get tryVoiceAgain;

  /// No description provided for @newStock.
  ///
  /// In en, this message translates to:
  /// **'New stock'**
  String get newStock;

  /// No description provided for @searchItemsHint.
  ///
  /// In en, this message translates to:
  /// **'Search items...'**
  String get searchItemsHint;

  /// No description provided for @runningLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get runningLow;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemCount(int count);

  /// No description provided for @leftQty.
  ///
  /// In en, this message translates to:
  /// **'{qty} left'**
  String leftQty(String qty);

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @allItems.
  ///
  /// In en, this message translates to:
  /// **'All items'**
  String get allItems;

  /// No description provided for @noMatchingStock.
  ///
  /// In en, this message translates to:
  /// **'No matching stock items.'**
  String get noMatchingStock;

  /// No description provided for @createOrderList.
  ///
  /// In en, this message translates to:
  /// **'Create order list'**
  String get createOrderList;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @unitWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Kilogram / gram (kg/g)'**
  String get unitWeightLabel;

  /// No description provided for @unitVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Litre / mL (L/mL)'**
  String get unitVolumeLabel;

  /// No description provided for @unitCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Piece (pc)'**
  String get unitCountLabel;

  /// No description provided for @sellingPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Selling price per {unit} (₹)'**
  String sellingPricePerUnit(String unit);

  /// No description provided for @costPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Cost price per {unit} (₹, optional)'**
  String costPricePerUnit(String unit);

  /// No description provided for @supplierBillPhoto.
  ///
  /// In en, this message translates to:
  /// **'Supplier bill photo'**
  String get supplierBillPhoto;

  /// No description provided for @itemsTapToEdit.
  ///
  /// In en, this message translates to:
  /// **'{count} items · Tap to edit'**
  String itemsTapToEdit(int count);

  /// No description provided for @noItemsScanned.
  ///
  /// In en, this message translates to:
  /// **'No items scanned yet.'**
  String get noItemsScanned;

  /// No description provided for @scanDemoBill.
  ///
  /// In en, this message translates to:
  /// **'Scan Demo bill #418'**
  String get scanDemoBill;

  /// No description provided for @speakToEditAnything.
  ///
  /// In en, this message translates to:
  /// **'Speak to edit anything'**
  String get speakToEditAnything;

  /// No description provided for @adding.
  ///
  /// In en, this message translates to:
  /// **'Adding...'**
  String get adding;

  /// No description provided for @yesAddToStock.
  ///
  /// In en, this message translates to:
  /// **'Yes, add to stock'**
  String get yesAddToStock;

  /// No description provided for @addedToStockMsg.
  ///
  /// In en, this message translates to:
  /// **'Added {count} items to stock.'**
  String addedToStockMsg(int count);

  /// No description provided for @couldNotReadBillPhoto.
  ///
  /// In en, this message translates to:
  /// **'Could not read bill photo.'**
  String get couldNotReadBillPhoto;

  /// No description provided for @addCredit.
  ///
  /// In en, this message translates to:
  /// **'Add credit'**
  String get addCredit;

  /// No description provided for @totalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get totalDue;

  /// No description provided for @customerCount.
  ///
  /// In en, this message translates to:
  /// **'{count} customers'**
  String customerCount(int count);

  /// No description provided for @noCustomersYet.
  ///
  /// In en, this message translates to:
  /// **'No customers yet. Add credit to start a khata.'**
  String get noCustomersYet;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @remind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remind;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @addCreditUdhaar.
  ///
  /// In en, this message translates to:
  /// **'Add credit (Udhaar)'**
  String get addCreditUdhaar;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get customerName;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get amountLabel;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @addUdhaarByVoiceDemo.
  ///
  /// In en, this message translates to:
  /// **'Add udhaar by voice (Demo)'**
  String get addUdhaarByVoiceDemo;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpense;

  /// No description provided for @whatDidYouSpendOn.
  ///
  /// In en, this message translates to:
  /// **'What did you spend on?'**
  String get whatDidYouSpendOn;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get totalExpenses;

  /// No description provided for @noExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded yet.'**
  String get noExpensesYet;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @totalSales.
  ///
  /// In en, this message translates to:
  /// **'Total sales'**
  String get totalSales;

  /// No description provided for @tapToAddOrView.
  ///
  /// In en, this message translates to:
  /// **'Tap to add or view'**
  String get tapToAddOrView;

  /// No description provided for @estimatedProfit.
  ///
  /// In en, this message translates to:
  /// **'Estimated profit'**
  String get estimatedProfit;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @someCostPricesMissing.
  ///
  /// In en, this message translates to:
  /// **'Some cost prices missing'**
  String get someCostPricesMissing;

  /// No description provided for @attentionLowStock.
  ///
  /// In en, this message translates to:
  /// **'Attention · Low stock'**
  String get attentionLowStock;

  /// No description provided for @tapToRestock.
  ///
  /// In en, this message translates to:
  /// **'Tap to restock'**
  String get tapToRestock;

  /// No description provided for @recentBills.
  ///
  /// In en, this message translates to:
  /// **'Recent bills'**
  String get recentBills;

  /// No description provided for @reversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get reversal;

  /// No description provided for @reverseBill.
  ///
  /// In en, this message translates to:
  /// **'Reverse bill'**
  String get reverseBill;

  /// No description provided for @reverseBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse {billNo}?'**
  String reverseBillTitle(String billNo);

  /// No description provided for @reverseBillBody.
  ///
  /// In en, this message translates to:
  /// **'This creates a reversal entry, restores stock, and updates khata if needed. Originals are never deleted.'**
  String get reverseBillBody;

  /// No description provided for @reverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get reverse;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseYourLanguage;

  /// No description provided for @speakYourShopName.
  ///
  /// In en, this message translates to:
  /// **'Speak your shop name'**
  String get speakYourShopName;

  /// No description provided for @heardShopName.
  ///
  /// In en, this message translates to:
  /// **'Heard shop name'**
  String get heardShopName;

  /// No description provided for @speakYourFirstBill.
  ///
  /// In en, this message translates to:
  /// **'Speak your first bill'**
  String get speakYourFirstBill;

  /// No description provided for @firstBillExample.
  ///
  /// In en, this message translates to:
  /// **'Example: \"2 kilo aata, 1 litre tel\"'**
  String get firstBillExample;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @shopDetails.
  ///
  /// In en, this message translates to:
  /// **'Shop details'**
  String get shopDetails;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// No description provided for @saveShopName.
  ///
  /// In en, this message translates to:
  /// **'Save shop name'**
  String get saveShopName;

  /// No description provided for @shopNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Shop name saved.'**
  String get shopNameSaved;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @voiceDemoTools.
  ///
  /// In en, this message translates to:
  /// **'Voice & Demo tools'**
  String get voiceDemoTools;

  /// No description provided for @testTooNoisy.
  ///
  /// In en, this message translates to:
  /// **'Test: Too noisy'**
  String get testTooNoisy;

  /// No description provided for @testAskMissingPrice.
  ///
  /// In en, this message translates to:
  /// **'Test: Ask missing price'**
  String get testAskMissingPrice;

  /// No description provided for @testNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Test: No internet'**
  String get testNoInternet;

  /// No description provided for @testMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Test: Mic permission denied'**
  String get testMicDenied;

  /// No description provided for @openFirstRunSetup.
  ///
  /// In en, this message translates to:
  /// **'Open First Run setup'**
  String get openFirstRunSetup;

  /// No description provided for @resetDemoData.
  ///
  /// In en, this message translates to:
  /// **'Reset demo data'**
  String get resetDemoData;

  /// No description provided for @resetDemoDataBody.
  ///
  /// In en, this message translates to:
  /// **'This restores the default Shree Ganesh Kirana seed products, customers, bills, and expenses.'**
  String get resetDemoDataBody;

  /// No description provided for @demoDataReset.
  ///
  /// In en, this message translates to:
  /// **'Demo data reset.'**
  String get demoDataReset;

  /// No description provided for @catShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get catShop;

  /// No description provided for @catDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get catDelivery;

  /// No description provided for @catPackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get catPackaging;

  /// No description provided for @catWages.
  ///
  /// In en, this message translates to:
  /// **'Wages'**
  String get catWages;

  /// No description provided for @catUtility.
  ///
  /// In en, this message translates to:
  /// **'Utility'**
  String get catUtility;

  /// No description provided for @prodAata.
  ///
  /// In en, this message translates to:
  /// **'Aata'**
  String get prodAata;

  /// No description provided for @prodToorDal.
  ///
  /// In en, this message translates to:
  /// **'Toor dal'**
  String get prodToorDal;

  /// No description provided for @prodJeera.
  ///
  /// In en, this message translates to:
  /// **'Jeera'**
  String get prodJeera;

  /// No description provided for @prodCheeni.
  ///
  /// In en, this message translates to:
  /// **'Cheeni'**
  String get prodCheeni;

  /// No description provided for @prodTel.
  ///
  /// In en, this message translates to:
  /// **'Tel'**
  String get prodTel;

  /// No description provided for @prodMoongDal.
  ///
  /// In en, this message translates to:
  /// **'Moong dal'**
  String get prodMoongDal;

  /// No description provided for @expTransportTempo.
  ///
  /// In en, this message translates to:
  /// **'Transport / Tempo'**
  String get expTransportTempo;

  /// No description provided for @expChaiSnacks.
  ///
  /// In en, this message translates to:
  /// **'Chai & snacks'**
  String get expChaiSnacks;

  /// No description provided for @expCarryBags.
  ///
  /// In en, this message translates to:
  /// **'Carry bags'**
  String get expCarryBags;

  /// No description provided for @whatIsPrice.
  ///
  /// In en, this message translates to:
  /// **'What is the price?'**
  String get whatIsPrice;

  /// No description provided for @orChoice.
  ///
  /// In en, this message translates to:
  /// **'{a} or {b}?'**
  String orChoice(String a, String b);

  /// No description provided for @todaysBills.
  ///
  /// In en, this message translates to:
  /// **'Today\'\'s bills'**
  String get todaysBills;

  /// No description provided for @totalBilledToday.
  ///
  /// In en, this message translates to:
  /// **'Total billed today'**
  String get totalBilledToday;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @noBillsYet.
  ///
  /// In en, this message translates to:
  /// **'No bills recorded yet.'**
  String get noBillsYet;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {billNo}?'**
  String deleteBillTitle(String billNo);

  /// No description provided for @deleteBillBody.
  ///
  /// In en, this message translates to:
  /// **'This creates a reversal entry, restores stock, and updates today\'\'s total.'**
  String get deleteBillBody;

  /// No description provided for @yesDelete.
  ///
  /// In en, this message translates to:
  /// **'Yes, delete'**
  String get yesDelete;

  /// No description provided for @billDeleted.
  ///
  /// In en, this message translates to:
  /// **'Bill reversed and stock restored.'**
  String get billDeleted;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @itemsTapToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Items (tap − or + to update)'**
  String get itemsTapToUpdate;

  /// No description provided for @updatedTotal.
  ///
  /// In en, this message translates to:
  /// **'Updated total'**
  String get updatedTotal;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @billUpdated.
  ///
  /// In en, this message translates to:
  /// **'Bill updated.'**
  String get billUpdated;

  /// No description provided for @orderList.
  ///
  /// In en, this message translates to:
  /// **'Order list'**
  String get orderList;

  /// No description provided for @lowStockCount.
  ///
  /// In en, this message translates to:
  /// **'{count} low-stock'**
  String lowStockCount(int count);

  /// No description provided for @addItemManually.
  ///
  /// In en, this message translates to:
  /// **'Add item manually'**
  String get addItemManually;

  /// No description provided for @addToList.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get addToList;

  /// No description provided for @speakToAddMore.
  ///
  /// In en, this message translates to:
  /// **'Speak to add more items'**
  String get speakToAddMore;

  /// No description provided for @orderListReady.
  ///
  /// In en, this message translates to:
  /// **'Order list ready to send on WhatsApp'**
  String get orderListReady;

  /// No description provided for @backToStock.
  ///
  /// In en, this message translates to:
  /// **'Back to Stock'**
  String get backToStock;

  /// No description provided for @noOrderItems.
  ///
  /// In en, this message translates to:
  /// **'No items in order list yet.'**
  String get noOrderItems;

  /// No description provided for @customerLedger.
  ///
  /// In en, this message translates to:
  /// **'Customer ledger'**
  String get customerLedger;

  /// No description provided for @sendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send reminder'**
  String get sendReminder;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noLedgerHistory.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet.'**
  String get noLedgerHistory;

  /// No description provided for @seeAllBills.
  ///
  /// In en, this message translates to:
  /// **'See all bills'**
  String get seeAllBills;

  /// No description provided for @reversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get reversed;

  /// No description provided for @addCreditPlus.
  ///
  /// In en, this message translates to:
  /// **'Add credit (+)'**
  String get addCreditPlus;

  /// No description provided for @paymentMinus.
  ///
  /// In en, this message translates to:
  /// **'Payment (−)'**
  String get paymentMinus;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your shop'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number. Returning owners go straight to their store.'**
  String get signInSubtitle;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-digit OTP'**
  String get enterOtp;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Demo OTP: 4821'**
  String get otpSentTo;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & continue'**
  String get verifyAndContinue;

  /// No description provided for @privacyFooter.
  ///
  /// In en, this message translates to:
  /// **'Your shop data stays private on your phone'**
  String get privacyFooter;

  /// No description provided for @createYourStore.
  ///
  /// In en, this message translates to:
  /// **'Create your store'**
  String get createYourStore;

  /// No description provided for @addOneOrMoreStores.
  ///
  /// In en, this message translates to:
  /// **'Add one or more stores'**
  String get addOneOrMoreStores;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Store name'**
  String get storeName;

  /// No description provided for @storeType.
  ///
  /// In en, this message translates to:
  /// **'Store type'**
  String get storeType;

  /// No description provided for @areaOrCity.
  ///
  /// In en, this message translates to:
  /// **'Area / City'**
  String get areaOrCity;

  /// No description provided for @addStarterItems.
  ///
  /// In en, this message translates to:
  /// **'Add demo starter items'**
  String get addStarterItems;

  /// No description provided for @addStoreToList.
  ///
  /// In en, this message translates to:
  /// **'Add store to my list'**
  String get addStoreToList;

  /// No description provided for @yourStoresTapToSelect.
  ///
  /// In en, this message translates to:
  /// **'Your stores · Tap to select'**
  String get yourStoresTapToSelect;

  /// No description provided for @storeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stores'**
  String storeCount(int count);

  /// No description provided for @openStore.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openStore(String name);

  /// No description provided for @storeKirana.
  ///
  /// In en, this message translates to:
  /// **'Kirana'**
  String get storeKirana;

  /// No description provided for @storeStationery.
  ///
  /// In en, this message translates to:
  /// **'Stationery'**
  String get storeStationery;

  /// No description provided for @storeGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get storeGeneral;

  /// No description provided for @storeMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get storeMedical;

  /// No description provided for @myStores.
  ///
  /// In en, this message translates to:
  /// **'My stores'**
  String get myStores;

  /// No description provided for @addStore.
  ///
  /// In en, this message translates to:
  /// **'Add store'**
  String get addStore;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @advanceCredit.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}'**
  String advanceCredit(String amount);

  /// No description provided for @custRameshPatel.
  ///
  /// In en, this message translates to:
  /// **'Ramesh Patel'**
  String get custRameshPatel;

  /// No description provided for @custMeenaShah.
  ///
  /// In en, this message translates to:
  /// **'Meena Shah'**
  String get custMeenaShah;

  /// No description provided for @custIqbalBhai.
  ///
  /// In en, this message translates to:
  /// **'Iqbal bhai'**
  String get custIqbalBhai;

  /// No description provided for @scenFullBill.
  ///
  /// In en, this message translates to:
  /// **'5-item bill (₹1,111)'**
  String get scenFullBill;

  /// No description provided for @scenUnclearQty.
  ///
  /// In en, this message translates to:
  /// **'Unclear quantity (Jeera)'**
  String get scenUnclearQty;

  /// No description provided for @scenUnknownItem.
  ///
  /// In en, this message translates to:
  /// **'Unknown item / Ask price'**
  String get scenUnknownItem;

  /// No description provided for @scenAskPriceReply.
  ///
  /// In en, this message translates to:
  /// **'Reply price (Sabudana ₹95)'**
  String get scenAskPriceReply;

  /// No description provided for @scenAddUdhaar.
  ///
  /// In en, this message translates to:
  /// **'Add udhaar (Ramesh ₹200)'**
  String get scenAddUdhaar;

  /// No description provided for @scenRecordPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment (Meena ₹300)'**
  String get scenRecordPayment;

  /// No description provided for @scenRecordExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense (Chai ₹50)'**
  String get scenRecordExpense;

  /// No description provided for @scenCheckLowStock.
  ///
  /// In en, this message translates to:
  /// **'Check low stock'**
  String get scenCheckLowStock;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'as',
    'bn',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mr',
    'or',
    'pa',
    'ta',
    'te',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'as':
      return AppLocalizationsAs();
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
    case 'ml':
      return AppLocalizationsMl();
    case 'mr':
      return AppLocalizationsMr();
    case 'or':
      return AppLocalizationsOr();
    case 'pa':
      return AppLocalizationsPa();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
