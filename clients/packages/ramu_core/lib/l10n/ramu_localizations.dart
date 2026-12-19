import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'ramu_localizations_en.dart';
import 'ramu_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of RamuLocalizations
/// returned by `RamuLocalizations.of(context)`.
///
/// Applications need to include `RamuLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/ramu_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: RamuLocalizations.localizationsDelegates,
///   supportedLocales: RamuLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the RamuLocalizations.supportedLocales
/// property.
abstract class RamuLocalizations {
  RamuLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static RamuLocalizations of(BuildContext context) {
    return Localizations.of<RamuLocalizations>(context, RamuLocalizations)!;
  }

  static const LocalizationsDelegate<RamuLocalizations> delegate =
      _RamuLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitleMobile.
  ///
  /// In en, this message translates to:
  /// **'Ramu Customer'**
  String get appTitleMobile;

  /// No description provided for @appTitlePos.
  ///
  /// In en, this message translates to:
  /// **'Ramu POS / KDS'**
  String get appTitlePos;

  /// No description provided for @appTitleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Ramu Back-Office'**
  String get appTitleAdmin;

  /// No description provided for @adminSkeletonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Management Console (Phase 1 Skeleton)'**
  String get adminSkeletonSubtitle;

  /// No description provided for @apiLabel.
  ///
  /// In en, this message translates to:
  /// **'API: {url}'**
  String apiLabel(String url);

  /// No description provided for @supabaseConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase: configured'**
  String get supabaseConfigured;

  /// No description provided for @supabaseNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase: not configured (dev mode)'**
  String get supabaseNotConfigured;

  /// No description provided for @healthStatusUp.
  ///
  /// In en, this message translates to:
  /// **'Status: {status} ({service})'**
  String healthStatusUp(String status, String service);

  /// No description provided for @apiOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline / unreachable: {error}'**
  String apiOffline(String error);

  /// No description provided for @refreshHealthCheck.
  ///
  /// In en, this message translates to:
  /// **'Refresh Health Check'**
  String get refreshHealthCheck;

  /// No description provided for @verifyConnection.
  ///
  /// In en, this message translates to:
  /// **'Verify Connection'**
  String get verifyConnection;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get langEnglish;

  /// No description provided for @langIndonesian.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get langIndonesian;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {message}'**
  String errorGeneric(String message);

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Ramu'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your staff account to access POS, Waiter, or KDS.'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @devQuickLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Dev Quick Sign-In'**
  String get devQuickLoginTitle;

  /// No description provided for @devQuickLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not configured. Tap a seeded account to mint a local dev token.'**
  String get devQuickLoginHint;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get invalidCredentials;

  /// No description provided for @staffOnlyWarning.
  ///
  /// In en, this message translates to:
  /// **'POS/KDS requires a staff account.'**
  String get staffOnlyWarning;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleCashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get roleCashier;

  /// No description provided for @roleWaiter.
  ///
  /// In en, this message translates to:
  /// **'Waiter'**
  String get roleWaiter;

  /// No description provided for @roleBarista.
  ///
  /// In en, this message translates to:
  /// **'Barista'**
  String get roleBarista;

  /// No description provided for @roleKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get roleKitchen;

  /// No description provided for @roleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get roleCustomer;

  /// No description provided for @tabPos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get tabPos;

  /// No description provided for @tabOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'Open Orders'**
  String get tabOpenOrders;

  /// No description provided for @tabKds.
  ///
  /// In en, this message translates to:
  /// **'KDS'**
  String get tabKds;

  /// No description provided for @selectOutlet.
  ///
  /// In en, this message translates to:
  /// **'Outlet'**
  String get selectOutlet;

  /// No description provided for @noOutletsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No active outlets found.'**
  String get noOutletsAvailable;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @soldOut86.
  ///
  /// In en, this message translates to:
  /// **'86 / Sold Out'**
  String get soldOut86;

  /// No description provided for @dineIn.
  ///
  /// In en, this message translates to:
  /// **'Dine-In'**
  String get dineIn;

  /// No description provided for @pickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickup;

  /// No description provided for @selectTable.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get selectTable;

  /// No description provided for @noTableSelected.
  ///
  /// In en, this message translates to:
  /// **'No table'**
  String get noTableSelected;

  /// No description provided for @tableOptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Table {code} ({capacity} seats)'**
  String tableOptionLabel(String code, int capacity);

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Current Order'**
  String get cartTitle;

  /// No description provided for @cartEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tap menu items to build an order.'**
  String get cartEmpty;

  /// No description provided for @cartItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String cartItemCount(int count);

  /// No description provided for @couponCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Coupon code (optional)'**
  String get couponCodeLabel;

  /// No description provided for @orderNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Order notes (optional)'**
  String get orderNotesLabel;

  /// No description provided for @estimatedSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Est. Subtotal'**
  String get estimatedSubtotal;

  /// No description provided for @serverPricingNote.
  ///
  /// In en, this message translates to:
  /// **'Final discount, tax, and total are computed by the server.'**
  String get serverPricingNote;

  /// No description provided for @submitOrder.
  ///
  /// In en, this message translates to:
  /// **'Submit Order'**
  String get submitOrder;

  /// No description provided for @submitAndPay.
  ///
  /// In en, this message translates to:
  /// **'Submit & Pay'**
  String get submitAndPay;

  /// No description provided for @orderCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Order {code} created.'**
  String orderCreatedToast(String code);

  /// No description provided for @addToOrder.
  ///
  /// In en, this message translates to:
  /// **'Add to Order'**
  String get addToOrder;

  /// No description provided for @modifiersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Modifiers'**
  String get modifiersTitle;

  /// No description provided for @itemNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Item note (optional)'**
  String get itemNotesLabel;

  /// No description provided for @qtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get qtyLabel;

  /// No description provided for @clearCart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearCart;

  /// No description provided for @menuEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active menu items available.'**
  String get menuEmpty;

  /// No description provided for @openOrdersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No orders matching this filter.'**
  String get openOrdersEmpty;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment'**
  String get orderStatusPending;

  /// No description provided for @orderStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get orderStatusQueued;

  /// No description provided for @orderStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get orderStatusPreparing;

  /// No description provided for @orderStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get orderStatusReady;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay Now'**
  String get payNow;

  /// No description provided for @voidOrder.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get voidOrder;

  /// No description provided for @managerPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Manager PIN Required'**
  String get managerPinTitle;

  /// No description provided for @managerPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Manager Override PIN'**
  String get managerPinLabel;

  /// No description provided for @reasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reasonLabel;

  /// No description provided for @pinRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN and reason.'**
  String get pinRequiredError;

  /// No description provided for @voidSuccess.
  ///
  /// In en, this message translates to:
  /// **'Order {code} voided.'**
  String voidSuccess(String code);

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment — {code}'**
  String paymentTitle(String code);

  /// No description provided for @subtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotalLabel;

  /// No description provided for @discountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discountLabel;

  /// No description provided for @taxLabel.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get taxLabel;

  /// No description provided for @totalDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get totalDueLabel;

  /// No description provided for @remainingDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remainingDueLabel;

  /// No description provided for @addPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Add Split Method'**
  String get addPaymentMethod;

  /// No description provided for @fillRemaining.
  ///
  /// In en, this message translates to:
  /// **'Fill Remaining'**
  String get fillRemaining;

  /// No description provided for @removeLeg.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeLeg;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get paymentMethodCard;

  /// No description provided for @paymentMethodEwallet.
  ///
  /// In en, this message translates to:
  /// **'E-Wallet / QR'**
  String get paymentMethodEwallet;

  /// No description provided for @paymentMethodStoreCredit.
  ///
  /// In en, this message translates to:
  /// **'Store Credit'**
  String get paymentMethodStoreCredit;

  /// No description provided for @amountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amountLabel;

  /// No description provided for @externalRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get externalRefLabel;

  /// No description provided for @capturePayment.
  ///
  /// In en, this message translates to:
  /// **'Capture Payment'**
  String get capturePayment;

  /// No description provided for @paymentSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Captured'**
  String get paymentSuccessTitle;

  /// No description provided for @pointsEarnedMessage.
  ///
  /// In en, this message translates to:
  /// **'Points earned: {points}'**
  String pointsEarnedMessage(int points);

  /// No description provided for @lowStockAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Low-Stock Alerts'**
  String get lowStockAlertsTitle;

  /// No description provided for @lowStockItemLine.
  ///
  /// In en, this message translates to:
  /// **'{name} ({sku}): {qtyAfter} left (reorder at {reorder})'**
  String lowStockItemLine(
    String name,
    String sku,
    String qtyAfter,
    String reorder,
  );

  /// No description provided for @cashDrawerOpenBadge.
  ///
  /// In en, this message translates to:
  /// **'Drawer Open'**
  String get cashDrawerOpenBadge;

  /// No description provided for @cashDrawerClosedBadge.
  ///
  /// In en, this message translates to:
  /// **'Drawer Closed'**
  String get cashDrawerClosedBadge;

  /// No description provided for @openCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Cash Drawer'**
  String get openCashDrawerTitle;

  /// No description provided for @closeCashDrawerTitle.
  ///
  /// In en, this message translates to:
  /// **'Close Cash Drawer'**
  String get closeCashDrawerTitle;

  /// No description provided for @openingFloatLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening Float'**
  String get openingFloatLabel;

  /// No description provided for @actualCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Counted Actual Cash'**
  String get actualCashLabel;

  /// No description provided for @expectedCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected Cash'**
  String get expectedCashLabel;

  /// No description provided for @varianceLabel.
  ///
  /// In en, this message translates to:
  /// **'Variance'**
  String get varianceLabel;

  /// No description provided for @drawerNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get drawerNotesLabel;

  /// No description provided for @openDrawerAction.
  ///
  /// In en, this message translates to:
  /// **'Open Drawer'**
  String get openDrawerAction;

  /// No description provided for @closeDrawerAction.
  ///
  /// In en, this message translates to:
  /// **'Close & Reconcile'**
  String get closeDrawerAction;

  /// No description provided for @drawerOpenedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Cash drawer opened.'**
  String get drawerOpenedSuccess;

  /// No description provided for @drawerClosedSummary.
  ///
  /// In en, this message translates to:
  /// **'Drawer closed. Expected {expected}, Actual {actual}, Variance {variance}.'**
  String drawerClosedSummary(String expected, String actual, String variance);

  /// No description provided for @invalidNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid non-negative amount.'**
  String get invalidNumberError;

  /// No description provided for @logWasteAction.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get logWasteAction;

  /// No description provided for @logWasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Inventory Waste'**
  String get logWasteTitle;

  /// No description provided for @inventoryItemLabel.
  ///
  /// In en, this message translates to:
  /// **'Inventory Item'**
  String get inventoryItemLabel;

  /// No description provided for @wasteQtyLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity ({unit})'**
  String wasteQtyLabel(String unit);

  /// No description provided for @wasteLoggedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Waste recorded for {name}.'**
  String wasteLoggedSuccess(String name);

  /// No description provided for @noInventoryItems.
  ///
  /// In en, this message translates to:
  /// **'No active inventory items found.'**
  String get noInventoryItems;

  /// No description provided for @kdsStationAll.
  ///
  /// In en, this message translates to:
  /// **'All Stations'**
  String get kdsStationAll;

  /// No description provided for @kdsStationBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get kdsStationBar;

  /// No description provided for @kdsStationKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get kdsStationKitchen;

  /// No description provided for @kdsStationRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get kdsStationRetail;

  /// No description provided for @kdsRealtimeLive.
  ///
  /// In en, this message translates to:
  /// **'Realtime Live'**
  String get kdsRealtimeLive;

  /// No description provided for @kdsPollingMode.
  ///
  /// In en, this message translates to:
  /// **'Auto-Poll 10s'**
  String get kdsPollingMode;

  /// No description provided for @kdsQueueEmpty.
  ///
  /// In en, this message translates to:
  /// **'All caught up — no active tickets.'**
  String get kdsQueueEmpty;

  /// No description provided for @kdsElapsedMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String kdsElapsedMinutes(int minutes);

  /// No description provided for @kdsStartPrep.
  ///
  /// In en, this message translates to:
  /// **'Start Prep'**
  String get kdsStartPrep;

  /// No description provided for @kdsMarkReady.
  ///
  /// In en, this message translates to:
  /// **'Mark Ready'**
  String get kdsMarkReady;

  /// No description provided for @kdsMarkServed.
  ///
  /// In en, this message translates to:
  /// **'Mark Served'**
  String get kdsMarkServed;

  /// No description provided for @kdsStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get kdsStatusQueued;

  /// No description provided for @kdsStatusPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get kdsStatusPreparing;

  /// No description provided for @kdsStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get kdsStatusReady;

  /// No description provided for @kdsStatusServed.
  ///
  /// In en, this message translates to:
  /// **'Served'**
  String get kdsStatusServed;

  /// No description provided for @kdsOrderPromotedReady.
  ///
  /// In en, this message translates to:
  /// **'Order {code} is now READY!'**
  String kdsOrderPromotedReady(String code);
}

class _RamuLocalizationsDelegate
    extends LocalizationsDelegate<RamuLocalizations> {
  const _RamuLocalizationsDelegate();

  @override
  Future<RamuLocalizations> load(Locale locale) {
    return SynchronousFuture<RamuLocalizations>(
      lookupRamuLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_RamuLocalizationsDelegate old) => false;
}

RamuLocalizations lookupRamuLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return RamuLocalizationsEn();
    case 'id':
      return RamuLocalizationsId();
  }

  throw FlutterError(
    'RamuLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
